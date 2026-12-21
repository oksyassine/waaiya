package org.waaiya.app

import android.content.Context
import android.graphics.Bitmap
import android.graphics.PixelFormat
import android.graphics.Rect
import android.hardware.display.DisplayManager
import android.hardware.display.VirtualDisplay
import android.media.ImageReader
import android.media.projection.MediaProjection
import android.os.Handler
import android.os.HandlerThread
import android.os.Looper
import android.os.Process
import android.os.SystemClock
import android.util.Log
import android.view.Display
import java.nio.ByteBuffer

/**
 * System-wide screen blur: captures the screen (same MediaProjection as the audio filter, small size), finds women /
 * people not confidently men / immodest frames ([Vision]) and covers them ([BlurOverlay]).
 *
 * Fail-closed knobs are the user's: when the models are missing or failing, or a frame waits too long, the screen is
 * either fully covered or shown with a warning badge (Settings.blurFailCover).
 * The overlay is drawn after the frame was captured (~1 frame + model time), so new content can show uncovered for
 * that long: covers are widened and moved ahead by the measured motion to limit it.
 *
 * Covers not in the capture (the usual case): the models run on their own thread while every new frame goes through
 * the tracker alone (a few ms), so covers follow a scroll at the capture's pace instead of the models'; a detection
 * is then moved by the scroll since its frame, and what scrolled in meanwhile stays covered until one has seen it
 * (Vision.apply). Covers in the capture: one thread does both, frame by frame, as the tracker needs.
 */
class ScreenBlur(private val context: Context, private val projection: MediaProjection, private val settings: Settings) {
    enum class State {
        STARTING, ON, ON_COVERS_VISIBLE, NO_OVERLAY, MODELS_MISSING, FAILING,
        /** Android refused the screen capture for the blur (its virtual display could not be created). */
        NO_CAPTURE,
    }

    companion object {
        private const val TAG = "IslamicMute"
        private const val LONG_SIDE = 640           // capture size: long side in pixels
        private const val NSFW_EVERY_MS = 300.0     // the nudity model is slower: a few times a second
        private const val STALL_MS = 1500L          // a frame waiting longer than this = "cannot keep up": warning bar
        // ... and the whole screen is covered only after this long (slow phones take ~1 s a frame, and one longer
        // frame (garbage collection, the system busy) used to cover the whole screen for a moment)
        private const val STALL_COVER_MS = 5000L
        private const val SELF_TEST_MS = 1000L
        private const val THUMB_W = 24              // blurred picture: the frame shrunk to 24 cells wide
        private const val MIN_INTERVAL_MS = 50L     // at most ~20 analysed frames a second (battery)
        // Portrait screens: the person detector also runs on 3 tiles (small people). When a frame takes longer than
        // this on average with all of them, they take turns, one per frame (the tracker holds people in between).
        private const val SLOW_FRAME_MS = 60.0
        // Still slower than this on average once tiles take turns: person outlines are dropped for the session
        // (whole rectangles; the segmenter costs ~250 ms a frame on a Helio G85-class phone, eval/results/blur_speed.md)
        private const val SLOW_OUTLINE_MS = 150.0
        private const val SPEED_FRAMES = 10         // frames measured after a speed step before the next one
        private const val TILES = 3                 // im_vision_params.tiles: passes for all tiles to have run once
        @Volatile var state: State? = null
            private set
        /** One line for the diagnostics report: the model time per frame. Null until a frame was analysed. */
        @Volatile var stats: String? = null
            private set
        /** One line for the diagnostics report: who draws the covers and what the self-test found. */
        @Volatile var coverInfo: String? = null
            private set
        /** Debug builds only (FilterService's debug receiver): covers drawn instead of the detections (x0, y0, x1, y1,
         *  kind per cover), to test the windows and touches without the models; and a forced capture failure. */
        @Volatile var debugCovers: FloatArray? = null
        @Volatile var debugFailCapture = false
        private val listeners = java.util.concurrent.CopyOnWriteArraySet<() -> Unit>()
        private val mainH = Handler(Looper.getMainLooper())
        fun addListener(l: () -> Unit) { listeners += l }
        fun removeListener(l: () -> Unit) { listeners -= l }
        private fun publish(s: State?) { if (state != s) { state = s; mainH.post { listeners.forEach { it() } } } }
    }

