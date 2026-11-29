package org.waaiya.app

import android.content.Context
import android.content.pm.PackageManager
import android.os.Build
import android.util.Log

/**
 * Android 15+ hides the text of notifications (only the app name shows) while any app captures the whole screen.
 * Filtering needs such a capture (Android hands over other apps' sound only through a screen-capture token), so
 * with Waaiya on, every notification looks empty.
 *
 * The Developer options switch "Disable screen share protections" is the global setting [KEY]. Waaiya writes it
 * (WRITE_SECURE_SETTINGS, granted by the one-time setup) only when the user asked for it with the Quick Settings
 * tile, and only while filtering: it is turned off before the capture starts and restored a few seconds after
 * filtering ends, so screen shares made while Waaiya is off stay protected. A value the user set by hand is never changed.
 */
object ScreenShareProtection {
    private const val TAG = "IslamicMute"
    const val KEY = "disable_screen_share_protections_for_apps_and_notifications"
    private const val PREFS = "screen_share"
    /** Waaiya changed [KEY] to 1 and must put it back. Kept on disk: a crash must not leave it changed for good. */
    private const val CHANGED = "changed_by_waaiya"

    val supported: Boolean get() = Build.VERSION.SDK_INT >= 35

    /** The permission, or Waaiya's helper on a phone that refused it ([HelperDumps]). */
    fun canWrite(ctx: Context) =
        ctx.checkSelfPermission(android.Manifest.permission.WRITE_SECURE_SETTINGS) == PackageManager.PERMISSION_GRANTED ||
            HelperDumps.helperReady

    /** The tile can work on this phone: the permission, or the helper mode (the helper may need starting again). */
    fun setUp(ctx: Context) =
        ctx.checkSelfPermission(android.Manifest.permission.WRITE_SECURE_SETTINGS) == PackageManager.PERMISSION_GRANTED ||
            HelperDumps.helperMode(ctx)

    /** The helper tried to write the switch and this phone refused: the tile says so instead of pretending. */
    @Volatile var refusedByPhone = false
        private set

    /** True when Android's protection is off now (by Waaiya or by hand): notification text shows during captures. */
    fun protectionOff(ctx: Context) =
        android.provider.Settings.Global.getInt(ctx.contentResolver, KEY, 0) != 0

    /**
     * Android asks before each capture on this phone (no PROJECT_MEDIA: Xiaomi and the OPPO family refuse it to the
     * setup). Android 15 QPR1+ then stops the capture at every screen lock (STOP_REASON_KEYGUARD, checked on the
     * Android 16 emulator, blur on or off), and Waaiya holds the other apps silent until the user resumes. With this
     * protection off the lock does not stop it. So on such a phone Waaiya lifts the protection while filtering
     * whatever the notification-text choice, when it can.
     */
    fun lockApplies(ctx: Context) = supported && !ctx.hasProjectMediaAppOp() && setUp(ctx)

    /** Lifted for the lock only after the user said yes ([Settings.keepAtLock]): it also unprotects other shares. */
    fun neededForLock(ctx: Context) = lockApplies(ctx) && Settings(ctx).keepAtLock == 1

    /** The question has not been answered yet: Start asks it first (the tile opens Waaiya for it). */
    fun lockAsk(ctx: Context) = lockApplies(ctx) && Settings(ctx).keepAtLock == -1

    /** Lift the protection at the next capture start: the user's notification-text choice, or [neededForLock]. */
    fun wanted(ctx: Context) = Settings(ctx).showNotificationText || neededForLock(ctx)

    /** The user turned the tile on but the permission is missing: the main screen shows the setup card again. */
    fun needsSetup(ctx: Context) = supported && Settings(ctx).showNotificationText && !setUp(ctx)

    private fun prefs(ctx: Context) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    /**
     * Whether notification text shows during the running capture: Android (SystemUI) reads the switch only when a
     * capture starts, so a change made while filtering applies at the next start. Null when not capturing.
     */
    @Volatile var shownInCapture: Boolean? = null
        private set

    /**
     * SystemUI does not read the switch when a capture starts: it keeps a copy, refreshed on a background thread
     * after each change and then on its main thread (SensitiveNotificationProtectionControllerImpl in AOSP), and
     * decides with that copy at the start, for the whole capture. A capture started a few ms after the write can
     * still be protected: seen on a Samsung S24 Ultra (Android 17) when started from the tile, while SystemUI was
     * closing the panel. So the capture waits until the write is [SETTLE_MS] old, the switch is written as early as
     * possible ([liftEarly]), and between captures it is put back only after [RESTORE_DELAY_MS].
     */
    const val SETTLE_MS = 1000L
    const val RESTORE_DELAY_MS = 10_000L
    private val main = android.os.Handler(android.os.Looper.getMainLooper())
    /** When Waaiya last turned the protection off (elapsedRealtime), 0 = never in this process. */
    @Volatile private var liftedAtMs = 0L
    /** Diagnostics: how the running capture started with the switch. Null when not capturing. */
    @Volatile var startNote: String? = null
        private set
    private var pendingRestore: Runnable? = null

