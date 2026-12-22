"""Training mixtures for the voice model, built on the GPU: near and far voices, horn loudspeakers, quiet sound.

voice_v1 only ever heard close, dry, normally loud voices, so it (and the DeepFilterNet3 default even more) mutes a far
adhan, speech across a room and very quiet speech (reports/adhan_filter.md). Here every voice may be sent through

  - a horn loudspeaker: band-limited (about 300-3400 Hz) and overdriven,
  - a room, a hall or a street: a measured impulse response, or a synthetic one with the echo up to 12 dB louder than
    the direct voice and RT60 up to 3 s,
  - some outdoor or room noise (optional, see Mixer),

and the target is the voice AS HEARD, with its echo: the model must remove instruments, not dry voices.
Music goes through rooms too (an echo must not mean "voice"), and whole mixtures are played at -60 to -3 dBFS.
"""
import math

import torch

SR = 48000


def _rand(n, lo, hi, dev, gen):
    return lo + (hi - lo) * torch.rand(n, device=dev, generator=gen)


def rms(x):
    return x.pow(2).mean(-1, keepdim=True).add(1e-12).sqrt()


def peak(x):
    return x.abs().amax(-1, keepdim=True).clamp_min(1e-6)


def fftconv(x, h):
    """Causal convolution of each row of x [B,T] with its row of h [B,L], cut to T."""
    n = x.shape[-1] + h.shape[-1]
    n = 1 << (n - 1).bit_length()
    return torch.fft.irfft(torch.fft.rfft(x, n) * torch.fft.rfft(h, n), n)[..., : x.shape[-1]]


def synth_rir(b, dev, gen, max_s=2.5, rt=(0.25, 3.0), drr=(-12.0, 10.0)):
    """Impulse responses [b, L]: a direct path at sample 0, a few early reflections, and a decaying noise tail in three
    bands (the highs die first). The direct-to-echo ratio is drawn directly, so "far away" is well covered."""
    L = int(max_s * SR)
    t = torch.arange(L, device=dev) / SR
    rt60 = torch.exp(_rand((b, 1), math.log(rt[0]), math.log(rt[1]), dev, gen))
    f = torch.fft.rfftfreq(L, 1 / SR, device=dev)
    tail = torch.zeros(b, L, device=dev)
    for lo, hi, k in ((0, 500, 1.1), (500, 3000, 1.0), (3000, 24001, 0.45)):
        n = torch.randn(b, L, device=dev, generator=gen)
        n = torch.fft.irfft(torch.fft.rfft(n) * ((f >= lo) & (f < hi)), L)
        tail = tail + n * torch.exp(-6.908 * t / (rt60 * k))
    pre = (_rand((b, 1), 0.002, 0.04, dev, gen) * SR).long()
    tail = tail * (torch.arange(L, device=dev)[None] >= pre)
    for _ in range(6):  # early reflections
        at = (_rand((b, 1), 0.001, 0.08, dev, gen) * SR).long()
        amp = _rand((b, 1), -0.8, 0.8, dev, gen) * peak(tail) * 2
        tail = tail.scatter_add(1, at, amp)
    tail = tail / tail.pow(2).sum(-1, keepdim=True).add(1e-12).sqrt()
    h = tail * 10 ** (-_rand((b, 1), drr[0], drr[1], dev, gen) / 20)
    h[:, 0] += 1.0
    return h


def shape_spectrum(x, gain_of_f):
    n = x.shape[-1]
    f = torch.fft.rfftfreq(n, 1 / SR, device=x.device)[None]
    return torch.fft.irfft(torch.fft.rfft(x) * gain_of_f(f), n)


def bandpass(x, lo, hi, order=4):
    """Butterworth-like band-pass, lo/hi [B,1] in Hz."""
    return shape_spectrum(x, lambda f: 1 / torch.sqrt((1 + (lo / f.clamp_min(1.0)) ** (2 * order)) *
                                                      (1 + (f / hi) ** (2 * order))))


def lowpass(x, hi, order=8):
    return shape_spectrum(x, lambda f: 1 / torch.sqrt(1 + (f / hi) ** (2 * order)))