    private val main = Handler(Looper.getMainLooper())
    private val thread = HandlerThread("im-blur", Process.THREAD_PRIORITY_DEFAULT).apply { start() }
    private val worker = Handler(thread.looper)
    // Vision's models part (detect, model settings, close) runs here; the worker owns everything else
    private val modelsThread = HandlerThread("im-blur-models", Process.THREAD_PRIORITY_DEFAULT).apply { start() }
    private val models = Handler(modelsThread.looper)
    private val overlay = BlurOverlay(context)
    private var display: VirtualDisplay? = null
    private var reader: ImageReader? = null
    private var vision: Vision? = null
    private var capW = 0
    private var capH = 0
    @Volatile private var stopped = false
    /** start() could not create the capture: nothing is analysed; the watchdog only reports it. */
    private var captureFailed = false
    /** Main thread: the overlay host the self-test last ran for (a new host needs a new test). */
    private var testedHost: BlurOverlay.Host? = null

    // worker-thread state
    private val frame = Vision.Frame(FloatArray(Vision.MAX_RECTS * 5), 0, false)
    private var lastNsfw = -1e9
    private var nsfwLeft = 0 // parts of the kept frame the nudity model has not seen yet (NudityTurns)
    private var failStreak = 0
    private var frameMs = 0.0          // moving average of the model time per frame
    private var tilesTakeTurns = false
    private var outlinesOff = false
    private var framesSinceStep = 0    // frames timed since the last speed step (the average restarts there)
    private var maleClear = 0f         // main thread: the strictness last sent to the worker
    private var thumbW = THUMB_W
    private var thumbH = THUMB_W * 2
    private var thumbPx = IntArray(thumbW * thumbH)
    private var testUntil = 0L
    private var testDone = false
    private var coversVisible = false
    @Volatile private var busySince = 0L
    @Volatile private var lastOk = SystemClock.uptimeMillis()
    @Volatile private var modelsBad = false
    private var lastStart = 0L
    private var pending = false
    // the last frame, kept for the passes a still screen would never get (worker thread)
    private var gen = 0
    private var stillBuf: ByteBuffer? = null
    private var stillStride = 0
    private var stillT = 0.0
    private var stillAt = 0L
    private var tilePasses = 0
    private var stillPasses = 0
    // models on their own thread (covers not in the capture; worker-thread state)
    private var detecting = false
    private var detBuf: ByteBuffer? = null      // the frame the models are looking at
    private var lastBuf: ByteBuffer? = null     // the newest frame the tracker saw, for the next detection
    private var lastStride = 0
    private var lastT = 0.0
    private var lastAt = 0L
    private var lastScroll = 0f
    private var lastGen = -1
    private var lastBm: Bitmap? = null
    private var trackerGen = 0                  // the tracker was made again (self-test): older detections are dropped
    /** Policy in force (main thread writes): 0 = blur off, the virtual display is parked (no surface, no cost). */
    @Volatile private var policy = -1

    private val dm = context.getSystemService(DisplayManager::class.java)
    private val displayListener = object : DisplayManager.DisplayListener {
        override fun onDisplayChanged(id: Int) { if (id == Display.DEFAULT_DISPLAY) worker.post { resizeIfNeeded() } }
        override fun onDisplayAdded(id: Int) {}
        override fun onDisplayRemoved(id: Int) {}
    }

    /**
     * Runs whenever filtering starts, even with the blur off: Android 14+ stops the whole projection (audio too) when
     * its virtual display is created more than a few minutes after consent, so the display is created now, parked
     * without a surface while the blur is off. The settings are then followed live (watchdog -> [apply]).
     */
    fun start() {
        try {
            if (BuildConfig.DEBUG && debugFailCapture) throw SecurityException("debug: capture refused")
            size(overlay.screen())
            val r = ImageReader.newInstance(capW, capH, PixelFormat.RGBA_8888, 3)
            reader = r
            r.setOnImageAvailableListener({ schedule() }, worker)
            display = projection.createVirtualDisplay("waaiya-blur", capW, capH, context.resources.displayMetrics.densityDpi,
                DisplayManager.VIRTUAL_DISPLAY_FLAG_AUTO_MIRROR, null, null, worker)
            dm.registerDisplayListener(displayListener, worker)
        } catch (e: Exception) {
            // e.g. a SecurityException when the projection was already stopped or Android refuses a second display.
            // Without this the thread and reader leaked and the screen said "starting" for the whole session.
            Log.e(TAG, "blur: cannot create the capture", e)
            captureFailed = true
            runCatching { reader?.close() }; reader = null
            thread.quitSafely()
        }
        main.post(watchdog)
        // Fix mistakes (FixMistakes): covers left off for a chosen app on screen, hand covers; both are applied in
        // BlurOverlay.show(), this only redraws when they change
        val redraw: () -> Unit = { main.post { if (!stopped && policy > 0) overlay.refresh() } }
        coversChanged = redraw
        FixMistakes.onCoversChanged = redraw
        FixMistakes.sessionStarted(context)
    }

