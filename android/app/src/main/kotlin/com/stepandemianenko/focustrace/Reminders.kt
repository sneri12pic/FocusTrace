package com.stepandemianenko.focustrace

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import androidx.work.Worker
import androidx.work.WorkerParameters
import java.util.Calendar
import java.util.concurrent.TimeUnit

/** Each reminder is opt-in and toggled on its own; all are off by default. */
enum class ReminderKind(val key: String) {
    CheckIn("checkIn"),
    UsageUp("usageUp"),
    WindDown("windDown"),
    ScheduleSoon("scheduleSoon"),
    WeeklyReflection("weeklyReflection"),
    RapidReopen("rapidReopen");

    /** These need to watch the app in front, so they run in BlockerService. */
    val live: Boolean get() = this == ScheduleSoon || this == RapidReopen
}

data class ReminderSettings(
    val enabled: Set<ReminderKind> = emptySet(),
    val checkInMinute: Int = 21 * 60,
    val usageUpPercent: Int = 50,
    val bedtimeMinute: Int = 23 * 60,
    val wakeMinute: Int = 7 * 60,
) {
    fun on(kind: ReminderKind) = kind in enabled

    fun toMap(): Map<String, Any> = buildMap {
        ReminderKind.values().forEach { put(it.key, on(it)) }
        put("checkInMinute", checkInMinute)
        put("usageUpPercent", usageUpPercent)
        put("bedtimeMinute", bedtimeMinute)
        put("wakeMinute", wakeMinute)
    }
}

/** Pure decisions, kept apart so they are tested without Android. */
internal object ReminderMath {
    const val DAILY_CAP = 3
    const val USAGE_UP_MIN_MS = 30 * 60_000L
    const val USAGE_UP_MIN_BASELINE_DAYS = 3
    const val WIND_DOWN_AFTER_MS = 20 * 60_000L
    const val SCHEDULE_LEAD_MS = 10 * 60_000L
    const val REOPEN_WINDOW_MS = 10 * 60_000L
    const val REOPEN_COUNT = 5

    /** [start, end) in minutes of the day, wrapping past midnight. */
    fun inWindow(minute: Int, start: Int, end: Int): Boolean = when {
        start == end -> false
        start < end -> minute in start until end
        else -> minute >= start || minute < end
    }

    /**
     * How far today runs ahead of the usual by the same time of day, or null
     * when it is not worth a reminder. Days with no data are left out of the
     * baseline (new install, events past Android's retention).
     */
    fun usageUpExtraMs(todayMs: Long, previousDaysMs: List<Long>, percent: Int): Long? {
        val days = previousDaysMs.filter { it > 0 }
        if (days.size < USAGE_UP_MIN_BASELINE_DAYS) return null
        val usual = days.average().toLong()
        val extra = todayMs - usual
        return extra.takeIf { it >= USAGE_UP_MIN_MS && todayMs * 100 >= usual * (100 + percent) }
    }

    /** The next start of [rule] after [nowMs] within a day, or null. */
    fun nextScheduleStartMs(rule: RestrictionRule, nowMs: Long): Long? {
        if (rule.type != RestrictionRuleType.Schedule) return null
        val start = rule.startMinute ?: return null
        val calendar = Calendar.getInstance().apply {
            timeInMillis = nowMs
            set(Calendar.HOUR_OF_DAY, start / 60)
            set(Calendar.MINUTE, start % 60)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
            if (timeInMillis <= nowMs) add(Calendar.DAY_OF_YEAR, 1)
        }
        val isoDay = (calendar.get(Calendar.DAY_OF_WEEK) + 5) % 7 + 1
        return calendar.timeInMillis.takeIf { isoDay in rule.weekdays }
    }

    fun dayKey(nowMs: Long): String {
        val c = Calendar.getInstance().apply { timeInMillis = nowMs }
        return "${c.get(Calendar.YEAR)}-${c.get(Calendar.DAY_OF_YEAR)}"
    }

