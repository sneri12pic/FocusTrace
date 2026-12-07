package com.stepandemianenko.focustrace

import android.content.Context
import android.content.SharedPreferences
import android.media.AudioManager
import android.os.Build

/**
 * Take a break: notices long continuous screen use and suggests a pause.
 * Settings and the little state it needs live in one private prefs file; no
 * usage history is stored. Only time in watched apps counts: every app with a
 * restriction or a preferred limit, plus [Settings.extraApps]. A break never
 * blocks anything, and blocking and preferred-usage nudges always win
 * (BlockerService).
 */
object TakeABreak {
    const val PREFS_NAME = "focustrace_take_a_break"
    val THRESHOLD_MINUTES = listOf(15, 30, 45, 60)
    val BREAK_MINUTES = listOf(2, 5, 10)
    const val SNOOZE_MS = 30 * 60_000L
    const val RETRY_MS = 60_000L

    private const val ENABLED = "enabled"
    private const val THRESHOLD = "thresholdMinutes"
    private const val BREAK = "breakMinutes"
    private const val NOTIFY = "notifyOnComplete"
    private const val EXTRA_APPS = "extraApps"
    private const val SNOOZE_UNTIL = "snoozeUntilMs"
    private const val PENDING = "suggestionPending"
    private const val LATER_USED = "laterUsed"
    private const val BREAK_COLOR = "breakColor"
    private const val SUGGESTED_MS = "suggestedContinuousMs"
    private const val BREAK_START = "breakStartMs"
    private const val BREAK_END = "breakEndMs"
    private const val BREAK_AWAY_MS = "breakAwayMs"
    private const val BREAK_NOTIFIED = "breakNotified"
    private const val SESSION_ACTIVE = "sessionActiveMs"
    private const val SESSION_LAST_ON = "sessionLastOnMs"
    private const val SCREEN_OFF_SINCE = "screenOffSinceMs"

    data class Settings(
        val enabled: Boolean = false,
        val thresholdMinutes: Int = 30,
        val breakMinutes: Int = 5,
        val notifyOnComplete: Boolean = false,
        val extraApps: Set<String> = emptySet(),
    ) {
        fun toMap() = mapOf(
            ENABLED to enabled,
            THRESHOLD to thresholdMinutes,
            BREAK to breakMinutes,
            NOTIFY to notifyOnComplete,
            EXTRA_APPS to extraApps.sorted(),
        )
    }

    /** Apps a break watches: the managed ones plus the user's extra picks. */
    fun watchedApps(configuration: RestrictionConfiguration, settings: Settings): Set<String> =
        configuration.appKeys + settings.extraApps

    /**
     * Over its preferred limit for the day, an app's break comes twice as
     * soon: the user already said they wanted less of it.
     */
    fun thresholdMs(settings: Settings, overPreferred: Boolean): Long =
        settings.thresholdMinutes * 60_000L / (if (overPreferred) 2 else 1)

    fun prefs(context: Context): SharedPreferences =
        context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    fun settings(context: Context): Settings = prefs(context).let {
        Settings(
            enabled = it.getBoolean(ENABLED, false),
            thresholdMinutes = it.getInt(THRESHOLD, 30).takeIf { m -> m in THRESHOLD_MINUTES } ?: 30,
            breakMinutes = it.getInt(BREAK, 5).takeIf { m -> m in BREAK_MINUTES } ?: 5,
            notifyOnComplete = it.getBoolean(NOTIFY, false),
            extraApps = it.getStringSet(EXTRA_APPS, null).orEmpty().toSet(),
        )
    }

    fun saveSettings(context: Context, values: Map<*, *>) {
        val current = settings(context)
        val next = Settings(
            enabled = values[ENABLED] as? Boolean ?: current.enabled,
            thresholdMinutes = (values[THRESHOLD] as? Number)?.toInt()
                ?.takeIf { it in THRESHOLD_MINUTES } ?: current.thresholdMinutes,
            breakMinutes = (values[BREAK] as? Number)?.toInt()
                ?.takeIf { it in BREAK_MINUTES } ?: current.breakMinutes,
            notifyOnComplete = values[NOTIFY] as? Boolean ?: current.notifyOnComplete,
            extraApps = (values[EXTRA_APPS] as? List<*>)?.filterIsInstance<String>()?.toSet()
                ?: current.extraApps,
        )
        prefs(context).edit().apply {
            putBoolean(ENABLED, next.enabled)
            putInt(THRESHOLD, next.thresholdMinutes)
            putInt(BREAK, next.breakMinutes)
            putBoolean(NOTIFY, next.notifyOnComplete)
            putStringSet(EXTRA_APPS, next.extraApps)
            // Turning it off forgets the session, any snooze and ends a break.
            if (!next.enabled) {
                remove(SNOOZE_UNTIL); remove(SESSION_ACTIVE); remove(SESSION_LAST_ON); remove(PENDING)
                remove(LATER_USED); remove(BREAK_START); remove(BREAK_END); remove(BREAK_AWAY_MS)
                putBoolean(BREAK_NOTIFIED, true)
            }
        }.apply()
    }

