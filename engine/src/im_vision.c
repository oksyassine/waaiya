/* Screen blur models: person detector -> woman/man classifier -> person segmenter (outlines), frame nudity
 * classifier. See im_vision.h. */
#include "im_vision.h"

#include <math.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#include "onnxruntime_c_api.h"
#include "im_path.h"

#define MAX_DETS 64
#define MAX_LABELS 8

typedef struct {
    OrtSession *sess;
    int in_w, in_h;
    float pad;
    float ctx; /* segmenter: context around the person box, each side, fraction of its size (im.context) */
    int n_labels;
    char labels[MAX_LABELS][24];
    char in_name[32], out_name[32];
    float *buf; /* input tensor, 3 * in_h * in_w */
    int ok;
} vmodel;

typedef struct { im_vrect r; int age; } vseen; /* a person covered by an earlier call (prm.reuse_frames) */

#define MAX_CAND 512 /* person candidates per frame, whole frame and tiles together */

#define PEOPLE (IM_VISION_WOMEN | IM_VISION_MEN)

/* What one frame of a screen leaves for the next one (im_vision_set_stream) */
typedef struct {
    int tile_next;        /* next tile to run when tiles take turns (prm.tiles_per_frame) */
    vseen seen[MAX_DETS]; /* people covered by the last call, with how many calls their verdict was reused */
    int n_seen;
    int nsfw_next;        /* next view for the nudity model (prm.nsfw_budget_ms) */
    float hot[4];         /* the view last judged immodest (x, y, w, h of the frame); hot[2] = 0: none */
} vstream;

struct im_vision {
    const OrtApi *api;
    OrtEnv *env;
    OrtMemoryInfo *mem;
    vmodel person, gender, nsfw, seg;
    unsigned policy;
    im_vision_params prm;
    int male_idx[MAX_LABELS], n_male;     /* man, boy */
    int female_idx[MAX_LABELS], n_female; /* woman, girl */
    int other_idx[MAX_LABELS], n_other;   /* other: not a person (an animal the detector took for one) */
    float last_nsfw;
    int nsfw_idx;
    char err[512];
    im_vrect cand[MAX_CAND]; /* person candidates of the frame being detected (detect_people) */
    int nsfw_views, nsfw_ran; /* im_vision_nsfw_ran */
    vstream stream[IM_VISION_STREAMS], *st; /* st: the current one */
};

#define REUSE_IOU 0.6f

#define MAX_VIEWS 16 /* regions of one frame the nudity model looks at (nsfw_views) */

static double now_ms(void) {
    struct timespec t;
#ifdef CLOCK_MONOTONIC
    clock_gettime(CLOCK_MONOTONIC, &t);
#else
    timespec_get(&t, TIME_UTC);
#endif
    return t.tv_sec * 1e3 + t.tv_nsec / 1e6;
}

static void seterr(im_vision *v, const char *what, OrtStatus *st) {
    const char *m = st ? v->api->GetErrorMessage(st) : "";
    size_t n = strlen(v->err);
    if (n < sizeof v->err - 2)
        snprintf(v->err + n, sizeof v->err - n, "%s%s%s%s", n ? "; " : "", what, *m ? ": " : "", m);
    if (st) v->api->ReleaseStatus(st);
}

static void quiet(im_vision *v, OrtStatus *st) { if (st) v->api->ReleaseStatus(st); }

static int meta(im_vision *v, OrtModelMetadata *md, OrtAllocator *al, const char *key, char *out, size_t n) {
    char *val = NULL;
    OrtStatus *st = v->api->ModelMetadataLookupCustomMetadataMap(md, al, key, &val);
    if (st) { v->api->ReleaseStatus(st); return 0; }
    if (!val) return 0;
    snprintf(out, n, "%s", val);
    quiet(v, v->api->AllocatorFree(al, val));
    return 1;
}

/* Loads one contract model; kind = "detector", "classifier" or "segmenter". */
static int load(im_vision *v, vmodel *m, const char *path, const char *kind, int threads) {
    const OrtApi *api = v->api;
    if (!path || !*path) return 0;
    OrtSessionOptions *so = NULL;
    OrtStatus *st = api->CreateSessionOptions(&so);
    if (st) { seterr(v, "session options", st); return 0; }
    OrtStatus *o[3] = {api->SetIntraOpNumThreads(so, threads), api->SetInterOpNumThreads(so, 1),
                       api->SetSessionGraphOptimizationLevel(so, ORT_ENABLE_ALL)};
    for (int i = 0; i < 3; i++)
        if (o[i]) api->ReleaseStatus(o[i]);
    st = im_create_session(api, v->env, path, so, &m->sess);
    api->ReleaseSessionOptions(so);
    if (st) { seterr(v, path, st); m->sess = NULL; return 0; }

    OrtAllocator *al = NULL;
    OrtModelMetadata *md = NULL;
    char s[256] = {0}, k[32] = {0};
    if ((st = api->GetAllocatorWithDefaultOptions(&al)) || (st = api->SessionGetModelMetadata(m->sess, &md))) {
        seterr(v, path, st);
        return 0;
    }
    int good = meta(v, md, al, "im.vision", s, sizeof s) && atoi(s) == 1 && meta(v, md, al, "im.kind", k, sizeof k) &&
               !strcmp(k, kind);
    if (good && meta(v, md, al, "im.input_w", s, sizeof s)) m->in_w = atoi(s);
    if (good && meta(v, md, al, "im.input_h", s, sizeof s)) m->in_h = atoi(s);
    m->pad = 0.5f;
    if (meta(v, md, al, "im.pad", s, sizeof s)) m->pad = (float)atof(s);
    m->ctx = 0.1f;
    if (meta(v, md, al, "im.context", s, sizeof s)) m->ctx = (float)atof(s);
    if (!(m->ctx >= 0 && m->ctx <= 1)) good = 0;
    if (meta(v, md, al, "im.labels", s, sizeof s)) {
        char *save = NULL;
        for (char *t = strtok_r(s, ",", &save); t && m->n_labels < MAX_LABELS; t = strtok_r(NULL, ",", &save))
            snprintf(m->labels[m->n_labels++], sizeof m->labels[0], "%s", t);
    }
    api->ReleaseModelMetadata(md);
    char *name = NULL;
    if (!(st = api->SessionGetInputName(m->sess, 0, al, &name))) {
        snprintf(m->in_name, sizeof m->in_name, "%s", name);
        quiet(v, api->AllocatorFree(al, name));
    } else seterr(v, path, st);
    if (!(st = api->SessionGetOutputName(m->sess, 0, al, &name))) {
        snprintf(m->out_name, sizeof m->out_name, "%s", name);
        quiet(v, api->AllocatorFree(al, name));
    } else seterr(v, path, st);
    if (!good || m->in_w <= 0 || m->in_h <= 0 || m->in_w > 2048 || m->in_h > 2048 ||
        (!strcmp(kind, "classifier") && m->n_labels < 2)) {
        char e[300];
        snprintf(e, sizeof e, "%s: not an im.vision %s model", path, kind);
        seterr(v, e, NULL);
        return 0;
    }
    m->buf = malloc(sizeof(float) * 3 * (size_t)m->in_w * m->in_h);
    if (!m->buf) return 0;
    m->ok = 1;
    return 1;
}

