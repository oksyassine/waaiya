package org.waaiya.app

import android.content.Context

/** User choices. The religious rules are the user's choice; the app only applies them. */
class Settings(context: Context) {
    private val p = context.getSharedPreferences("settings", Context.MODE_PRIVATE)

    /** "man", "woman" or "" (not answered yet). Asked at first launch. */
    var gender: String
        get() = p.getString("gender", "") ?: ""
        set(v) = p.edit().putString("gender", v).apply()

    /** For men: also mute women's singing (needs the singing/gender detector model). */
    var muteWomenSinging: Boolean
        get() = p.getBoolean("mute_women_singing", false)
        set(v) = p.edit().putBoolean("mute_women_singing", v).apply()

    /** Fail-closed: silence apps whose audio cannot be filtered instead of letting them play unfiltered. */
    var silenceUnfilterable: Boolean
        get() = p.getBoolean("silence_unfilterable", true)
        set(v) = p.edit().putBoolean("silence_unfilterable", v).apply()

    /** Screen blur on or off (the Screen page's power button). What it covers is [blurWomen] and [blurNudity]; off
     *  keeps that choice. Default on: before this switch existed those two alone turned the blur on. */
    var blurEnabled: Boolean
        get() = p.getBoolean("blur_on", true)
        set(v) = p.edit().putBoolean("blur_on", v).apply()

    /** Screen blur: cover women (whole body; people the model cannot tell apart are covered too). */
    var blurWomen: Boolean
        get() = p.getBoolean("blur_women", false)
        set(v) = p.edit().putBoolean("blur_women", v).apply()

    /** Screen blur: cover nudity / immodest images of anyone. */
    var blurNudity: Boolean
        get() = p.getBoolean("blur_nudity", false)
        set(v) = p.edit().putBoolean("blur_nudity", v).apply()

    /** When the blur cannot keep up or its models fail: true = cover the whole screen, false = show it with a warning. */
    var blurFailCover: Boolean
        get() = p.getBoolean("blur_fail_cover", true)
        set(v) = p.edit().putBoolean("blur_fail_cover", v).apply()

    /**
     * Screen blur: how sure the model must be that a person is a man before leaving him uncovered (a woman, when men
     * are covered). 0 strict (the default), 1 balanced, 2 relaxed: [blurClear].
     */
    var blurStrictness: Int
        get() = p.getInt("blur_strictness", 0).coerceIn(0, 2)
        set(v) = p.edit().putInt("blur_strictness", v.coerceIn(0, 2)).apply()

    /**
     * Screen blur, the people switch ([blurWomen], key kept from before this choice): "women" (default) or "men".
     * Chosen here whatever [gender] says.
     */
    var blurTarget: String
        get() = p.getString("blur_target", "women").takeIf { it == "men" } ?: "women"
        set(v) = p.edit().putString("blur_target", if (v == "men") "men" else "women").apply()

    /**
     * Screen blur: how much of what is under a cover shows. 0 fully hidden (the default), 1 strong, 2 medium,
     * 3 light (a soft blur: shapes show a little). BlurOverlay.STRENGTH.
     */
    var blurStrength: Int
        get() = p.getInt("blur_strength", 0).coerceIn(0, 3)
        set(v) = p.edit().putInt("blur_strength", v.coerceIn(0, 3)).apply()

    /** The classifier threshold for [blurStrictness] and [blurTarget]. */
    val blurMaleClear: Float get() = blurClear(blurStrictness, blurTarget)

    val blurOn: Boolean get() = blurEnabled && (blurWomen || blurNudity)

    /**
     * Live filter in stereo (left and right kept apart). Off by default (owner's decision, 0.2.10): mono runs the model
     * once per hop instead of twice, so about half the battery, and keeps up on more phones; speech is almost always
     * centred. Even with stereo chosen, a phone too slow for it switches to mono by itself ([audioMono]).
     */
    var audioStereo: Boolean
        get() = p.getBoolean("audio_stereo", false)
        set(v) = p.edit().putBoolean("audio_stereo", v).apply()

    /**
     * When Android ends filtering (the capture is stopped or dies, not the user's Stop), keep the other apps' original
     * sound muted until the user starts again or taps Stop, instead of letting it play unfiltered. On by default
     * (owner's decision, 0.2.10). Needs the one-time setup (DUMP): without it nothing can be muted.
     */
    var holdSilence: Boolean
        get() = p.getBoolean("hold_silence", true)
        set(v) = p.edit().putBoolean("hold_silence", v).apply()