    /** What the break screen shows; all times are wall-clock ms. */
    data class BreakState(
        val suggestedContinuousMs: Long,
        val startMs: Long?,
        val endMs: Long?,
        val awayMs: Long,
        val canLater: Boolean,
    )

    fun breakState(context: Context): BreakState = prefs(context).let {
        BreakState(
            suggestedContinuousMs = it.getLong(SUGGESTED_MS, 0L),
            startMs = it.getLong(BREAK_START, 0L).takeIf { ms -> ms > 0 },
            endMs = it.getLong(BREAK_END, 0L).takeIf { ms -> ms > 0 },
            awayMs = awayMs(context, System.currentTimeMillis()),
            canLater = !it.getBoolean(LATER_USED, false),
        )
    }

    /**
     * Held off for a minute, so a start the system refuses cannot loop. The
     * 30-minute snooze comes only from the person's own choice on the screen;
     * a refused start no longer costs half an hour.
     */
    fun markSuggested(context: Context, continuousMs: Long, nowMs: Long) {
        prefs(context).edit()
            .putLong(SUGGESTED_MS, continuousMs)
            .putLong(SNOOZE_UNTIL, nowMs + RETRY_MS)
            .putBoolean(PENDING, true)
            .remove(BREAK_START).remove(BREAK_END).remove(BREAK_AWAY_MS).remove(BREAK_NOTIFIED)
            .apply()
    }

    fun snoozedUntil(context: Context): Long = prefs(context).getLong(SNOOZE_UNTIL, 0L)

    /** Maybe later, Back, Home: no penalty, just quiet for 30 minutes. */
    fun later(context: Context, nowMs: Long) {
        prefs(context).edit()
            .putLong(SNOOZE_UNTIL, nowMs + SNOOZE_MS)
            .remove(PENDING)
            .putBoolean(LATER_USED, true)
            .apply()
    }

    /** One Maybe later per long session; a fresh session gets it back. */
    fun onSessionReset(context: Context) {
        prefs(context).edit().remove(LATER_USED).apply()
    }

    /**
     * Shown and not answered yet: leaving with Home, recents or the lock
     * screen is no answer, so the screen comes back on the next app opened.
     */
    fun isPending(context: Context): Boolean = prefs(context).getBoolean(PENDING, false)

    fun clearPending(context: Context) {
        prefs(context).edit().remove(PENDING).apply()
    }

    fun startBreak(context: Context, minutes: Int, nowMs: Long, color: Int? = null) {
        val m = minutes.takeIf { it in BREAK_MINUTES } ?: settings(context).breakMinutes
        prefs(context).edit()
            .apply { if (color != null) putInt(BREAK_COLOR, color) }
            .remove(PENDING)
            .putLong(BREAK_START, nowMs)
            .putLong(BREAK_END, nowMs + m * 60_000L)
            .putLong(BREAK_AWAY_MS, 0L)
            .putBoolean(BREAK_NOTIFIED, false)
            .apply()
    }

    /**
     * Ends the break, early or on time. Phone use starts counting afresh,
     * and the next suggestion waits at least a full threshold.
     */
    fun finishBreak(context: Context, nowMs: Long) {
        prefs(context).edit()
            .remove(BREAK_START).remove(BREAK_END).remove(BREAK_AWAY_MS).remove(PENDING)
            .remove(LATER_USED)
            .putBoolean(BREAK_NOTIFIED, true)
            .putLong(SESSION_ACTIVE, 0L)
            .putLong(SESSION_LAST_ON, nowMs)
            .putLong(SNOOZE_UNTIL, nowMs)
            .apply()
        sessionResetRequested = true
    }

    /** The theme's main colour, sent by the break screen, for the notification. */
    fun breakColor(context: Context): Int? =
        prefs(context).let { if (it.contains(BREAK_COLOR)) it.getInt(BREAK_COLOR, 0) else null }

    /** Start and end of the running break, for the progress notification. */
    fun breakWindow(context: Context): Pair<Long, Long>? = prefs(context).let {
        val start = it.getLong(BREAK_START, 0L)
        val end = it.getLong(BREAK_END, 0L)
        if (start > 0 && end > start) start to end else null
    }

    /** Set by the break screen, read by BlockerService (same process). */
    @Volatile
    var sessionResetRequested = false

    /** Started and not finished; a break left open for long is forgotten. */
    fun isBreakRunning(context: Context, nowMs: Long = System.currentTimeMillis()): Boolean =
        prefs(context).let { it.getLong(BREAK_START, 0L) > 0 && nowMs < it.getLong(BREAK_END, 0L) + SNOOZE_MS }

    /** Started, not finished, and its timer has not run out yet. */
    fun timerRunning(context: Context, nowMs: Long): Boolean =
        prefs(context).let { it.getLong(BREAK_START, 0L) > 0 && nowMs < it.getLong(BREAK_END, 0L) }

    /** First tick that sees the screen off or locked; one write per off period. */
    fun markScreenOff(context: Context, nowMs: Long) {
        val p = prefs(context)
        if (!p.contains(SCREEN_OFF_SINCE)) p.edit().putLong(SCREEN_OFF_SINCE, nowMs).apply()
    }

