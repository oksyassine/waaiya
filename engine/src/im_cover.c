/* Screen blur tracker: detections over time -> rectangles to draw. See im_vision.h.
 *
 * Two situations:
 *  - covers not visible in the capture (the overlay is excluded from screen capture): every frame shows the real
 *    content, so covers follow the detections, are moved ahead by the measured motion (the overlay is drawn
 *    ~100 ms after the frame was captured), and are held a little after a missed detection.
 *  - covers visible in the capture: what is under a cover cannot be seen any more. A cover then stays until the
 *    uncovered part of the screen shows a scene change, or a scroll moves it off screen; a person stepping out of
 *    a cover makes it grow. Over-covering is preferred to uncovering a woman to check whether she is still there.
 *
 * A person with an outline (im_vshape, from the segmenter) is drawn as strips that follow the body, each kept inside
 * the rectangle they would get otherwise; in the second situation outlines are not used (the capture would show our
 * own covers to the segmenter). Rectangles closer than merge_gap are drawn as their bounding box (a group); an
 * outlined person instead gets a bridge to each close neighbour, so text beside a group stays readable but the space
 * between two people (where a missed one may stand) is still covered.
 */
#include <math.h>
#include <stdlib.h>
#include <string.h>

#include "im_vision.h"

#define TW 32
#define TH 48 /* thumbnail cells, portrait-ish; only used as a grid */
#define MAX_TRACKS 48
#define MAX_OUT 256 /* rects remembered for the scene-change mask; callers' buffers are sized the same */
#define SHIFT 6
/* covers not in the capture: scrolls are measured on row profiles, PR rows over the frame's height (about 2 px each
 * on a 640-px capture: slow scrolls of a few pixels a frame add up instead of rounding to nothing), each the mean of
 * PB vertical bands; looked for up to half the frame up or down (a flick between two captures 0.5-1 s apart) */
#define PR 320
#define PB 4
#define SCROLL_MAX (PR / 2)

typedef struct {
    im_vrect r;
    double last_seen;
    float vx, vy;  /* centre velocity, frame units per ms */
    int matched;   /* took a detection in this update: one detection per track per frame */
    int nv;        /* has a velocity measurement */
    int seen_here; /* detected since the screen last changed: a still screen keeps this cover alive */
    im_vshape sh;  /* outline from the last detection (rows = 0: the whole rectangle) */
} track;

struct im_cover {
    int covers_visible;
    im_cover_params p;
    track t[MAX_TRACKS];
    int nt;
    float thumb[TW * TH], prev[TW * TH];
    unsigned char mask[TW * TH];
    int have_prev;
    int static_screen; /* this update: the screen did not change since the last one (static_level) */
    im_vrect out_prev[MAX_OUT], out_last[MAX_OUT];
    int n_prev, n_last;
    /* output scratch: outlined people's strips and rectangles, and every cover's extent for the bridges */
    im_vrect strip[MAX_TRACKS][IM_SHAPE_ROWS], unit_rect[MAX_TRACKS];
    int unit_n[MAX_TRACKS];
    im_vrect ext[MAX_OUT + MAX_TRACKS], ext_rect[MAX_OUT + MAX_TRACKS]; /* drawn extent; rectangle (closeness) */
    unsigned char ext_outlined[MAX_OUT + MAX_TRACKS];
    double full_until;
    /* covers visible: hold doubling of the whole-frame cover (full_max_hold_ms). full_end is when the last full
     * cover was due to end; unlike full_until it is not cleared by a scene change, because our own cover lifting
     * looks like one. */
    double full_end;
    int full_level;
    /* covers visible, scene not judgeable (blind_hold_ms): since when, when the last lift was, its doubling level */
    int blind;
    double blind_since, blind_end;
    int blind_level;
    double t_last;
    /* covers not in the capture: the content's total measured vertical movement (frame units) and its speed
     * (units/ms), and when the last frame was looked at */
    float oy, svy;
    /* the part of the frame (y0..y1, frame units, moved with every scroll) the models have looked at; what scrolled in
     * since is covered until a detection sees it (none of that before the first detection) */
    float seen0, seen1;
    int have_seen;
    double t_thumb;
    float prof[PR * PB], prof_prev[PR * PB];
};

im_cover *im_cover_create(int covers_visible) {
    im_cover *c = calloc(1, sizeof *c);
    if (!c) return NULL;
    c->covers_visible = covers_visible;
    c->p = (im_cover_params){0.20f, 0.015f, 120.0f, 500.0f, 1500.0f, 0.12f, 0.30f, 0.10f, 0.30f, 0.80f, 0.08f, 0.15f, 0.03f, 60000.0f,
                          3000.0f, 24000.0f};
    return c;
}

void im_cover_destroy(im_cover *c) { free(c); }
void im_cover_get_params(const im_cover *c, im_cover_params *p) { if (c && p) *p = c->p; }
void im_cover_set_params(im_cover *c, const im_cover_params *p) { if (c && p) c->p = *p; }