    /**
     * Android 15+: show the text of notifications while filtering. Android hides it during any whole-screen capture,
     * and filtering is one. Set from the Quick Settings tile ([ScreenShareTileService]); [ScreenShareProtection]
     * turns the protection off only while Waaiya filters. Off by default: it also unprotects other screen shares
     * that happen at the same time.
     */
    var showNotificationText: Boolean
        get() = p.getBoolean("show_notification_text", false)
        set(v) = p.edit().putBoolean("show_notification_text", v).apply()

    /**
     * On a phone where Android asks before each start (no PROJECT_MEDIA), Android stops filtering at every screen lock
     * unless its screen-share protection is lifted while filtering (ScreenShareProtection.neededForLock). The user's
     * answer: -1 not asked yet (nothing is lifted; Start asks), 0 stop at each lock, 1 keep filtering (lifted).
     */
    var keepAtLock: Int
        get() = p.getInt("keep_at_lock", -1)
        set(v) = p.edit().putInt("keep_at_lock", v).apply()

    /** This phone's capture refused the sound of a one-app share once: ask for the entire screen ([CaptureChoice]). */
    var oneAppRefused: Boolean
        get() = p.getBoolean("one_app_refused", false)
        set(v) = p.edit().putBoolean("one_app_refused", v).apply()

    /** Simple mode (TEST): filter without the one-time setup by muting media while filtering ([SimpleMode]). */
    var simpleMode: Boolean
        get() = p.getBoolean("simple_mode", false)
        set(v) = p.edit().putBoolean("simple_mode", v).apply()

    /** Simple mode's output channel: "alarm" or "notification". */
    var simpleChannel: String
        get() = p.getString("simple_channel", "alarm")?.takeIf { it == "notification" } ?: "alarm"
        set(v) = p.edit().putString("simple_channel", v).apply()

    /** The user saw what the notification-text tile changes (shown once, at the first turn-on). */
    var notificationTextExplained: Boolean
        get() = p.getBoolean("notification_text_explained", false)
        set(v) = p.edit().putBoolean("notification_text_explained", v).apply()

    /**
     * This phone needed mono to filter live sound in time (set by FilterService), so the next start begins in
     * mono instead of cutting again. Forgotten after a week or an app update: the phone may only have been hot
     * or busy that day, and an update may bring a faster model, so stereo gets another try.
     */
    var audioMono: Boolean
        get() = p.getInt("audio_mono_version", -1) == BuildConfig.VERSION_CODE &&
            System.currentTimeMillis() < p.getLong("audio_mono_until", 0)
        set(v) = p.edit().putInt("audio_mono_version", if (v) BuildConfig.VERSION_CODE else -1)
            .putLong("audio_mono_until", if (v) System.currentTimeMillis() + 7 * 24 * 3600 * 1000L else 0).apply()

    // --- 0.2.13 features (docs/FEATURES_CONTRACT.md). Weakening changes pass Protection.checkSetting first. ---

    /** Apps the live filter leaves alone (comma-separated package names): their sound is neither captured nor muted. */
    var filterOffApps: Set<String>
        get() = csv(p.getString("filter_off_apps", ""))
        set(v) = p.edit().putString("filter_off_apps", v.sorted().joinToString(",")).apply()

    /** Apps the screen blur leaves alone while they are in the foreground (comma-separated package names). */
    var blurOffApps: Set<String>
        get() = csv(p.getString("blur_off_apps", ""))
        set(v) = p.edit().putString("blur_off_apps", v.sorted().joinToString(",")).apply()

    /** Keep singing voices (the voice_v1 model) instead of removing them with the instruments. Test, off by default. */
    var keepSinging: Boolean
        get() = p.getBoolean("keep_singing", false)
        set(v) = p.edit().putBoolean("keep_singing", v).apply()

    /** Ringer silent (Do Not Disturb) from each prayer time, for that prayer's [prayerSilentMinutes]. Off by default. */
    var prayerSilent: Boolean
        get() = p.getBoolean("prayer_silent", false)
        set(v) = p.edit().putBoolean("prayer_silent", v).apply()