static void unload(im_vision *v, vmodel *m) {
    if (m->sess) v->api->ReleaseSession(m->sess);
    free(m->buf);
    memset(m, 0, sizeof *m);
}

im_vision *im_vision_create(const im_vision_config *cfg, char *err, size_t errlen) {
    im_vision *v = calloc(1, sizeof *v);
    if (!v) { if (err && errlen) snprintf(err, errlen, "out of memory"); return NULL; }
    v->prm = (im_vision_params){0.10f, 0.5f, 0.999f, 0.6f, 12, 3, 0, 0, 0, 1, 0.15f, 0.25f, 6, 48, 0, 3, 2, 0};
    v->st = v->stream;
    v->last_nsfw = -1;
    v->nsfw_idx = -1;
    v->policy = cfg ? cfg->policy : 0;
    v->api = OrtGetApiBase()->GetApi(ORT_API_VERSION);
    if (!v->api) { snprintf(v->err, sizeof v->err, "ONNX Runtime API version mismatch"); goto done; }
    OrtStatus *st = v->api->CreateEnv(ORT_LOGGING_LEVEL_WARNING, "waaiya-vision", &v->env);
    if (st) { seterr(v, "CreateEnv", st); v->env = NULL; goto done; }
    if ((st = v->api->CreateCpuMemoryInfo(OrtArenaAllocator, OrtMemTypeDefault, &v->mem))) {
        seterr(v, "memory info", st);
        goto done;
    }
    if (!cfg) goto done;
    int th = cfg->threads > 0 ? cfg->threads : 2;
    load(v, &v->person, cfg->person_model, "detector", th);
    if (load(v, &v->gender, cfg->gender_model, "classifier", th)) {
        for (int i = 0; i < v->gender.n_labels; i++) {
            const char *l = v->gender.labels[i];
            if (!strcmp(l, "man") || !strcmp(l, "boy") || !strcmp(l, "male")) v->male_idx[v->n_male++] = i;
            else if (!strcmp(l, "woman") || !strcmp(l, "girl") || !strcmp(l, "female")) v->female_idx[v->n_female++] = i;
            else if (!strcmp(l, "other")) v->other_idx[v->n_other++] = i;
        }
        if (!v->n_male || !v->n_female) {
            seterr(v, "gender model needs 'man' and 'woman' labels", NULL);
            unload(v, &v->gender);
        }
    }
    if (load(v, &v->nsfw, cfg->nsfw_model, "classifier", th)) {
        for (int i = 0; i < v->nsfw.n_labels; i++)
            if (!strcmp(v->nsfw.labels[i], "nsfw")) v->nsfw_idx = i;
        if (v->nsfw_idx < 0) { seterr(v, "nudity model has no 'nsfw' label", NULL); unload(v, &v->nsfw); }
    }
    load(v, &v->seg, cfg->seg_model, "segmenter", th); /* optional: without it, rectangles */
done:
    if (err && errlen) snprintf(err, errlen, "%s", v->err);
    return v;
}

void im_vision_destroy(im_vision *v) {
    if (!v) return;
    if (v->api) {
        unload(v, &v->person);
        unload(v, &v->gender);
        unload(v, &v->nsfw);
        unload(v, &v->seg);
        if (v->mem) v->api->ReleaseMemoryInfo(v->mem);
        if (v->env) v->api->ReleaseEnv(v->env);
    }
    free(v);
}

void im_vision_set_policy(im_vision *v, unsigned p) {
    if (!v) return;
    /* a reused verdict is a p_clear of the old side: forget them when the side changes */
    if ((p ^ v->policy) & PEOPLE)
        for (int i = 0; i < IM_VISION_STREAMS; i++) v->stream[i].n_seen = 0;
    if ((p ^ v->policy) & IM_VISION_NSFW) /* switched off or on: start afresh */
        for (int i = 0; i < IM_VISION_STREAMS; i++) { v->stream[i].hot[2] = 0; v->stream[i].nsfw_next = 0; }
    v->policy = p;
}
void im_vision_get_params(const im_vision *v, im_vision_params *p) { if (v && p) *p = v->prm; }
void im_vision_set_params(im_vision *v, const im_vision_params *p) { if (v && p) v->prm = *p; }
const char *im_vision_error(const im_vision *v) { return v ? v->err : "no vision"; }
void im_vision_set_stream(im_vision *v, int stream) {
    if (v && stream >= 0 && stream < IM_VISION_STREAMS) v->st = &v->stream[stream];
}

