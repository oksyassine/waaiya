# Woman/man classifier v4 (2026-12-22): better than v3 on both sides, used since models-vision-v3

`gender_v4` has the size, input (192x128) and speed of `gender_v3`. At equal safety for women it leaves more men clear,
most of all men in a thobe or a head cover, and it no longer takes any woman of our modest-dress test for a man. It did
not reach the goal set before training (a man alone left clear half of the time); the person detector is what holds that
back now (below).

## What changed in training

`train_gender_v4.py`, `kaggle/make_gender4.py` (2x T4, 3 h 50 min):

- two ConvNeXt-Tiny teachers, each trained on half of the photos and asked about the other half; labels they find nearly
  impossible are left out (1645 of 463,251 men, 91 of 318,008 women), the rest is mixed with their opinion;
- 913,929 crops of people (v2: 444,000) and 14,658 of animals and objects;
- 1,178 people in modest dress from Open Images (`prep_dress_crops.py`) and 1,422 from Wikimedia Commons
  (`prep_commons_crops.py`), always with their own label, never the teachers' opinion.

A second student at 224x160 (46% more pixels per person) was no better (last table).

## Thresholds

v4 is less sure of itself than v3, so the same number means a stricter setting. The three presets that keep at least as
many women covered as v3 did: **0.995 / 0.97 / 0.95** instead of 0.999 / 0.99 / 0.98. When men are covered, the presets
stay **0.999 / 0.99 / 0.98** (section "Covering men").

## People in general photos

Open Images validation photos shown as on an upright phone (2,400 photos) and full screen (1,600), through the app's
cover code. "Covered" = at least 90% of the box, "left clear" = less than 10%.

| preset | model | women covered, phone | men left clear | a man alone | women covered, full screen | men left clear | a man alone |
|---|---|---|---|---|---|---|---|
| Strict | v3 0.999 | 2822 of 2944 | 6.8% | 16% | 1795 of 1883 | 5.8% | 16% |
| | v4 0.995 | 2827 | 10.0% | 24% | 1796 | 10.9% | 27% |
| Balanced | v3 0.99 | 2805 | 14.1% | 32% | 1784 | 15.7% | 35% |
| | v4 0.97 | 2813 | 17.6% | 38% | 1791 | 20.2% | 40% |
| Relaxed | v3 0.98 | 2796 | 16.9% | 38% | 1781 | 19.8% | 44% |
| | v4 0.95 | 2800 | 20.0% | 42% | 1785 | 23.8% | 47% |

The differences for women are a handful of people: read them as "no worse". For men, a threshold chosen on one half of
the photos and read on the other gives these gains (95% bootstrap interval, points): Balanced +2.9 to +6.2 on the phone
(0.97) and +4.8 to +9.7 full screen (0.96); Relaxed +2.8 to +6.0 and +2.1 to +6.4 (0.95). For Strict that choice (0.97,
0.96) lost 0.6 points of women on the other half, so 0.995 was picked afterwards on all photos and has no such
independent check.

**What holds a man alone back now is the person detector.** With a perfect classifier 65% would be left clear (63% full
screen), because the detector also boxes his arms, legs or reflections; with those boxes cleared too, 82% (87%).

## Modest dress

693 people in 396 Wikimedia photos (hijab, niqab or burqa, thobe, caps and turbans). None of these photos was trained on,
and no Wikimedia training photo is by one of their photographers. Through the C engine and the cover code:

| preset | model | women taken for a man | women not covered at all | men left clear |
|---|---|---|---|---|
| Strict | v3 0.999 | 0 of 284 | 0 | 12% of 409 |
| | v4 0.995 | 0 | 0 | 31% |
| Balanced | v3 0.99 | 3 | 2 | 28% |
| | v4 0.97 | 0 | 0 | 42% |
| Relaxed | v3 0.98 | 5 | 3 | 33% |
| | v4 0.95 | 0 | 0 | 44% |

Limits: people the detector missed are not in this test, so it says nothing about them; and the sides of both the test
and the training photos were given by the same AI assistant looking at the photos, so a mistake of habit would not show.

## Covering men

The same photos with men as the covered side. With the presets for women, v4 would cover fewer men full screen than v3
did (2240 and 2223 of 2347 at Balanced and Relaxed); with v3's numbers it keeps as many covered, so those stay. The
gain is small here: women are left clear a little more often at Strict, about the same otherwise.

| preset | model | men covered, phone | women left clear | a woman alone | men covered, full screen | women left clear | a woman alone |
|---|---|---|---|---|---|---|---|
| Strict | v3 0.999 | 3334 of 3519 | 8.9% | 10% | 2270 of 2347 | 7.2% | 10% |
| | v4 0.999 | 3331 | 11.7% | 12% | 2272 | 9.6% | 11% |
| Balanced | v3 0.99 | 3300 | 21.0% | 29% | 2257 | 20.4% | 27% |
| | v4 0.99 | 3317 | 21.9% | 25% | 2257 | 20.6% | 22% |
| Relaxed | v3 0.98 | 3282 | 25.4% | 34% | 2244 | 24.1% | 35% |
| | v4 0.98 | 3302 | 24.3% | 30% | 2247 | 25.0% | 31% |

## Animals

600 photos of animals without people (`eval_animals.py`); every cover is a mistake. v4 makes slightly more of them:

| preset | v3 | v4 |
|---|---|---|
| Strict | 10.0% of photos, 2.4% of the screen | 11.2%, 3.5% |
| Balanced | 8.5%, 1.9% | 9.7%, 2.6% |
| Relaxed | 7.7%, 1.5% | 9.3%, 2.3% |

## Also tried

Balanced on the phone; women and men on the report half of the photos, a man alone on all of them.

| idea | women covered | men left clear | a man alone |
|---|---|---|---|
| v4 0.97 | 96.2% | 18.9% | 38% |
| v4 at 224x160, 0.97 | 96.0% | 18.4% | 39% |
| both v4 models averaged, 0.97 | 96.1% | 19.2% | 37% |
| v3 and v4 averaged, 0.98 | 96.1% | 17.3% | 36% |
| v4 0.97, and a box inside a clear man's box is cleared from 0.5 | 96.0% | 22.2% | 40% |

The last one gives men the most and costs a few women, as with v3: not taken.