void im_cover_reset(im_cover *c) {
    if (!c) return;
    im_cover_params p = c->p;
    int cv = c->covers_visible;
    memset(c, 0, sizeof *c);
    c->p = p;
    c->covers_visible = cv;
}

static void make_thumb(const uint8_t *rgba, int w, int h, int stride, float *th) {
    for (int ty = 0; ty < TH; ty++)
        for (int tx = 0; tx < TW; tx++) {
            float acc = 0;
            for (int sy = 0; sy < 3; sy++)
                for (int sx = 0; sx < 3; sx++) {
                    int x = (int)(((tx + (sx + 0.5f) / 3) / TW) * w), y = (int)(((ty + (sy + 0.5f) / 3) / TH) * h);
                    if (x >= w) x = w - 1;
                    if (y >= h) y = h - 1;
                    const uint8_t *q = rgba + (size_t)y * stride + (size_t)x * 4;
                    acc += 0.299f * q[0] + 0.587f * q[1] + 0.114f * q[2];
                }
            th[ty * TW + tx] = acc / (9 * 255.0f);
        }
}

static void mark(unsigned char *mask, const im_vrect *r, int n) {
    for (int i = 0; i < n; i++) {
        int x0 = (int)floorf(r[i].x0 * TW), x1 = (int)ceilf(r[i].x1 * TW);
        int y0 = (int)floorf(r[i].y0 * TH), y1 = (int)ceilf(r[i].y1 * TH);
        for (int y = y0 < 0 ? 0 : y0; y < y1 && y < TH; y++)
            for (int x = x0 < 0 ? 0 : x0; x < x1 && x < TW; x++) mask[y * TW + x] = 1;
    }
}

/* Mean absolute change between the current and previous thumbnail, the content moved by (dx, dy) cells,
 * over cells not under a cover. Returns -1 when too few cells can be compared. */
static float change(const im_cover *c, int dx, int dy) {
    float acc = 0;
    int n = 0;
    for (int y = 0; y < TH; y++) {
        int py = y - dy;
        if (py < 0 || py >= TH) continue;
        for (int x = 0; x < TW; x++) {
            int px = x - dx;
            if (px < 0 || px >= TW || c->mask[y * TW + x] || c->mask[py * TW + px]) continue;
            acc += fabsf(c->thumb[y * TW + x] - c->prev[py * TW + px]);
            n++;
        }
    }
    return n * 10 >= TW * TH * 3 ? acc / n : -1;
}

static int center_in(const im_vrect *a, const im_vrect *b) {
    float cx = (a->x0 + a->x1) / 2, cy = (a->y0 + a->y1) / 2;
    return cx >= b->x0 && cx <= b->x1 && cy >= b->y0 && cy <= b->y1;
}

static float overlap(const im_vrect *a, const im_vrect *b) {
    float ix = fminf(a->x1, b->x1) - fmaxf(a->x0, b->x0), iy = fminf(a->y1, b->y1) - fmaxf(a->y0, b->y0);
    if (ix <= 0 || iy <= 0) return 0;
    float i = ix * iy, u = (a->x1 - a->x0) * (a->y1 - a->y0) + (b->x1 - b->x0) * (b->y1 - b->y0) - i;
    return u > 0 ? i / u : 0;
}

static int stricter(int a, int b) {
    /* WOMAN and UNSURE are both covered; keep WOMAN once seen as such */
    if (a == IM_VK_WOMAN || b == IM_VK_WOMAN) return IM_VK_WOMAN;
    if (a == IM_VK_NSFW || b == IM_VK_NSFW) return IM_VK_NSFW;
    return IM_VK_UNSURE;
}

static void drop(im_cover *c, int i) { c->t[i] = c->t[--c->nt]; }

/* Limits on a group, so covers do not chain across a page of photos (a grid of thumbnails, rows of people). Without
 * them a Google Images grid on a phone became one cover over 60-90% of the screen, captions included (2026-11-30).
 * They apply only to a group bigger than MERGE_FREE_AREA of the frame (small people in a crowd keep grouping): such a
 * group is at most MERGE_MAX_TALL times as tall as the tallest person cover in it (chains down the page), and a join
 * that makes it taller may add at most MERGE_MAX_FILL times the two covers' area (photos offset from row to row,
 * across the gap between two columns). eval/results/blur.md, "Groups that do not chain across a page". */
#define MERGE_FREE_AREA 0.15f
#define MERGE_MAX_TALL 2.0f
#define MERGE_MAX_FILL 1.25f

static float area(const im_vrect *r) { return (r->x1 - r->x0) * (r->y1 - r->y0); }

/* Group covers: two covers whose gap is at most gap * (the smaller one's height) become their bounding box, within
 * the limits above, until no pair is left. Only the drawn rects are merged; tracks stay one per person. A FULL rect
 * is left alone. */
