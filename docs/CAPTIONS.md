# Live captions (Arabic)

Status: on `main` (the screen) and the branch `claude/captions-real-model` (the model, captions for played files).
Not released. Measured here on synthetic Arabic speech only; nothing has run on a phone yet.

## What it does

The Filter page has a card, **Live captions** (only in a build that bundles the Arabic speech model). Its button opens a
full-screen page that listens to the microphone and writes what is said in Arabic as large text, right to left,
scrolling as it grows. It is meant for deaf and hard-of-hearing listeners at a khutba or a lesson: the phone is
pointed at the imam or the loudspeaker.

- The line being spoken shows dimmer and changes as more is heard; it becomes a finished line after a short pause.
- **Pause / Resume**, **Clear**, **Smaller text / Bigger text** (20 to 72 sp, default 34), **Colours** (white on
  black, black on white, yellow on black) and **Remove background sounds first** (off by default: see "Measured"). All are kept.
- The screen stays on while the page is open. It listens only while the page is in front: leaving it, or the phone
  locking, stops the microphone.
- A note under the text: "Written by the phone: some words can be wrong."
- Everything runs on the phone. Nothing is sent (no new network code; `NoNetworkTest` covers the new files).

### Captions of files played in Waaiya

The player (a file shared or opened with Waaiya, or a web link played in Waaiya) has an **Arabic captions**
switch in its top corner, shown with the player's controls, off until ticked; the choice is kept. Ticked, the last two
finished lines and the line being heard show over the lower part of the video, white on a dark band, and move up out
of the time bar's way when the controls show. "Preparing the captions..." shows while the model loads.

- The captions hear what the user hears: the sound after the filter (`CaptionsTap`, after `VoiceFilterProcessor` in
  the player's audio chain), copied and passed on unchanged.
- Recognition runs on its own thread (`Captions.Feed`): playback never waits for it. If the phone falls more than 8 s
  behind, the oldest sound is dropped (a few words are skipped) and the "slow phone" line shows, instead of the text
  falling further and further behind the picture.
- A seek drops the line being heard; the end of the file finishes the last line; leaving the player stops recognition
  and frees the model.
- Only in a build with the model; without it the switch is not there.

## How it works

```
microphone 48 kHz ─► [voice model, optional] ─► im_captions ─► recogniser (im_asr, ONNX) ─► text
                      Engine.open(mono)          48→16 kHz        CTC greedy decoding
                      (the filter's model)       level gate
                                                 line cutting
```

- **Clean sound first**: the same voice-keeping model as the filter (`Engine.open(context, 1, mono = true)`), so
  noise, music and echo are reduced before recognition. If it cannot open, the raw microphone is used: captions only
  show text, so no captions would help nobody. The user's voice policy (women's singing) applies as in the filter.
