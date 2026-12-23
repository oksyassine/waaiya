package org.waaiya.app

import android.content.Context
import java.nio.ByteBuffer

/**
 * Screen blur models and tracker (engine/src/im_vision.c + im_cover.c) through JNI. Two parts, each used by one
 * thread at a time: the models ([detect] and the model settings [setTilesPerFrame], [setOutlines], [setMaleClear])
 * and the tracker ([frame], [apply], [scroll], [setCoversVisible]). [frame] with models = true uses both. ScreenBlur
 * runs the models on its models thread and the tracker on its worker, and closes this on the models thread. The
 * models part is also locked, so a setting changed from another thread waits for a detection instead of racing it.
 */
class Vision private constructor(private var handle: Long) : AutoCloseable {
    private val modelLock = Any()

    companion object {
        init {
            System.loadLibrary("onnxruntime")
            System.loadLibrary("imengine")
        }

        @JvmStatic private external fun nativeCreate(person: String?, gender: String?, nsfw: String?, seg: String?,
                                                     threads: Int, policy: Int, coversVisible: Boolean): Long
        @JvmStatic private external fun nativeDestroy(h: Long)
        @JvmStatic private external fun nativeStatus(h: Long): Int
        @JvmStatic private external fun nativeError(h: Long): String
        @JvmStatic private external fun nativeSetCoversVisible(h: Long, visible: Boolean)
        @JvmStatic private external fun nativeSetTilesPerFrame(h: Long, n: Int)
        @JvmStatic private external fun nativeNsfwRan(h: Long): Int
        @JvmStatic private external fun nativeSetOutlines(h: Long, on: Boolean)
        @JvmStatic private external fun nativeSetMaleClear(h: Long, t: Float)
        @JvmStatic private external fun nativeFrame(h: Long, buf: ByteBuffer, w: Int, hh: Int, stride: Int, tMs: Double,
                                                    models: Boolean, nsfw: Boolean, out: FloatArray, thumb: IntArray?,
                                                    tw: Int, th: Int): Int
        @JvmStatic private external fun nativeDetect(h: Long, buf: ByteBuffer, w: Int, hh: Int, stride: Int, nsfw: Boolean): Int
        @JvmStatic private external fun nativeApply(h: Long, tMs: Double, scrollAt: Float, out: FloatArray): Int
        @JvmStatic private external fun nativeScroll(h: Long): Float

        // engine/include/im_vision.h
        const val POLICY_WOMEN = 1
        const val POLICY_NSFW = 2
        const val POLICY_MEN = 4
        const val KIND_WOMAN = 1
        const val KIND_UNSURE = 2
        const val KIND_NSFW = 3
        const val KIND_FULL = 4
        /** Flag in a rect's kind: one strip of an outlined person, or a bridge between people (square corners). */
        const val KIND_PART = 16
        /** Rects per frame (vision_jni.c MAX_RECTS): an outlined person is drawn as up to 16 strips. */
        const val MAX_RECTS = 256

        fun policy(s: Settings): Int = (if (!s.blurWomen) 0 else if (s.blurTarget == "men") POLICY_MEN else POLICY_WOMEN) or
            (if (s.blurNudity) POLICY_NSFW else 0)

        fun open(context: Context, policy: Int, coversVisible: Boolean): Vision = Vision(nativeCreate(
            ModelStore.blurModel(context, ModelStore.BLUR_PERSON),
            ModelStore.blurModel(context, ModelStore.BLUR_GENDER),
            ModelStore.blurModel(context, ModelStore.BLUR_NSFW),
            ModelStore.blurModel(context, ModelStore.BLUR_SEG), // optional: without it, whole rectangles
            2, policy, coversVisible))
    }

    /** Policy bits the bundled models cannot serve (0 = all fine). */
    val status: Int get() = if (handle == 0L) -1 else nativeStatus(handle)
    val error: String get() = if (handle == 0L) "no memory" else nativeError(handle)

    fun setCoversVisible(v: Boolean) { if (handle != 0L) nativeSetCoversVisible(handle, v) }

    /** A person is left uncovered only when the model's p(man), or p(woman) when men are covered, is at least [t] (Settings.blurMaleClear). */
    fun setMaleClear(t: Float) = synchronized(modelLock) { if (handle != 0L) nativeSetMaleClear(handle, t) }