float im_vision_last_nsfw(const im_vision *v) { return v ? v->last_nsfw : -1; }

int im_vision_nsfw_ran(const im_vision *v, int *views) {
    if (views) *views = v ? v->nsfw_views : 0;
    return v ? v->nsfw_ran : 0;
}

unsigned im_vision_status(const im_vision *v) {
    if (!v) return IM_VISION_WOMEN | IM_VISION_MEN | IM_VISION_NSFW;
    unsigned bad = 0;
    if (!v->person.ok) bad |= v->policy & PEOPLE;
    if ((v->policy & IM_VISION_NSFW) && !v->nsfw.ok) bad |= IM_VISION_NSFW;
    return bad;
}

/* Bilinear sample of the source rect (sx0,sy0)-(sx1,sy1) (source pixels) into a dw x dh region of the model input
 * at (ox, oy); the rest of the input keeps whatever was there (padding). RGB 0..1, planar. */
static void sample(const uint8_t *rgba, int w, int h, int stride, float sx0, float sy0, float sx1, float sy1,
                   float *dst, int in_w, int in_h, int ox, int oy, int dw, int dh) {
    size_t plane = (size_t)in_w * in_h;
    float fx = (sx1 - sx0) / dw, fy = (sy1 - sy0) / dh;
    /* box-average when shrinking a lot (> 2x), to avoid aliasing on text and fine patterns */
    int ax = fx > 2 ? (int)(fx / 2) : 0, ay = fy > 2 ? (int)(fy / 2) : 0;
    const float k = 1.0f / 255.0f;
    for (int y = 0; y < dh; y++) {
        float sy = sy0 + (y + 0.5f) * fy - 0.5f;
        if (sy < 0) sy = 0;
        if (sy > h - 1) sy = (float)(h - 1);
        int y0 = (int)sy, y1 = y0 + 1 < h ? y0 + 1 : y0;
        float wy = sy - y0;
        float *pr = dst + (size_t)(oy + y) * in_w + ox, *pg = pr + plane, *pb = pg + plane;
        for (int x = 0; x < dw; x++) {
            float sx = sx0 + (x + 0.5f) * fx - 0.5f;
            if (sx < 0) sx = 0;
            if (sx > w - 1) sx = (float)(w - 1);
            int x0 = (int)sx, x1 = x0 + 1 < w ? x0 + 1 : x0;
            float wx = sx - x0;
            float c[3];
            if (ax || ay) {
                int n = 0;
                float acc[3] = {0, 0, 0};
                for (int yy = y0 - ay; yy <= y0 + ay; yy++) {
                    if (yy < 0 || yy >= h) continue;
                    for (int xx = x0 - ax; xx <= x0 + ax; xx++) {
                        if (xx < 0 || xx >= w) continue;
                        const uint8_t *p = rgba + (size_t)yy * stride + (size_t)xx * 4;
                        acc[0] += p[0]; acc[1] += p[1]; acc[2] += p[2];
                        n++;
                    }
                }
                for (int i = 0; i < 3; i++) c[i] = acc[i] / (n ? n : 1);
            } else {
                const uint8_t *a = rgba + (size_t)y0 * stride + (size_t)x0 * 4, *b = rgba + (size_t)y0 * stride + (size_t)x1 * 4;
                const uint8_t *cc = rgba + (size_t)y1 * stride + (size_t)x0 * 4, *d = rgba + (size_t)y1 * stride + (size_t)x1 * 4;
                for (int i = 0; i < 3; i++)
                    c[i] = (a[i] * (1 - wx) + b[i] * wx) * (1 - wy) + (cc[i] * (1 - wx) + d[i] * wx) * wy;
            }
            pr[x] = c[0] * k; pg[x] = c[1] * k; pb[x] = c[2] * k;
        }
    }
}

/* Runs a model on its filled input buffer. Returns a pointer into the output tensor (valid until *out_val is
 * released) and the element count; dims (optional) gets the first 4 dimensions of the output (0 = absent). */
static const float *run_dims(im_vision *v, vmodel *m, OrtValue **out_val, size_t *count, int64_t dims[4]) {
    const OrtApi *api = v->api;
    int64_t shape[4] = {1, 3, m->in_h, m->in_w};
    OrtValue *in = NULL;
    *out_val = NULL;
    OrtStatus *st = api->CreateTensorWithDataAsOrtValue(v->mem, m->buf, sizeof(float) * 3 * (size_t)m->in_w * m->in_h,
                                                        shape, 4, ONNX_TENSOR_ELEMENT_DATA_TYPE_FLOAT, &in);
    if (st) { seterr(v, "input tensor", st); return NULL; }
    const char *in_names[1] = {m->in_name}, *out_names[1] = {m->out_name};
    st = api->Run(m->sess, NULL, in_names, (const OrtValue *const *)&in, 1, out_names, 1, out_val);
    api->ReleaseValue(in);
    if (st) { seterr(v, "run", st); *out_val = NULL; return NULL; }
    float *p = NULL;
    OrtTensorTypeAndShapeInfo *info = NULL;
    if ((st = api->GetTensorMutableData(*out_val, (void **)&p)) || (st = api->GetTensorTypeAndShape(*out_val, &info))) {
        seterr(v, "output", st);
        api->ReleaseValue(*out_val);
        *out_val = NULL;
        return NULL;
    }
    quiet(v, api->GetTensorShapeElementCount(info, count));
    if (dims) {
        size_t nd = 0;
        dims[0] = dims[1] = dims[2] = dims[3] = 0;
        quiet(v, api->GetDimensionsCount(info, &nd));
        if (nd >= 1 && nd <= 4) quiet(v, api->GetDimensions(info, dims, nd));
    }
    api->ReleaseTensorTypeAndShapeInfo(info);
    return p;
}

