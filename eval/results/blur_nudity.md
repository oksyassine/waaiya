# Immodest images: the screen in parts (2026-12-21)

The nudity model (`nsfw_marqo_int8`, 384x384 input, threshold 0.6) was shown the whole screen squeezed into its input.
On an upright phone a 16:9 video is then about 100 pixels high among the app's buttons, and it was never flagged. Now
the engine (`im_vision.c`, `nsfw_views`) shows it parts of an elongated screen: up to 3 overlapping squares along the
long side (`nsfw_tiles`), and on upright screens up to 2 pictures cut out between their straight top and bottom edges
(`nsfw_pictures`). One part judged immodest covers the whole screen, as before.

## Result

150 Open Images validation photos: the 40 of our 449 sampled photos that the model flags when it sees the photo itself,
and 110 it does not. Each photo is placed in eight screen layouts (long side 640). So "found" means "found again on
the screen", not "immodest by a person's judgement": no set of truly explicit pictures was used.

| Screen | Found of 40, before | now | False alarms in 110, before | now |
|---|---|---|---|---|
| Upright, 16:9 strip on black | 0 | 19 | 0 | 0 |
| Upright, video over a real light or dark page | 0 | 19 | 0 | 0 |
| Upright, square photo on a real page | 0 | 32 | 0 | 0 |
| Upright, photo in a feed | 1 | 36 | 0 | 0 |
| Upright, photo card with margins | 4 | 37 | 0 | 1 |
| Upright, vertical video | 16 | 38 | 0 | 3 |
| PC, full-screen video | 22 | 38 | 0 | 1 |
| PC, video page in a window | 7 | 25 | 0 | 1 |

- One of the 7 found before in the PC window is missed now.
- 90 screens of 30 real web pages at phone size (news, YouTube results, Wikipedia, shops, maps; about five sites only
  showed a "blocked" notice): no false alarm, highest score 0.43 over the three squares.
- The 16:9 strip is limited by resolution: cut out exactly, the model finds 24 of 40.
- A first test drew pages out of flat grey blocks and lines; the model scored those 0.5 to 0.8 by themselves (17 false
  alarms in 110). Real pages do not do that. Test this model on real pages only.

## Cutting out the picture

A picture lies between two rows where most columns change at once. Pairing only neighbouring edges cut out 16:9 videos
right (93% overlap) in 49% of cases, because a horizon or a table inside the picture is an edge too. Now every pair counts;
a page is told from a picture by its rows of plain background between lines of text. On 120 photos and 8 pages not
used for choosing the rule: 16:9 74% -> 92%, 4:3 64% -> 71%, square 61% -> 82%, 4:5 57% -> 87%; an unusual shape
got worse, 66% -> 38% (55% at 85% overlap), and is still seen by the squares. About 2 ms per frame on a PC, copy
included. `make test-views` checks it on drawn screens.

## Threshold

For a picture cut out exactly (16:9), 318 photos the model finds clearly harmless (under 0.3 on the photo itself):

| Threshold | Found of 40 | False alarms in 318 |
|---|---|---|
| 0.6 (kept) | 24 | 2 |
| 0.5 | 30 | 4 |
| 0.4 | 40 | 7 |

A false alarm hides the whole screen, so 0.6 stays for now.

## Time

A screen now has 3 to 5 parts. Android and the desktop app stop starting new parts after 100 ms (`nsfw_budget_ms`) and go
on with the others at the next pass; the part last judged immodest is looked at first, so a cover holds. A still screen
is passed again until every part was seen (`NudityTurns`, `ib_pass_nsfw`). On a cheap phone, where one look takes
about 440 ms, all parts need about 2 s by that sum; not timed on a phone.

The desktop app now also keeps a covered person's verdict for 3 frames, as Android does (`reuse_frames`), each
monitor on its own (`im_vision_set_stream`).
