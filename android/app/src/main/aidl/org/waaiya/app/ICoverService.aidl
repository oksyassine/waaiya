package org.waaiya.app;

// Screen-blur covers drawn by a Shizuku UserService (shell uid), see ShizukuCovers.kt.
// The shell owns one top-level layer, marked trusted (touches pass through) and left out of screen capture.
interface ICoverService {
    // Transaction id reserved by Shizuku: called when the service is removed; must exit the process.
    void destroy() = 16777114;

    // Creates the layer and draws one hidden test cover with the same calls as update(), so a device whose
    // SurfaceControl lacks one of them fails here (false) instead of later in the one-way update().
    // `app` is any binder of the app: when the app dies, the covers are removed.
    boolean start(IBinder app) = 1;

    // The covers to show now, in display pixels: count records of 8 floats
    // (x0, y0, x1, y1, kind, red, green, blue; colours 0..1). An empty update hides all.
    // Without an update for 2.5 s every cover is hidden (the app keeps sending at least twice a second).
    oneway void update(in float[] rects, int count) = 2;

    // Removes the layer and all covers.
    void stop() = 3;

    // Two-way health check (update() is one-way and cannot report): 0 = the layer exists and every update since
    // the last call was drawn; 1 = no layer; 2 = an update failed (the error is in the shell's logcat).
    int health() = 4;

    // --- Waaiya's helper only (CoverHelper): what the app would need a permission for, on phones whose system
    // refuses the one-time grants (Xiaomi, OPPO family without their Developer options switch). The shell user holds
    // these permissions itself. Narrow on purpose: no command execution.

    // Writes the system's dump of `service` (only "media.audio_policy" or "audio": the sound sessions SessionMuter
    // silences) into `sink`, in the background; the app reads `sink` until it ends. False for another service.
    boolean dumpAudio(String service, in ParcelFileDescriptor sink) = 5;

    // The global setting "disable_screen_share_protections_for_apps_and_notifications" (ScreenShareProtection), 0 or 1.
    boolean putScreenShareProtection(int value) = 6;

    // Writes `dumpsys window visible-apps` (which app is on screen, for "blur off for chosen apps") into `sink`.
    // Only that section of the window manager's dump; no other arguments are accepted.
    boolean dumpVisibleApps(in ParcelFileDescriptor sink) = 7;

    // How much of what is under a person's cover shows (Settings.blurStrength, 0 opaque .. 3 light): applied from the
    // next update(). A helper older than this call ignores it and keeps every cover opaque.
    oneway void setStrength(int level) = 8;
}