static const float *run(im_vision *v, vmodel *m, OrtValue **out_val, size_t *count) {
    return run_dims(v, m, out_val, count, NULL);
}

/* Letterbox a region of the frame into the model input (top-left, pad elsewhere). Returns the scale. */
static float letterbox_region(vmodel *m, const uint8_t *rgba, int w, int h, int stride, float rx, float ry, float rw,
                              float rh) {
    float s = fminf((float)m->in_w / rw, (float)m->in_h / rh);
    int dw = (int)lroundf(rw * s), dh = (int)lroundf(rh * s);
    if (dw < 1) dw = 1;
    if (dh < 1) dh = 1;
    if (dw > m->in_w) dw = m->in_w;
    if (dh > m->in_h) dh = m->in_h;
    size_t n = 3 * (size_t)m->in_w * m->in_h;
    for (size_t i = 0; i < n; i++) m->buf[i] = m->pad;
    sample(rgba, w, h, stride, rx, ry, rx + rw, ry + rh, m->buf, m->in_w, m->in_h, 0, 0, dw, dh);
    return s;
}

static float iou(const im_vrect *a, const im_vrect *b) {
    float ix = fminf(a->x1, b->x1) - fmaxf(a->x0, b->x0), iy = fminf(a->y1, b->y1) - fmaxf(a->y0, b->y0);
    if (ix <= 0 || iy <= 0) return 0;
    float i = ix * iy, u = (a->x1 - a->x0) * (a->y1 - a->y0) + (b->x1 - b->x0) * (b->y1 - b->y0) - i;
    return u > 0 ? i / u : 0;
}

static int by_score(const void *a, const void *b) {
    float d = ((const im_vrect *)b)->score - ((const im_vrect *)a)->score;
    return (d > 0) - (d < 0);
}

static float area(const im_vrect *r) { return (r->x1 - r->x0) * (r->y1 - r->y0); }

static int by_area(const void *a, const void *b) {
    float d = area((const im_vrect *)b) - area((const im_vrect *)a);
    return (d > 0) - (d < 0);
}

/* Adds the detector's boxes for one region (frame pixels) to cand, normalised to the frame. Boxes touching an edge
 * listed in cut (bit 1 top, 2 bottom, 4 left, 8 right: an edge inside the frame where a tile was cut) are dropped:
 * the person is cut there, and the overlapping tile or the whole-frame pass sees them whole. */
static int detect_region(im_vision *v, const uint8_t *rgba, int w, int h, int stride, float rx, float ry, float rw,
                         float rh, unsigned cut, im_vrect *cand, int *nc) {
    vmodel *m = &v->person;
    float s = letterbox_region(m, rgba, w, h, stride, rx, ry, rw, rh);
    OrtValue *ov = NULL;
    size_t cnt = 0;
    const float *d = run(v, m, &ov, &cnt);
    if (!d) return -1;
    const float edge = 2.0f; /* frame pixels */
    for (size_t i = 0; i + 5 <= cnt; i += 5) {
        /* tiles always have a cut edge (n >= 2), the whole frame never: cut != 0 means "a tile" */
        if (d[i + 4] < (cut ? fmaxf(v->prm.person_score, v->prm.tile_score) : v->prm.person_score)) continue;
        float x0 = rx + d[i] / s, y0 = ry + d[i + 1] / s, x1 = rx + d[i + 2] / s, y1 = ry + d[i + 3] / s;
        if (((cut & 1) && y0 <= ry + edge) || ((cut & 2) && y1 >= ry + rh - edge) ||
            ((cut & 4) && x0 <= rx + edge) || ((cut & 8) && x1 >= rx + rw - edge))
            continue;
        im_vrect r = {x0 / w, y0 / h, x1 / w, y1 / h, IM_VK_UNSURE, d[i + 4], -1};
        r.x0 = fmaxf(r.x0, 0); r.y0 = fmaxf(r.y0, 0); r.x1 = fminf(r.x1, 1); r.y1 = fminf(r.y1, 1);
        if (r.x1 <= r.x0 || r.y1 <= r.y0) continue;
        if (*nc < MAX_CAND) cand[(*nc)++] = r;
        else { /* keep the best */
            int lo = 0;
            for (int j = 1; j < *nc; j++) if (cand[j].score < cand[lo].score) lo = j;
            if (r.score > cand[lo].score) cand[lo] = r;
        }
    }
    v->api->ReleaseValue(ov);
    return 0;
}

/* Person boxes, normalised to the frame, after threshold + NMS: the whole frame, plus square tiles along the long
 * side of an elongated frame (prm.tiles), which see small people at about twice the size. */
