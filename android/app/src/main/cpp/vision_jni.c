/* JNI bridge: org.waaiya.app.Vision <-> screen blur (engine/src/im_vision.c, im_cover.c). */
#include <android/log.h>
#include <jni.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

#include "im_vision.h"

#define TAG "IslamicMute"
#define MAX_DETS 64
#define MAX_RECTS 256 /* covers per frame: outlined people are drawn as several strips (Vision.kt sizes its buffer the same) */

typedef struct {
    im_vision *v;
    im_cover *c;
    /* nativeDetect's result, read by nativeApply (another thread, after it: ScreenBlur passes it on) */
    im_vrect dets[MAX_DETS];
    im_vshape shapes[MAX_DETS];
    int ndet;
} blur;

static const char *str(JNIEnv *env, jstring s) { return s ? (*env)->GetStringUTFChars(env, s, NULL) : NULL; }
static void unstr(JNIEnv *env, jstring s, const char *c) { if (s) (*env)->ReleaseStringUTFChars(env, s, c); }

JNIEXPORT jlong JNICALL Java_org_waaiya_app_Vision_nativeCreate(JNIEnv *env, jclass cls, jstring person,
                                                                       jstring gender, jstring nsfw, jstring seg,
                                                                       jint threads, jint policy, jboolean coversVisible) {
    (void)cls;
    blur *b = calloc(1, sizeof *b);
    if (!b) return 0;
    const char *p = str(env, person), *g = str(env, gender), *n = str(env, nsfw), *sg = str(env, seg);
    im_vision_config cfg = {p, g, n, threads, (unsigned)policy, sg};
    char err[512] = {0};
    b->v = im_vision_create(&cfg, err, sizeof err);
    if (b->v) { /* frames of one screen: a covered person keeps their verdict for 3 frames (only ever covers) */
        im_vision_params prm;
        im_vision_get_params(b->v, &prm);
        prm.reuse_frames = 3;
        prm.nsfw_budget_ms = 100; /* nudity model: a slow phone looks at one part of the screen per pass, in turns */
        im_vision_set_params(b->v, &prm);
    }
    b->c = im_cover_create(coversVisible ? 1 : 0);
    unstr(env, person, p);
    unstr(env, gender, g);
    unstr(env, nsfw, n);
    unstr(env, seg, sg);
    if (err[0]) __android_log_print(ANDROID_LOG_ERROR, TAG, "blur models: %s", err);
    return (jlong)(intptr_t)b;
}

JNIEXPORT void JNICALL Java_org_waaiya_app_Vision_nativeDestroy(JNIEnv *env, jclass cls, jlong h) {
    (void)env; (void)cls;
    blur *b = (blur *)(intptr_t)h;
    if (!b) return;
    im_vision_destroy(b->v);
    im_cover_destroy(b->c);
    free(b);
}

/* Bits of the policy the models cannot serve (0 = fine). */
JNIEXPORT jint JNICALL Java_org_waaiya_app_Vision_nativeStatus(JNIEnv *env, jclass cls, jlong h) {
    (void)env; (void)cls;
    blur *b = (blur *)(intptr_t)h;
    return b && b->v && b->c ? (jint)im_vision_status(b->v) : -1;
}

JNIEXPORT jstring JNICALL Java_org_waaiya_app_Vision_nativeError(JNIEnv *env, jclass cls, jlong h) {
    (void)cls;
    blur *b = (blur *)(intptr_t)h;
    return (*env)->NewStringUTF(env, b && b->v ? im_vision_error(b->v) : "out of memory");
}

JNIEXPORT void JNICALL Java_org_waaiya_app_Vision_nativeSetCoversVisible(JNIEnv *env, jclass cls, jlong h,
                                                                                jboolean visible) {
    (void)env; (void)cls;
    blur *b = (blur *)(intptr_t)h;
    if (!b) return;
    im_cover_params p;
    im_cover_get_params(b->c, &p);
    im_cover_destroy(b->c);
    b->c = im_cover_create(visible ? 1 : 0);
    if (b->c) im_cover_set_params(b->c, &p);
}