- **im_captions** (`engine/src/im_captions.c`, header `engine/include/im_captions.h`): decimates to 16 kHz (windowed
  sinc), finds speech with a level gate that follows the room's noise floor, re-recognises the open line every 1.5 s or
  more (it waits three times as long as the last run took, so the line being heard uses at most about a third of the
  phone's time), finishes a line after 0.7 s of pause, and cuts a line longer than 12 s at its
  quietest moment, so a khutba with few pauses still comes out as readable lines and no word is lost or doubled.
- **im_asr** (`engine/src/im_asr.c`): runs any ONNX model that follows the ASR contract in `im_captions.h` (16 kHz
  waveform in, CTC logits out, tokens in the file's metadata). The decoder is `engine/src/im_ctc.c`.
- **Android**: `Captions.kt` (feature `captions`, the microphone listener, the player's feed, `CaptionsNative`, the
  text rules), `CaptionsActivity.kt`, `PlayerActivity.kt` (`CaptionsTap` and the overlay), `cpp/captions_jni.c`. The model is the asset `captions_ar.onnx`, copied out of the APK the
  first time the page opens (it is large; it is not copied with the other models at start).
- **Flutter**: `ui/lib/src/captions.dart` (the card).
- **Desktop / files**: `im-caption -a model.onnx [-m voice.onnx] [--partials] [--partial-every S] [--max-line S]
  file.wav` prints the captions of a
  WAV file exactly as the phone would make them, with the time each line would appear, and how fast it ran.

## The model, and the choice

Default: Meta's **Omnilingual ASR 300M CTC** (Apache-2.0), the int8 ONNX file published by the sherpa-onnx project on
GitHub, fitted to the contract by `models/asr/convert_omnilingual.py`: 365 MB. The Android build bundles it when the
file is there (see `models/asr/README.md`).

Why this one: NVIDIA's FastConformer Arabic, the first choice, is on Hugging Face and NGC, which the machine that did
this work cannot reach; its export script is ready for a computer that can. Of the Arabic-capable models published on
GitHub, two were tried on the same test (below): Omnilingual 300M and Dolphin base (a CTC model for Asian languages
and Arabic). Omnilingual made a fifth fewer word errors and a third fewer letter errors on clean speech, and Dolphin got
every word wrong in the simulated mosque.

| Model | Size | For | Against |
|---|---|---|---|
| Omnilingual ASR 300M CTC (default) | 365 MB int8 | Downloadable, Apache-2.0; best Arabic of what was tried; one CTC pass, cheap for finished lines | Large: over Google Play's single-APK limit; no punctuation or diacritics; 1600 languages share its capacity |
| Dolphin base CTC | 104 MB int8 | Small and very fast (0.02 s per second of audio) | 66% word error on clean synthetic speech, nothing usable with reverberation |
| FastConformer Arabic `_pc` | ~115M params, ~120 MB int8 | Made for Arabic, with punctuation; a third of the size | Not downloadable here; not measured yet |
| FastConformer Arabic `_pcd` | same | Diacritics, trained with Classical Arabic (Quran) | Same; diacritics are harder to read at speed |
| Whisper (small or larger) | 240M+ | Many languages | Too slow for live captions on a mid-range phone; invents text in silence |

**Size**: 365 MB does not fit in one Play APK (about 200 MB). A Play release needs it in an asset pack (Play Asset
Delivery) or as a download on first use; a directly installed build can carry it. Not decided.

**Darija**: none of these handles Moroccan Arabic well. A khutba in Fusha will read much better than a dars in Darija.
The plan is to fine-tune a model's CTC head on Darija speech later; the app needs no change for that, only a new model
file that follows the contract.

## Measured

`eval/captions_eval.py`, results in `eval/results/captions.md`. **Synthetic speech only**: no recorded khutba could be
downloaded here, so ten khutba sentences were written for the test and spoken by two Piper Arabic voices, clean and
in a simulated mosque (reverberation 1.2 s, noise 10 dB below the speech), about 86 s per voice. The voices
mispronounce some words, so these error rates are probably worse than a clear imam would get, and the simulated mosque is not
a real one. They are for comparing models and settings; a real recording is still needed.

Omnilingual 300M through `im-caption` (the app's path), with the settings on this branch:

| Voice, room | Word errors | Letter errors | Same, voice model first (words / letters) | Time per second of audio |
|---|---|---|---|---|
| kareem, clean | 48.6% | 21.4% | 50.0% / 22.4% | 0.29 |
| SA_miro, clean | 52.8% | 23.6% | 50.0% / 22.5% | 0.32 |
| kareem, mosque | 75.0% | 36.0% | 86.1% / 48.3% | 0.33 |
| SA_miro, mosque | 93.8% | 49.8% | 93.1% / 59.4% | 0.35 |

What it shows:

- Clean speech: about half the words have at least one wrong letter, but only about a quarter of the letters are wrong:
  most errors are one or two letters in a word (spelling of hamza and ta marbuta is already forgiven). Not yet good
  enough to follow without effort.
- Simulated mosque: much worse (75 to 94% of words).
- **The voice model hurts recognition** with reverberation (10 to 12 more letters in 100 wrong), and makes no clear
  difference on clean speech. So "Remove background sounds first" is now off by default; it may
  still help against music or loud noise, which this test does not have.
- Speed, on a 4-core x86 server with 2 threads: finished lines alone take 0.08 s per second of audio. The line being
  heard is recognised again and again, which cost 0.57 s per second with the first setting (every 0.8 s); it now waits
  three times as long as the last run took, at least 1.5 s, which brought the total to 0.29 to 0.35 s per second with
  the same finished text. A mid-range phone is slower than this server; how much is not measured.

## Tested here, and not

Tested (`make test-captions`, `flutter test`, CI):

- Line cutting, partial lines, long-line cuts with no word lost or doubled, clicks ignored, flush, reset, recogniser
  failures, 48 kHz decimation (a 1 kHz tone passes, 12 kHz is removed), CTC decoding and UTF-8 cuts (`test_captions.c`).
- The ONNX runner on a made-up model, metadata checks, refusals, and the whole path at 48 kHz (`test_asr.c`).
- The card: hidden without the model, opens the page, fits in every language (`captions_test.dart`).
- The screen's text rules, sizes, colours and the "slow phone" note (`CaptionsTextTest.kt`).

- The player's captions overlay rule (`CaptionsTextTest.kt`).

Not tested yet:

- A real khutba or lesson recording: the measurements above are synthetic.
- Anything on a phone: speed, memory (the model takes several hundred MB once loaded), battery and heat over a
  30-minute khutba, microphone quality across a mosque, and the player's captions over a real video.
- FastConformer Arabic, to compare on the same test.

## Left to do

- Measure on real recordings (a few khutbas and lessons, with permission) and on a mid-range phone.
- Decide how a Play release carries the model (asset pack or a download on first use).
- Export FastConformer Arabic on a computer that reaches Hugging Face and compare.
- Captions on the desktop app.
- Darija.
