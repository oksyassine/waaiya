"""Live captions: word and character error of an Arabic speech model through im-caption (docs/CAPTIONS.md).

No recorded khutba could be downloaded where this was first run, so the test set is synthetic: ten khutba sentences
(written for this test, eval/captions_texts.txt) spoken by two Piper Arabic voices, each clean and in a simulated
mosque (reverberation RT60 1.2 s, pink noise at 10 dB SNR), joined into one 48 kHz "khutba" per voice and condition.
Synthetic speech mispronounces some words, so the error rates are higher than a clear human speaker would get and say
little about real mosques: use them to compare models and settings, and measure real recordings with `score`.

    pip install "sherpa-onnx<2" soundfile scipy numpy jiwer
    # the two voices (Piper, from the sherpa-onnx GitHub release "tts-models"):
    #   vits-piper-ar_JO-kareem-medium.tar.bz2, vits-piper-ar_JO-SA_miro-high.tar.bz2, unpacked into VOICES
    python eval/captions_eval.py make VOICES OUT
    python eval/captions_eval.py score [--clean] models/asr/omnilingual_300m_ctc_int8.onnx OUT [-- im-caption options]
    python eval/captions_eval.py score MODEL --wav khutba.wav --ref khutba.txt   # a real recording and its text

Scoring ignores diacritics, tatweel, punctuation and the spelling of alef, hamza seats, alef maqsura and ta marbuta.
"""
import argparse
import glob
import os
import re
import subprocess
import sys

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
VOICES = ["vits-piper-ar_JO-kareem-medium", "vits-piper-ar_JO-SA_miro-high"]
DIAC = re.compile("[ؐ-ًؚ-ٰٟۖ-ۭـ]")


def norm(s):
    s = DIAC.sub("", s)
    s = re.sub("[إأآٱ]", "ا", s)
    s = s.replace("ى", "ي").replace("ة", "ه").replace("ؤ", "و").replace("ئ", "ي")
    s = re.sub(r"[^\w\s]", " ", s)
    return " ".join(s.split())


def texts():
    return [t for t in open(os.path.join(HERE, "captions_texts.txt"), encoding="utf-8").read().split("\n") if t]


def make(voices_dir, out):
    import sherpa_onnx
    import soundfile as sf
    from scipy.signal import fftconvolve, resample_poly

    os.makedirs(out, exist_ok=True)
    rng = np.random.default_rng(7)

    def rir(sr, rt60=1.2):
        n = int(sr * rt60)
        t = np.arange(n) / sr
        h = rng.standard_normal(n) * np.exp(-6.9 * t / rt60)
        h[0] = 1.0
        for d, g in [(0.011, .6), (0.023, .45), (0.037, .35), (0.052, .3)]:  # early reflections
            h[int(d * sr)] += g
        return h / np.sqrt((h ** 2).sum())

    def pink(n):
        f = np.fft.rfft(rng.standard_normal(n))
        f /= np.sqrt(np.arange(1, len(f) + 1))
        return np.fft.irfft(f, n)

    ts = texts()
    for v in VOICES:
        d = glob.glob(os.path.join(voices_dir, v, "*", ""))[0] if glob.glob(os.path.join(voices_dir, v, "*", "")) \
            else os.path.join(voices_dir, v, "")
        m = glob.glob(d + "*.onnx")[0]
        tts = sherpa_onnx.OfflineTts(sherpa_onnx.OfflineTtsConfig(model=sherpa_onnx.OfflineTtsModelConfig(
            vits=sherpa_onnx.OfflineTtsVitsModelConfig(model=m, tokens=d + "tokens.txt", data_dir=d + "espeak-ng-data"),
            num_threads=4)))
        clean, mosque = [], []
        for t in ts:
            a = tts.generate(t, sid=0, speed=0.95)
            x = np.array(a.samples, dtype=np.float32)
            x = resample_poly(x, 16000, a.sample_rate).astype(np.float32) if a.sample_rate != 16000 else x
            x = np.concatenate([np.zeros(4000, np.float32), x, np.zeros(8000, np.float32)])
            x = 0.3 * x / (np.abs(x).max() + 1e-9)
            y = fftconvolve(x, rir(16000))[:len(x)]
            nz = pink(len(y))
            nz *= np.sqrt((y ** 2).mean() / (nz ** 2).mean()) / 10 ** (10 / 20)
            y = y + nz
            clean.append(x)
            mosque.append((0.3 * y / np.abs(y).max()).astype(np.float32))
        name = v.split("-")[3]
        for c, parts in (("clean", clean), ("mosque", mosque)):
            y = resample_poly(np.concatenate(parts), 3, 1).astype(np.float32)
            sf.write(os.path.join(out, f"khutba_{name}_{c}_48k.wav"), y, 48000, subtype="FLOAT")
    print("made", sorted(os.listdir(out)))


def caption(model, wav, extra, voice=None):
    exe = os.path.join(ROOT, "build", "im-caption")
    cmd = [exe, "-a", model, "--threads", "2"] + extra + (["-m", voice] if voice else []) + [wav]
    env = dict(os.environ, LD_LIBRARY_PATH=os.path.join(ROOT, "third_party", "onnxruntime", "lib"))
    r = subprocess.run(cmd, capture_output=True, text=True, env=env)
    if r.returncode != 0:
        sys.exit(r.stderr)
    hyp = " ".join(re.sub(r"^\[\d+:\d+\] ", "", l) for l in r.stdout.split("\n") if l.startswith("["))
    return hyp, float(re.search(r"per_second=([\d.]+)", r.stderr).group(1))


def score(a):
    import jiwer
    voice = os.path.join(ROOT, "models", "dfn3", "dfn3_stream_int8.onnx") if a.clean else None
    if a.wav:
        jobs = [(os.path.basename(a.wav), a.wav, open(a.ref, encoding="utf-8").read())]
    else:
        ref = " ".join(texts())
        jobs = [(os.path.basename(p)[7:-8], p, ref) for p in sorted(glob.glob(os.path.join(a.dir, "khutba_*_48k.wav")))]
    for name, wav, ref in jobs:
        for v in ([None, voice] if voice else [None]):
            hyp, ps = caption(a.model, wav, a.extra, v)
            r, h = norm(ref), norm(hyp) or "x"
            print(f"{name:16s} {'cleaned' if v else 'raw    '}  WER {jiwer.wer(r, h):6.1%}  CER {jiwer.cer(r, h):6.1%}"
                  f"  time per second of audio {ps:.3f}")


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    m = sub.add_parser("make")
    m.add_argument("voices")
    m.add_argument("out")
    s = sub.add_parser("score")
    s.add_argument("model")
    s.add_argument("dir", nargs="?")
    s.add_argument("--wav")
    s.add_argument("--ref")
    s.add_argument("--clean", action="store_true", help="also score with the voice model first (-m)")
    s.add_argument("extra", nargs=argparse.REMAINDER, help="after --: options for im-caption")
    a = p.parse_args()
    if a.cmd == "make":
        make(a.voices, a.out)
    else:
        a.extra = [x for x in a.extra if x != "--"]
        if not a.dir and not (a.wav and a.ref):
            p.error("give OUT (made by make) or --wav and --ref")
        score(a)


if __name__ == "__main__":
    main()