    /** Monday of this week as yyyy-MM-dd, the same key Flutter uses. */
    fun weekKey(nowMs: Long): String {
        val c = Calendar.getInstance().apply {
            timeInMillis = nowMs
            add(Calendar.DAY_OF_YEAR, -((get(Calendar.DAY_OF_WEEK) + 5) % 7))
        }
        return "%04d-%02d-%02d".format(
            c.get(Calendar.YEAR), c.get(Calendar.MONTH) + 1, c.get(Calendar.DAY_OF_MONTH),
        )
    }

    fun minuteOfDay(nowMs: Long): Int {
        val c = Calendar.getInstance().apply { timeInMillis = nowMs }
        return c.get(Calendar.HOUR_OF_DAY) * 60 + c.get(Calendar.MINUTE)
    }

    /** Start of the most recent bedtime at or before [nowMs]. */
    fun lastBedtimeMs(nowMs: Long, bedtimeMinute: Int): Long {
        val c = Calendar.getInstance().apply {
            timeInMillis = nowMs
            set(Calendar.HOUR_OF_DAY, bedtimeMinute / 60)
            set(Calendar.MINUTE, bedtimeMinute % 60)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
            if (timeInMillis > nowMs) add(Calendar.DAY_OF_YEAR, -1)
        }
        return c.timeInMillis
    }
}

/**
 * Counts opens of each app: the app in front changing to it from anything
 * else (another app, home, screen off). Fed once per BlockerService tick.
 */
internal class ReopenTracker {
    private var last: String? = null
    private val opens = mutableMapOf<String, ArrayDeque<Long>>()

    /** The app's opens in the window when this tick is a new open, else 0. */
    fun onForeground(packageName: String?, nowMs: Long): Int {
        val previous = last
        last = packageName
        if (packageName == null || packageName == previous) return 0
        val times = opens.getOrPut(packageName) { ArrayDeque() }
        times.addLast(nowMs)
        while (times.isNotEmpty() && times.first() <= nowMs - ReminderMath.REOPEN_WINDOW_MS) times.removeFirst()
        return times.size
    }
}

/**
 * The reminder engine: one place that decides whether a notification may be
 * posted (opt-in per kind, quiet hours, a daily cap, once per day/night/week),
 * so reminders never pile up. Time-based ones run in a 15 min worker; the
 * ones that watch the app in front run in BlockerService.
 */
object Reminders {
    const val LAUNCH_EXTRA = "focustrace_open"
    const val OPEN_CHECK_IN = "check_in"
    const val OPEN_REPORTS = "reports"
    private const val PREFS = "focustrace_reminders"
    private const val WORK_NAME = "focustrace_reminders"
    private const val CHANNEL_ID = "focustrace_reminders"
    private const val NOTIFICATION_BASE_ID = 7500
    private const val REOPEN_COOLDOWN_MS = 60 * 60_000L
    private const val USAGE_CHECK_EVERY_MS = 60 * 60_000L
    private const val WEEKLY_FROM_MINUTE = 18 * 60

    internal fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun settings(context: Context): ReminderSettings {
        migrateCheckIn(context)
        val p = prefs(context)
        val defaults = ReminderSettings()
        return ReminderSettings(
            enabled = ReminderKind.values().filter { p.getBoolean(it.key, false) }.toSet(),
            checkInMinute = p.getInt("checkInMinute", defaults.checkInMinute),
            usageUpPercent = p.getInt("usageUpPercent", defaults.usageUpPercent),
            bedtimeMinute = p.getInt("bedtimeMinute", defaults.bedtimeMinute),
            wakeMinute = p.getInt("wakeMinute", defaults.wakeMinute),
        )
    }

    fun saveSettings(context: Context, values: Map<*, *>) {
        val edit = prefs(context).edit()
        ReminderKind.values().forEach { kind ->
            (values[kind.key] as? Boolean)?.let { edit.putBoolean(kind.key, it) }
        }
        listOf("checkInMinute", "usageUpPercent", "bedtimeMinute", "wakeMinute").forEach { key ->
            (values[key] as? Number)?.let { edit.putInt(key, it.toInt()) }
        }
        edit.commit()
        apply(context)
    }