    /** Portrait frames: person-detector tiles per frame (0 = all every frame, 1 = one, taking turns). */
    fun setTilesPerFrame(n: Int) = synchronized(modelLock) { if (handle != 0L) nativeSetTilesPerFrame(handle, n) }

    /** The last pass with the nudity model: parts of the screen it has, and how many it looked at. */
    @Volatile var nsfwViews = 0; private set
    @Volatile var nsfwDone = 0; private set

    private fun readNsfw(ran: Boolean) {
        if (!ran || handle == 0L) return
        val r = nativeNsfwRan(handle)
        nsfwViews = r shr 8
        nsfwDone = r and 255
    }

    /** Person outlines (when the segmenter is bundled); false = whole rectangles, skipping the segmenter. */
    fun setOutlines(on: Boolean) = synchronized(modelLock) { if (handle != 0L) nativeSetOutlines(handle, on) }

    /** Result of one frame: rects as x0,y0,x1,y1 (0..1), kind (maybe | [KIND_PART]); [failed] = the models failed
     *  (covers were held). */
    class Frame(val rects: FloatArray, var count: Int, var failed: Boolean)

    fun frame(buf: ByteBuffer, w: Int, h: Int, stride: Int, tMs: Double, models: Boolean, nsfw: Boolean,
              out: Frame, thumb: IntArray?, tw: Int, th: Int) {
        val r = if (models) synchronized(modelLock) {
                frameNative(buf, w, h, stride, tMs, true, nsfw, out, thumb, tw, th).also { readNsfw(nsfw) }
            }
            else frameNative(buf, w, h, stride, tMs, false, false, out, thumb, tw, th)
        out.failed = r < 0
        out.count = if (r < 0) -r - 1 else r
    }

    /** Models only, on a frame already passed to [frame] (with models = false); the result is kept for [apply].
     *  False when the models failed. */
    fun detect(buf: ByteBuffer, w: Int, h: Int, stride: Int, nsfw: Boolean): Boolean =
        synchronized(modelLock) {
            (handle != 0L && nativeDetect(handle, buf, w, h, stride, nsfw) >= 0).also { readNsfw(nsfw) }
        }

    private fun frameNative(buf: ByteBuffer, w: Int, h: Int, stride: Int, tMs: Double, models: Boolean, nsfw: Boolean,
                            out: Frame, thumb: IntArray?, tw: Int, th: Int): Int =
        if (handle == 0L) -1 else nativeFrame(handle, buf, w, h, stride, tMs, models, nsfw, out.rects, thumb, tw, th)

    /** The last [detect] result into the tracker at [tMs]: [scrollAt] = [scroll] when its frame was passed to
     *  [frame]; it is moved by the scroll since, and what scrolled in since stays covered until a detection sees it. */
    fun apply(tMs: Double, scrollAt: Float, out: Frame) {
        val r = if (handle == 0L) -1 else nativeApply(handle, tMs, scrollAt, out.rects)
        out.failed = r < 0
        out.count = if (r < 0) -r - 1 else r
    }

    /** How far the screen's content has scrolled in total (frame heights), covers not in the capture. */
    fun scroll(): Float = if (handle == 0L) 0f else nativeScroll(handle)

    override fun close() = synchronized(modelLock) {
        if (handle != 0L) { nativeDestroy(handle); handle = 0L }
    }
}

/** Which parts of a still screen the nudity model still has to look at (no native code here: unit-tested). */
object NudityTurns {
    /**
     * The nudity model looks at a screen in parts (im_vision.h, nsfw_tiles) and a slow phone at one per pass, so
     * the last frame before the screen goes still is passed again until every part was seen. Parts left after a
     * pass, from [left] before it: [still] = over the same kept frame, [ran] = the pass had the nudity model,
     * which looked at [done] of [views] parts. -1 = all of them (how many is not known yet).
     */
    fun left(left: Int, still: Boolean, ran: Boolean, views: Int, done: Int): Int {
        if (!ran) return if (still) left else -1
        return ((if (still && left >= 0) left else views) - done).coerceAtLeast(0)
    }
}