static int detect_people(im_vision *v, const uint8_t *rgba, int w, int h, int stride, im_vrect *out, int max) {
    im_vrect *cand = v->cand;
    int nc = 0;
    if (detect_region(v, rgba, w, h, stride, 0, 0, (float)w, (float)h, 0, cand, &nc)) return -1;
    float S = (float)(w < h ? w : h), L = (float)(w < h ? h : w);
    if (v->prm.tiles >= 2 && L >= 1.4f * S) {
        /* the fewest tiles (at most prm.tiles) that overlap by at least 30% of a tile; then spread them evenly */
        int n = 2;
        while (n < v->prm.tiles && (L - S) / (n - 1) > 0.7f * S) n++;
        float step = (L - S) / (n - 1);
        int k = v->prm.tiles_per_frame > 0 && v->prm.tiles_per_frame < n ? v->prm.tiles_per_frame : n;
        int first = k < n ? v->st->tile_next % n : 0;
        v->st->tile_next = (first + k) % n;
        for (int j = 0; j < k; j++) {
            int t = (first + j) % n;
            float o = t * step;
            unsigned cut = (t > 0 ? 1u : 0u) | (t < n - 1 ? 2u : 0u);
            int r = w < h ? detect_region(v, rgba, w, h, stride, 0, o, S, S, cut, cand, &nc)
                          : detect_region(v, rgba, w, h, stride, o, 0, S, S, ((cut & 1) ? 4u : 0u) | ((cut & 2) ? 8u : 0u),
                                          cand, &nc);
            if (r) return -1;
        }
    }
    qsort(cand, nc, sizeof cand[0], by_score);
    int n = 0;
    for (int i = 0; i < nc && n < max; i++) {
        int keep = 1;
        for (int j = 0; j < n && keep; j++) {
            if (iou(&cand[i], &out[j]) > v->prm.nms_iou) keep = 0;
            else if (v->prm.nest > 0 && area(&out[j]) * 2 >= area(&cand[i])) {
                const im_vrect *a = &cand[i], *b = &out[j];
                float ix = fminf(a->x1, b->x1) - fmaxf(a->x0, b->x0), iy = fminf(a->y1, b->y1) - fmaxf(a->y0, b->y0);
                if (ix > 0 && iy > 0 && ix * iy >= v->prm.nest * area(a) && area(b) <= 2 * area(a)) keep = 0;
            }
        }
        if (keep) out[n++] = cand[i];
    }
    return n;
}

/* ---- what the nudity model looks at ----
 * It was trained on whole pictures and sees 384x384 pixels. A phone screen squeezed into that leaves a video strip
 * about 100 pixels high among the app's buttons, and nothing in it was ever flagged (eval/results/blur_nudity.md). So
 * an elongated frame is looked at in parts. */

/* Pictures of an upright frame, as [top, bottom) rows, most likely first; returns the count.
 * A video or photo in an app ends on the same row all across the screen, which text and faces do not. So: rows where
 * most columns change at once are edges, and a picture lies between two of them. A straight line inside the picture (a
 * horizon, a table) is an edge too, so every pair counts, and these tell the picture from a piece of it or from the
 * page: how full its edges are, the usual shapes of videos and photos, its height, and that a page has rows of plain
 * background between its lines of text while a picture has almost none. */
static int find_pictures(const uint8_t *rgba, int w, int h, int stride, int (*out)[2], int max) {
    enum { COLS = 48, MAX_EDGES = 64 };
    static const float shape[] = {9 / 16.f, 3 / 4.f, 1, 5 / 4.f}; /* height / width */
    int x[COLS], edge[MAX_EDGES + 1], ne = 0, n = 0, best_c = 0, best_y = -1;
    float full[MAX_EDGES + 1], score[4];
    int *plain = calloc((size_t)(h + 1) * 2, sizeof *plain), *busy = plain ? plain + h + 1 : NULL; /* sums up to a row */
    if (!plain) return 0;
    if (max > 4) max = 4;
    for (int i = 0; i < COLS; i++) x[i] = (int)(w * (0.06f + 0.88f * (i + 0.5f) / COLS));
    edge[ne] = 0; full[ne++] = 1;
    for (int y = 0; y < h; y++) {
        const uint8_t *r = rgba + (size_t)y * stride;
        int c = 0, b = 0;
        for (int i = 1; i < COLS; i++) {
            const uint8_t *p = r + (size_t)x[i - 1] * 4, *q = r + (size_t)x[i] * 4;
            b += abs(p[0] - q[0]) + abs(p[1] - q[1]) + abs(p[2] - q[2]) > 9;
        }
        busy[y + 1] = busy[y] + b;
        plain[y + 1] = plain[y] + (b < 3);
        if (y > 0 && y < h - 1) /* two rows apart: the capture is shrunk, so an edge may be spread over a row */
            for (int i = 0; i < COLS; i++) {
                const uint8_t *p = r - stride + (size_t)x[i] * 4, *q = r + stride + (size_t)x[i] * 4;
                c += abs(p[0] - q[0]) > 20 || abs(p[1] - q[1]) > 20 || abs(p[2] - q[2]) > 20;
            }
        if (c * 10 >= COLS * 6) { /* neighbouring rows are one edge: its fullest row */
            if (c > best_c) { best_c = c; best_y = y; }
        } else if (best_y >= 0) {
            if (ne < MAX_EDGES) { edge[ne] = best_y; full[ne++] = (float)best_c / COLS; }
            best_c = 0; best_y = -1;
        }
    }
    edge[ne] = h; full[ne++] = 1;
    for (int a = 0; a < ne; a++)
        for (int b = a + 1; b < ne; b++) {
            int y0 = edge[a] ? edge[a] + 1 : 0, y1 = edge[b], ph = y1 - y0;
            if (ph < w * 0.3f) continue;
            if (ph > w * 1.3f) break;
            float gaps = (float)(plain[y1] - plain[y0]) / ph;
            if (gaps > 0.08f || busy[y1] - busy[y0] < ph * (COLS - 1) / 4) continue;
            float s = fminf(full[a], full[b]) - gaps + 0.3f * ph / w;
            for (int i = 0; i < 4; i++)
                if (fabsf(ph / (w * shape[i]) - 1) < 0.03f) { s += 0.2f; break; }
            /* overlapping candidates are one picture: the better one stays */
            int at = n, worse = 0;
            for (int i = 0; i < n && !worse; i++) {
                float in = fminf((float)y1, (float)out[i][1]) - fmaxf((float)y0, (float)out[i][0]);
                float all = fmaxf((float)y1, (float)out[i][1]) - fminf((float)y0, (float)out[i][0]);
                if (in < 0.7f * all) continue;
                if (score[i] >= s) worse = 1;
                else if (at == n) at = i;
            }
            if (worse) continue;
            if (at == n) {
                if (n < max) n++;
                else if (score[--at] >= s) continue;
            }
            for (; at > 0 && score[at - 1] < s; at--) { /* kept sorted, best first */
                score[at] = score[at - 1]; out[at][0] = out[at - 1][0]; out[at][1] = out[at - 1][1];
            }
            score[at] = s; out[at][0] = y0; out[at][1] = y1;
        }
    free(plain);
    return n;
}