def tilt(x, db):
    """Gentle spectral tilt: db [B,1] at 8 kHz relative to 250 Hz."""
    return shape_spectrum(x, lambda f: 10 ** (db / 20 * (torch.log2(f.clamp(60, 16000) / 250) / 5)))


class Mixer:
    """raw parts from the loader -> (mixture, target, gain), all [B, T]. `args`: see train.py."""

    def __init__(self, args, dev, rirs=None, seed=0):
        self.a, self.dev = args, dev
        self.rirs = rirs  # [N, L] measured impulse responses, direct path at sample 0, unit energy
        self.gen = torch.Generator(device=dev)
        self.gen.manual_seed(seed)

    def r(self, b, lo=0.0, hi=1.0):
        return _rand((b, 1), lo, hi, self.dev, self.gen)

    def room(self, x, drr=(-12.0, 10.0), rt=(0.25, 3.0)):
        b = x.shape[0]
        h = synth_rir(b, self.dev, self.gen, drr=drr, rt=rt)
        if self.rirs is not None:
            i = torch.randint(len(self.rirs), (b,), device=self.dev, generator=self.gen)
            real = torch.nn.functional.pad(self.rirs[i], (0, max(0, h.shape[1] - self.rirs.shape[1])))[:, : h.shape[1]]
            h = torch.where(self.r(b) < 0.35, real, h)
        y = fftconv(x, h)
        return y * rms(x) / rms(y)

    def horn(self, x):
        b = x.shape[0]
        y = bandpass(x, self.r(b, 200, 500), self.r(b, 2500, 5500))
        y = y / peak(y) * 10 ** (self.r(b, -6, 15) / 20)
        y = torch.tanh(y)
        return y * rms(x) / rms(y)

    @torch.no_grad()
    def __call__(self, v, m, nz, kind, real_far, length):
        """v, m, nz: voice, music, noise [B, T0] (T0 >= length: the start only feeds the echoes and is cut off).
        kind [B,1]: 0 voice + music, 1 voice only, 2 music only. real_far [B,1]: the voice is a real far recording
        (adhan from a street): no room added."""
        a, b = self.a, v.shape[0]
        far = (self.r(b) < a.p_far) & ~real_far
        horn = (self.r(b) < a.p_horn) & ~real_far
        v = torch.where(horn, self.horn(v), v)
        v = torch.where(far, self.room(v), v)
        v = torch.where(self.r(b) < 0.3, tilt(v, self.r(b, -8, 8)), v)
        m = torch.where(self.r(b) < a.p_music_room, self.room(m, drr=(-6.0, 12.0), rt=(0.2, 1.8)), m)
        m = torch.where(self.r(b) < 0.3, tilt(m, self.r(b, -8, 8)), m)
        v, m, nz = v[:, -length:], m[:, -length:], nz[:, -length:]
        has_v = (kind != 2).float()
        v = v * has_v
        # optional (--noise): noise kept as part of the voice. Not used for voice_v2: even though it only ever came with
        # a voice, it taught the model to let noise and rough music through (eval/results/voice_v2.md). Give the noise
        # as --music instead, so it is removed
        noisy = ((self.r(b) < a.p_noise) & ~real_far).float() * has_v
        nz = nz / rms(nz) * rms(v) * 10 ** (-self.r(b, 5, 25) / 20) * noisy
        target = v + nz
        mvr = self.r(b, a.mvr_min, a.mvr_max)
        m = m / rms(m) * torch.where(kind == 2, torch.full_like(mvr, 0.1), rms(v) * 10 ** (mvr / 20))
        m = m * (kind != 1).float()
        mix = target + m
        # old codecs and 16 kHz sources: the same cut on both sides
        cut = self.r(b, 5000, 16000)
        lp = self.r(b) < 0.2
        mix, target = torch.where(lp, lowpass(mix, cut), mix), torch.where(lp, lowpass(target, cut), target)
        quiet = self.r(b) < a.p_quiet
        db = torch.where(quiet, self.r(b, a.level_min, -30.0), self.r(b, -30.0, -3.0))
        g = 10 ** (db / 20) / peak(mix)
        return mix * g, target * g, 10 ** (db / 20)
