# Screen blur, end to end (2000 Open Images validation images, long side 640)

- person model: `person_yolox_nano.onnx`; gender model: `gender.onnx`
- params: person_score 0.10, male_clear 0.98, nms 0.50, margin 0.20

| measure | all | large (h>=30%) | medium (10-30%) | small (<10%) | group boxes |
|---|---|---|---|---|---|
| women covered | 93.2% (2439) | 95.4% (1848) | 91.7% (349) | 87.5% (112) | 71.5% (130) |
| men left clear | 8.8% (2955) | 7.4% (1851) | 6.1% (751) | 33.6% (214) | 4.3% (139) |

- screen covered: mean 66.5%
- time per frame (models + tracker, 2 threads, this machine): median 21.9 ms, p95 38.2 ms

## Choosing male_clear (the same 2000 images)

| male_clear | women covered | men left clear |
|---|---|---|
| no gender model (every person covered) | 93.6% | 4.0% |
| 0.99 | 93.6% | 5.1% |
| **0.98 (default)** | **93.2%** | **8.8%** |
| 0.95 | 91.8% | 17.3% |

The classifier (`models/vision/train_gender.py`, MobileNetV3-small on 52k Open Images person crops, 82% woman/man
accuracy on held-out crops) is the weak part: a stricter threshold gives back few men, a looser one uncovers women.
0.98 costs 0.4 points of women covered. Next step: train on the Open Images train split (many more crops) and a
larger backbone on a GPU.

What these numbers do not measure: video (motion, the overlay delay), phone speed, and nudity (no explicit test
images are collected; on 1000 ordinary photos the nudity model flags 1.9%, mostly bikinis and lingerie).

## Group covers (`merge_gap`, engine/src/im_cover.c)

Women in group boxes were the weakest case (71.5%). Of the women missed there, 36 of 37 were partly covered:
each person got their own cover and the gaps between them, where a hidden or missed person often is, stayed
open. Covers closer than `merge_gap` × (the smaller one's height) are now drawn as one. Measured with every
person covered (no gender model), so only the detector and the tracker play; the second slice was not used to
choose the value.

| merge_gap | images | women covered | small | group boxes | screen covered |
|---|---|---|---|---|---|
| 0 (before) | 0-2000 | 93.6% | 88.4% | 71.5% | 70.8% |
| 0.05 | 0-2000 | 95.4% | 93.8% | 86.2% | 74.3% |
| **0.30 (default)** | 0-2000 | **95.7%** | 93.8% | **90.0%** | 75.6% |
| 1.00 | 0-2000 | 95.9% | 93.8% | 91.5% | 76.6% |
| 0 (before) | 2000-4000 (held out) | 91.4% | 62.2% | 75.2% | 70.3% |
| **0.30 (default)** | 2000-4000 (held out) | **94.7%** | 78.8% | **90.3%** | 75.2% |

Cost: about 5 points more of the screen covered. With the gender model, a man standing between covered people is
now covered as well; that number has not been measured again (needs `gender.onnx`).

### Groups that do not chain across a page (2026-11-30)

On a phone, a Google Images grid of people (Men target; rectangles, frames being slow) was drawn as one cover over
60-88% of the screen, captions included: close covers chained from photo to photo. A group bigger than 15% of the
frame (`MERGE_FREE_AREA`) is now at most 2x as tall as the tallest person cover in it (`MERGE_MAX_TALL`), and a join
that makes it taller may add at most 1.25x the two covers' area (`MERGE_MAX_FILL`). Smaller groups are unchanged.

Two phone frames run again through the C code (biggest cover): 88% -> 14%, 60% -> 15%.

Report half, gender_v3, male_clear 0.999; in the men rows "covered" is men (`--men`):

| limits | phone frames | women: covered | women: groups | men: covered | men: small | men: groups |
|---|---|---|---|---|---|---|
| none (before) | 88%, 60% | 95.8% | 92.4% | 95.1% | 82.8% | 86.9% |
| height 1.5x the two joined covers | 13%, 60% | 95.7% | 91.6% | 95.1% | 82.8% | 86.9% |
| height 1.5x tallest person, every group | 13%, 39% | 95.6% | 90.1% | 94.2% | 75.3% | 82.8% |
| fill 1.25x, every group | 13%, 60% | 95.7% | 91.6% | 94.0% | 74.2% | 84.1% |
| height 2x + fill 1.25x, every group | 13%, 15% | 95.7% | 91.6% | 94.0% | 74.2% | 84.1% |
| **height 2x + fill 1.25x, groups over 15%** | **14%, 15%** | **95.7%** | **91.6%** | **94.6%** | **79.8%** | **85.5%** |
| same, groups over 25% | 32%, 23% | 95.7% | 91.6% | 94.7% | 79.8% | 85.5% |

Cost of the chosen row on photos: women 95.8% -> 95.7%; men covered 95.1% -> 94.6%, small men 82.8% -> 79.8% (small
men in crowds that used to be covered by a group). Screen covered 70.2% -> 69.9% (women), 72.2% -> 71.9% (men).
