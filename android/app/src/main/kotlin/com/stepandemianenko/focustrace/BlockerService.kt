package com.stepandemianenko.focustrace

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.Button
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.LinearLayout
import android.widget.TextView
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import kotlin.math.absoluteValue

class BlockerService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private val tickRunnable = object : Runnable {
        override fun run() {
            tick()
            handler.postDelayed(this, POLL_INTERVAL_MS)
        }
    }

    private lateinit var windowManager: WindowManager
    private var configuration = RestrictionConfiguration()
    private val configurationCache = RestrictionConfigurationCache()
    private var overlayView: View? = null
    private var overlayAppKey: String? = null
    private var nudgeView: View? = null
    private var pendingNudge: PreferredNudge? = null
    private var nudgeForeground: String? = null
    private val nudgeSchedule = NudgeSchedule()
    private val hideNudge = Runnable { removeNudge() }
    private var lastBlockedAppKey: String? = null
    private var dayKey: String = ""
    private val warnedDailyLimitKeys = mutableSetOf<String>()
    private val usageState = UsageStats.IncrementalState()

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        createNotificationChannels()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        configuration = loadConfiguration()
        if (configuration.isEmpty) {
            stopSelf()
            return START_NOT_STICKY
        }
        dayKey = currentDayKey(System.currentTimeMillis())
        startForegroundCompat()
        handler.removeCallbacks(tickRunnable)
        handler.post(tickRunnable)
        return START_STICKY
    }

    override fun onDestroy() {
        handler.removeCallbacks(tickRunnable)
        usageState.invalidate()
        removeOverlay()
        removeNudge()
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun tick() {
        val performance = BlockerPerformance.startTick(this)
        val queryMetrics = performance?.let { UsageStats.QueryMetrics() }
        try {
            // Only an open, unblocked app near its preferred limit sets pendingNudge.
            pendingNudge = null
            nudgeForeground = null
            tick(performance, queryMetrics)
            val nudge = pendingNudge
            if (nudge == null) removeNudge()
            if (nudgeSchedule.isDue(nudgeForeground, nudge, System.currentTimeMillis())) showNudge(nudge!!)
        } finally {
            performance?.finish(queryMetrics)
        }
    }

    private fun tick(
        performance: BlockerPerformance.Tick?,
        queryMetrics: UsageStats.QueryMetrics?,
    ) {
        val latestConfiguration = loadConfiguration()
        if (latestConfiguration.isEmpty) {
            usageState.invalidate()
            stopSelf()
            return
        }
        configuration = latestConfiguration

        val now = System.currentTimeMillis()
        val currentDay = currentDayKey(now)
        if (currentDay != dayKey) {
            dayKey = currentDay
            warnedDailyLimitKeys.clear()
        }

        if (!FocusTracePermissions.hasOverlayPermission(this) ||
            !FocusTracePermissions.hasUsageAccess(this)
        ) {
            usageState.invalidate()
            lastBlockedAppKey = null
            removeOverlay()
            return
        }

        val packageNames = configuration.appKeys
        val snapshot = try {
            UsageStats.incrementalBlockerSnapshot(
                context = this,
                dayStartMs = UsageStats.startOfDayMillis(now),
                nowMs = now,
                packageNames = packageNames,
                state = usageState,
                metrics = queryMetrics,
            )
        } catch (_: SecurityException) {
            usageState.invalidate()
            lastBlockedAppKey = null
            removeOverlay()
            return
        }
        val usageSeconds = snapshot.usageMs.mapValues { it.value / 1000L }
        maybeNotifyDailyLimitWarnings(usageSeconds, now)

        val foregroundPackage = snapshot.currentForegroundPackage
        nudgeForeground = foregroundPackage

        // Our own block screen (TikTok path) is foreground while active.
        if (foregroundPackage == null || foregroundPackage == packageName) {
            lastBlockedAppKey = null
            removeOverlay()
            return
        }

        var reasons = emptyList<BlockReason>()
        val decide = {
            reasons = configuration.blockReasons(foregroundPackage, now, usageSeconds)
        }
        if (performance == null) {
            decide()
        } else {
            performance.measureDecision(queryMetrics?.latestForegroundEventMs, decide)
        }
        if (reasons.isEmpty()) {
            lastBlockedAppKey = null
            removeOverlay()
            pendingNudge = configuration.preferredNudge(foregroundPackage, usageSeconds)
            return
        }

        val first = reasons.first()
        val blockedAppName = first.rule?.appName
            ?: first.routine?.apps?.firstOrNull { it.appKey == foregroundPackage }?.appName
            ?: foregroundPackage
        val eventReason = first.eventName
        // Every active reason is listed, so lifting one never looks like the
        // whole explanation. The app opens again only after the last one ends.
        val reason = reasons.joinToString("\n", transform = ::reasonFor)
        val untilMs = if (reasons.any { it.untilMs == null }) null else reasons.maxOf { it.untilMs!! }

        if (lastBlockedAppKey != foregroundPackage) {
            lastBlockedAppKey = foregroundPackage
            RestrictionEventStore.recordBlocked(
                this,
                appKey = foregroundPackage,
                appName = blockedAppName,
                reason = eventReason,
                occurredAtMs = now,
            )
        }

        if (foregroundPackage in TIKTOK_PACKAGES) {
            // TikTok autoplays video; only a real foreground activity pauses it.
            removeOverlay()
            BlockActivity.start(
                this,
                appKey = foregroundPackage,
                appName = blockedAppName,
                reason = reason,
                untilMs = untilMs,
                performance = performance?.presentation(
                    BlockerPerformance.Action.BlockActivity,
                    queryMetrics?.latestForegroundEventMs,
                ),
            )
        } else {
            showOverlay(
                appKey = foregroundPackage,
                appName = blockedAppName,
                reason = reason,
                untilMs = untilMs,
                performance = performance?.presentation(
                    BlockerPerformance.Action.Overlay,
                    queryMetrics?.latestForegroundEventMs,
                ),
            )
        }
    }

    private fun loadConfiguration(): RestrictionConfiguration {
        val json = getSharedPreferences(RestrictionRules.PREFS_NAME, Context.MODE_PRIVATE)
            .getString(RestrictionRules.PREFS_RULES_KEY, null)
        return configurationCache.at(json, System.currentTimeMillis())
    }

    private fun maybeNotifyDailyLimitWarnings(
        usageSeconds: Map<String, Long>,
        now: Long,
    ) {
        for (rule in configuration.rules) {
            if (rule.type != RestrictionRuleType.DailyLimit) continue
            val limitSeconds = (rule.limitMinutes ?: continue) * 60L
            val usedSeconds = usageSeconds[rule.appKey] ?: 0L
            val remainingSeconds = limitSeconds - usedSeconds
            val key = "${dayKey}:${rule.appKey}:${rule.limitMinutes}"
            if (remainingSeconds in 1..WARNING_LEAD_SECONDS &&
                !warnedDailyLimitKeys.contains(key)
            ) {
                warnedDailyLimitKeys.add(key)
                showWarningNotification(rule, remainingSeconds, now)
            }
        }
        for (routine in configuration.routines) {
            val limitSeconds = routine.limitMinutes * 60L
            val remainingSeconds = limitSeconds - routine.usageSeconds(usageSeconds)
            val key = "${dayKey}:routine:${routine.id}:${routine.limitMinutes}"
            if (remainingSeconds in 1..WARNING_LEAD_SECONDS &&
                !warnedDailyLimitKeys.contains(key)
            ) {
                warnedDailyLimitKeys.add(key)
                showRoutineWarningNotification(routine, remainingSeconds, now)
            }
        }
    }

    private fun showWarningNotification(
        rule: RestrictionRule,
        remainingSeconds: Long,
        now: Long,
    ) {
        val minutes = (remainingSeconds / 60L).coerceAtLeast(1L)
        val notification = notificationBuilder(WARNING_CHANNEL_ID)
            .setContentTitle(
                FocusTraceLocale.getString(
                    this,
                    R.string.restriction_warning_title,
                    rule.appName,
                )
            )
            .setContentText(
                FocusTraceLocale.getQuantityString(
                    this,
                    R.plurals.restriction_warning_minutes,
                    minutes.toInt(),
                    minutes,
                )
            )
            .setSmallIcon(R.drawable.ic_launcher)
            .setWhen(now)
            .setAutoCancel(true)
            .build()

        try {
            (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager)
                .notify(WARNING_NOTIFICATION_BASE_ID + rule.appKey.hashCode().absoluteValue, notification)
        } catch (_: SecurityException) {
            // Android 13+ may deny POST_NOTIFICATIONS; blocking still works.
        }
    }

    private fun showRoutineWarningNotification(
        routine: RoutineLimit,
        remainingSeconds: Long,
        now: Long,
    ) {
        val minutes = (remainingSeconds / 60L).coerceAtLeast(1L)
        val notification = notificationBuilder(WARNING_CHANNEL_ID)
            .setContentTitle(
                FocusTraceLocale.getString(
                    this,
                    R.string.restriction_routine_warning_title,
                    routine.name,
                )
            )
            .setContentText(
                FocusTraceLocale.getQuantityString(
                    this,
                    R.plurals.restriction_warning_minutes,
                    minutes.toInt(),
                    minutes,
                )
            )
            .setSmallIcon(R.drawable.ic_launcher)
            .setWhen(now)
            .setAutoCancel(true)
            .build()

        try {
            (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager)
                .notify(
                    WARNING_NOTIFICATION_BASE_ID + routine.id.hashCode().absoluteValue,
                    notification,
                )
        } catch (_: SecurityException) {
            // Android 13+ may deny POST_NOTIFICATIONS; blocking still works.
        }
    }

    private fun showOverlay(
        appKey: String,
        appName: String,
        reason: String,
        untilMs: Long?,
        performance: BlockerPerformance.Presentation?,
    ) {
        if (overlayView != null && overlayAppKey == appKey) return
        removeOverlay()
        if (!FocusTracePermissions.hasOverlayPermission(this)) return

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(48, 48, 48, 48)
            setBackgroundColor(Color.argb(244, 7, 10, 16))
        }

        val icon = ImageView(this).apply {
            try {
                setImageDrawable(packageManager.getApplicationIcon(appKey))
            } catch (_: Exception) {
                setImageResource(R.drawable.ic_launcher)
            }
            adjustViewBounds = true
            maxWidth = 128
            maxHeight = 128
        }
        root.addView(icon)

        root.addView(TextView(this).apply {
            text = appName
            setTextColor(Color.WHITE)
            textSize = 24f
            gravity = Gravity.CENTER
            setPadding(0, 24, 0, 8)
        })
        root.addView(TextView(this).apply {
            text = reason
            setTextColor(Color.rgb(219, 226, 239))
            textSize = 16f
            gravity = Gravity.CENTER
        })
        if (untilMs != null) {
            root.addView(TextView(this).apply {
                text = FocusTraceLocale.getString(
                    this@BlockerService,
                    R.string.restriction_until,
                    clock(untilMs),
                )
                setTextColor(Color.rgb(156, 169, 190))
                textSize = 14f
                gravity = Gravity.CENTER
                setPadding(0, 8, 0, 24)
            })
        }
        root.addView(
            Button(this).apply {
                text = FocusTraceLocale.getString(
                    this@BlockerService,
                    R.string.restriction_leave,
                )
                setOnClickListener {
                    startActivity(
                        Intent(Intent.ACTION_MAIN)
                            .addCategory(Intent.CATEGORY_HOME)
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    )
                    removeOverlay()
                }
            },
            LinearLayout.LayoutParams(
                resources.displayMetrics.widthPixels / 2,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            ).apply { gravity = Gravity.CENTER_HORIZONTAL },
        )
        BlockerPerformance.logFirstDraw(root, performance)

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            overlayType(),
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.CENTER
        }

        try {
            windowManager.addView(root, params)
            root.playBlockHaptic()
            overlayView = root
            overlayAppKey = appKey
        } catch (_: Exception) {
            overlayView = null
            overlayAppKey = null
        }
    }

    private fun removeOverlay() {
        val view = overlayView ?: return
        try {
            windowManager.removeView(view)
        } catch (_: Exception) {
        } finally {
            overlayView = null
            overlayAppKey = null
        }
    }

    private fun overlayType(): Int =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

    /** A soft edge glow and a time label that fade away; touches pass through. */
    private fun showNudge(nudge: PreferredNudge) {
        removeNudge()
        val density = resources.displayMetrics.density
        val color = if (nudge.red) NUDGE_RED_COLOR else NUDGE_AMBER_COLOR
        val glowSize = (NUDGE_GLOW_DP * density).toInt()
        // Drawn fully opaque from the first frame. While FocusTrace is in the
        // background its process gets no further frames, so an in-app fade
        // never progressed and the nudge stayed invisible. The system fades
        // the window in and out instead (see nudgeParams).
        val root = FrameLayout(this)
        for ((gravity, orientation) in listOf(
            Gravity.TOP to GradientDrawable.Orientation.TOP_BOTTOM,
            Gravity.BOTTOM to GradientDrawable.Orientation.BOTTOM_TOP,
            Gravity.LEFT to GradientDrawable.Orientation.LEFT_RIGHT,
            Gravity.RIGHT to GradientDrawable.Orientation.RIGHT_LEFT,
        )) {
            val isHorizontal = gravity == Gravity.TOP || gravity == Gravity.BOTTOM
            root.addView(
                View(this).apply {
                    background = GradientDrawable(orientation, intArrayOf(color, Color.TRANSPARENT))
                },
                FrameLayout.LayoutParams(
                    if (isHorizontal) FrameLayout.LayoutParams.MATCH_PARENT else glowSize,
                    if (isHorizontal) glowSize else FrameLayout.LayoutParams.MATCH_PARENT,
                    gravity,
                ),
            )
        }
        root.addView(
            TextView(this).apply {
                val minutes = nudge.minutesLeft
                text = if (minutes == 0) {
                    FocusTraceLocale.getString(this@BlockerService, R.string.preferred_nudge_reached)
                } else {
                    FocusTraceLocale.getQuantityString(
                        this@BlockerService,
                        if (minutes > 0) {
                            R.plurals.preferred_nudge_minutes_left
                        } else {
                            R.plurals.preferred_nudge_minutes_over
                        },
                        kotlin.math.abs(minutes),
                        kotlin.math.abs(minutes).toLong(),
                    )
                }
                setTextColor(Color.WHITE)
                textSize = 14f
                val padding = (10 * density).toInt()
                setPadding(padding * 2, padding, padding * 2, padding)
                background = GradientDrawable().apply {
                    setColor(Color.argb(220, 13, 17, 26))
                    setStroke(density.toInt().coerceAtLeast(1), color)
                    cornerRadius = 24 * density
                }
            },
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.WRAP_CONTENT,
                FrameLayout.LayoutParams.WRAP_CONTENT,
                Gravity.TOP or Gravity.CENTER_HORIZONTAL,
            ).apply { topMargin = (NUDGE_LABEL_TOP_DP * density).toInt() },
        )
        try {
            windowManager.addView(root, nudgeParams())
        } catch (_: Exception) {
            return
        }
        nudgeView = root
        if (nudge.red) playRedNudgeHaptic()
        // On the handler: no frame or animation is needed to take it down.
        handler.postDelayed(hideNudge, NUDGE_HOLD_MS)
    }

    private fun removeNudge() {
        handler.removeCallbacks(hideNudge)
        val view = nudgeView ?: return
        nudgeView = null
        try {
            windowManager.removeView(view)
        } catch (_: Exception) {
        }
    }

    private fun nudgeParams() = WindowManager.LayoutParams(
        WindowManager.LayoutParams.MATCH_PARENT,
        WindowManager.LayoutParams.MATCH_PARENT,
        overlayType(),
        WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
            WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
            WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
        PixelFormat.TRANSLUCENT,
    ).apply {
        // Android 12+ drops touches under an overlay more opaque than 0.8.
        alpha = NUDGE_WINDOW_ALPHA
        // A system fade, run by the window manager rather than this process.
        windowAnimations = android.R.style.Animation_Toast
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            layoutInDisplayCutoutMode =
                WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
        }
    }

    private fun startForegroundCompat() {
        val notification = notificationBuilder(SERVICE_CHANNEL_ID)
            .setContentTitle(
                FocusTraceLocale.getString(
                    this,
                    R.string.restriction_service_notification_title,
                )
            )
            .setContentText(
                FocusTraceLocale.getString(
                    this,
                    R.string.restriction_service_notification_body,
                )
            )
            .setSmallIcon(R.drawable.ic_launcher)
            .setOngoing(true)
            .build()

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                startForeground(
                    SERVICE_NOTIFICATION_ID,
                    notification,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
                )
            } else {
                startForeground(SERVICE_NOTIFICATION_ID, notification)
            }
        } catch (_: SecurityException) {
            stopSelf()
        }
    }

    private fun notificationBuilder(channelId: String): Notification.Builder {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, channelId)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
    }

    private fun createNotificationChannels() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val notificationManager =
            getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        notificationManager.createNotificationChannel(
            NotificationChannel(
                SERVICE_CHANNEL_ID,
                FocusTraceLocale.getString(
                    this,
                    R.string.restriction_service_channel_name,
                ),
                NotificationManager.IMPORTANCE_MIN,
            ).apply {
                setShowBadge(false)
            }
        )
        notificationManager.createNotificationChannel(
            NotificationChannel(
                WARNING_CHANNEL_ID,
                FocusTraceLocale.getString(
                    this,
                    R.string.restriction_warning_channel_name,
                ),
                NotificationManager.IMPORTANCE_DEFAULT,
            )
        )
    }

    private fun reasonFor(reason: BlockReason): String {
        val until = reason.untilMs?.let(::clock) ?: ""
        val routineName = reason.routine?.name ?: ""
        return when (reason.kind) {
            BlockReason.Kind.BlockNow -> FocusTraceLocale.getString(
                this,
                R.string.restriction_reason_block_now_until,
                until,
            )
            BlockReason.Kind.DailyLimit -> FocusTraceLocale.getString(
                this,
                R.string.restriction_reason_daily_app_limit,
            )
            BlockReason.Kind.Schedule -> FocusTraceLocale.getString(
                this,
                R.string.restriction_reason_schedule_until,
                until,
            )
            BlockReason.Kind.RoutineBlock -> FocusTraceLocale.getString(
                this,
                R.string.restriction_reason_routine,
            )
            BlockReason.Kind.RoutineShared -> FocusTraceLocale.getString(
                this,
                R.string.restriction_reason_routine_shared,
                routineName,
            )
            BlockReason.Kind.RoutineApp -> FocusTraceLocale.getString(
                this,
                R.string.restriction_reason_routine_app,
                routineName,
            )
        }
    }

    private fun clock(ms: Long): String {
        return SimpleDateFormat("HH:mm", Locale.getDefault()).format(ms)
    }

    private fun currentDayKey(nowMs: Long): String {
        val calendar = Calendar.getInstance().apply { timeInMillis = nowMs }
        return "${calendar.get(Calendar.YEAR)}-${calendar.get(Calendar.DAY_OF_YEAR)}"
    }

    private companion object {
        const val POLL_INTERVAL_MS = 1000L
        const val WARNING_LEAD_SECONDS = 5 * 60L
        const val SERVICE_CHANNEL_ID = "focustrace_restriction_service"
        const val WARNING_CHANNEL_ID = "focustrace_restriction_warnings"
        const val SERVICE_NOTIFICATION_ID = 7301
        const val WARNING_NOTIFICATION_BASE_ID = 7400
        const val NUDGE_WINDOW_ALPHA = 0.75f
        const val NUDGE_GLOW_DP = 32
        const val NUDGE_LABEL_TOP_DP = 48
        const val NUDGE_HOLD_MS = 3000L
        const val NUDGE_AMBER_COLOR = 0xFFFFB74D.toInt()
        const val NUDGE_RED_COLOR = 0xFFE53935.toInt()
        val TIKTOK_PACKAGES = setOf(
            "com.zhiliaoapp.musically",
            "com.ss.android.ugc.trill",
        )
    }
}