/* The regions of this frame (x, y, w, h in frame pixels). */
static int nsfw_views(const im_vision *v, const uint8_t *rgba, int w, int h, int stride, float (*out)[4]) {
    float S = (float)(w < h ? w : h), L = (float)(w < h ? h : w);
    int n = 0, tiles = v->prm.nsfw_tiles > 8 ? 8 : v->prm.nsfw_tiles;
    if (tiles < 2 || L < 1.4f * S) {
        out[0][0] = out[0][1] = 0; out[0][2] = (float)w; out[0][3] = (float)h;
        return 1;
    }
    if (h > w && v->prm.nsfw_pictures > 0) {
        int pic[4][2] = {{0}}, np = find_pictures(rgba, w, h, stride, pic, v->prm.nsfw_pictures > 4 ? 4 : v->prm.nsfw_pictures);
        for (int i = 0; i < np; i++, n++) {
            out[n][0] = 0; out[n][1] = (float)pic[i][0]; out[n][2] = (float)w; out[n][3] = (float)(pic[i][1] - pic[i][0]);
        }
    }
    /* as detect_people: the fewest tiles that overlap by at least 30%, spread evenly */
    int k = 2;
    while (k < tiles && (L - S) / (k - 1) > 0.7f * S) k++;
    for (int t = 0; t < k; t++, n++) {
        float o = t * (L - S) / (k - 1);
        out[n][0] = w < h ? 0 : o; out[n][1] = w < h ? o : 0; out[n][2] = out[n][3] = S;
    }
    return n;
}

/* p(immodest) of one region, or -1 when the model failed. NaN counts as 1: "cover". */
static float nsfw_score(im_vision *v, const uint8_t *rgba, int w, int h, int stride, const float r[4]) {
    letterbox_region(&v->nsfw, rgba, w, h, stride, r[0], r[1], r[2], r[3]);
    OrtValue *ov = NULL;
    size_t cnt = 0;
    const float *p = run(v, &v->nsfw, &ov, &cnt);
    if (!p) return -1;
    float s = (size_t)v->nsfw_idx < cnt ? p[v->nsfw_idx] : 0;
    v->api->ReleaseValue(ov);
    return s == s ? s : 1;
}

/* Looks at the views of one frame, as many as the budget allows: the one judged immodest last time first (so a cover
 * is confirmed by one look), then the others in turns. Returns 1 = immodest, 0 = not, -1 = the model failed. */
static int nsfw_pass(im_vision *v, const uint8_t *rgba, int w, int h, int stride) {
    float view[MAX_VIEWS][4];
    int n = nsfw_views(v, rgba, w, h, stride, view), failed = 0;
    double t0 = now_ms(), took = 0;
    v->nsfw_views = n;
    v->nsfw_ran = 0;
    v->last_nsfw = 0;
    for (int i = v->st->hot[2] > 0 ? -1 : 0; i < n; i++) {
        float r[4];
        double t = now_ms();
        if (i < 0) { r[0] = v->st->hot[0] * w; r[1] = v->st->hot[1] * h; r[2] = v->st->hot[2] * w; r[3] = v->st->hot[3] * h; }
        else {
            if (v->nsfw_ran && v->prm.nsfw_budget_ms > 0 && t - t0 + took > v->prm.nsfw_budget_ms) break;
            memcpy(r, view[v->st->nsfw_next % n], sizeof r);
            v->st->nsfw_next = (v->st->nsfw_next + 1) % n;
        }
        float s = nsfw_score(v, rgba, w, h, stride, r);
        took = now_ms() - t; /* the next one will take about as long */
        if (i >= 0) v->nsfw_ran++;
        if (s < 0) { failed = 1; continue; }
        if (s > v->last_nsfw) v->last_nsfw = s;
        if (s >= v->prm.nsfw_score) {
            v->st->hot[0] = r[0] / w; v->st->hot[1] = r[1] / h; v->st->hot[2] = r[2] / w; v->st->hot[3] = r[3] / h;
            v->nsfw_ran = n;
            return 1;
        }
        if (i < 0) v->st->hot[2] = 0;
    }
    return failed ? -1 : 0;
}

/* p_clear for one person box (im_vrect.p_clear: man/boy under IM_VISION_WOMEN, woman/girl under IM_VISION_MEN, plus
 * "other"), with the same 10% context as training (fetch_openimages.py). Only called when one side is covered. */
