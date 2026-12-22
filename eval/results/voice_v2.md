# voice_v2: far, quiet and loudspeaker voices (2026-12-22). Two trainings, neither is good enough yet

`voice_v1` ("keep singing") and the DeepFilterNet3 default were trained on close, dry, normally loud voices. They mute a
far adhan and speech across a room. voice_v2 is voice_v1 trained further, same size and speed, on voices sent through rooms,
streets, horn loudspeakers and down to -60 dBFS (`models/voice/augment.py`).

**Bar, set before training:** adhan median above -6 dB with no clip muted (over 20 dB lost), and music removed no worse
than voice_v1. Both trainings keep the voices and miss the bar on music. The app is unchanged.

## Results

Our test set (Freesound, Free Music Archive, FLEURS, reciters; `testset/build_music_check.py`) through the C engine,
fp16 models. Median change of level in dB, and in brackets the clips that lost more than 20 dB. For voices closer to 0 is
better, for music lower. Choices were made on the tune half; this is the other half.

| | default (DFN3) | voice_v1 | run 1 | run 2 | mix: 25% run 1, 75% voice_v1 |
|---|---|---|---|---|---|
| adhan | -20.7 (13 of 25) | -12.0 (4) | -0.7 (0) | -1.5 (0) | -6.0 (0) |
| speech across a room | -9.2 (11 of 40) | -6.1 (4) | -0.8 (0) | -1.1 (0) | -3.9 (3) |
| recitation in a hall | -3.9 (0 of 27) | -0.9 (0) | -0.3 (0) | -0.4 (0) | -0.6 (0) |
| close speech | -0.5 (23 of 84) | -0.4 (1) | | -0.4 (0) | -0.4 (0) |
| close recitation | -0.5 (0 of 69) | -0.3 (0) | | -0.3 (0) | -0.2 (0) |
| singing without instruments | -0.4 (0 of 27) | -0.3 (0) | | -0.3 (0) | -0.3 (0) |
| nasheed with duff | | -1.2 (0 of 25) | -0.7 (0) | -1.1 (0) | -1.1 (0) |
| **instruments** | -27.7 (56 of 69) | **-34.9 (59)** | -14.9 (26) | -16.2 (27) | -35.1 (55) |
| **drums and percussion** | | **-58.6 (27 of 31)** | -23.7 (17) | -48.7 (21) | -55.0 (26) |
| songs (a voice is kept) | -18.3 (19 of 41) | -17.9 (15) | -13.3 (11) | -12.3 (10) | -16.6 (15) |

Nine instrumentals by artists who are also in the training music are left out. Empty: not measured.

## Why the music comes through

- **Run 1** had outdoor noise behind the voices and kept it as part of the voice (`--noise`), to sound natural. It learned
  that rough sound stays: plain noise loses 1.7 dB (voice_v1: 20.2; tune half), and metal, industrial music and clapping pass.
- **Run 2** treats noise as one more sound to remove. On its own held-out music and noise it removes everything (-73 and
  -70 dB), yet on our test set noise loses only 4.7 dB (tune half; 4.2 on the other). What passes is wind, rain, waves, a street, a cafe, harsh
  electronic music: even, smeared sound, which is also what a far voice full of echo looks like. The training knew noise
  from one collection of mostly small technical sounds, and music from 260 tracks and Slakh.

So the missing part is variety in what to remove. The next training adds about 20 hours of open music and 20 hours of
natural sounds (`kaggle/prepare_voice2_more.py`), checked by a tagger so that no singing gets in.

## Mixing the weights

voice_v2 starts from voice_v1, so the two networks can be averaged weight by weight. On the tune half (clips muted):

| share of the new model | adhan, 21 | speech across a room, 26 | instruments, 40 | percussion, 30 |
|---|---|---|---|---|
| none (voice_v1) | -8.5 (2) | -8.2 (3) | -26.8 (26) | -55.5 (29) |
| 25% of run 1 | -3.3 (2) | -5.7 (1) | -32.2 (29) | -54.6 (28) |
| 25% of run 2 | -4.2 (2) | -7.9 (1) | -36.4 (25) | -56.0 (29) |
| 35% of run 2 | -3.0 (2) | -7.8 (1) | -34.0 (25) | -56.1 (28) |
| 50% of run 2 | -2.6 (2) | -5.8 (1) | -22.2 (21) | -55.2 (28) |
| 75% of run 2 | -2.3 (0) | -4.9 (0) | -16.7 (14) | -50.6 (26) |

A quarter of run 1 is the best of these. It is a real step from voice_v1 (the loss on adhan about halved, music about
equal), but two adhan clips of the tune half stay muted, so it misses the bar as well. It is kept as a fallback in case
the next training fails too.

## Again

    python kaggle/make_voice2.py --owner KAGGLE_USER          # three jobs: data, more, train
    python eval/adhan_filter.py --groups adhan,speech_room,music_instr,percussion --models voice_v1_fp16,NEW_fp16.onnx --out kept.jsonl