    /** Turns the protection off when Waaiya will lift it at the capture start; true when it was written now. */
    @android.annotation.SuppressLint("ApplySharedPref")
    private fun lift(ctx: Context): Boolean {
        if (!(supported && wanted(ctx) && canWrite(ctx) && !protectionOff(ctx) && put(ctx, 1))) return false
        prefs(ctx).edit().putBoolean(CHANGED, true).commit()
        liftedAtMs = android.os.SystemClock.elapsedRealtime()
        return true
    }

    /** Main thread. Before Android's screen-capture question (the tile, the app's Start): the time it takes counts
     *  towards [SETTLE_MS]. When no capture follows (Cancel), the switch is put back after [RESTORE_DELAY_MS]. */
    fun liftEarly(ctx: Context) {
        cancelRestore()
        if (lift(ctx)) scheduleRestore(ctx)
    }

    /** Called by FilterService just before the capture starts (main thread). Returns how long the capture must wait
     *  so that SystemUI has seen the switch (0: start now). */
    fun apply(ctx: Context): Long {
        cancelRestore()
        lift(ctx)
        shownInCapture = if (supported) protectionOff(ctx) else null
        val age = android.os.SystemClock.elapsedRealtime() - liftedAtMs
        val wait = if (supported && shownInCapture == true && liftedAtMs > 0 && age < SETTLE_MS) SETTLE_MS - age else 0L
        startNote = when {
            !supported -> null
            shownInCapture != true -> "protection on at the start (text hidden)"
            !prefs(ctx).getBoolean(CHANGED, false) -> "protection off by hand, text should show"
            liftedAtMs == 0L -> "protection off since an earlier run, text should show"
            else -> "protection off %.1f s before the start (waited %d ms), text should show"
                .format(java.util.Locale.ROOT, (age + wait) / 1000.0, wait)
        }
        return wait
    }

    /** Called when the capture ends (FilterService): put back after a pause, as a new capture often follows. */
    fun captureEnded(ctx: Context) {
        shownInCapture = null
        startNote = null
        scheduleRestore(ctx)
    }

    private fun cancelRestore() { pendingRestore?.let { main.removeCallbacks(it) }; pendingRestore = null }

    private fun scheduleRestore(ctx: Context) {
        cancelRestore()
        val app = ctx.applicationContext
        val r = Runnable { pendingRestore = null; if (shownInCapture == null) restore(app) }
        pendingRestore = r
        main.postDelayed(r, RESTORE_DELAY_MS)
    }

    /** Called when the capture ends, when the tile is turned off, and at app start (after a crash). */
    @android.annotation.SuppressLint("ApplySharedPref")
    fun restore(ctx: Context) {
        if (android.os.Looper.myLooper() == android.os.Looper.getMainLooper()) cancelRestore()
        if (!prefs(ctx).getBoolean(CHANGED, false)) return
        // Forget the mark only when Android's switch really is back (written now, or already 0). When it cannot be
        // written now (helper stopped), the mark stays: CoverHelperProvider calls this again when a helper answers.
        if (put(ctx, 0) || !protectionOff(ctx)) prefs(ctx).edit().putBoolean(CHANGED, false).commit()
    }

    /**
     * Through the helper (no permission): the helper runs `settings put`, which takes a moment and which some phones
     * refuse to the shell too (OPPO family). So: off the calling thread with a deadline (this is called on the main
     * thread just before a capture starts), and believed only when the value reads back.
     */
    private fun put(ctx: Context, v: Int): Boolean = runCatching {
        if (ctx.checkSelfPermission(android.Manifest.permission.WRITE_SECURE_SETTINGS) == PackageManager.PERMISSION_GRANTED)
            return@runCatching android.provider.Settings.Global.putInt(ctx.contentResolver, KEY, v)
        val helper = CoverHelper.service ?: return@runCatching false
        val task = java.util.concurrent.FutureTask { helper.putScreenShareProtection(v) }
        kotlin.concurrent.thread(name = "im-ssp-put", isDaemon = true) { task.run() }
        val said = runCatching { task.get(2500, java.util.concurrent.TimeUnit.MILLISECONDS) }.getOrDefault(false)
        val took = protectionOff(ctx) == (v != 0)
        refusedByPhone = !took
        if (!took) Log.w(TAG, "screen share protection: the helper's write did not take (helper said $said)")
        took
    }.onFailure { Log.w(TAG, "screen share protection: cannot write $KEY", it) }.getOrDefault(false)
}
