package org.waaiya.app

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.text.SpannableStringBuilder
import android.text.Spanned
import android.text.style.ForegroundColorSpan
import android.util.TypedValue
import android.view.Gravity
import android.view.View
import android.widget.CheckBox
import android.widget.FrameLayout
import android.widget.LinearLayout
import android.widget.TextView
import androidx.annotation.OptIn
import androidx.media3.common.C
import androidx.media3.common.MediaItem
import androidx.media3.common.audio.AudioProcessor
import androidx.media3.common.audio.AudioProcessor.AudioFormat
import androidx.media3.common.audio.BaseAudioProcessor
import androidx.media3.common.audio.SonicAudioProcessor
import androidx.media3.common.util.UnstableApi
import androidx.media3.exoplayer.DefaultRenderersFactory
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.exoplayer.audio.AudioCapabilities
import androidx.media3.exoplayer.audio.AudioSink
import androidx.media3.exoplayer.audio.DefaultAudioSink
import androidx.media3.exoplayer.audio.SilenceSkippingAudioProcessor
import androidx.media3.datasource.DefaultHttpDataSource
import androidx.media3.exoplayer.source.MediaSource
import androidx.media3.exoplayer.source.MergingMediaSource
import androidx.media3.exoplayer.source.ProgressiveMediaSource
import androidx.media3.ui.PlayerView
import java.nio.ByteBuffer
import java.nio.ByteOrder

/**
 * "Share to" / "Open with" player. The filter runs inside the player's audio pipeline and its delay is
 * removed exactly (priming samples dropped, tail flushed), so audio and video stay in perfect sync on
 * any output (speaker, wired, Bluetooth).
 */
@OptIn(UnstableApi::class)
open class PlayerActivity : Activity() {
    override fun attachBaseContext(base: android.content.Context) { super.attachBaseContext(Lang.wrap(base)) }

    private var player: ExoPlayer? = null

    /** Arabic captions of what plays (docs/CAPTIONS.md), off until the user ticks them; only in a build with the model. */
    private val tap = CaptionsTap()
    private var feed: Captions.Feed? = null
    private val main = Handler(Looper.getMainLooper())
    private var capBox: LinearLayout? = null
    private var capStatus: TextView? = null
    private var capText: TextView? = null
    private var capToggle: CheckBox? = null
    private var capLines: List<String> = emptyList()
    private var capPartial = ""
    private var capProblem: Int? = null
    private var capReady = false
    private var capSlow = false

    companion object {
        /** Streams from [Links.resolve], as JSON (see [Links.streamsJson]): plays a web link instead of a file.
         *  Read only by [LinkPlayerActivity] (not exported), never from another app's intent. */
        const val EXTRA_STREAMS = "streams"
        const val EXTRA_TITLE = "title"
        /** Where to start (ms): "Listen here" after a music check starts at the first part with music. */
        const val EXTRA_START_MS = "start_ms"
        /** The captions page's settings file; "player" = captions over played files are on. */
        private const val CAPTIONS_PREFS = "captions"
        private const val CAPTIONS_PREF_ON = "player"
        /** Space under the captions (dp): above the time bar when the controls show, near the edge otherwise. */
        private const val CAPTIONS_HIGH_DP = 96
        private const val CAPTIONS_LOW_DP = 24
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // This activity is exported (share / open with): another app could otherwise hand it any URLs with any
        // request headers to fetch in Waaiya's name. A stream list is taken only through the non-exported entry.
        val streams = if (this is LinkPlayerActivity) intent?.getStringExtra(EXTRA_STREAMS) else null
        val uri: Uri? = when (intent?.action) {
            Intent.ACTION_SEND -> if (Build.VERSION.SDK_INT >= 33) intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)
                                  else @Suppress("DEPRECATION") intent.getParcelableExtra(Intent.EXTRA_STREAM)
            else -> intent?.data
        }?.takeIf { it.scheme == "content" || it.scheme == "file" }  // a file, never a web address (explicit intents
                                                                       // skip the manifest's filters)
        if (streams == null && uri == null) { finish(); return }

