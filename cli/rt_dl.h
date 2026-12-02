/* Real-time scheduling for im-pulse's audio threads, as PulseAudio and PipeWire give their own.
 *
 * Why: a thread at normal priority can wait 20-40 ms for a CPU when other programs burst on every core
 * (measured on a laptop: a browser tab's work once a minute delayed every normal thread by up to 40 ms;
 * capture arrived late, the playback buffer ran dry and the sound clicked, while PulseAudio itself, being
 * real-time, never missed). With the worker and the mainloop thread real-time, those stalls stopped.
 *
 * How: SCHED_RR directly when RLIMIT_RTPRIO allows it, else through rtkit (org.freedesktop.RealtimeKit1
 * on the system bus, what desktops use for this), with libdbus-1.so.3 loaded at run time so building needs
 * no libdbus-dev. rtkit requires RLIMIT_RTTIME to be set at or below its RTTimeUSecMax: a real-time thread
 * that runs that long without sleeping is killed by the kernel, so callers must drop back to normal
 * scheduling (rt_drop) well before a thread could run that long (rt_rttime_us gives the limit). If none of this is available (no
 * rtkit, a container, a policy), the threads simply keep normal priority.
 *
 * Only the handful of libdbus calls below are used; their ABI is stable since dbus 1.0. DBusError and
 * DBusMessageIter are passed by pointer only, in storage at least as large and as aligned as the real ones. */
#ifndef IM_RT_DL_H
#define IM_RT_DL_H

#include <dlfcn.h>
#include <errno.h>
#include <pthread.h>
#include <sched.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/syscall.h>
#include <unistd.h>

#ifndef SCHED_RESET_ON_FORK
#define SCHED_RESET_ON_FORK 0x40000000
#endif
#ifndef RLIMIT_RTTIME
#define RLIMIT_RTTIME 15
#endif

typedef struct { const char *name, *message; unsigned int dummy; void *padding; } imrt_error; /* = DBusError */
typedef union { void *p[16]; char c[128]; } imrt_iter;                                         /* >= DBusMessageIter */
typedef struct imrt_conn imrt_conn;
typedef struct imrt_msg imrt_msg;

static struct {
    void (*error_init)(imrt_error *);
    void (*error_free)(imrt_error *);
    unsigned (*error_is_set)(const imrt_error *);
    imrt_conn *(*bus_get_private)(int, imrt_error *);
    void (*set_exit_on_disconnect)(imrt_conn *, unsigned);
    void (*conn_close)(imrt_conn *);
    void (*conn_unref)(imrt_conn *);
    imrt_msg *(*new_method_call)(const char *, const char *, const char *, const char *);
    unsigned (*append_args)(imrt_msg *, int, ...);
    imrt_msg *(*send_block)(imrt_conn *, imrt_msg *, int, imrt_error *);
    void (*msg_unref)(imrt_msg *);
    unsigned (*iter_init)(imrt_msg *, imrt_iter *);
    int (*iter_type)(imrt_iter *);
    void (*iter_recurse)(imrt_iter *, imrt_iter *);
    void (*iter_basic)(imrt_iter *, void *);
} imrt;

enum { IMRT_BUS_SYSTEM = 1, IMRT_T_INVALID = 0, IMRT_T_STRING = 's', IMRT_T_VARIANT = 'v', IMRT_T_INT32 = 'i',
       IMRT_T_UINT32 = 'u', IMRT_T_INT64 = 'x', IMRT_T_UINT64 = 't' };

#define IMRT_DEST "org.freedesktop.RealtimeKit1"
#define IMRT_PATH "/org/freedesktop/RealtimeKit1"

static int imrt_load(void) {
    static int state; /* 0 not tried, 1 loaded, -1 unavailable */
    if (state) return state > 0 ? 0 : -1;
    state = -1;
    void *h = dlopen("libdbus-1.so.3", RTLD_NOW | RTLD_LOCAL);
    if (!h) return -1;
#define IMRT_SYM(f, n) if (!(*(void **)&imrt.f = dlsym(h, n))) return -1;
    IMRT_SYM(error_init, "dbus_error_init") IMRT_SYM(error_free, "dbus_error_free")
    IMRT_SYM(error_is_set, "dbus_error_is_set") IMRT_SYM(bus_get_private, "dbus_bus_get_private")
    IMRT_SYM(set_exit_on_disconnect, "dbus_connection_set_exit_on_disconnect")
    IMRT_SYM(conn_close, "dbus_connection_close") IMRT_SYM(conn_unref, "dbus_connection_unref")
    IMRT_SYM(new_method_call, "dbus_message_new_method_call") IMRT_SYM(append_args, "dbus_message_append_args")
    IMRT_SYM(send_block, "dbus_connection_send_with_reply_and_block") IMRT_SYM(msg_unref, "dbus_message_unref")
    IMRT_SYM(iter_init, "dbus_message_iter_init") IMRT_SYM(iter_type, "dbus_message_iter_get_arg_type")
    IMRT_SYM(iter_recurse, "dbus_message_iter_recurse") IMRT_SYM(iter_basic, "dbus_message_iter_get_basic")
#undef IMRT_SYM
    state = 1;
    return 0;
}