/* Person-detector tiles run per frame on elongated frames: 0 = all every frame, n = n per frame taking turns. */
JNIEXPORT void JNICALL Java_org_waaiya_app_Vision_nativeSetTilesPerFrame(JNIEnv *env, jclass cls, jlong h,
                                                                               jint n) {
    (void)env; (void)cls;
    blur *b = (blur *)(intptr_t)h;
    if (!b || !b->v) return;
    im_vision_params p;
    im_vision_get_params(b->v, &p);
    p.tiles_per_frame = n < 0 ? 0 : n;
    im_vision_set_params(b->v, &p);
}

/* The last pass with the nudity model: parts of the screen it has << 8 | parts it looked at (im_vision_nsfw_ran). */
JNIEXPORT jint JNICALL Java_org_waaiya_app_Vision_nativeNsfwRan(JNIEnv *env, jclass cls, jlong h) {
    (void)env; (void)cls;
    blur *b = (blur *)(intptr_t)h;
    int views = 0, ran = b && b->v ? im_vision_nsfw_ran(b->v, &views) : 0;
    return views << 8 | ran;
}

/* Person outlines (segmenter): 0 = rectangles only, skipping the segmenter (slow phones). */
JNIEXPORT void JNICALL Java_org_waaiya_app_Vision_nativeSetOutlines(JNIEnv *env, jclass cls, jlong h, jboolean on) {
    (void)env; (void)cls;
    blur *b = (blur *)(intptr_t)h;
    if (!b || !b->v) return;
    im_vision_params p;
    im_vision_get_params(b->v, &p);
    p.seg = on ? 1 : 0;
    im_vision_set_params(b->v, &p);
}

/* Classifier threshold: a person is left uncovered only when p(man or boy) >= this (the user's strictness). */
JNIEXPORT void JNICALL Java_org_waaiya_app_Vision_nativeSetMaleClear(JNIEnv *env, jclass cls, jlong h,
                                                                           jfloat t) {
    (void)env; (void)cls;
    blur *b = (blur *)(intptr_t)h;
    if (!b || !b->v || !(t > 0.5f && t <= 1.0f)) return; /* never below 0.5: that would clear people judged women */
    im_vision_params p;
    im_vision_get_params(b->v, &p);
    p.male_clear = t;
    im_vision_set_params(b->v, &p);
}

static int write_rects(JNIEnv *env, jfloatArray out, const im_vrect *rects, int m) {
    jint cap = (*env)->GetArrayLength(env, out) / 5;
    float tmp[MAX_RECTS * 5];
    if (m > cap) m = cap;
    if (m > MAX_RECTS) m = MAX_RECTS;
    for (int i = 0; i < m; i++) {
        tmp[i * 5] = rects[i].x0; tmp[i * 5 + 1] = rects[i].y0;
        tmp[i * 5 + 2] = rects[i].x1; tmp[i * 5 + 3] = rects[i].y1;
        tmp[i * 5 + 4] = (float)rects[i].kind;
    }
    if (m > 0) (*env)->SetFloatArrayRegion(env, out, 0, m * 5, tmp);
    return m;
}

static int cap_of(JNIEnv *env, jfloatArray out) {
    jint cap = (*env)->GetArrayLength(env, out) / 5;
    return cap < MAX_RECTS ? (cap > 0 ? cap : 1) : MAX_RECTS;
}

/* Models only (the models thread, while the tracker goes on with newer frames): the result is kept for nativeApply.
 * Returns the detection count, or -1 when the models failed. */
JNIEXPORT jint JNICALL Java_org_waaiya_app_Vision_nativeDetect(JNIEnv *env, jclass cls, jlong h, jobject buf, jint w,
                                                                      jint hh, jint stride, jboolean nsfw) {
    (void)cls;
    blur *b = (blur *)(intptr_t)h;
    const uint8_t *px = buf ? (const uint8_t *)(*env)->GetDirectBufferAddress(env, buf) : NULL;
    if (!b || !b->v || !px) return -1;
    b->ndet = im_vision_detect_shapes(b->v, px, w, hh, stride, nsfw ? 1 : 0, b->dets, b->shapes, MAX_DETS);
    return b->ndet;
}

/* nativeDetect's result into the tracker, scrollAt = nativeScroll() when its frame went through nativeFrame (the
 * detections are moved by the scroll since; im_cover_update_late). Same return as nativeFrame. */