    private var coversChanged: (() -> Unit)? = null

    /** Applies the blur settings (main thread): off parks everything, on/changed (re)loads the models. */
    private fun apply(p: Int) {
        if (p == policy) return
        val was = policy
        policy = p
        if (p == 0) {
            FixMistakes.clearHandCovers(context)  // hand covers last while the blur runs, not across restarts
            overlay.detach()
            testedHost = null
            worker.post {
                gen++
                runCatching { display?.surface = null }
                closeVision()
                modelsBad = false; failStreak = 0
            }
            publish(null)
            return
        }
        val turningOn = was <= 0
        if (turningOn) {
            publish(State.STARTING)
            if (overlay.attach()) overlay.show(FloatArray(0), 0, null, 0, true) // self-test square
            testedHost = overlay.host // null while the shell layer connects: the watchdog tests it once it draws
        }
        worker.post {
            if (policy != p) return@post // changed again meanwhile
            if (turningOn) { testDone = false; coversVisible = false; testUntil = SystemClock.uptimeMillis() + SELF_TEST_MS }
            closeVision()
            vision = Vision.open(context, p, coversVisible).also {
                modelsBad = it.status != 0
                if (modelsBad) Log.e(TAG, "blur models: ${it.error}")
                if (tilesTakeTurns) it.setTilesPerFrame(1)
                if (outlinesOff) it.setOutlines(false)
                it.setMaleClear(settings.blurMaleClear)
            }
            failStreak = 0
            if (turningOn) runCatching { display?.surface = reader?.surface }
        }
    }

    fun stop() {
        stopped = true
        if (FixMistakes.onCoversChanged === coversChanged) FixMistakes.onCoversChanged = null
        FixMistakes.sessionEnded(context)
        stats = null
        coverInfo = null
        main.removeCallbacks(watchdog)
        runCatching { dm.unregisterDisplayListener(displayListener) }
        worker.post {
            runCatching { display?.release() }
            runCatching { reader?.close() }
            closeVision()
            modelsThread.quitSafely() // after the close just posted to it
        }
        thread.quitSafely()
        main.post { overlay.detach() }
        publish(null)
    }

    /** Worker: the models may still be running a detection on the old one, so it is closed after it, on their
     *  thread; a detection that finishes for it is then dropped (vision is no longer it). */
    private fun closeVision() {
        val v = vision ?: return
        vision = null
        models.post { v.close() }
    }

    private fun size(scr: Rect) {
        val (cw, ch) = captureSize(scr.width(), scr.height())
        capW = cw; capH = ch
        thumbW = if (capW <= capH) THUMB_W else THUMB_W * capW / capH
        thumbH = maxOf(1, thumbW * capH / capW)
        thumbPx = IntArray(thumbW * thumbH)
    }

    /** The virtual display keeps the screen's shape (rotation, a foldable unfolding without rotating, a resolution
     *  change), otherwise the capture is letterboxed and the covers land in the wrong place. Worker thread. */
    private fun resizeIfNeeded() {
        if (stopped || captureFailed) return
        val scr = overlay.screen()
        val (w, h) = captureSize(scr.width(), scr.height())
        if (w == capW && h == capH) return
        Log.i(TAG, "blur: screen ${scr.width()}x${scr.height()}, capture ${capW}x$capH -> ${w}x$h")
        gen++ // the kept frame has the old shape
        size(scr)
        val r = ImageReader.newInstance(capW, capH, PixelFormat.RGBA_8888, 3)
        r.setOnImageAvailableListener({ schedule() }, worker)
        display?.resize(capW, capH, context.resources.displayMetrics.densityDpi)
        if (policy > 0) display?.surface = r.surface
        reader?.close()
        reader = r
    }

