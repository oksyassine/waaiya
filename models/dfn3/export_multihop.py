"""Multi-hop streaming DeepFilterNet3: one ONNX run processes K hops (frames) at once.

Same engine contract as export_stream.py, with im.hop = K * 480. On slow CPUs (32-bit TV chips) the time per run is
mostly per-operator overhead (583 nodes for 480 samples), so running K frames through each operator at once divides
that overhead by K. Output is the same stream as the single-hop model, sample for sample (up to float rounding):
the K frames go through the same layers in time order (GRUs get a K-long sequence, the causal convs see their past
frames from the state plus the K new ones, the running norms use the closed form of their recursion).
Extra delay: the engine waits for K hops before a run, so (K - 1) * 10 ms more.

    python export_multihop.py --k 4 --out dfn3_stream_k4.onnx
"""
import argparse
import inspect
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import numpy as np
import torch

from export_stream import StreamDFN3, build, run_nopad


class StreamDFN3K(StreamDFN3):
    def __init__(self, model, df_state, k: int):
        super().__init__(model, df_state)
        assert k >= 2
        self.k = k
        a = self.alpha
        # x_t = a x_{t-1} + (1 - a) v_t for t = 0..K-1  ->  x = P * x_prev + W @ v
        w = torch.zeros(k, k, dtype=torch.float64)
        for t in range(k):
            for s in range(t + 1):
                w[t, s] = (1 - a) * a ** (t - s)
        self.register_buffer("ema_w", w.float())
        self.register_buffer("ema_p", torch.tensor([[a ** (t + 1)] for t in range(k)], dtype=torch.float64).float())
        o = self.order
        self.register_buffer("win_idx", (torch.arange(k)[:, None] + torch.arange(o)[None]).long())  # [K, O]
        self.register_buffer("tgt_idx", torch.arange(k) + (o - 1 - self.la))

    def forward(self, audio_in: torch.Tensor, state_in: torch.Tensor):
        m, K, hop = self.m, self.k, self.hop
        ana_mem = self.get(state_in, "ana_mem")
        syn_mem = self.get(state_in, "syn_mem")
        erb_norm = self.get(state_in, "erb_norm")
        unit_norm = self.get(state_in, "unit_norm")
        erb_hist = self.get(state_in, "erb_hist")
        specf_hist = self.get(state_in, "specf_hist")
        c0_hist = self.get(state_in, "c0_hist")
        spec_hist = self.get(state_in, "spec_hist")
        h_enc = self.get(state_in, "h_enc")
        h_erb = self.get(state_in, "h_erb")
        h_df = self.get(state_in, "h_df")

        # analysis, K frames
        x = audio_in.reshape(K, hop)
        prev = torch.cat([ana_mem[None], x[:-1]])
        frames = torch.cat([prev, x], 1) * self.win  # [K, N]
        re = frames @ self.fwd_re  # [K, F]
        im = frames @ self.fwd_im

        # features
        erb = (re * re + im * im) @ self.erb_mean_fb
        erb_db = 10.0 * torch.log10(erb + 1e-10)  # [K, E]
        erb_norm_seq = self.ema_p * erb_norm[None] + self.ema_w @ erb_db
        feat_erb = (erb_db - erb_norm_seq) / 40.0
        re_l = re[:, : self.nb_df]
        im_l = im[:, : self.nb_df]
        mag = torch.sqrt(re_l * re_l + im_l * im_l)
        unit_seq = self.ema_p * unit_norm[None] + self.ema_w @ mag
        sq = torch.sqrt(unit_seq)
        feat_spec = torch.stack([re_l / sq, im_l / sq], 1)  # [K, 2, F']

        # encoder
        fe = torch.cat([erb_hist, feat_erb]).reshape(1, 1, K + 2, self.nb_erb)
        e0 = run_nopad(m.enc.erb_conv0, fe)  # [1, C, K, E]
        e1 = m.enc.erb_conv1(e0)
        e2 = m.enc.erb_conv2(e1)
        e3 = m.enc.erb_conv3(e2)
        fs = torch.cat([specf_hist, feat_spec]).permute(1, 0, 2).reshape(1, 2, K + 2, self.nb_df)
        c0 = run_nopad(m.enc.df_conv0, fs)  # [1, ch, K, F']
        c1 = m.enc.df_conv1(c0)
        cemb = m.enc.df_fc_emb(c1.permute(0, 2, 3, 1).flatten(2))
        emb = m.enc.combine(e3.permute(0, 2, 3, 1).flatten(2), cemb)
        emb, h_enc_new = m.enc.emb_gru(emb, h_enc)

        # ERB decoder
        emb_d, h_erb_new = m.erb_dec.emb_gru(emb, h_erb)
        f8 = e3.shape[3]
        emb_d = emb_d.view(1, K, f8, -1).permute(0, 3, 1, 2)
        d3 = m.erb_dec.convt3(m.erb_dec.conv3p(e3) + emb_d)
        d2 = m.erb_dec.convt2(m.erb_dec.conv2p(e2) + d3)
        d1 = m.erb_dec.convt1(m.erb_dec.conv1p(e1) + d2)
        mask = m.erb_dec.conv0_out(m.erb_dec.conv0p(e0) + d1)  # [1, 1, K, E]

        # DF decoder
        c, h_df_new = m.df_dec.df_gru(emb, h_df)
        if m.df_dec.df_skip is not None:
            c = c + m.df_dec.df_skip(emb)
        c0_new = c0[0].permute(1, 0, 2)  # [K, ch, F']
        c0_all = torch.cat([c0_hist, c0_new])
        c0_seq = c0_all.permute(1, 0, 2).reshape(1, self.ch, self.kt - 1 + K, self.nb_df)
        c0p = run_nopad(m.df_dec.df_convp, c0_seq).permute(0, 2, 3, 1)  # [1, K, F', O*2]
        c = m.df_dec.df_out(c).view(1, K, self.nb_df, self.order * 2) + c0p
        coefs = c.view(K, self.nb_df, self.order, 2)

        # deep filter + ERB gain; output frame t uses spectrum frames t-(order-1)..t
        spec_all = torch.cat([spec_hist, torch.stack([re, im], 1)])  # [O-1+K, 2, F]
        target = spec_all[self.tgt_idx]  # [K, 2, F]
        gain = mask.reshape(K, self.nb_erb) @ m.mask.erb_inv_fb  # [K, F]
        out_re = target[:, 0] * gain
        out_im = target[:, 1] * gain
        sw = spec_all[self.win_idx][..., : self.nb_df]  # [K, O, 2, F']
        cr = coefs[..., 0].permute(0, 2, 1)  # [K, O, F']
        ci = coefs[..., 1].permute(0, 2, 1)
        df_re = (sw[:, :, 0] * cr - sw[:, :, 1] * ci).sum(1)
        df_im = (sw[:, :, 0] * ci + sw[:, :, 1] * cr).sum(1)
        out_re = torch.cat([df_re, out_re[:, self.nb_df:]], 1)
        out_im = torch.cat([df_im, out_im[:, self.nb_df:]], 1)

        # synthesis, overlap-add of K frames
        y = (out_re @ self.inv_re + out_im @ self.inv_im) * self.win  # [K, N]
        tails = torch.cat([syn_mem[None], y[:-1, hop:]])
        audio_out = (y[:, :hop] + tails).reshape(-1)
        new_state = torch.cat([
            x[-1],
            y[-1, hop:],
            erb_norm_seq[-1],
            unit_seq[-1],
            torch.cat([erb_hist, feat_erb])[-2:].flatten(),
            torch.cat([specf_hist, feat_spec])[-2:].flatten(),
            c0_all[-(self.kt - 1):].flatten(),
            spec_all[-(self.order - 1):].flatten(),
            h_enc_new.flatten(),
            h_erb_new.flatten(),
            h_df_new.flatten(),
        ])
        return audio_out, new_state