static int merge_close(im_vrect *r, int n, float gap) {
    if (gap <= 0) return n;
    if (n > MAX_OUT) return n; /* cannot happen (one rect per track, plus FULL): no grouping rather than lost covers */
    float tall[MAX_OUT]; /* the tallest person cover in each group */
    for (int i = 0; i < n; i++) tall[i] = r[i].y1 - r[i].y0;
    for (int again = 1; again;) {
        again = 0;
        for (int i = 0; i < n && !again; i++) {
            if (r[i].kind == IM_VK_FULL) continue;
            for (int j = i + 1; j < n; j++) {
                if (r[j].kind == IM_VK_FULL) continue;
                float g = gap * fminf(r[i].y1 - r[i].y0, r[j].y1 - r[j].y0);
                float gx = fmaxf(r[i].x0, r[j].x0) - fminf(r[i].x1, r[j].x1); /* < 0: they overlap on this axis */
                float gy = fmaxf(r[i].y0, r[j].y0) - fminf(r[i].y1, r[j].y1);
                if (gx > g || gy > g) continue;
                im_vrect u = r[i];
                u.x0 = fminf(r[i].x0, r[j].x0); u.y0 = fminf(r[i].y0, r[j].y0);
                u.x1 = fmaxf(r[i].x1, r[j].x1); u.y1 = fmaxf(r[i].y1, r[j].y1);
                float t = fmaxf(tall[i], tall[j]);
                if (area(&u) > MERGE_FREE_AREA) {
                    if (u.y1 - u.y0 > MERGE_MAX_TALL * t) continue;
                    /* side by side (one within the other's height): any fill; otherwise the join must not add much */
                    float h = fmaxf(r[i].y1 - r[i].y0, r[j].y1 - r[j].y0);
                    if (u.y1 - u.y0 > h * 1.001f && area(&u) > MERGE_MAX_FILL * (area(&r[i]) + area(&r[j]))) continue;
                }
                u.kind = stricter(r[i].kind, r[j].kind);
                u.score = fmaxf(r[i].score, r[j].score);
                u.p_clear = -1;
                r[i] = u;
                tall[i] = t;
                r[j] = r[--n];
                tall[j] = tall[n];
                again = 1; /* the grown cover may now reach others: start over */
                break;
            }
        }
    }
    return n;
}

/* The strips of an outlined track (see im_vshape), in frame units: each row widened by the strip margin, the top and
 * bottom rows extended by it, stretched by the motion lead (lx, ly) like the rectangle, and clipped to rect = the cover
 * the person would get without an outline. Where the body goes on past the segmenter's crop (the detector's box was
 * too short: legs, a long dress, hair), the top or bottom strip reaches open_reach of the person's height past the
 * box instead, beyond the rectangle. Rows with the same span are joined. Returns the strip count (0 = draw rect). */
static int strips_of(const im_cover_params *p, const im_vrect *b, const im_vshape *sh, float lx, float ly,
                     const im_vrect *rect, im_vrect *s) {
    if (sh->rows < 1 || sh->rows > IM_SHAPE_ROWS || !(sh->y1 > sh->y0)) return 0;
    float bw = b->x1 - b->x0, bh = b->y1 - b->y0;
    float mx = fmaxf(p->strip_margin * bw, 0.5f * p->margin_min), my = fmaxf(p->strip_margin * bh, 0.5f * p->margin_min);
    float rh = (sh->y1 - sh->y0) / sh->rows * bh, seam = fminf(0.25f * rh, 0.003f); /* overlap: no hairline gaps */
    int first = -1, last = -1, n = 0;
    for (int k = 0; k < sh->rows; k++)
        if (sh->l[k] <= sh->r[k]) { if (first < 0) first = k; last = k; }
    if (first < 0) return 0;
    /* each row spans its filled neighbours too: a looser shape that does not trace the body */
    float L[IM_SHAPE_ROWS], R[IM_SHAPE_ROWS];
    for (int k = 0; k < sh->rows; k++) {
        L[k] = sh->l[k]; R[k] = sh->r[k];
        if (L[k] > R[k]) continue;
        for (int j = k - 1; j <= k + 1; j++)
            if (j >= 0 && j < sh->rows && sh->l[j] <= sh->r[j]) { L[k] = fminf(L[k], sh->l[j]); R[k] = fmaxf(R[k], sh->r[j]); }
    }
    for (int k = first; k <= last; k++) {
        if (sh->l[k] > sh->r[k]) continue;
        float ya = b->y0 + sh->y0 * bh + k * rh;
        im_vrect r = *b;
        r.kind |= IM_VK_PART;
        r.x0 = b->x0 + L[k] * bw - mx;
        r.x1 = b->x0 + R[k] * bw + mx;
        r.y0 = ya - seam;
        r.y1 = ya + rh + seam;
        int open_top = k == first && k == 0 && (sh->flags & IM_SHAPE_OPEN_TOP);
        int open_bottom = k == last && k == sh->rows - 1 && (sh->flags & IM_SHAPE_OPEN_BOTTOM);
        float top = open_top ? fminf(rect->y0, b->y0 - p->open_reach * bh) : rect->y0;
        float bottom = open_bottom ? fmaxf(rect->y1, b->y1 + p->open_reach * bh) : rect->y1;
        if (k == first) r.y0 = open_top ? top : ya - my;
        if (k == last) r.y1 = open_bottom ? bottom : ya + rh + my;
        if (lx < 0) r.x0 += lx; else r.x1 += lx;
        if (ly < 0) r.y0 += ly; else r.y1 += ly;
        r.x0 = fmaxf(r.x0, rect->x0); r.x1 = fminf(r.x1, rect->x1);
        r.y0 = fmaxf(r.y0, fmaxf(top, 0)); r.y1 = fminf(r.y1, fminf(bottom, 1));
        if (r.x1 <= r.x0 || r.y1 <= r.y0) continue;
        if (n && fabsf(r.x0 - s[n - 1].x0) < 0.004f && fabsf(r.x1 - s[n - 1].x1) < 0.004f && r.y0 <= s[n - 1].y1) {
            s[n - 1].x0 = fminf(s[n - 1].x0, r.x0); s[n - 1].x1 = fmaxf(s[n - 1].x1, r.x1);
            s[n - 1].y1 = fmaxf(s[n - 1].y1, r.y1);
        } else s[n++] = r;
    }
    return n;
}