    /** Capture size for a screen: long side [LONG_SIDE], same shape, even sizes. */
    private fun captureSize(sw: Int, sh: Int): Pair<Int, Int> {
        val w = sw.coerceAtLeast(1); val h = sh.coerceAtLeast(1)
        val s = LONG_SIDE.toFloat() / maxOf(w, h)
        return ((w * s).toInt() / 2 * 2).coerceAtLeast(2) to ((h * s).toInt() / 2 * 2).coerceAtLeast(2)
    }

    /** A new frame: analyse it now, or (frame-rate cap) the newest frame as soon as the interval is over. Never
     *  dropped outright: the last frame before the screen goes still must be analysed. */
    private fun schedule() {
        if (pending || stopped) return
        val wait = lastStart + MIN_INTERVAL_MS - SystemClock.uptimeMillis()
        if (wait <= 0) reader?.let { onImage(it) }
        else { pending = true; worker.postDelayed({ pending = false; reader?.let { onImage(it) } }, wait) }
    }

    private fun onImage(r: ImageReader) {
        if (stopped) return
        lastStart = SystemClock.uptimeMillis()
        val img = runCatching { r.acquireLatestImage() }.getOrNull() ?: return
        try {
            val v = vision ?: return
            if (img.width != capW || img.height != capH) return // a frame from before a resize
            val plane = img.planes[0]
            gen++ // a newer frame: passes still planned on the previous one are dropped
            busySince = SystemClock.uptimeMillis()
            process(v, plane.buffer, plane.rowStride, img.timestamp / 1e6, false)
        } finally {
            busySince = 0
            img.close()
        }
    }

    /**
     * Analyses one frame. [still] = it is the kept copy of the last frame (the screen sent nothing newer).
     *
     * Android sends a frame only when the screen changes, and one pass does not do everything: the nudity model
     * runs a few times a second and on a slow phone looks at one part of the screen per pass, the detector tiles
     * may take turns, and the self-test only looks for its square.
     * So when a pass skipped something, the frame is kept and passed again shortly after, unless a newer frame
     * came: the last frame before the screen goes still is always analysed in full.
     */
    private fun process(v: Vision, buf: ByteBuffer, stride: Int, t: Double, still: Boolean) {
        val now = SystemClock.uptimeMillis()
        if (!testDone) {
            // Self-test: is our overlay in the capture? Look for the magenta square at the top-left corner.
            if (overlay.host == null) { testDone = true } else {
                val px = (BlurOverlay.TEST_SQUARE_DP * context.resources.displayMetrics.density * capW /
                    overlay.screen().width()).toInt().coerceAtLeast(2)
                val p = px / 2
                val off = (capH / 2 + p) * stride + p * 4
                val rr = buf.get(off).toInt() and 255; val gg = buf.get(off + 1).toInt() and 255
                val bb = buf.get(off + 2).toInt() and 255
                if (rr > 200 && gg < 60 && bb > 200) { coversVisible = true; testDone = true }
                else if (now >= testUntil) testDone = true
                if (testDone) {
                    v.setCoversVisible(coversVisible)
                    trackerGen++
                    Log.i(TAG, "blur: covers ${if (coversVisible) "VISIBLE" else "not visible"} in the capture " +
                        "(host ${overlay.host}, skip flag applied ${overlay.skipApplied})")
                } else {
                    main.post { overlay.show(frame.rects, 0, null, 0, true) }
                    again(buf, stride, t, still, (testUntil - now).coerceAtLeast(0) + 20)
                    return
                }
            }
        }

        // covers not in the capture: the models run on their thread; and in any case not while they are busy there
        if (detecting || !coversVisible) { track(v, buf, stride, t, still); return }

        val runNsfw = t - lastNsfw >= NSFW_EVERY_MS
        if (runNsfw) lastNsfw = t
        val t0 = SystemClock.elapsedRealtimeNanos()
        v.frame(buf, capW, capH, stride, t, true, runNsfw, frame, thumbPx, thumbW, thumbH)
        val ms = (SystemClock.elapsedRealtimeNanos() - t0) / 1e6
        frameMs = if (frameMs == 0.0) ms else frameMs * 0.9 + ms * 0.1
        framesSinceStep++
        // Speed steps, each for the rest of this session; the average restarts after a step so the next one is
        // judged on frames with the cheaper setting only
        if (!tilesTakeTurns && frameMs > SLOW_FRAME_MS) {
            tilesTakeTurns = true
            v.setTilesPerFrame(1)
            Log.i(TAG, "blur: frames take ${frameMs.toInt()} ms, detector tiles now take turns")
            frameMs = 0.0; framesSinceStep = 0
        } else if (tilesTakeTurns && !outlinesOff && framesSinceStep >= SPEED_FRAMES && frameMs > SLOW_OUTLINE_MS) {
            outlinesOff = true
            v.setOutlines(false)
            Log.i(TAG, "blur: frames still take ${frameMs.toInt()} ms, person outlines off (rectangles)")
            frameMs = 0.0; framesSinceStep = 0
        }
        if (still) stillPasses++
        stats = ("Frames: %.0f ms each on average (last %.0f ms), tiles take turns %s, outlines %s, capture %dx%d, " +
            "still-screen passes %d").format(java.util.Locale.ROOT, frameMs, ms, if (tilesTakeTurns) "yes" else "no",
            if (outlinesOff) "off (slow)" else "on", capW, capH, stillPasses)
        failStreak = if (frame.failed) failStreak + 1 else 0
        if (!frame.failed) lastOk = SystemClock.uptimeMillis()
        val bm = Bitmap.createBitmap(thumbPx, thumbW, thumbH, Bitmap.Config.ARGB_8888)
        val dbg = if (BuildConfig.DEBUG) debugCovers else null
        val rects = dbg ?: frame.rects.copyOf(frame.count * 5)
        val n = dbg?.let { it.size / 5 } ?: frame.count
        main.post { if (!stopped) overlay.show(rects, n, bm, failMode(), false) }

        // what this pass skipped: the nudity model (it ran too recently, or has parts left), the other detector tiles
        nsfwLeft = NudityTurns.left(nsfwLeft, still, runNsfw, v.nsfwViews, v.nsfwDone)
        val needNsfw = nsfwLeft != 0 && policy and Vision.POLICY_NSFW != 0
        tilePasses = if (!tilesTakeTurns) 0 else if (still) tilePasses - 1 else TILES - 1
        if (needNsfw) again(buf, stride, t, still, (NSFW_EVERY_MS - (t - lastNsfw)).toLong().coerceAtLeast(MIN_INTERVAL_MS))
        else if (tilePasses > 0) again(buf, stride, t, still, MIN_INTERVAL_MS)
    }