    /** Starts or stops the worker and the service to match the settings. */
    fun apply(context: Context) {
        val settings = settings(context)
        val work = WorkManager.getInstance(context.applicationContext)
        work.cancelUniqueWork(OLD_CHECK_IN_WORK)
        if (settings.enabled.any { !it.live }) {
            work.enqueueUniquePeriodicWork(
                WORK_NAME,
                ExistingPeriodicWorkPolicy.KEEP,
                PeriodicWorkRequestBuilder<ReminderWorker>(15, TimeUnit.MINUTES).build(),
            )
        } else {
            work.cancelUniqueWork(WORK_NAME)
        }
        BlockerService.sync(context)
    }

    fun needsService(context: Context) = settings(context).enabled.any { it.live }

    fun markCheckInSaved(context: Context) {
        prefs(context).edit().putString("checkInSavedDay", ReminderMath.dayKey(System.currentTimeMillis())).apply()
        cancel(context, ReminderKind.CheckIn)
    }

    fun markReflectionSaved(context: Context, weekKey: String) {
        prefs(context).edit().putString("reflectionSavedWeek", weekKey).apply()
        cancel(context, ReminderKind.WeeklyReflection)
    }

    /** The 15 min worker: check-in, usage up, wind down, weekly reflection. */
    fun runWorker(context: Context, nowMs: Long = System.currentTimeMillis()) {
        val s = settings(context)
        val p = prefs(context)
        val today = ReminderMath.dayKey(nowMs)
        val minute = ReminderMath.minuteOfDay(nowMs)

        if (s.on(ReminderKind.CheckIn) && minute >= s.checkInMinute &&
            p.getString("checkInSavedDay", null) != today &&
            p.getString("checkInPostedDay", null) != today
        ) {
            // The person picked this time, so quiet hours do not hold it.
            if (post(context, ReminderKind.CheckIn, R.string.check_in_title.str(context),
                    R.string.check_in_body.str(context), OPEN_CHECK_IN, nowMs, ignoreQuiet = true)
            ) p.edit().putString("checkInPostedDay", today).apply()
        }

        val week = ReminderMath.weekKey(nowMs)
        val sunday = Calendar.getInstance().apply { timeInMillis = nowMs }
            .get(Calendar.DAY_OF_WEEK) == Calendar.SUNDAY
        if (s.on(ReminderKind.WeeklyReflection) && sunday && minute >= WEEKLY_FROM_MINUTE &&
            p.getString("reflectionSavedWeek", null) != week &&
            p.getString("reflectionPostedWeek", null) != week
        ) {
            if (post(context, ReminderKind.WeeklyReflection, R.string.reminder_reflection_title.str(context),
                    R.string.reminder_reflection_body.str(context), OPEN_REPORTS, nowMs)
            ) p.edit().putString("reflectionPostedWeek", week).apply()
        }

        try {
            if (s.on(ReminderKind.UsageUp)) usageUp(context, s, nowMs)
            if (s.on(ReminderKind.WindDown)) windDown(context, s, nowMs)
        } catch (_: SecurityException) {
            // Usage access was revoked; nothing to compare.
        }
    }