    /** Back on: the off period that overlapped a break counts as time away. */
    fun markScreenOn(context: Context, nowMs: Long) {
        val p = prefs(context)
        if (!p.contains(SCREEN_OFF_SINCE)) return
        val away = p.getLong(BREAK_AWAY_MS, 0L) + offDuringBreak(p, nowMs)
        p.edit().remove(SCREEN_OFF_SINCE).putLong(BREAK_AWAY_MS, away).apply()
    }

    /** Verified time away so far: only screen-off time inside the break. */
    fun awayMs(context: Context, nowMs: Long): Long = prefs(context).let {
        it.getLong(BREAK_AWAY_MS, 0L) + offDuringBreak(it, nowMs)
    }

    private fun offDuringBreak(p: SharedPreferences, nowMs: Long): Long {
        val offSince = p.getLong(SCREEN_OFF_SINCE, 0L).takeIf { it > 0 } ?: return 0L
        val start = p.getLong(BREAK_START, 0L).takeIf { it > 0 } ?: return 0L
        return overlapMs(offSince, nowMs, start, p.getLong(BREAK_END, 0L))
    }

    fun overlapMs(aStart: Long, aEnd: Long, bStart: Long, bEnd: Long): Long =
        (minOf(aEnd, bEnd) - maxOf(aStart, bStart)).coerceAtLeast(0L)

    /** True once per break, when its timer has run out. */
    fun takeCompletion(context: Context, nowMs: Long): Boolean {
        val p = prefs(context)
        val end = p.getLong(BREAK_END, 0L)
        if (end <= 0 || nowMs < end || p.getBoolean(BREAK_NOTIFIED, true)) return false
        p.edit().putBoolean(BREAK_NOTIFIED, true).apply()
        return true
    }

    fun loadSession(context: Context): ContinuousSession = prefs(context).let {
        ContinuousSession(
            activeMs = it.getLong(SESSION_ACTIVE, 0L),
            lastOnMs = it.getLong(SESSION_LAST_ON, 0L).takeIf { ms -> ms > 0 },
        )
    }

    fun saveSession(context: Context, session: ContinuousSession) {
        prefs(context).edit()
            .putLong(SESSION_ACTIVE, session.activeMs)
            .putLong(SESSION_LAST_ON, session.lastOnMs ?: 0L)
            .apply()
    }

    /**
     * Calls, navigation and system screens where a full-screen suggestion
     * would get in the way. Best effort: only what Android lets us see.
     */
    fun isCriticalMoment(foregroundPackage: String?, audioMode: Int): Boolean =
        audioMode == AudioManager.MODE_IN_CALL ||
            audioMode == AudioManager.MODE_IN_COMMUNICATION ||
            audioMode == AudioManager.MODE_RINGTONE ||
            (Build.VERSION.SDK_INT >= 30 && audioMode == AudioManager.MODE_CALL_SCREENING) ||
            foregroundPackage == null ||
            foregroundPackage in CRITICAL_PACKAGES ||
            CRITICAL_PREFIXES.any { foregroundPackage.startsWith(it) }

    private val CRITICAL_PACKAGES = setOf(
        // Navigation
        "com.google.android.apps.maps", "com.waze", "com.here.app.maps",
        "net.osmand", "net.osmand.plus", "com.sygic.aura", "ru.yandex.yandexnavi",
        "com.google.android.projection.gearhead", // Android Auto
        // Calls and system screens
        "com.android.systemui", "com.android.settings", "com.android.phone",
        "com.google.android.dialer", "com.samsung.android.dialer", "com.android.dialer",
        "com.samsung.android.incallui", "com.android.server.telecom",
        "com.google.android.permissioncontroller", "com.android.permissioncontroller",
        "com.google.android.packageinstaller", "com.android.packageinstaller",
        "com.android.emergency", "com.google.android.apps.safetyhub",
    )
    private val CRITICAL_PREFIXES = listOf("com.android.camera", "com.sec.android.app.camera")
}

/**
 * Continuous screen use, fed once per BlockerService tick. Time only counts
 * between two ticks that both saw the screen on and unlocked; a longer gap
 * means the screen was off (or the process frozen), which pauses the count,
 * and [RESET_AFTER_MS] or more of it starts a new session.
 */
class ContinuousSession(var activeMs: Long = 0L, var lastOnMs: Long? = null) {
    fun onTick(nowMs: Long, screenOn: Boolean) {
        if (!screenOn) return
        val last = lastOnMs
        lastOnMs = nowMs
        val gap = if (last == null) -1L else nowMs - last
        when {
            gap < 0 -> activeMs = 0L // first tick, or the clock went back
            gap <= MAX_COUNTED_GAP_MS -> activeMs += gap
            gap >= RESET_AFTER_MS -> activeMs = 0L
            // A brief screen-off: paused, not reset.
        }
    }

    companion object {
        // ponytail: the 1s tick can slip under load; 3s still counts as "on".
        const val MAX_COUNTED_GAP_MS = 3_000L
        const val RESET_AFTER_MS = 5 * 60_000L
    }
}