/* A rect over the space between two covers (extents a, b): between their centres along the axis they are apart on,
 * over the span they share on the other one (between the centres too when they share none). */
static im_vrect bridge(const im_vrect *a, const im_vrect *b) {
    float ax = (a->x0 + a->x1) / 2, ay = (a->y0 + a->y1) / 2, bx = (b->x0 + b->x1) / 2, by = (b->y0 + b->y1) / 2;
    float sw = (a->x1 - a->x0 + b->x1 - b->x0) / 2, sh = (a->y1 - a->y0 + b->y1 - b->y0) / 2;
    im_vrect r = *a;
    r.kind = stricter(a->kind & ~IM_VK_PART, b->kind & ~IM_VK_PART) | IM_VK_PART;
    r.score = fmaxf(a->score, b->score);
    r.p_clear = -1;
    float ox0 = fmaxf(a->x0, b->x0), ox1 = fminf(a->x1, b->x1), oy0 = fmaxf(a->y0, b->y0), oy1 = fminf(a->y1, b->y1);
    if (fabsf(ax - bx) / sw >= fabsf(ay - by) / sh) { /* side by side */
        r.x0 = fminf(ax, bx); r.x1 = fmaxf(ax, bx);
        if (oy1 > oy0) { r.y0 = oy0; r.y1 = oy1; } else { r.y0 = fminf(ay, by); r.y1 = fmaxf(ay, by); }
    } else {                                          /* one above the other */
        r.y0 = fminf(ay, by); r.y1 = fmaxf(ay, by);
        if (ox1 > ox0) { r.x0 = ox0; r.x1 = ox1; } else { r.x0 = fminf(ax, bx); r.x1 = fmaxf(ax, bx); }
    }
    return r;
}

static int close_to(const im_vrect *a, const im_vrect *b, float gap) {
    float g = gap * fminf(a->y1 - a->y0, b->y1 - b->y0);
    return fmaxf(a->x0, b->x0) - fminf(a->x1, b->x1) <= g && fmaxf(a->y0, b->y0) - fminf(a->y1, b->y1) <= g;
}

/* A detection of the same person standing still: centre moved less than still_frac of the size, size about the same. */
static int still(const im_cover_params *p, const im_vrect *r, const im_vrect *d) {
    if (p->still_frac <= 0) return 0;
    float rw = r->x1 - r->x0, rh = r->y1 - r->y0, dw = d->x1 - d->x0, dh = d->y1 - d->y0;
    float s = fmaxf(fmaxf(rw, rh), 1e-4f);
    float dx = (d->x0 + d->x1 - r->x0 - r->x1) / 2, dy = (d->y0 + d->y1 - r->y0 - r->y1) / 2;
    return sqrtf(dx * dx + dy * dy) < p->still_frac * s &&
           fabsf(dw - rw) < 2 * p->still_frac * fmaxf(rw, 1e-4f) && fabsf(dh - rh) < 2 * p->still_frac * fmaxf(rh, 1e-4f);
}

/* Still person, new outline: each row widens at once and narrows slowly (rate k); a new row shape replaces the old one
 * when the two do not line up (different rows or vertical span). */
static void settle_shape(im_vshape *old, const im_vshape *nw, float k) {
    if (old->rows != nw->rows || fabsf(old->y0 - nw->y0) > 0.1f || fabsf(old->y1 - nw->y1) > 0.1f) { *old = *nw; return; }
    for (int i = 0; i < nw->rows; i++) {
        int o = old->l[i] <= old->r[i], n = nw->l[i] <= nw->r[i];
        if (!n) continue;                       /* an empty row in the new mask: keep the old row (never uncover at once) */
        if (!o) { old->l[i] = nw->l[i]; old->r[i] = nw->r[i]; continue; }
        old->l[i] = nw->l[i] < old->l[i] ? nw->l[i] : old->l[i] + k * (nw->l[i] - old->l[i]);
        old->r[i] = nw->r[i] > old->r[i] ? nw->r[i] : old->r[i] + k * (nw->r[i] - old->r[i]);
    }
    old->y0 = fminf(old->y0, nw->y0); old->y1 = fmaxf(old->y1, nw->y1);
    old->flags |= nw->flags;
}