    private fun usageUp(context: Context, s: ReminderSettings, nowMs: Long) {
        val p = prefs(context)
        val today = ReminderMath.dayKey(nowMs)
        if (p.getString("usageUpPostedDay", null) == today) return
        if (quiet(s, nowMs)) return
        // ponytail: 8 event queries, so at most hourly; cache per day if it shows in battery stats.
        if (nowMs - p.getLong("usageUpCheckedAt", 0L) < USAGE_CHECK_EVERY_MS) return
        p.edit().putLong("usageUpCheckedAt", nowMs).apply()
        val dayStart = UsageStats.startOfDayMillis(nowMs)
        val sinceStart = nowMs - dayStart
        val todayMs = screenTimeMs(context, dayStart, nowMs)
        val previous = (1..7).map { daysBack ->
            val start = Calendar.getInstance().apply {
                timeInMillis = dayStart
                add(Calendar.DAY_OF_YEAR, -daysBack)
            }.timeInMillis
            screenTimeMs(context, start, start + sinceStart)
        }
        val extra = ReminderMath.usageUpExtraMs(todayMs, previous, s.usageUpPercent) ?: return
        if (post(context, ReminderKind.UsageUp, R.string.reminder_usage_up_title.str(context),
                FocusTraceLocale.getString(context, R.string.reminder_usage_up_body,
                    duration(context, todayMs), duration(context, extra)), null, nowMs)
        ) p.edit().putString("usageUpPostedDay", today).apply()
    }

    private fun windDown(context: Context, s: ReminderSettings, nowMs: Long) {
        if (!quiet(s, nowMs)) return
        val p = prefs(context)
        val bedtime = ReminderMath.lastBedtimeMs(nowMs, s.bedtimeMinute)
        if (p.getLong("windDownPostedFor", 0L) == bedtime) return
        val intervals = UsageStats.foregroundIntervals(context, bedtime, nowMs)
        val total = intervals.sumOf { it.endedAtMs - it.startedAtMs }
        if (total < ReminderMath.WIND_DOWN_AFTER_MS) return
        val top = intervals.groupBy { it.packageName }
            .maxByOrNull { (_, list) -> list.sumOf { it.endedAtMs - it.startedAtMs } }!!.key
        if (post(context, ReminderKind.WindDown, R.string.reminder_wind_down_title.str(context),
                FocusTraceLocale.getString(context, R.string.reminder_wind_down_body,
                    duration(context, total), clock(context, bedtime), UsageStats.appLabelFor(context, top)),
                null, nowMs, ignoreQuiet = true)
        ) p.edit().putLong("windDownPostedFor", bedtime).apply()
    }

    /**
     * Called by BlockerService every tick. [opens] is the foreground app's
     * opens in the last 10 min when this tick is a new open, else 0.
     */
    internal fun serviceTick(
        context: Context,
        configuration: RestrictionConfiguration,
        foreground: String?,
        opens: Int,
        blocked: Boolean,
        nowMs: Long,
    ) {
        val s = settings(context)
        if (s.on(ReminderKind.ScheduleSoon)) scheduleSoon(context, s, configuration, nowMs)
        if (s.on(ReminderKind.RapidReopen) && foreground != null && !blocked &&
            opens >= ReminderMath.REOPEN_COUNT
        ) {
            val p = prefs(context)
            val key = "reopenPostedAt:$foreground"
            if (nowMs - p.getLong(key, 0L) < REOPEN_COOLDOWN_MS) return
            val name = UsageStats.appLabelFor(context, foreground)
            if (post(context, ReminderKind.RapidReopen,
                    FocusTraceLocale.getString(context, R.string.reminder_reopen_title, name),
                    FocusTraceLocale.getString(context, R.string.reminder_reopen_body, opens), null, nowMs)
            ) p.edit().putLong(key, nowMs).apply()
        }
    }

    private fun scheduleSoon(
        context: Context,
        s: ReminderSettings,
        configuration: RestrictionConfiguration,
        nowMs: Long,
    ) {
        val starting = configuration.rules
            .mapNotNull { rule -> ReminderMath.nextScheduleStartMs(rule, nowMs)?.let { it to rule } }
            .filter { it.first - nowMs <= ReminderMath.SCHEDULE_LEAD_MS }
        if (starting.isEmpty()) return
        val start = starting.minOf { it.first }
        val p = prefs(context)
        if (p.getLong("scheduleSoonFor", 0L) >= start) return
        // Marked even when quiet hours or the cap hold it, so it never retries late.
        p.edit().putLong("scheduleSoonFor", start).apply()
        val apps = starting.filter { it.first == start }.map { it.second.appName }.distinct()
        post(context, ReminderKind.ScheduleSoon,
            FocusTraceLocale.getString(context, R.string.reminder_schedule_title, clock(context, start)),
            FocusTraceLocale.getString(context, R.string.reminder_schedule_body, apps.joinToString(", ")),
            null, nowMs)
    }