        val renderers = object : DefaultRenderersFactory(this) {
            override fun buildAudioSink(context: Context, enableFloatOutput: Boolean, enableAudioTrackPlaybackParams: Boolean): AudioSink {
                val to48k = SonicAudioProcessor().apply { setOutputSampleRateHz(Engine.SAMPLE_RATE) }
                val chain = DefaultAudioSink.DefaultAudioProcessorChain(
                    arrayOf(to48k, VoiceFilterProcessor(context), tap), SilenceSkippingAudioProcessor(), SonicAudioProcessor())
                // No Context: with one, the sink reads the output's capabilities and plays AC-3 / E-AC-3 / DTS
                // tracks encoded ("passthrough") to a TV or soundbar that takes them, around the processor chain,
                // so the sound would be unfiltered. Without one it uses the given capabilities: PCM only, so every
                // track is decoded and filtered (a phone with no decoder for it fails to play, which is safe).
                @Suppress("DEPRECATION")
                return DefaultAudioSink.Builder().setAudioCapabilities(AudioCapabilities.DEFAULT_AUDIO_CAPABILITIES)
                    .setAudioProcessorChain(chain).build()
            }
        }
        // audio focus: another app's music pauses while a video plays here (it would be heard unfiltered over it)
        val p = ExoPlayer.Builder(this, renderers)
            .setAudioAttributes(androidx.media3.common.AudioAttributes.Builder().setUsage(C.USAGE_MEDIA)
                .setContentType(C.AUDIO_CONTENT_TYPE_MOVIE).build(), true)
            .build()
        player = p
        val view = PlayerView(this).apply { this.player = p }
        setContentView(if (ModelStore.hasAsset(this, ModelStore.CAPTIONS)) withCaptions(view) else view)
        // A link that cannot be played (expired, blocked, unsupported audio): say so instead of a black screen.
        p.addListener(object : androidx.media3.common.Player.Listener {
            override fun onPlayerError(error: androidx.media3.common.PlaybackException) {
                // Leaving the player releases it; a release that runs past its timeout is reported here as an
                // error. Nothing is playing any more, so say nothing (the toast would claim a failed video).
                if (closing || isFinishing || isDestroyed) {
                    android.util.Log.w("IslamicMute", "player error while closing, ignored", error); return
                }
                android.util.Log.w("IslamicMute", "playback failed", error)
                android.widget.Toast.makeText(this@PlayerActivity, R.string.link_play_failed, android.widget.Toast.LENGTH_LONG).show()
                finish()
            }
        })
        // the activity is exported (share / open with): a malformed or empty request closes it instead of crashing
        val ok = runCatching {
            if (streams != null) p.setMediaSource(webSource(Links.streamsFromJson(streams)))
            else p.setMediaItem(MediaItem.fromUri(uri!!))
        }.isSuccess
        if (!ok) {
            android.widget.Toast.makeText(this, R.string.link_play_failed, android.widget.Toast.LENGTH_LONG).show()
            finish()
            return
        }
        intent?.getLongExtra(EXTRA_START_MS, 0L)?.takeIf { it > 0 }?.let { p.seekTo(it) }
        p.prepare()
        p.play()
    }

    /** Leaving the player (home, another app, screen off) pauses it: there is no background playback control. */
    override fun onStop() { player?.pause(); stopCaptions(); super.onStop() }

    override fun onStart() {
        super.onStart()
        if (capToggle?.isChecked == true) startCaptions()
    }

    /** Set before the player is released: errors after this are about closing, not about the video. */
    private var closing = false

    override fun onDestroy() { closing = true; stopCaptions(); player?.release(); player = null; super.onDestroy() }

    /** The video with the captions over its lower part and their switch in the top corner, shown with the controls. */
    private fun withCaptions(view: PlayerView): View {
        val d = resources.displayMetrics.density
        fun px(v: Int) = (v * d).toInt()
        val prefs = getSharedPreferences(CAPTIONS_PREFS, MODE_PRIVATE)
        val root = FrameLayout(this)
        root.addView(view, FrameLayout.LayoutParams(-1, -1))
        val layer = FrameLayout(this)  // kept clear of the system bars and the cut-out
        layer.setOnApplyWindowInsetsListener { v, insets ->
            val b = if (Build.VERSION.SDK_INT >= 30)
                insets.getInsets(android.view.WindowInsets.Type.systemBars() or android.view.WindowInsets.Type.displayCutout())
            else @Suppress("DEPRECATION") android.graphics.Insets.of(insets.systemWindowInsetLeft,
                insets.systemWindowInsetTop, insets.systemWindowInsetRight, insets.systemWindowInsetBottom)
            v.setPadding(b.left, b.top, b.right, b.bottom)
            insets
        }
        root.addView(layer, FrameLayout.LayoutParams(-1, -1))

        val box = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(0xB3000000.toInt())
            setPadding(px(12), px(6), px(12), px(6))
            visibility = View.GONE
            // the captions never take a tap meant for the video (show the controls, double-tap to seek)
            isClickable = false; isFocusable = false
        }
        capStatus = TextView(this).apply {
            textSize = 13f
            setTextColor(0xCCFFFFFF.toInt())
            gravity = Gravity.CENTER
            textDirection = View.TEXT_DIRECTION_LOCALE
        }
        capText = TextView(this).apply {
            // the captions are Arabic whatever the app's language
            textDirection = View.TEXT_DIRECTION_RTL
            layoutDirection = View.LAYOUT_DIRECTION_RTL
            gravity = Gravity.CENTER
            setTextColor(0xFFFFFFFF.toInt())
            setTypeface(typeface, android.graphics.Typeface.BOLD)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, CaptionsText.PLAYER_SP.toFloat())
            setLineSpacing(0f, 1.15f)
        }
        box.addView(capStatus, LinearLayout.LayoutParams(-1, -2))
        box.addView(capText, LinearLayout.LayoutParams(-1, -2))
        val boxParams = FrameLayout.LayoutParams(-1, -2, Gravity.BOTTOM).apply {
            setMargins(px(16), 0, px(16), px(CAPTIONS_LOW_DP))
        }
        layer.addView(box, boxParams)
        capBox = box

        val themed = android.view.ContextThemeWrapper(this, android.R.style.Theme_DeviceDefault)
        val toggle = CheckBox(themed).apply {
            setText(R.string.player_captions)
            setTextColor(0xFFFFFFFF.toInt())
            buttonTintList = android.content.res.ColorStateList.valueOf(0xFFFFFFFF.toInt())
            setBackgroundColor(0x80000000.toInt())
            setPadding(px(4), px(2), px(12), px(2))
            isChecked = prefs.getBoolean(CAPTIONS_PREF_ON, false)
            setOnCheckedChangeListener { _, on ->
                prefs.edit().putBoolean(CAPTIONS_PREF_ON, on).apply()
                if (on) startCaptions() else stopCaptions()
            }
        }
        layer.addView(toggle, FrameLayout.LayoutParams(-2, -2, Gravity.TOP or Gravity.END).apply {
            setMargins(px(8), px(8), px(8), px(8))
        })
        capToggle = toggle
        // the switch comes and goes with the player's controls; the captions move up out of their way
        view.setControllerVisibilityListener(PlayerView.ControllerVisibilityListener { vis ->
            toggle.visibility = vis
            boxParams.bottomMargin = px(if (vis == View.VISIBLE) CAPTIONS_HIGH_DP else CAPTIONS_LOW_DP)
            box.layoutParams = boxParams
        })
        return root
    }

    private fun startCaptions() {
        if (feed != null || capToggle == null) return
        val app = applicationContext
        capProblem = null; capReady = false; capSlow = false; capPartial = ""
        // the model is copied out of the APK and loaded on the feed's thread: playback does not wait for it
        val f = Captions.Feed({ ModelStore.captionsPath(app) }, { u -> main.post { onCaptions(u) } },
            { pr -> main.post { onCaptionsProblem(pr) } })
        feed = f
        f.start()
        tap.feed = f
        renderCaptions()
    }

    private fun stopCaptions() {
        val f = feed ?: return
        tap.feed = null
        feed = null
        capPartial = ""
        Thread({ f.close() }, "im-captions-stop").start()
        renderCaptions()
    }

    private fun onCaptions(u: Captions.Listener.Update) {
        if (isFinishing || isDestroyed || feed == null) return
        capReady = true
        capLines = CaptionsText.append(capLines, u.finals)
        capPartial = u.partial
        capSlow = u.slow
        renderCaptions()
    }

    private fun onCaptionsProblem(p: Captions.Listener.Problem) {
        if (isFinishing || isDestroyed) return
        capProblem = if (p == Captions.Listener.Problem.NO_MODEL) R.string.captions_card_missing else R.string.captions_failed
        stopCaptions()
        renderCaptions()
    }

    private fun renderCaptions() {
        val box = capBox ?: return
        val on = feed != null
        val status = when {
            capProblem != null -> getString(capProblem!!)
            on && !capReady -> getString(R.string.player_captions_preparing)
            on && capSlow -> getString(R.string.captions_slow)
            else -> ""
        }
        val shown = if (on) CaptionsText.overlay(capLines, capPartial) else emptyList()
        val sb = SpannableStringBuilder()
        for (l in shown) { if (sb.isNotEmpty()) sb.append("\n"); sb.append(l) }
        if (on && capPartial.isNotBlank()) {
            if (sb.isNotEmpty()) sb.append("\n")
            val at = sb.length
            sb.append(capPartial)
            sb.setSpan(ForegroundColorSpan(0x99FFFFFF.toInt()), at, sb.length, Spanned.SPAN_EXCLUSIVE_EXCLUSIVE)
        }
        capText?.text = sb
        capText?.visibility = if (sb.isEmpty()) View.GONE else View.VISIBLE
        capStatus?.text = status
        capStatus?.visibility = if (status.isEmpty()) View.GONE else View.VISIBLE
        box.visibility = if (sb.isEmpty() && status.isEmpty()) View.GONE else View.VISIBLE
    }

    /** Separate video + audio streams are merged; each request carries the headers the site expects. */
    private fun webSource(st: Links.Streams): MediaSource {
        fun source(s: Links.Stream): MediaSource {
            val http = DefaultHttpDataSource.Factory().setAllowCrossProtocolRedirects(true)
                .setDefaultRequestProperties(s.headers - "User-Agent")
                .setUserAgent(s.headers["User-Agent"] ?: "Mozilla/5.0")
            return ProgressiveMediaSource.Factory(http).createMediaSource(MediaItem.fromUri(s.url))
        }
        val parts = listOfNotNull(st.progressive, st.video, st.audio).map(::source)
        return if (parts.size == 1) parts[0] else MergingMediaSource(*parts.toTypedArray())
    }
}