def parity(s1: StreamDFN3, sk: StreamDFN3K, seconds: float = 4.0) -> float:
    """Max |difference| between the single-hop and K-hop streams on music-like noise."""
    torch.manual_seed(0)
    n = int(seconds * s1.sr) // (s1.hop * sk.k) * (s1.hop * sk.k)
    t = torch.arange(n) / s1.sr
    x = 0.3 * torch.sin(2 * torch.pi * 220 * t) + 0.2 * torch.sin(2 * torch.pi * 330 * t) + 0.05 * torch.randn(n)
    with torch.no_grad():
        st = s1.state_init.clone()
        y1 = []
        for i in range(0, n, s1.hop):
            o, st = s1(x[i:i + s1.hop], st)
            y1.append(o)
        st = sk.state_init.clone()
        yk = []
        step = s1.hop * sk.k
        for i in range(0, n, step):
            o, st = sk(x[i:i + step], st)
            yk.append(o)
    y1, yk = torch.cat(y1), torch.cat(yk)
    return float((y1 - yk).abs().max()), float(y1.abs().max())


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--k", type=int, default=4)
    ap.add_argument("--out", default="")
    ap.add_argument("--checkpoint", default="")
    ap.add_argument("--name", default="DeepFilterNet3 (speech mode)")
    ap.add_argument("--keeps", default="speech")
    ap.add_argument("--lookahead", type=int, default=None)
    args = ap.parse_args()
    out = args.out or f"dfn3_stream_k{args.k}.onnx"
    s1, model, df_state = build(args.checkpoint, args.lookahead)
    sk = StreamDFN3K(model, df_state, args.k).eval()
    err, peak = parity(s1, sk)
    print(f"torch parity K={args.k}: max |diff| {err:.2e} (signal peak {peak:.2f})")
    x = torch.zeros(sk.hop * sk.k)
    st = sk.state_init.clone()
    with torch.no_grad():
        torch.onnx.export(
            sk, (x, st), out, input_names=["audio_in", "state_in"],
            output_names=["audio_out", "state_out"], opset_version=17, do_constant_folding=True,
            **({"dynamo": False} if "dynamo" in inspect.signature(torch.onnx.export).parameters else {}),
        )
    import onnx
    mp = onnx.load(out)
    meta = {
        "im.contract": "1", "im.sample_rate": str(sk.sr), "im.hop": str(sk.hop * sk.k),
        "im.state_size": str(sk.state_size), "im.latency_samples": str(sk.latency_samples),
        "im.model_name": args.name, "im.licence": "MIT OR Apache-2.0",
        "im.keeps": args.keeps, "im.lookahead_frames": str(sk.la), "im.hops_per_run": str(sk.k),
    }
    for kk, v in meta.items():
        e = mp.metadata_props.add()
        e.key, e.value = kk, v
    onnx.save(mp, out)
    sk.state_init.numpy().astype("<f4").tofile(out.replace(".onnx", ".state_init.bin"))
    print(f"exported {out}: {len(mp.graph.node)} nodes, hop {sk.hop * sk.k}, state {sk.state_size}")


if __name__ == "__main__":
    main()