    /** Keeps the frame and passes it through [process] again after [delayMs], unless a newer frame arrives first. */
    private fun again(buf: ByteBuffer, stride: Int, t: Double, still: Boolean, delayMs: Long) {
        if (!still) {
            val copy = stillBuf?.takeIf { it.capacity() == buf.capacity() }
                ?: ByteBuffer.allocateDirect(buf.capacity()).also { stillBuf = it }
            copy.clear(); buf.rewind(); copy.put(buf); copy.rewind()
            stillStride = stride; stillT = t; stillAt = SystemClock.uptimeMillis()
        }
        val g = gen
        worker.postDelayed({
            val v = vision
            val b = stillBuf
            if (!stopped && g == gen && v != null && b != null && policy > 0) {
                busySince = SystemClock.uptimeMillis()
                // the kept frame's time moves on with the clock: covers and tracks age as on a live frame
                try { process(v, b, stillStride, stillT + (SystemClock.uptimeMillis() - stillAt), true) }
                finally { busySince = 0 }
            }
        }, delayMs)
    }

    /** A frame through the tracker alone (the screen moved: covers follow it now), kept for the next detection, and
     *  one started when the models are free. */
    private fun track(v: Vision, buf: ByteBuffer, stride: Int, t: Double, still: Boolean) {
        v.frame(buf, capW, capH, stride, t, false, false, frame, thumbPx, thumbW, thumbH)
        val bm = Bitmap.createBitmap(thumbPx, thumbW, thumbH, Bitmap.Config.ARGB_8888)
        lastBm = bm
        show(bm)
        if (!still) {
            val copy = lastBuf?.takeIf { it.capacity() == buf.capacity() }
                ?: ByteBuffer.allocateDirect(buf.capacity()).also { lastBuf = it }
            copy.clear(); buf.rewind(); copy.put(buf); copy.rewind()
            lastStride = stride; lastT = t; lastAt = SystemClock.uptimeMillis(); lastScroll = v.scroll(); lastGen = gen
        }
        if (!detecting && !coversVisible) startDetect(v, false)
    }