/** The player for a resolved web link, started only by [LinkActivity] (not exported: see the manifest). */
class LinkPlayerActivity : PlayerActivity()

/** Media3 audio processor running the engine with exact delay compensation. Fail-closed on unsupported formats. */
@OptIn(UnstableApi::class)
class VoiceFilterProcessor(
    private val context: Context,
    private val strict: Boolean = false,
    /** Extra frames to drop at the start: the AAC encoder's priming when saving a file (see [AacDelay]). */
    private val extraDropFrames: Int = 0,
) : BaseAudioProcessor() {
    private var engine: Engine? = null
    private var channels = 0
    private var dropFrames = 0
    /** The delayed tail is pushed out once per stream. Transformer calls queueEndOfStream() again until isEnded();
     *  pushing zeros on every call made the audio endless and the export never finished. */
    private var tailQueued = false
    private var inF = FloatArray(0)
    private var outF = FloatArray(0)

    override fun onConfigure(inputAudioFormat: AudioFormat): AudioFormat {
        if (inputAudioFormat.encoding != C.ENCODING_PCM_16BIT || inputAudioFormat.sampleRate != Engine.SAMPLE_RATE ||
            inputAudioFormat.channelCount !in 1..2) {
            // Refuse instead of passing audio through unfiltered.
            throw AudioProcessor.UnhandledAudioFormatException(inputAudioFormat)
        }
        channels = inputAudioFormat.channelCount
        return inputAudioFormat
    }

    override fun onFlush() {
        engine?.close()
        engine = Engine.open(context, channels)
        // Saved files must never be silent or unfiltered by accident: refuse instead (the export then fails).
        if (strict && engine!!.failed) throw IllegalStateException("voice model failed to load")
        dropFrames = engine!!.latency + extraDropFrames
        tailQueued = false
    }

    override fun queueInput(inputBuffer: ByteBuffer) {
        val e = engine ?: return
        val shorts = inputBuffer.order(ByteOrder.nativeOrder()).asShortBuffer()
        val n = shorts.remaining()
        if (inF.size < n) { inF = FloatArray(n); outF = FloatArray(n) }
        for (i in 0 until n) inF[i] = shorts.get(i) / 32768f
        inputBuffer.position(inputBuffer.limit())
        e.process(inF, outF, n / channels)
        emit(n)
    }

    override fun onQueueEndOfStream() {
        if (tailQueued) return
        tailQueued = true
        val e = engine ?: return
        val n = e.latency * channels  // push zeros through so the last part of the audio comes out
        if (inF.size < n) { inF = FloatArray(n); outF = FloatArray(n) }
        java.util.Arrays.fill(inF, 0, n, 0f)
        e.process(inF, outF, n / channels)
        emit(n)
    }

    private fun emit(n: Int) {
        var start = 0
        if (dropFrames > 0) {  // the first `latency` frames are the engine's priming delay
            val d = minOf(dropFrames * channels, n)
            start = d; dropFrames -= d / channels
        }
        val count = n - start
        if (count <= 0) return
        val out = replaceOutputBuffer(count * 2).order(ByteOrder.nativeOrder())
        for (i in start until n) out.putShort((outF[i].coerceIn(-1f, 1f) * 32767f).toInt().toShort())
        out.flip()
    }

    override fun onReset() { engine?.close(); engine = null }
}