JNIEXPORT jint JNICALL Java_org_waaiya_app_Vision_nativeApply(JNIEnv *env, jclass cls, jlong h, jdouble tMs,
                                                                     jfloat scrollAt, jfloatArray out) {
    (void)cls;
    blur *b = (blur *)(intptr_t)h;
    if (!b || !b->c) return -1;
    im_vrect rects[MAX_RECTS];
    int failed = b->ndet < 0, m;
    if (failed) m = im_cover_update_shapes(b->c, tMs, NULL, 0, 0, 0, NULL, NULL, -1, rects, cap_of(env, out));
    else m = im_cover_update_late(b->c, tMs, b->dets, b->shapes, b->ndet, scrollAt, rects, cap_of(env, out));
    m = write_rects(env, out, rects, m);
    return failed ? -(m + 1) : m;
}

/* How far the content has scrolled in total (im_cover_scroll). */
JNIEXPORT jfloat JNICALL Java_org_waaiya_app_Vision_nativeScroll(JNIEnv *env, jclass cls, jlong h) {
    (void)env; (void)cls;
    blur *b = (blur *)(intptr_t)h;
    return b && b->c ? im_cover_scroll(b->c) : 0;
}

/* One captured frame (direct ByteBuffer, RGBA8888). models = run the person models, nsfw = also the nudity model.
 * out: float[max * 5] = x0, y0, x1, y1 (0..1), kind (| IM_VK_PART for a strip of an outlined person or a bridge). thumb: optional int[tw * th] ARGB, the frame shrunk by area
 * averaging (the overlay draws it enlarged as the blurred picture). Returns the rect count m, or -(m + 1) when the
 * models failed on this frame (the tracker still ran and the rects are still valid: held covers). */
JNIEXPORT jint JNICALL Java_org_waaiya_app_Vision_nativeFrame(JNIEnv *env, jclass cls, jlong h, jobject buf,
                                                                     jint w, jint hh, jint stride, jdouble tMs,
                                                                     jboolean models, jboolean nsfw, jfloatArray out,
                                                                     jintArray thumb, jint tw, jint th) {
    (void)cls;
    blur *b = (blur *)(intptr_t)h;
    const uint8_t *px = buf ? (const uint8_t *)(*env)->GetDirectBufferAddress(env, buf) : NULL;
    if (!b || !b->v || !b->c || !px) return -1; /* = failed, no rects */
    im_vrect dets[MAX_DETS], rects[MAX_RECTS]; /* ~21 KB on the stack in all */
    im_vshape shapes[MAX_DETS];
    int n = -1, failed = 0;
    if (models) {
        n = im_vision_detect_shapes(b->v, px, w, hh, stride, nsfw ? 1 : 0, dets, shapes, MAX_DETS);
        if (n < 0) failed = 1;
    }
    /* the tracker writes no more than the caller can take (it falls back to whole rectangles, never cuts an outline) */
    int m = im_cover_update_shapes(b->c, tMs, px, w, hh, stride, dets, shapes, n, rects, cap_of(env, out));
    m = write_rects(env, out, rects, m);
    if (thumb && tw > 0 && th > 0 && (*env)->GetArrayLength(env, thumb) >= tw * th) {
        jint *t = malloc(sizeof(jint) * (size_t)tw * th);
        if (t) {
            for (int y = 0; y < th; y++) {
                int y0 = y * hh / th, y1 = (y + 1) * hh / th;
                if (y1 <= y0) y1 = y0 + 1;
                for (int x = 0; x < tw; x++) {
                    int x0 = x * w / tw, x1 = (x + 1) * w / tw;
                    if (x1 <= x0) x1 = x0 + 1;
                    unsigned r = 0, g = 0, bl = 0, cnt = 0;
                    /* every second pixel is plenty for a blur */
                    for (int yy = y0; yy < y1 && yy < hh; yy += 2)
                        for (int xx = x0; xx < x1 && xx < w; xx += 2) {
                            const uint8_t *q = px + (size_t)yy * stride + (size_t)xx * 4;
                            r += q[0]; g += q[1]; bl += q[2]; cnt++;
                        }
                    if (!cnt) cnt = 1;
                    t[y * tw + x] = (jint)(0xFF000000u | ((r / cnt) << 16) | ((g / cnt) << 8) | (bl / cnt));
                }
            }
            (*env)->SetIntArrayRegion(env, thumb, 0, tw * th, t);
            free(t);
        }
    }
    return failed ? -(m + 1) : m;
}
