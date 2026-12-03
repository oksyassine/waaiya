"""Turns Meta's Omnilingual ASR CTC model, as sherpa-onnx publishes it, into an ASR-contract model for live captions.

Source (Apache-2.0, Meta; ONNX export by k2-fsa/sherpa-onnx, a GitHub release asset, no Hugging Face needed):
    https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/
        sherpa-onnx-omnilingual-asr-1600-languages-300M-ctc-int8-2025-11-12.tar.bz2
It holds model.int8.onnx (input "x": raw 16 kHz audio [N, samples]; output "logits" [N, frames, 9812], one frame per
20 ms) and tokens.txt (characters; "<s>" = 0 is the CTC blank, a single space separates words).

What this adds, as the contract asks (engine/include/im_captions.h):
  - the input is renamed "audio", and the per-line normalisation the model expects (zero mean, unit variance, as
    sherpa-onnx does before it runs the model) moves inside the graph;
  - the metadata: asr.contract, asr.sample_rate, asr.blank, asr.frame_ms, asr.model_name, asr.tokens.
The weights are not touched. --check WAV compares the result with the source model run the sherpa-onnx way.

Usage: python models/asr/convert_omnilingual.py SRC_DIR OUT.onnx [--check a.wav ...]
"""
import argparse
import sys

import numpy as np
import onnx
from onnx import TensorProto, helper, numpy_helper

NAME = "omnilingual-asr-300M-ctc-int8"


def read_tokens(path: str) -> list:
    toks = {}
    for line in open(path, encoding="utf-8").read().split("\n"):
        if not line:
            continue
        tok, idx = line.rsplit(" ", 1)
        toks[int(idx)] = tok if tok else " "  # the line "  4" is the space token
    assert sorted(toks) == list(range(len(toks))), "token ids are not 0..V-1"
    for t in toks.values():
        assert "\n" not in t
    return [toks[i] for i in range(len(toks))]


def convert(src_dir: str, out: str) -> None:
    m = onnx.load(f"{src_dir}/model.int8.onnx")
    g = m.graph
    assert [i.name for i in g.input] == ["x"] and [o.name for o in g.output] == ["logits"], "unexpected model"
    tokens = read_tokens(f"{src_dir}/tokens.txt")
    vocab = g.output[0].type.tensor_type.shape.dim[2].dim_value
    assert vocab == len(tokens), (vocab, len(tokens))
    assert tokens[0] == "<s>" and tokens[4] == " "

    # audio -> (audio - mean) / sqrt(var + 1e-5) -> x
    g.input[0].name = "audio"
    g.input[0].type.tensor_type.shape.dim[0].dim_value = 1
    g.initializer.append(numpy_helper.from_array(np.array(1e-5, dtype=np.float32), "asr_eps"))
    nodes = [
        helper.make_node("ReduceMean", ["audio"], ["asr_mean"], axes=[1], keepdims=1, name="asr_mean"),
        helper.make_node("Sub", ["audio", "asr_mean"], ["asr_centred"], name="asr_centre"),
        helper.make_node("Mul", ["asr_centred", "asr_centred"], ["asr_sq"], name="asr_sq"),
        helper.make_node("ReduceMean", ["asr_sq"], ["asr_var"], axes=[1], keepdims=1, name="asr_var"),
        helper.make_node("Add", ["asr_var", "asr_eps"], ["asr_var_eps"], name="asr_var_eps"),
        helper.make_node("Sqrt", ["asr_var_eps"], ["asr_std"], name="asr_std"),
        helper.make_node("Div", ["asr_centred", "asr_std"], ["x"], name="asr_normalise"),
    ]
    for n in reversed(nodes):
        g.node.insert(0, n)
    opset = next(o.version for o in m.opset_import if o.domain in ("", "ai.onnx"))
    assert opset < 18, f"opset {opset}: ReduceMean takes its axes as an input from 18"

    del m.metadata_props[:]
    meta = {
        "asr.contract": "1",
        "asr.sample_rate": "16000",
        "asr.blank": "0",
        "asr.frame_ms": "20",
        "asr.model_name": NAME,
        "asr.tokens": "\n".join(tokens),
        "asr.source": "facebookresearch/omnilingual-asr 300M CTC (Apache-2.0), ONNX by k2-fsa/sherpa-onnx",
    }
    for k, v in meta.items():
        p = m.metadata_props.add()
        p.key, p.value = k, v
    onnx.checker.check_model(m)
    onnx.save(m, out)


def check(src_dir: str, out: str, wavs: list) -> int:
    """The greedy text of the converted model against the source model run the sherpa-onnx way. Logits differ a
    little (the normalisation now runs in float32 inside the graph, and the int8 layers quantise their input
    dynamically), and this int8 model is touchy: the source alone, given the same audio 0.01% louder, already changes
    a few percent of its characters on noisy speech. So the check compares the converted model with that: over all
    the files, it may not differ from the source by more than the source differs from itself, plus 1 point."""
    import onnxruntime as ort
    import soundfile as sf

    tokens = read_tokens(f"{src_dir}/tokens.txt")

    def text(logits):
        out, prev = [], -1
        for t in logits[0].argmax(-1):
            if t != prev and t != 0 and not (tokens[t].startswith("<") and tokens[t].endswith(">")):
                out.append(tokens[t])
            prev = t
        return " ".join("".join(out).split())

    def distance(a, b):
        d = list(range(len(b) + 1))
        for i, ca in enumerate(a, 1):
            prev, d[0] = d[0], i
            for j, cb in enumerate(b, 1):
                prev, d[j] = d[j], min(d[j] + 1, d[j - 1] + 1, prev + (ca != cb))
        return d[len(b)]

    a = ort.InferenceSession(f"{src_dir}/model.int8.onnx", providers=["CPUExecutionProvider"])
    b = ort.InferenceSession(out, providers=["CPUExecutionProvider"])
    total = {"converted": 0, "source_louder": 0, "chars": 0}
    for w in wavs:
        x, sr = sf.read(w, dtype="float32")
        assert sr == 16000 and x.ndim == 1, f"{w}: needs 16 kHz mono"
        n = ((x - x.mean()) / np.sqrt(x.var() + 1e-5)).astype(np.float32)
        ref = text(a.run(None, {"x": n[None]})[0])
        louder = text(a.run(None, {"x": (n * np.float32(1.0001))[None]})[0])
        got = text(b.run(None, {"audio": x[None]})[0])
        total["converted"] += distance(ref, got)
        total["source_louder"] += distance(ref, louder)
        total["chars"] += max(1, len(ref))
        print(f"{w}: {distance(ref, got)} characters differ\n  source:    {ref}\n  converted: {got}")
    conv, own = total["converted"] / total["chars"], total["source_louder"] / total["chars"]
    print(f"converted vs source: {conv:.1%} of characters; source vs itself 0.01% louder: {own:.1%}")
    return int(conv > own + 0.01)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("src")
    ap.add_argument("out")
    ap.add_argument("--check", nargs="*", default=[])
    a = ap.parse_args()
    convert(a.src, a.out)
    print("wrote", a.out)
    if a.check and check(a.src, a.out, a.check):
        sys.exit("the converted model does not match the source")


if __name__ == "__main__":
    main()