    /**
     * Minutes silent from each prayer time, by prayer key (WorshipTimes.FIVE: "fajr" ... "isha"). Stored as
     * prayer_silent_minutes_<key>; a prayer not set yet takes the former single prayer_silent_minutes (or 20).
     */
    val prayerSilentMinutes: Map<String, Int>
        get() {
            val all = p.getInt("prayer_silent_minutes", 20)
            return WorshipTimes.FIVE.associate { it.key to p.getInt("prayer_silent_minutes_${it.key}", all).coerceIn(5, 90) }
        }

    fun setPrayerSilentMinutes(prayer: String, v: Int) =
        p.edit().putInt("prayer_silent_minutes_$prayer", v.coerceIn(5, 90)).apply()

    /** Media muted for [prayerAdhanMinutes] at each adhan time. Off by default. */
    var prayerAdhanMute: Boolean
        get() = p.getBoolean("prayer_adhan_mute", false)
        set(v) = p.edit().putBoolean("prayer_adhan_mute", v).apply()

    var prayerAdhanMinutes: Int
        get() = p.getInt("prayer_adhan_minutes", 5).coerceIn(1, 30)
        set(v) = p.edit().putInt("prayer_adhan_minutes", v.coerceIn(1, 30)).apply()

    /** A city id from the bundled list, or "custom:LAT,LON,TZID"; "" = not chosen (prayer features stay off). */
    var prayerPlace: String
        get() = p.getString("prayer_place", "") ?: ""
        set(v) = p.edit().putString("prayer_place", v).apply()

    /** Calculation method (index into WorshipTimes.METHODS) and Asr rule (0 standard, 1 Hanafi): the user's choice. */
    var prayerMethod: Int
        get() = p.getInt("prayer_method", 0).coerceIn(0, 15)
        set(v) = p.edit().putInt("prayer_method", v.coerceIn(0, 15)).apply()

    var prayerAsr: Int
        get() = p.getInt("prayer_asr", 0).coerceIn(0, 1)
        set(v) = p.edit().putInt("prayer_asr", v.coerceIn(0, 1)).apply()

    /**
     * Reply by SMS to a call that rings unanswered for [prayerSmsDelaySeconds] inside a prayer window (the
     * that prayer's [prayerSilentMinutes] from each prayer time). Off by default; not in Play builds (WorshipSms).
     */
    var prayerSmsReply: Boolean
        get() = p.getBoolean("prayer_sms_reply", false)
        set(v) = p.edit().putBoolean("prayer_sms_reply", v).apply()

    var prayerSmsDelaySeconds: Int
        get() = p.getInt("prayer_sms_delay_seconds", 5).coerceIn(3, 60)
        set(v) = p.edit().putInt("prayer_sms_delay_seconds", v.coerceIn(3, 60)).apply()

    /** The SMS text; "" = the default text in the app's language. */
    var prayerSmsText: String
        get() = p.getString("prayer_sms_text", "") ?: ""
        set(v) = p.edit().putString("prayer_sms_text", v).apply()

    /** Waiting period, in minutes, before switching off or weakening takes effect. 0 = none (the default). */
    var protectDelayMinutes: Int
        get() = p.getInt("protect_delay_minutes", 0).coerceIn(0, 1440)
        set(v) = p.edit().putInt("protect_delay_minutes", v.coerceIn(0, 1440)).apply()

    companion object {
        /**
         * Thresholds of gender_v4 for strict, balanced, relaxed: each keeps as many people of the covered side covered
         * as gender_v3 did. That takes other numbers for women than for men (eval/results/blur_gender_v4.md).
         * The Linux helper has the same ones (ib_male_clear in linux/blur/blur_core.c).
         */
        private val CLEAR_COVERING_WOMEN = floatArrayOf(0.995f, 0.97f, 0.95f)
        private val CLEAR_COVERING_MEN = floatArrayOf(0.999f, 0.99f, 0.98f)

        fun blurClear(strictness: Int, target: String): Float =
            (if (target == "men") CLEAR_COVERING_MEN else CLEAR_COVERING_WOMEN)[strictness]

        fun csv(s: String?): Set<String> = s.orEmpty().split(',').map { it.trim() }.filter { it.isNotEmpty() }.toSet()
    }
}