    private fun quiet(s: ReminderSettings, nowMs: Long) =
        ReminderMath.inWindow(ReminderMath.minuteOfDay(nowMs), s.bedtimeMinute, s.wakeMinute)

    private fun screenTimeMs(context: Context, fromMs: Long, toMs: Long): Long =
        UsageStats.foregroundIntervals(context, fromMs, toMs).sumOf { it.endedAtMs - it.startedAtMs }

    /** Quiet hours and the daily cap, then the notification itself. */
    private fun post(
        context: Context,
        kind: ReminderKind,
        title: String,
        body: String,
        open: String?,
        nowMs: Long,
        ignoreQuiet: Boolean = false,
    ): Boolean {
        val s = settings(context)
        if (!ignoreQuiet && quiet(s, nowMs)) return false
        val p = prefs(context)
        val today = ReminderMath.dayKey(nowMs)
        val count = if (p.getString("capDay", null) == today) p.getInt("capCount", 0) else 0
        if (count >= ReminderMath.DAILY_CAP) return false

        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.deleteNotificationChannel(OLD_CHECK_IN_CHANNEL)
            manager.createNotificationChannel(
                NotificationChannel(CHANNEL_ID, R.string.reminders_channel_name.str(context),
                    NotificationManager.IMPORTANCE_DEFAULT),
            )
            Notification.Builder(context, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        val intent = Intent(context, MainActivity::class.java)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
        if (open != null) intent.putExtra(LAUNCH_EXTRA, open)
        val notification = builder
            .setSmallIcon(R.drawable.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(Notification.BigTextStyle().bigText(body))
            .setContentIntent(PendingIntent.getActivity(context, id(kind), intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE))
            .setAutoCancel(true)
            .build()
        return try {
            manager.notify(id(kind), notification)
            p.edit().putString("capDay", today).putInt("capCount", count + 1).apply()
            true
        } catch (_: SecurityException) {
            false // Notifications denied after a reminder was turned on.
        }
    }

    private fun cancel(context: Context, kind: ReminderKind) =
        (context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).cancel(id(kind))

    private fun id(kind: ReminderKind) = NOTIFICATION_BASE_ID + kind.ordinal

    private fun Int.str(context: Context) = FocusTraceLocale.getString(context, this)

    private fun duration(context: Context, ms: Long): String {
        val minutes = (ms / 60_000L).toInt()
        return if (minutes >= 60) {
            FocusTraceLocale.getString(context, R.string.awareness_hours_minutes, minutes / 60, minutes % 60)
        } else {
            FocusTraceLocale.getString(context, R.string.awareness_minutes, minutes)
        }
    }

    private fun clock(context: Context, ms: Long): String =
        android.text.format.DateFormat.getTimeFormat(context).format(java.util.Date(ms))

    /** Dev 94-98 had a lone 9 PM check-in reminder; keep its on/off state. */
    private const val OLD_CHECK_IN_WORK = "focustrace_check_in_reminder"
    private const val OLD_CHECK_IN_CHANNEL = "focustrace_daily_check_in"
    private fun migrateCheckIn(context: Context) {
        val p = prefs(context)
        if (p.getBoolean("migrated", false)) return
        val old = context.getSharedPreferences(RestrictionRules.PREFS_NAME, Context.MODE_PRIVATE)
        p.edit()
            .putBoolean(ReminderKind.CheckIn.key, old.getBoolean("check_in_reminder_enabled", false))
            .putBoolean("migrated", true)
            .commit()
    }
}

class ReminderWorker(appContext: Context, params: WorkerParameters) : Worker(appContext, params) {
    override fun doWork(): Result {
        Reminders.runWorker(applicationContext)
        return Result.success()
    }
}