/* an integer property of rtkit (MaxRealtimePriority, RTTimeUSecMax), or -1 */
static long long imrt_prop(imrt_conn *c, const char *name) {
    imrt_msg *m = imrt.new_method_call(IMRT_DEST, IMRT_PATH, "org.freedesktop.DBus.Properties", "Get");
    if (!m) return -1;
    const char *iface = IMRT_DEST;
    long long v = -1;
    if (imrt.append_args(m, IMRT_T_STRING, &iface, IMRT_T_STRING, &name, IMRT_T_INVALID)) {
        imrt_error e;
        imrt.error_init(&e);
        imrt_msg *r = imrt.send_block(c, m, 1000, &e);
        imrt_iter it, sub;
        if (r && imrt.iter_init(r, &it) && imrt.iter_type(&it) == IMRT_T_VARIANT) {
            imrt.iter_recurse(&it, &sub);
            int t = imrt.iter_type(&sub);
            if (t == IMRT_T_INT32 || t == IMRT_T_UINT32) { int32_t x; imrt.iter_basic(&sub, &x); v = t == IMRT_T_INT32 ? (long long)x : (long long)(uint32_t)x; }
            else if (t == IMRT_T_INT64 || t == IMRT_T_UINT64) { int64_t x; imrt.iter_basic(&sub, &x); v = x; }
        }
        if (r) imrt.msg_unref(r);
        if (imrt.error_is_set(&e)) imrt.error_free(&e);
    }
    imrt.msg_unref(m);
    return v;
}

static pid_t rt_gettid(void) { return (pid_t)syscall(SYS_gettid); }

/* this process's RLIMIT_RTTIME in µs (200 ms when unlimited: rtkit's usual value, a safe budget either way) */
static long long rt_rttime_us(void) {
    struct rlimit rl;
    if (getrlimit(RLIMIT_RTTIME, &rl) != 0 || rl.rlim_cur == RLIM_INFINITY) return 200000;
    return (long long)rl.rlim_cur;
}

/* Makes the threads tids[0..n) of this process real-time (SCHED_RR) at priority prio (lowered to what rtkit
 * allows). Returns the number of threads made real-time; how (or why not) goes into how[]. Blocks for up to a
 * few seconds (D-Bus), so call it without holding locks the audio path needs. */
static int rt_request(const pid_t *tids, int n, int prio, char *how, size_t howlen) {
    snprintf(how, howlen, "not requested");
    if (prio <= 0 || n <= 0) return 0;
    /* RLIMIT_RTPRIO allows it (root, or an audio group limit): no rtkit needed */
    struct rlimit rl;
    if (getrlimit(RLIMIT_RTPRIO, &rl) == 0 && rl.rlim_cur >= (rlim_t)prio) {
        struct sched_param sp = {.sched_priority = prio};
        int ok = 0;
        for (int i = 0; i < n; i++)
            if (sched_setscheduler(tids[i], SCHED_RR | SCHED_RESET_ON_FORK, &sp) == 0) ok++;
        if (ok == n) { snprintf(how, howlen, "SCHED_RR %d (RLIMIT_RTPRIO)", prio); return ok; }
    }
    if (imrt_load() != 0) { snprintf(how, howlen, "no libdbus-1.so.3"); return 0; }
    imrt_error e;
    imrt.error_init(&e);
    imrt_conn *c = imrt.bus_get_private(IMRT_BUS_SYSTEM, &e);
    if (!c) {
        snprintf(how, howlen, "no system bus (%s)", imrt.error_is_set(&e) && e.message ? e.message : "?");
        if (imrt.error_is_set(&e)) imrt.error_free(&e);
        return 0;
    }
    imrt.set_exit_on_disconnect(c, 0);
    int ok = 0;
    long long maxprio = imrt_prop(c, "MaxRealtimePriority"), maxrt = imrt_prop(c, "RTTimeUSecMax");
    if (maxprio < 1 || maxrt < 1) {
        snprintf(how, howlen, "rtkit not available");
        goto done;
    }
    if (prio > maxprio) prio = (int)maxprio;
    /* rtkit only accepts a process whose RLIMIT_RTTIME is set, at most RTTimeUSecMax */
    rl.rlim_cur = rl.rlim_max = (rlim_t)maxrt;
    if (setrlimit(RLIMIT_RTTIME, &rl) != 0) {
        snprintf(how, howlen, "cannot set RLIMIT_RTTIME (%s)", strerror(errno));
        goto done;
    }
    const char *why = NULL;
    for (int i = 0; i < n; i++) {
        imrt_msg *m = imrt.new_method_call(IMRT_DEST, IMRT_PATH, IMRT_DEST, "MakeThreadRealtimeWithPID");
        if (!m) continue;
        uint64_t p = (uint64_t)getpid(), t = (uint64_t)tids[i];
        uint32_t pr = (uint32_t)prio;
        if (imrt.append_args(m, IMRT_T_UINT64, &p, IMRT_T_UINT64, &t, IMRT_T_UINT32, &pr, IMRT_T_INVALID)) {
            imrt_msg *r = imrt.send_block(c, m, 2000, &e);
            if (r) { ok++; imrt.msg_unref(r); }
            else if (imrt.error_is_set(&e)) {
                if (!why) snprintf(how, howlen, "rtkit refused (%s)", e.message ? e.message : "?"), why = how;
                imrt.error_free(&e);
            }
        }
        imrt.msg_unref(m);
    }
    if (ok) snprintf(how, howlen, "SCHED_RR %d via rtkit (RLIMIT_RTTIME %.0f ms)%s", prio, maxrt / 1e3,
                     ok < n ? ", some threads refused" : "");
done:
    imrt.conn_close(c);
    imrt.conn_unref(c);
    return ok;
}

/* back to normal scheduling (always allowed); the calling thread */
static void rt_drop(void) {
    struct sched_param sp = {.sched_priority = 0};
    pthread_setschedparam(pthread_self(), SCHED_OTHER, &sp);
}

#endif