    /** The models on the newest kept frame, on their thread; [finishDetect] back on the worker. */
    private fun startDetect(v: Vision, stillPass: Boolean) {
        val src = lastBuf ?: return
        val dst = detBuf?.takeIf { it.capacity() == src.capacity() }
            ?: ByteBuffer.allocateDirect(src.capacity()).also { detBuf = it }
        dst.clear(); src.rewind(); dst.put(src); dst.rewind(); src.rewind()
        val w = capW; val h = capH; val stride = lastStride; val scrollAt = lastScroll; val g = lastGen
        val tg = trackerGen
        val runNsfw = lastT - lastNsfw >= NSFW_EVERY_MS
        if (runNsfw) lastNsfw = lastT
        detecting = true
        busySince = SystemClock.uptimeMillis()
        models.post {
            val t0 = SystemClock.elapsedRealtimeNanos()
            val ok = v.detect(dst, w, h, stride, runNsfw)
            val ms = (SystemClock.elapsedRealtimeNanos() - t0) / 1e6
            worker.post { finishDetect(v, ok, ms, scrollAt, g, tg, runNsfw, stillPass) }
        }
    }

    private fun finishDetect(v: Vision, ok: Boolean, ms: Double, scrollAt: Float, g: Int, tg: Int, ranNsfw: Boolean,
                             stillPass: Boolean) {
        detecting = false
        busySince = 0
        if (stopped || v !== vision || policy <= 0) return
        if (tg == trackerGen) {
            // now, on the tracker's clock (the frames' timestamps)
            v.apply(lastT + (SystemClock.uptimeMillis() - lastAt), scrollAt, frame)
            timed(v, ms, stillPass)
            failStreak = if (!ok || frame.failed) failStreak + 1 else 0
            if (ok && !frame.failed) lastOk = SystemClock.uptimeMillis()
            show(lastBm)
        }
        nsfwLeft = NudityTurns.left(nsfwLeft, stillPass, ranNsfw, v.nsfwViews, v.nsfwDone)
        if (coversVisible) return // the self-test changed the mode: frames go through process() again
        if (lastGen != g) { startDetect(v, false); return } // the screen moved on meanwhile: the newest frame
        // the screen stayed still: what this pass skipped (the nudity model ran too recently or has parts of the
        // screen left, the other tiles)
        val needNsfw = nsfwLeft != 0 && policy and Vision.POLICY_NSFW != 0
        tilePasses = if (!tilesTakeTurns) 0 else if (stillPass) tilePasses - 1 else TILES - 1
        val delay = if (needNsfw) (NSFW_EVERY_MS - (lastT - lastNsfw)).toLong().coerceAtLeast(MIN_INTERVAL_MS)
            else if (tilePasses > 0) MIN_INTERVAL_MS else return
        worker.postDelayed({
            if (!stopped && !detecting && v === vision && lastGen == g && !coversVisible) {
                stillPasses++
                startDetect(v, true)
            }
        }, delay)
    }

    /** Model time per frame and the speed steps (see process()); model settings go to the models' thread. */
    private fun timed(v: Vision, ms: Double, still: Boolean) {
        frameMs = if (frameMs == 0.0) ms else frameMs * 0.9 + ms * 0.1
        framesSinceStep++
        if (!tilesTakeTurns && frameMs > SLOW_FRAME_MS) {
            tilesTakeTurns = true
            models.post { v.setTilesPerFrame(1) }
            Log.i(TAG, "blur: frames take ${frameMs.toInt()} ms, detector tiles now take turns")
            frameMs = 0.0; framesSinceStep = 0
        } else if (tilesTakeTurns && !outlinesOff && framesSinceStep >= SPEED_FRAMES && frameMs > SLOW_OUTLINE_MS) {
            outlinesOff = true
            models.post { v.setOutlines(false) }
            Log.i(TAG, "blur: frames still take ${frameMs.toInt()} ms, person outlines off (rectangles)")
            frameMs = 0.0; framesSinceStep = 0
        }
        stats = ("Frames: %.0f ms each on average (last %.0f ms), tiles take turns %s, outlines %s, capture %dx%d, " +
            "still-screen passes %d, models on their own thread %s").format(java.util.Locale.ROOT, frameMs, ms,
            if (tilesTakeTurns) "yes" else "no", if (outlinesOff) "off (slow)" else "on", capW, capH, stillPasses,
            if (coversVisible) "no" else "yes")
    }