static void make_profile(const uint8_t *rgba, int w, int h, int stride, float *pr) {
    for (int ry = 0; ry < PR; ry++) {
        int y = (int)((ry + 0.5f) / PR * h);
        if (y >= h) y = h - 1;
        const uint8_t *row = rgba + (size_t)y * stride;
        for (int b = 0; b < PB; b++) {
            float acc = 0;
            for (int k = 0; k < 16; k++) {
                int x = (int)((b + (k + 0.5f) / 16) / PB * w);
                if (x >= w) x = w - 1;
                const uint8_t *q = row + (size_t)x * 4;
                acc += 0.299f * q[0] + 0.587f * q[1] + 0.114f * q[2];
            }
            pr[ry * PB + b] = acc / (16 * 255.0f);
        }
    }
}

/* Mean absolute difference of the row profiles, the content moved down by d rows (-1: too little overlap). */
static float prof_change(const im_cover *c, int d) {
    int y0 = d > 0 ? d : 0, y1 = d < 0 ? PR + d : PR;
    if (y1 - y0 < PR / 3) return -1;
    float acc = 0;
    for (int y = y0; y < y1; y++)
        for (int b = 0; b < PB; b++) acc += fabsf(c->prof[y * PB + b] - c->prof_prev[(y - d) * PB + b]);
    return acc / ((y1 - y0) * PB);
}

/* Covers not in the capture: the whole content moved up or down since the last frame (a scroll) -> every track
 * moves with it, so a cover follows its person between detections and late detections can be moved to now
 * (im_cover_scroll). Taken only when one shift explains the change much better than none; otherwise nothing moves
 * (a video playing, a new page: the detections sort that out). Never drops a track for leaving the frame here: a
 * wrong match must not uncover anyone, and a track that really left expires with its hold. */
static void scroll(im_cover *c, double t_ms) {
    float still = prof_change(c, 0), best = still;
    int bd = 0;
    if (still > 0.002f)
        for (int d = -SCROLL_MAX; d <= SCROLL_MAX; d++) {
            float ch = prof_change(c, d);
            if (ch >= 0 && ch < best - 1e-5f) { best = ch; bd = d; }
        }
    double dt = t_ms - c->t_thumb;
    float vy = 0;
    if (bd && best < 0.5f * still) {
        float oy = (float)bd / PR;
        for (int i = 0; i < c->nt; i++) { c->t[i].r.y0 += oy; c->t[i].r.y1 += oy; }
        c->oy += oy;
        c->seen0 += oy; c->seen1 += oy;
        if (dt > 1) vy = (float)(oy / dt);
    }
    if (dt > 1) c->svy = 0.5f * c->svy + 0.5f * vy;
}

float im_cover_scroll(const im_cover *c) { return c ? c->oy : 0; }

#define MAX_LATE 256
int im_cover_update_late(im_cover *c, double t_ms, const im_vrect *dets, const im_vshape *shapes, int n,
                         float scroll_at, im_vrect *out, int max) {
    if (!c || !out || max < 1 || n < 0) return 0;
    if (n > MAX_LATE) n = MAX_LATE; /* callers' buffers hold 128 */
    im_vrect moved[MAX_LATE];
    float d = c->oy - scroll_at;
    for (int i = 0; i < n; i++) {
        moved[i] = dets[i];
        if (moved[i].kind != IM_VK_FULL) { moved[i].y0 += d; moved[i].y1 += d; }
    }
    c->seen0 = d; c->seen1 = 1 + d; c->have_seen = 1;
    return im_cover_update_shapes(c, t_ms, NULL, 0, 0, 0, moved, shapes, n, out, max);
}

int im_cover_update(im_cover *c, double t_ms, const uint8_t *rgba, int w, int h, int stride, const im_vrect *dets,
                    int n, im_vrect *out, int max) {
    return im_cover_update_shapes(c, t_ms, rgba, w, h, stride, dets, NULL, n, out, max);
}