/**
 * Hands a copy of the player's sound (after the filter, so what the user hears) to the captions [feed], mono at
 * 48 kHz, and passes the sound on unchanged. With no feed it only passes the sound on. A seek resets the captions;
 * the end of the file finishes the last line.
 */
@OptIn(UnstableApi::class)
class CaptionsTap : BaseAudioProcessor() {
    @Volatile var feed: Captions.Feed? = null
    private var channels = 0
    private var rate = 0
    private var mono = FloatArray(0)

    override fun onConfigure(inputAudioFormat: AudioFormat): AudioFormat {
        if (inputAudioFormat.encoding != C.ENCODING_PCM_16BIT) throw AudioProcessor.UnhandledAudioFormatException(inputAudioFormat)
        channels = inputAudioFormat.channelCount
        rate = inputAudioFormat.sampleRate
        return inputAudioFormat
    }

    override fun queueInput(inputBuffer: ByteBuffer) {
        val bytes = inputBuffer.remaining()
        if (bytes == 0) return
        val f = feed
        if (f != null && rate == Engine.SAMPLE_RATE && channels > 0) {
            val s = inputBuffer.duplicate().order(ByteOrder.nativeOrder()).asShortBuffer()
            val frames = s.remaining() / channels
            if (mono.size < frames) mono = FloatArray(frames)
            val scale = 1f / (32768f * channels)
            for (i in 0 until frames) {
                var acc = 0
                for (c in 0 until channels) acc += s.get(i * channels + c)
                mono[i] = acc * scale
            }
            f.feed(mono, frames)
        }
        val out = replaceOutputBuffer(bytes)
        out.put(inputBuffer)
        out.flip()
    }

    override fun onQueueEndOfStream() { feed?.finish() }

    override fun onFlush() { feed?.reset() }
}
