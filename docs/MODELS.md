# Model files: how they are produced and shipped

Model weights are **not in git**. `.gitignore` excludes `*.onnx`, `*.state_init.bin`, `*.pt`/`*.pth`/`*.ckpt`.

| File | Size | How to get it |
|---|---|---|
| `models/dfn3/dfn3_stream.onnx` + `.state_init.bin` | 16 MB | `python models/dfn3/export_stream.py --out models/dfn3/dfn3_stream.onnx` (downloads the official DeepFilterNet3 checkpoint) |
| `models/dfn3/dfn3_stream_{fp16,int8}.onnx` | 4.4 / 2.4 MB | `python models/shrink.py models/dfn3/dfn3_stream.onnx --fp16 --int8` **Default** for the APK and `waaiya install` is the int8 file (listening check passed) |
| `models/dfn3/dfn3_stream_k4_int8.onnx` + `.state_init.bin` (models-v1 since 2026-12-21) | 2.4 MB | the same model for Android TV, four 10 ms steps per call: `python models/dfn3/export_multihop.py --k 4 --out models/dfn3/dfn3_stream_k4.onnx`, then `models/shrink.py --int8`; bundled as `voice_tv.onnx`, without it TVs run the default model (`docs/SETUP.md`) |
| `voice_v1_fp16.onnx` + `.state_init.bin` ("keep singing", models-v1) | 4.4 MB (fp16 of the 16 MB voice_v1) | Kaggle notebook `kaggle/voice-train` (see `models/voice/README.md`) |
| `models/detector/detector_v1.onnx` | ~4 MB | Kaggle notebook `kaggle/detector-train` |
| `models/detector/weights/mn04_as_mAP_432.pt` | 4 MB | EfficientAT release v0.0.1 (fetched by the detector notebook) |
| `models/music/tagger_mn04.onnx` (models-v1) | 4.2 MB | "Check for music" on Android, AudioSet tagger: `models/music/export_tagger.py` (`docs/MUSIC_CHECK.md`) |
| `models/vision/person_yolox_nano.onnx` | 3.6 MB | screen blur, people: `python models/vision/export_vision.py yolox --src yolox_nano.onnx --out ...` (official YOLOX ONNX, release 0.1.1rc0); the score is 0 where a COCO animal class beats person (`eval/results/blur_animals.md`; published since `models-vision-v2`, `models-vision-v1` has the older one) |
| `models/vision/gender_v4.onnx` | ~17 MB | screen blur (bundled since models-vision-v3), woman/man/girl/boy/other (animals, left clear) per person, MobileNetV3-large: `kaggle/make_gender4.py` (2x T4, 3 h 50 min), `train_gender_v4.py`; scores and the presets in `eval/results/blur_gender_v4.md` |
| `models/vision/gender_v3.onnx` (previous, in models-vision-v2) | ~17 MB | the same labels, MobileNetV3-large: `prep_train_crops.py` + `prep_other_crops.py` + `kaggle/blur-gender/` (run gender_v3_other, 2x T4), `train_gender_v2.py --other`; scores in `eval/results/blur_animals.md` |
| `models/vision/gender_v2.onnx` (previous, in models-vision-v1) | ~17 MB | woman/man per person, MobileNetV3-large: `prep_train_crops.py` + `kaggle/blur-gender/` (2x T4, ~100 min), `train_gender_v2.py`; scores in `eval/results/blur_gender_v2.md` |
| `models/vision/gender.onnx` (v1, comparison) | ~6 MB | screen blur, woman/man per person: `fetch_openimages.py` (both splits), `train_gender.py` (CPU, ~2 h), `export_vision.py gender` |
| `models/vision/seg.onnx` | 12.9 MB | screen blur (bundled as `blur_seg.onnx` when present; without it covers are rectangles), person outlines: LR-ASPP MobileNetV3-large fine-tuned on Open Images V7 person masks: `kaggle/blur-seg/` (`prep_seg_crops.py` + `train_seg.py`, 2x T4), then `export_vision.py seg --src seg_s192.pt --out seg.onnx`; scores in `eval/results/blur_silhouette.md` |
| `models/vision/nsfw_marqo_int8.onnx` | 6.7 MB | screen blur, immodest images: `export_vision.py marqo` (Marqo/nsfw-image-detection-384), then int8 (MatMul/Gemm only, `quantize_dynamic` in the same script) |
| `models/asr/fastconformer_ar_int8.onnx` | 176 MB (int8 of ~115M parameters; sha256 of the 2026-12-03 export 6153239f…99035f) | live captions (bundled as `captions_ar.onnx` when present): `HF_HUB_DISABLE_XET=1 python models/asr/export_fastconformer.py` with NeMo and Hugging Face access (NVIDIA `stt_ar_fastconformer_hybrid_large_pc_v1.0`, CC BY 4.0, CTC head). See `models/asr/README.md` |
| `models/asr/omnilingual_300m_ctc_int8.onnx` | ~365 MB (int8 of ~300M parameters) | live captions, used when the FastConformer file is absent (bundled as `captions_ar.onnx`): Meta Omnilingual ASR 300M CTC, int8 ONNX from the sherpa-onnx GitHub release, fitted to the ASR contract by `python models/asr/convert_omnilingual.py`. See `models/asr/README.md` |

## Distribution: release assets

Published models are attached to a tagged release (for example `models-v1`) as
`<name>.onnx`, `<name>.state_init.bin` and a `SHA256SUMS` file, plus release notes that list each model's
base model, training data and licences (from `THIRD_PARTY_LICENSES.md`). App and daemon releases bundle the
model they were tested with. `scripts/fetch_deps.sh` downloads and checks them: `models` (voice, `models-v1`),
`vision` (the three screen-blur models, `models-vision-v3`, bundled in the Linux desktop app).

Why not the alternatives:

- **In-repo**: every retrain adds 2-16 MB of binary history that every clone downloads forever.
- **Git LFS**: forks and source archives get pointer files instead of models, free hosting quotas are small,
  and contributors need an extra tool. It brings nothing that release assets do not.

Before publishing a trained model, check the data-licence section of `THIRD_PARTY_LICENSES.md`
(the Quran recitation training data is not cleared; the owner chose to publish with a disclosure, 2026-11-20).
