# Live captions: Arabic speech models (Dec 2026)

Made with `eval/captions_eval.py` (`make`, then `score --clean`), on a 4-core x86 server, ONNX Runtime 1.19.2,
2 threads. **Synthetic speech**: ten khutba sentences (`eval/captions_texts.txt`, written for this test) spoken by two
Piper Arabic voices (`ar_JO-kareem-medium`, `ar_JO-SA_miro-high`), about 86 s per voice, clean and in a simulated
mosque (reverberation RT60 1.2 s, pink noise 10 dB below the speech). No recorded khutba could be downloaded on that
machine. The voices mispronounce some words, so real speech by a clear imam should do better than these figures, and
a real mosque differs from the simulation. Two runs of `make` give slightly different audio (the voices are not
deterministic): expect a few points of difference between runs.

Scoring: word error rate (WER) and character error rate (CER) after removing diacritics, tatweel and punctuation and
unifying alef, hamza seats, alef maqsura and ta marbuta.

## Omnilingual ASR 300M CTC int8, through im-caption (the app's path)

Defaults of the branch `claude/captions-real-model` (partial lines every 1.5 s or more, 0.7 s pause, 12 s lines).
"cleaned" = the voice model (`dfn3_stream_int8`) first, as "Remove background sounds first" does.

| Voice | Room | Sound | WER | CER | Time per second of audio |
|---|---|---|---|---|---|
| kareem | clean | raw | 48.6% | 21.4% | 0.29 |
| kareem | clean | cleaned | 50.0% | 22.4% | 0.42 |
| kareem | mosque | raw | 75.0% | 36.0% | 0.33 |
| kareem | mosque | cleaned | 86.1% | 48.3% | 0.45 |
| SA_miro | clean | raw | 52.8% | 23.6% | 0.32 |
| SA_miro | clean | cleaned | 50.0% | 22.5% | 0.43 |
| SA_miro | mosque | raw | 93.8% | 49.8% | 0.35 |
| SA_miro | mosque | cleaned | 93.1% | 59.4% | 0.43 |

The voice model makes no clear difference on clean speech and makes reverberant speech worse (CER +10 to +12
points), so "Remove background sounds first" is off by default.

## Cost of the line being heard (kareem, clean, raw)

The open line is recognised again from its start each time, so its cost grows with the line. Finished lines are not
affected by these settings (same text).

| Setting | Time per second of audio |
|---|---|
| Finished lines only (`--partial-every 100`) | 0.08 |
| Previous default: every 0.8 s, or 1.5x the last run | 0.57 |
| `--partial-every 2` (and 1.5x the last run) | 0.26 |
| `--partial-every 2 --max-line 8` | 0.21 |
| New default: every 1.5 s, or 3x the last run | 0.29 |

## Omnilingual against Dolphin (one pass per sentence, sherpa-onnx, earlier set)

Each sentence recognised whole (no line cutting), on the first synthesis of the same sentences.

| Model | Size | Clean WER / CER | Mosque WER / CER | Time per second |
|---|---|---|---|---|
| Omnilingual ASR 300M CTC int8 | 365 MB | 52.1% / 16.1% | 83.0% / 40.6% | 0.20 |
| Dolphin base CTC int8 | 104 MB | 65.6% / 24.4% | 100% / (not recorded) | 0.02 |
