# Arabic speech model for live captions

Live captions (`docs/CAPTIONS.md`) run any ONNX model that follows the **ASR contract** (`engine/include/im_captions.h`):

- input `audio`: float32 `[1, N]`, mono, 16 kHz, -1..1 (feature extraction is inside the model);
- output `logits`: float32 `[1, T, V]`, CTC scores per frame;
- metadata: `asr.contract` = `1`, `asr.sample_rate` = `16000`, `asr.blank` (blank token index), `asr.frame_ms`,
  `asr.model_name`, and `asr.tokens` (the V tokens, one per line; `▁` starts a word, `<...>` tokens are skipped).

A model that lacks the contract is refused when it loads, so a wrong file gives "could not start", never wrong text.

## Files

- `make_test_model.py`: a tiny made-up model that follows the contract, for the engine's tests (`make test-captions`).
- `convert_omnilingual.py`: fits Meta's **Omnilingual ASR 300M CTC** (int8 ONNX, as exported by sherpa-onnx) to the
  contract: renames the input, adds the model's own loudness normalisation in front of the graph, and writes the
  tokens and metadata. `--check a.wav ...` compares its text with the original's, within the original's own noise.
- `export_fastconformer.py`: exports NVIDIA's Arabic FastConformer (default
  `nvidia/stt_ar_fastconformer_hybrid_large_pc_v1.0`) with its CTC head, then an int8 copy. It checks its own front end
  against NeMo, ONNX Runtime against PyTorch, and int8 text against float text, and stops on any mismatch.

## Making the default model (Omnilingual, ~365 MB)

Downloaded from the sherpa-onnx GitHub release (Apache-2.0, Meta; sha256 of the archive
`cdcd0559c7c73efed54209a926e321afc914d046c5fdbf3665f00dc78180e5ed`):

```
curl -LO https://github.com/k2-fsa/sherpa-onnx/releases/download/asr-models/sherpa-onnx-omnilingual-asr-1600-languages-300M-ctc-int8-2025-11-12.tar.bz2
tar xjf sherpa-onnx-omnilingual-asr-1600-languages-300M-ctc-int8-2025-11-12.tar.bz2
pip install onnx onnxruntime soundfile numpy
python models/asr/convert_omnilingual.py sherpa-onnx-omnilingual-asr-1600-languages-300M-ctc-int8-2025-11-12 \
    models/asr/omnilingual_300m_ctc_int8.onnx --check khutba1.wav
make build/im-caption && build/im-caption -a models/asr/omnilingual_300m_ctc_int8.onnx --partials khutba1.wav
```

The Android build bundles the first of `models/asr/omnilingual_300m_ctc_int8.onnx` and
`models/asr/fastconformer_ar_int8.onnx` that exists as `captions_ar.onnx` (or `-PimCaptionsModel=/path`). Without
either the build still works and the app offers no captions.

**Size**: 365 MB is more than Google Play takes in one APK (about 200 MB for the base). A Play release needs the model
in an asset pack (Play Asset Delivery) or a separate download; a build installed directly (GitHub, F-Droid style)
can carry it as it is. Not decided yet.

## The NVIDIA model (not made here)

NVIDIA's model is on Hugging Face and NGC, which this machine cannot reach. On a computer that can:

```
pip install "nemo_toolkit[asr]" onnx onnxruntime soundfile
python models/asr/export_fastconformer.py --out models/asr/fastconformer_ar --check khutba1.wav khutba2.wav
build/im-caption -a models/asr/fastconformer_ar_int8.onnx --partials khutba1.wav
```

Before shipping it: read the licence on the model card and credit NVIDIA in `THIRD_PARTY_LICENSES.md`. Either model
is published as a release asset like the other models (`docs/MODELS.md`), never in git.

## Choice and trade-offs

See `docs/CAPTIONS.md`. In short: Omnilingual is the best Arabic model that could be downloaded and checked here;
FastConformer Arabic, made for Arabic alone and about a third of the size, may read Modern Standard Arabic better and
is worth exporting and comparing on the same recordings. Darija needs a fine-tuned model later; it drops in as a new file that follows the
contract.