static float classify(im_vision *v, const uint8_t *rgba, int w, int h, int stride, const im_vrect *r) {
    vmodel *m = &v->gender;
    float bw = (r->x1 - r->x0) * w, bh = (r->y1 - r->y0) * h;
    float x0 = fmaxf(0, r->x0 * w - 0.1f * bw), x1 = fminf((float)w, r->x1 * w + 0.1f * bw);
    float y0 = fmaxf(0, r->y0 * h - 0.1f * bh), y1 = fminf((float)h, r->y1 * h + 0.1f * bh);
    if (x1 - x0 < 2 || y1 - y0 < 2) return 0;
    sample(rgba, w, h, stride, x0, y0, x1, y1, m->buf, m->in_w, m->in_h, 0, 0, m->in_w, m->in_h);
    OrtValue *ov = NULL;
    size_t cnt = 0;
    const float *p = run(v, m, &ov, &cnt);
    if (!p) return -1;
    const int men = (v->policy & PEOPLE) == IM_VISION_MEN;
    const int *idx = men ? v->female_idx : v->male_idx, n = men ? v->n_female : v->n_male;
    float clear = 0;
    for (int i = 0; i < n; i++)
        if ((size_t)idx[i] < cnt) clear += p[idx[i]];
    for (int i = 0; i < v->n_other; i++)
        if ((size_t)v->other_idx[i] < cnt) clear += p[v->other_idx[i]];
    v->api->ReleaseValue(ov);
    return clear;
}

/* p(person) map lookup, bilinear, at crop-normalised (u across, t down). */
static float map_at(const float *p, int oh, int ow, float u, float t) {
    float fx = u * ow - 0.5f, fy = t * oh - 0.5f;
    fx = fminf(fmaxf(fx, 0), (float)(ow - 1));
    fy = fminf(fmaxf(fy, 0), (float)(oh - 1));
    int x0 = (int)fx, y0 = (int)fy, x1 = x0 + 1 < ow ? x0 + 1 : x0, y1 = y0 + 1 < oh ? y0 + 1 : y0;
    float wx = fx - x0, wy = fy - y0;
    return (p[y0 * ow + x0] * (1 - wx) + p[y0 * ow + x1] * wx) * (1 - wy) +
           (p[y1 * ow + x0] * (1 - wx) + p[y1 * ow + x1] * wx) * wy;
}

/* Outline of one person (see im_vshape): the segmenter runs on the box plus its context (stretched, like the
 * classifier); each of IM_SHAPE_ROWS rows of that crop keeps its leftmost and rightmost covered point. A row
 * touching the crop's side (inside the frame) is left open to that side (the body may go on: the tracker then
 * covers up to the rectangle's edge); same for the top and bottom rows. Empty rows between covered ones are
 * filled, and each row is widened to its neighbours, so a stack of strips has no notches. Returns 0 (sh->rows = 0
 * when the outline is not trusted), -1 on a model error. */
static int segment(im_vision *v, const uint8_t *rgba, int w, int h, int stride, const im_vrect *r, im_vshape *sh) {
    vmodel *m = &v->seg;
    memset(sh, 0, sizeof *sh);
    float bw = r->x1 - r->x0, bh = r->y1 - r->y0, c = m->ctx;
    if (bw <= 0 || bh <= 0) return 0;
    float cx0 = fmaxf(0, r->x0 - c * bw), cx1 = fminf(1, r->x1 + c * bw);
    float cy0 = fmaxf(0, r->y0 - c * bh), cy1 = fminf(1, r->y1 + c * bh);
    if ((cx1 - cx0) * w < 2 || (cy1 - cy0) * h < 2) return 0;
    sample(rgba, w, h, stride, cx0 * w, cy0 * h, cx1 * w, cy1 * h, m->buf, m->in_w, m->in_h, 0, 0, m->in_w, m->in_h);
    OrtValue *ov = NULL;
    size_t cnt = 0;
    int64_t d[4];
    const float *p = run_dims(v, m, &ov, &cnt, d);
    if (!p) return -1;
    int oh = (int)d[2], ow = (int)d[3];
    if (d[0] != 1 || d[1] != 1 || oh < 2 || ow < 2 || (size_t)oh * ow != cnt) {
        seterr(v, "segmenter: output is not [1,1,H,W]", NULL);
        v->api->ReleaseValue(ov);
        return -1;
    }
    const int R = IM_SHAPE_ROWS, NX = 4 * ow, NY = (4 * oh + R - 1) / R; /* samples: about 4 per map cell */
    const float thr = v->prm.seg_threshold, cw = cx1 - cx0, ch = cy1 - cy0;
    /* the box inside the crop, crop-normalised */
    float ub0 = (r->x0 - cx0) / cw, ub1 = (r->x1 - cx0) / cw, tb0 = (r->y0 - cy0) / ch, tb1 = (r->y1 - cy0) / ch;
    float l[IM_SHAPE_ROWS], rr[IM_SHAPE_ROWS];
    int in_box = 0, on_box = 0, any = 0;
    for (int k = 0; k < R; k++) {
        int lo = NX, hi = -1;
        for (int j = 0; j < NY; j++) {
            float t = (k + (j + 0.5f) / NY) / R;
            int inb_y = t >= tb0 && t <= tb1;
            for (int i = 0; i < NX; i++) {
                float u = (i + 0.5f) / NX;
                int on = map_at(p, oh, ow, u, t) >= thr;
                if (inb_y && u >= ub0 && u <= ub1) { in_box++; on_box += on; }
                if (on) { if (i < lo) lo = i; if (i > hi) hi = i; }
            }
        }
        if (hi < 0) { l[k] = 1; rr[k] = 0; continue; }
        any = 1;
        /* to box units; a row reaching the crop's side inside the frame stays open to that side */
        l[k] = lo == 0 && cx0 > 0 ? -100.0f : (cx0 + (float)lo / NX * cw - r->x0) / bw;
        rr[k] = hi == NX - 1 && cx1 < 1 ? 100.0f : (cx0 + (float)(hi + 1) / NX * cw - r->x0) / bw;
    }
    v->api->ReleaseValue(ov);
    if (!any || (float)on_box < v->prm.seg_min_fill * (float)(in_box ? in_box : 1)) return 0; /* not trusted */
    /* fill empty rows between covered ones with the union of the nearest covered rows above and below */
    for (int k = 0; k < R; k++) {
        if (l[k] <= rr[k]) continue;
        int a = k - 1, b = k + 1;
        while (a >= 0 && l[a] > rr[a]) a--;
        while (b < R && l[b] > rr[b]) b++;
        if (a >= 0 && b < R) { l[k] = fminf(l[a], l[b]); rr[k] = fmaxf(rr[a], rr[b]); }
    }
    /* widen each row to its neighbours (vertical dilation by one row) */
    for (int k = 0; k < R; k++) {
        float a = l[k], b = rr[k];
        for (int j = k - 1; j <= k + 1; j++)
            if (j >= 0 && j < R && l[j] <= rr[j]) { a = fminf(a, l[j]); b = fmaxf(b, rr[j]); }
        sh->l[k] = a;
        sh->r[k] = b;
    }
    sh->rows = R;
    sh->y0 = (cy0 - r->y0) / bh;
    sh->y1 = (cy1 - r->y0) / bh;
    if (sh->l[0] <= sh->r[0] && cy0 > 0) sh->flags |= IM_SHAPE_OPEN_TOP;
    if (sh->l[R - 1] <= sh->r[R - 1] && cy1 < 1) sh->flags |= IM_SHAPE_OPEN_BOTTOM;
    return 0;
}