    /** The current covers to the overlay (main thread). */
    private fun show(bm: Bitmap?) {
        val dbg = if (BuildConfig.DEBUG) debugCovers else null
        val rects = dbg ?: frame.rects.copyOf(frame.count * 5)
        val n = dbg?.let { it.size / 5 } ?: frame.count
        main.post { if (!stopped) overlay.show(rects, n, bm, failMode(), false) }
    }

    /** start() failed: with the blur on, say so and show the warning badge (a whole-screen cover could never lift,
     *  since nothing is analysed); with it off, nothing. */
    private fun reportNoCapture() {
        if (!settings.blurOn) { overlay.detach(); publish(null); return }
        if (overlay.host == null && !overlay.connecting) overlay.attach()
        overlay.setFailMode(2)
        overlay.heartbeat()
        publish(State.NO_CAPTURE)
    }

    /** 0 fine, 1 cover the screen, 2 warning badge (Settings.blurFailCover decides between 1 and 2). */
    private fun failMode(): Int {
        val now = SystemClock.uptimeMillis()
        val busy = busySince
        // A model missing from this build never comes back: a whole-screen cover would hide the app's own switch
        // for good, so that case gets the badge (and the status line says which model is missing).
        if (modelsBad) return 2
        val stalled = busy != 0L && now - busy > STALL_MS
        val failing = failStreak >= 3 || stalled
        if (!failing) return 0
        // a full-screen cover only where touches pass through it (accessibility overlay): otherwise the phone is stuck
        val canCover = settings.blurFailCover &&
            (overlay.host == BlurOverlay.Host.ACCESSIBILITY || overlay.host == BlurOverlay.Host.SHELL)
        // failing models cover at once; a slow frame only once it is really stuck
        val stuck = failStreak >= 3 || now - busy > STALL_COVER_MS
        return if (canCover && stuck) 1 else 2
    }

    private val watchdog = object : Runnable {
        override fun run() {
            if (stopped) return
            if (captureFailed) { reportNoCapture(); main.postDelayed(this, 500); return }
            apply(if (settings.blurOn) Vision.policy(settings) else 0) // settings apply live
            overlay.strength = settings.blurStrength
            val mc = settings.blurMaleClear
            if (mc != maleClear) { maleClear = mc; worker.post { vision?.let { v -> models.post { v.setMaleClear(mc) } } } }
            if (policy <= 0) { main.postDelayed(this, 500); return }
            if (overlay.host == null && !overlay.connecting && overlay.attach())
                Log.i(TAG, "blur overlay attached late (${overlay.host ?: "shell layer connecting"})")
            val fm = failMode()
            overlay.setFailMode(fm)
            overlay.heartbeat()           // may replace a host that stopped drawing
            // A new host (attached late, the shell layer confirmed, or a fallback from it to a window, or from a
            // switched-off accessibility service): whether its covers show in the capture is not known, so the
            // self-test runs again. Without this a window that replaced the shell layer on Android 10/11-like
            // behaviour kept "covers not visible", and the tracker uncovered whatever its own covers hid.
            val h = overlay.host
            if (h != testedHost) {
                testedHost = h
                if (h != null) {
                    Log.i(TAG, "blur: covers now drawn by $h, testing the capture again")
                    overlay.show(FloatArray(0), 0, null, 0, true)
                    worker.post { testDone = false; coversVisible = false; testUntil = SystemClock.uptimeMillis() + SELF_TEST_MS }
                }
            }
            // shell layer: "drawing" only means its calls did not fail (the layer is left out of the capture, so
            // the app cannot see it on screen)
            coverInfo = "Covers drawn by: ${overlay.hostName ?: if (overlay.connecting) "shell layer (connecting)" else "nothing"}" +
                ", skip-screenshot flag ${if (overlay.skipApplied) "on" else "off"}, covers in the capture " +
                (if (!testDone) "being tested" else if (coversVisible) "yes" else "no")
            worker.post { resizeIfNeeded() } // a shape change that sent no display event (e.g. some foldables)
            publish(when {
                overlay.connecting -> State.STARTING
                overlay.host == null -> State.NO_OVERLAY
                modelsBad -> State.MODELS_MISSING
                fm != 0 -> State.FAILING
                !testDone -> State.STARTING
                coversVisible -> State.ON_COVERS_VISIBLE
                else -> State.ON
            })
            main.postDelayed(this, 500)
        }
    }
}