int im_cover_update_shapes(im_cover *c, double t_ms, const uint8_t *rgba, int w, int h, int stride,
                           const im_vrect *dets, const im_vshape *shapes, int n, im_vrect *out, int max) {
    if (!c || !out || max < 1) return 0;
    const im_cover_params *p = &c->p;

    /* 1. scene change / scroll, measured where no cover hides the content */
    if (rgba && w >= 8 && h >= 8) {
        make_thumb(rgba, w, h, stride, c->thumb);
        if (c->covers_visible && c->have_prev) {
            memset(c->mask, 0, sizeof c->mask);
            mark(c->mask, c->out_last, c->n_last); /* the overlay may lag a frame behind: both outputs */
            mark(c->mask, c->out_prev, c->n_prev);
            float still = change(c, 0, 0);
            if (still < 0 && c->nt > 0 && p->blind_hold_ms > 0) {
                /* the covers hide too much to tell whether the scene changed (blind_hold_ms) */
                if (!c->blind) {
                    double prev = ldexp(p->blind_hold_ms, c->blind_level);
                    if (p->blind_max_hold_ms > p->blind_hold_ms && prev > p->blind_max_hold_ms) prev = p->blind_max_hold_ms;
                    if (c->blind_end > 0 && t_ms - c->blind_end < 2 * prev) { if (c->blind_level < 16) c->blind_level++; }
                    else c->blind_level = 0;
                    c->blind = 1;
                    c->blind_since = t_ms;
                }
                double hold = ldexp(p->blind_hold_ms, c->blind_level);
                if (p->blind_max_hold_ms > p->blind_hold_ms && hold > p->blind_max_hold_ms) hold = p->blind_max_hold_ms;
                if (t_ms - c->blind_since >= hold) {
                    c->nt = 0; /* lift, and look again */
                    c->blind = 0;
                    c->blind_end = t_ms;
                }
            } else if (still >= 0) c->blind = 0;
            if (still >= 0) {
                float best = still;
                int bx = 0, by = 0;
                if (still > 0.01f)
                    for (int dy = -SHIFT; dy <= SHIFT; dy++)
                        for (int dx = -SHIFT / 2; dx <= SHIFT / 2; dx++) {
                            float ch = change(c, dx, dy);
                            if (ch >= 0 && ch < best - 1e-4f) { best = ch; bx = dx; by = dy; }
                        }
                if (best > p->cut_level) {
                    c->nt = 0; /* new scene: nothing known about it, start over */
                    c->full_until = 0;
                } else if ((bx || by) && best < 0.7f * still) {
                    float ox = (float)bx / TW, oy = (float)by / TH;
                    for (int i = c->nt - 1; i >= 0; i--) {
                        im_vrect *r = &c->t[i].r;
                        r->x0 += ox; r->x1 += ox; r->y0 += oy; r->y1 += oy;
                        if (r->x1 <= 0 || r->x0 >= 1 || r->y1 <= 0 || r->y0 >= 1) drop(c, i);
                    }
                }
            }
        }
        if (!c->covers_visible) {
            make_profile(rgba, w, h, stride, c->prof);
            if (c->have_prev) scroll(c, t_ms);
            memcpy(c->prof_prev, c->prof, sizeof c->prof_prev);
        }
        c->t_thumb = t_ms;
        c->static_screen = 0;
        if (!c->covers_visible && c->have_prev && p->static_level > 0) {
            float mx = 0;
            for (int i = 0; i < TW * TH; i++) mx = fmaxf(mx, fabsf(c->thumb[i] - c->prev[i]));
            c->static_screen = mx < p->static_level;
        }
        memcpy(c->prev, c->thumb, sizeof c->prev);
        c->have_prev = 1;
    } else c->static_screen = 0;

    if (rgba && n >= 0) { c->seen0 = 0; c->seen1 = 1; c->have_seen = 1; } /* the models looked at this frame */

    /* 2. detections -> tracks (one-to-one per frame: overlapping people must keep separate covers) */
    for (int i = 0; i < c->nt; i++) c->t[i].matched = 0;
    for (int k_det = 0; k_det < n; k_det++) {
        const int k = k_det;
        const im_vrect *d = &dets[k];
        if (d->kind == IM_VK_FULL) {
            double hold = p->full_hold_ms;
            if (c->covers_visible) {
                /* The capture shows our cover, not the picture: the cover would expire after its hold, lift for a
                 * frame, and be put back by the next detection, so a video under it shows through every few
                 * seconds. Seen again right after a lift (or while up): the next hold doubles, up to
                 * full_max_hold_ms. Fail-closed both ways: the cover never lifts earlier than before. */
                hold = 2 * p->full_hold_ms;
                if (p->full_max_hold_ms > 0) {
                    if (t_ms >= c->full_until) { /* the cover is down: a new one */
                        if (c->full_end > 0 && t_ms - c->full_end < 2 * p->full_hold_ms) {
                            if (c->full_level < 16) c->full_level++;
                        } else
                            c->full_level = 0;
                    }
                    hold = ldexp(hold, c->full_level);
                    if (hold > p->full_max_hold_ms) hold = fmax(p->full_max_hold_ms, 2 * p->full_hold_ms);
                }
            }
            if (t_ms + hold > c->full_until) c->full_until = t_ms + hold;
            if (c->full_until > c->full_end) c->full_end = c->full_until;
            continue;
        }
        if (d->kind == IM_VK_CLEAR) continue; /* a man: never refreshes a cover, so flickering labels stay covered */
        int best = -1;
        float bo = 0.2f;
        for (int i = 0; i < c->nt; i++) {
            if (c->t[i].matched && !c->covers_visible) continue;
            float o = overlap(d, &c->t[i].r);
            if (o > bo || (best < 0 && center_in(d, &c->t[i].r))) { bo = o > bo ? o : bo; best = i; }
        }
        if (best < 0 && !c->covers_visible) {
            /* fast mover: no overlap with its last box, but a track of similar size within one body width */
            float dw = d->x1 - d->x0, dh = d->y1 - d->y0, bd = 1e9f;
            for (int i = 0; i < c->nt; i++) {
                const im_vrect *r = &c->t[i].r;
                if (c->t[i].matched) continue;
                float rw = r->x1 - r->x0, rh = r->y1 - r->y0;
                if (rw < 0.6f * dw || rw > 1.6f * dw || rh < 0.6f * dh || rh > 1.6f * dh) continue;
                float dx = (d->x0 + d->x1 - r->x0 - r->x1) / 2, dy = (d->y0 + d->y1 - r->y0 - r->y1) / 2;
                float dist = sqrtf(dx * dx + dy * dy);
                if (dist < fmaxf(dw, rw) * 1.2f && dist < bd) { bd = dist; best = i; }
            }
        }
        if (best >= 0) {
            track *tr = &c->t[best];
            if (c->covers_visible) {
                tr->r.x0 = fminf(tr->r.x0, d->x0); tr->r.y0 = fminf(tr->r.y0, d->y0);
                tr->r.x1 = fmaxf(tr->r.x1, d->x1); tr->r.y1 = fmaxf(tr->r.y1, d->y1);
            } else if (c->static_screen || still(p, &tr->r, d)) {
                /* the same still person: grow at once to take the detection in, shrink slowly (not at all while the
                 * screen is still: then the differences are only detector noise), no motion */
                im_vrect *r = &tr->r;
                float k = c->static_screen ? 0.0f : p->shrink_rate;
                r->x0 = d->x0 < r->x0 ? d->x0 : r->x0 + k * (d->x0 - r->x0);
                r->y0 = d->y0 < r->y0 ? d->y0 : r->y0 + k * (d->y0 - r->y0);
                r->x1 = d->x1 > r->x1 ? d->x1 : r->x1 + k * (d->x1 - r->x1);
                r->y1 = d->y1 > r->y1 ? d->y1 : r->y1 + k * (d->y1 - r->y1);
                r->kind = stricter(r->kind, d->kind);
                r->score = d->score;
                tr->vx *= 0.5f; tr->vy *= 0.5f;
                if (shapes && shapes[k_det].rows > 0) settle_shape(&tr->sh, &shapes[k_det], k);
                tr->last_seen = t_ms;
                tr->matched = 1;
                tr->seen_here = 1;
                continue;
            } else {
                double dt = t_ms - tr->last_seen;
                if (dt > 1 && dt < 1000) {
                    float vx = (float)(((d->x0 + d->x1) - (tr->r.x0 + tr->r.x1)) / 2 / dt);
                    float vy = (float)(((d->y0 + d->y1) - (tr->r.y0 + tr->r.y1)) / 2 / dt);
                    float k = tr->nv ? 0.5f : 1.0f; /* the first measurement is taken as is */
                    tr->vx = (1 - k) * tr->vx + k * vx;
                    tr->vy = (1 - k) * tr->vy + k * vy;
                    tr->nv = 1;
                }
                int kind = tr->r.kind;
                tr->r = *d;
                tr->r.kind = stricter(kind, d->kind);
            }
            /* the outline of this detection, or none (the whole rectangle) */
            tr->sh.rows = 0;
            if (shapes && !c->covers_visible) tr->sh = shapes[k];
            tr->last_seen = t_ms;
            tr->matched = 1;
            tr->seen_here = 1;
        } else {
            int o = c->nt;
            if (c->nt < MAX_TRACKS) c->nt++;
            else /* full: replace the oldest */
                for (int i = o = 0; i < c->nt; i++) if (c->t[i].last_seen < c->t[o].last_seen) o = i;
            c->t[o] = (track){*d, t_ms, 0, 0, 1, 0, 1, {0}};
            if (shapes && !c->covers_visible) c->t[o].sh = shapes[k];
        }
    }

    /* 3. expiry (only when the capture shows what is under the covers, and only on a frame the models looked at:
     *    between detections, a cover must not expire for lack of one) */
    if (!c->covers_visible && n >= 0) {
        /* nothing moved on screen: a person detected since the last change and missed this time is still there */
        for (int i = 0; i < c->nt; i++) {
            if (!c->static_screen) { if (!c->t[i].matched) c->t[i].seen_here = 0; continue; }
            if (c->t[i].seen_here) { c->t[i].last_seen = t_ms; c->t[i].vx = c->t[i].vy = 0; }
        }
        for (int i = c->nt - 1; i >= 0; i--)
            if (t_ms - c->t[i].last_seen > p->hold_ms) drop(c, i);
    }

    /* 4. output: the whole-frame cover, then rectangle covers (close ones joined), then outlined people as strips
     * (or their rectangle when out has no room for all of them), then bridges between outlined people and their
     * close neighbours */
    int m = 0, nu = 0;
    if (t_ms < c->full_until) out[m++] = (im_vrect){0, 0, 1, 1, IM_VK_FULL, 1, -1};
    for (int i = 0; i < c->nt && m < max; i++) {
        im_vrect r = c->t[i].r, b = r;
        float bw = r.x1 - r.x0, bh = r.y1 - r.y0, lx = 0, ly = 0;
        float mx = fmaxf(p->margin * bw, p->margin_min), my = fmaxf(p->margin * bh, p->margin_min);
        r.x0 -= mx; r.x1 += mx; r.y0 -= my; r.y1 += my;
        if (!c->covers_visible) {
            /* cover where the person is now (motion since the frame) and where they were */
            /* the person's own motion since they were seen, and the scroll (already applied up to this frame) */
            lx = c->t[i].vx * (float)(p->lead_ms + (t_ms - c->t[i].last_seen));
            ly = c->t[i].vy * (float)(p->lead_ms + (t_ms - c->t[i].last_seen)) + c->svy * p->lead_ms;
            lx = fmaxf(-0.3f, fminf(0.3f, lx));
            ly = fmaxf(-0.3f, fminf(0.3f, ly));
            if (lx < 0) r.x0 += lx; else r.x1 += lx;
            if (ly < 0) r.y0 += ly; else r.y1 += ly;
        }
        r.x0 = fmaxf(0, r.x0); r.y0 = fmaxf(0, r.y0); r.x1 = fminf(1, r.x1); r.y1 = fminf(1, r.y1);
        if (r.x1 <= r.x0 || r.y1 <= r.y0) continue;
        int ns = c->covers_visible ? 0 : strips_of(p, &b, &c->t[i].sh, lx, ly, &r, c->strip[nu]);
        if (ns > 0) {
            c->unit_rect[nu] = r;
            c->unit_n[nu++] = ns;
        } else out[m++] = r;
    }
    m = merge_close(out, m, p->merge_gap);
    int n_ext = 0;
    for (int i = 0; i < m; i++)
        if (out[i].kind != IM_VK_FULL) {
            c->ext[n_ext] = c->ext_rect[n_ext] = out[i];
            c->ext_outlined[n_ext++] = 0;
        }
    for (int u = 0; u < nu && m < max; u++) {
        const im_vrect *s = c->strip[u];
        int ns = c->unit_n[u];
        if (m + ns > max) { /* no room for the whole outline: never a partial one */
            out[m++] = c->unit_rect[u];
            c->ext[n_ext] = c->ext_rect[n_ext] = c->unit_rect[u];
            c->ext_outlined[n_ext++] = 0;
            continue;
        }
        im_vrect e = s[0];
        for (int k = 0; k < ns; k++) {
            out[m++] = s[k];
            e.x0 = fminf(e.x0, s[k].x0); e.y0 = fminf(e.y0, s[k].y0);
            e.x1 = fmaxf(e.x1, s[k].x1); e.y1 = fmaxf(e.y1, s[k].y1);
        }
        c->ext[n_ext] = e;
        c->ext_rect[n_ext] = c->unit_rect[u];
        c->ext_outlined[n_ext++] = 1;
    }
    if (p->bridge_gap > 0)
        for (int i = 0; i < n_ext && m < max; i++)
            for (int j = i + 1; j < n_ext && m < max; j++) {
                if (!c->ext_outlined[i] && !c->ext_outlined[j]) continue;
                /* close as rectangles (as merge_gap judges them); the bridge spans what is drawn */
                if (!close_to(&c->ext_rect[i], &c->ext_rect[j], p->bridge_gap)) continue;
                im_vrect r = bridge(&c->ext[i], &c->ext[j]);
                if (r.x1 > r.x0 && r.y1 > r.y0) out[m++] = r;
            }
    /* covers not in the capture: what scrolled in since the frame of the last detection, not looked at yet */
    if (!c->covers_visible && c->have_seen) {
        /* reaching ahead by the scroll over lead_ms, as the person covers: the content moves on before it is drawn */
        float ly = c->svy * p->lead_ms, s0 = c->seen0 + fmaxf(0, ly), s1 = c->seen1 + fminf(0, ly);
        if (s0 > 0.01f && m < max) out[m++] = (im_vrect){0, 0, 1, fminf(1, s0), IM_VK_UNSURE, 0, -1};
        if (s1 < 0.99f && m < max) out[m++] = (im_vrect){0, fmaxf(0, s1), 1, 1, IM_VK_UNSURE, 0, -1};
    }
    memcpy(c->out_prev, c->out_last, sizeof c->out_prev);
    c->n_prev = c->n_last;
    c->n_last = m < MAX_OUT ? m : MAX_OUT;
    memcpy(c->out_last, out, sizeof(im_vrect) * c->n_last);
    c->t_last = t_ms;
    return m;
}