int im_vision_detect(im_vision *v, const uint8_t *rgba, int w, int h, int stride, int run_nsfw, im_vrect *out,
                     int max) {
    return im_vision_detect_shapes(v, rgba, w, h, stride, run_nsfw, out, NULL, max);
}

int im_vision_detect_shapes(im_vision *v, const uint8_t *rgba, int w, int h, int stride, int run_nsfw, im_vrect *out,
                            im_vshape *shapes, int max) {
    if (!v || !rgba || w < 8 || h < 8 || stride < w * 4 || !out || max < 1) return -1;
    v->err[0] = 0;
    int n = 0, failed = 0, nseg = 0, n_seen = 0, used[MAX_DETS] = {0};
    vseen seen[MAX_DETS];
    /* both sides covered: everyone, no classifier */
    const int one_side = (v->policy & PEOPLE) == IM_VISION_WOMEN || (v->policy & PEOPLE) == IM_VISION_MEN;
    if ((v->policy & PEOPLE) && v->person.ok) {
        im_vrect people[MAX_DETS];
        int np = detect_people(v, rgba, w, h, stride, people, MAX_DETS);
        if (np < 0) failed = 1;
        if (np > 0) {
            qsort(people, np, sizeof people[0], by_area);
            for (int i = 0; i < np; i++) {
                im_vrect r = people[i];
                r.kind = IM_VK_UNSURE; /* fail-closed default */
                if (one_side && v->gender.ok && i < v->prm.max_people) {
                    /* reuse: the best-overlapping person covered last call, while young enough, and only when
                       their p_clear still means "cover" at today's male_clear (clear verdicts are never reused) */
                    int best = -1, age = 0;
                    float bi = REUSE_IOU;
                    for (int j = 0; v->prm.reuse_frames > 0 && j < v->st->n_seen; j++) {
                        float o = iou(&r, &v->st->seen[j].r);
                        if (!used[j] && o >= bi && v->st->seen[j].age < v->prm.reuse_frames &&
                            v->st->seen[j].r.p_clear < v->prm.male_clear) { bi = o; best = j; }
                    }
                    float pm;
                    if (best >= 0) { used[best] = 1; pm = v->st->seen[best].r.p_clear; age = v->st->seen[best].age + 1; }
                    else pm = classify(v, rgba, w, h, stride, &r);
                    if (pm >= 0 && pm < v->prm.male_clear && v->prm.reuse_frames > 0 && n_seen < MAX_DETS) {
                        seen[n_seen].r = r;
                        seen[n_seen].r.p_clear = pm;
                        seen[n_seen++].age = age;
                    }
                    if (pm < 0) failed = 1;
                    else {
                        r.p_clear = pm;
                        r.kind = pm >= v->prm.male_clear ? IM_VK_CLEAR : pm <= 1 - v->prm.male_clear ? IM_VK_WOMAN
                                                                                                      : IM_VK_UNSURE;
                    }
                }
                if (n >= max) continue;
                if (shapes) {
                    shapes[n].rows = 0;
                    /* an outline failing is not a model failure: that person gets the whole rectangle */
                    if (v->seg.ok && v->prm.seg && r.kind != IM_VK_CLEAR && i < v->prm.max_people &&
                        nseg < v->prm.seg_max_people && (r.y1 - r.y0) * h >= v->prm.seg_min_px) {
                        segment(v, rgba, w, h, stride, &r, &shapes[n]);
                        nseg++;
                    }
                }
                out[n++] = r;
            }
        }
    }
    memcpy(v->st->seen, seen, (size_t)n_seen * sizeof seen[0]); /* a failed or empty call forgets everyone */
    v->st->n_seen = failed ? 0 : n_seen;
    if ((v->policy & IM_VISION_NSFW) && v->nsfw.ok && run_nsfw) {
        int r = nsfw_pass(v, rgba, w, h, stride);
        if (r < 0) failed = 1;
        else if (r && n < max) {
            if (shapes) shapes[n].rows = 0;
            out[n++] = (im_vrect){0, 0, 1, 1, IM_VK_FULL, v->last_nsfw, -1};
        }
    }
    return failed ? -1 : n;
}
