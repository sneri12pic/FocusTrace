package com.stepandemianenko.focustrace

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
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
    private var pendingAwarenessTime: AwarenessTime? = null
    private var nudgeAppKey: String? = null
    private var leaveButtonView: View? = null
    private var nudgeForeground: String? = null

    /** The app in front is past its preferred limit today (set each tick). */
    private var breakOverPreferred = false
    private val nudgeSchedule = NudgeSchedule()
    private val hideNudge = Runnable { removeNudge() }
    private val hideLeaveButton = Runnable { removeLeaveButton() }
    private var lastBlockedAppKey: String? = null
    private var dayKey: String = ""
    private val warnedDailyLimitKeys = mutableSetOf<String>()
    private val usageState = UsageStats.IncrementalState()
    private var breakSession: ContinuousSession? = null
    private var breakSessionSavedAtMs = 0L
    private var breakReturnedAtMs = 0L
    private var breakProgressPostedAtMs = 0L

    override fun onCreate() {
        super.onCreate()
        windowManager = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        createNotificationChannels()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        configuration = loadConfiguration()
        if (!shouldRun(this, configuration)) {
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
        breakSession?.let { TakeABreak.saveSession(this, it) }
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun tick() {
        val performance = BlockerPerformance.startTick(this)
        val queryMetrics = performance?.let { UsageStats.QueryMetrics() }
        try {
            // Only an open, unblocked app near its preferred limit sets pendingNudge.
            pendingNudge = null
            pendingAwarenessTime = null
            breakOverPreferred = false
            nudgeForeground = null
            tick(performance, queryMetrics)
            val nudge = pendingNudge
            // Leaving the app (or a hard block taking over) takes it down at once.
            if (nudge == null || nudge.appKey != nudgeAppKey) removeNudge()
            if (nudgeSchedule.isDue(nudgeForeground, nudge, System.currentTimeMillis())) {
                showNudge(nudge!!, pendingAwarenessTime.takeIf { nudgeSchedule.awareness })
            }
            takeABreakTick()
        } finally {
            performance?.finish(queryMetrics)
        }
    }

    private fun tick(
        performance: BlockerPerformance.Tick?,
        queryMetrics: UsageStats.QueryMetrics?,
    ) {
        val latestConfiguration = loadConfiguration()
        if (!shouldRun(this, latestConfiguration)) {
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
            breakOverPreferred = configuration.tightestPreferredLimit(foregroundPackage, usageSeconds)
                ?.let { it.secondsLeft(usageSeconds) <= 0 } == true
            pendingNudge = configuration.preferredNudge(foregroundPackage, usageSeconds)
            if (pendingNudge != null) {
                pendingAwarenessTime = configuration.tightestPreferredLimit(foregroundPackage, usageSeconds)
                    ?.let { AwarenessTime.of(it, usageSeconds) }
            }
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

    /**
     * Take a break, after blocking and preferred usage have had their turn
     * this tick. Lowest priority: anything they show, or are about to show,
     * defers it, and it is re-checked from scratch on the next tick.
     */
    private fun takeABreakTick() {
        val now = System.currentTimeMillis()
        val settings = TakeABreak.settings(this)
        val screenOn = (getSystemService(Context.POWER_SERVICE) as android.os.PowerManager).isInteractive &&
            !(getSystemService(Context.KEYGUARD_SERVICE) as android.app.KeyguardManager).isKeyguardLocked
        if (screenOn) TakeABreak.markScreenOn(this, now) else TakeABreak.markScreenOff(this, now)
        if (TakeABreak.takeCompletion(this, now)) {
            cancelBreakProgress()
            playBreakEndHaptic()
            if (settings.notifyOnComplete && !BreakActivity.isVisible) showBreakCompleteNotification(now)
        }
        if (TakeABreak.timerRunning(this, now)) showBreakProgress(now) else cancelBreakProgress()
        if (!settings.enabled) {
            breakSession = null
            return
        }
        val session = breakSession ?: TakeABreak.loadSession(this).also { breakSession = it }
        if (TakeABreak.sessionResetRequested) {
            TakeABreak.sessionResetRequested = false
            session.activeMs = 0L
            session.lastOnMs = now
        }
        // Only watched apps count; anywhere else pauses the session like a
        // screen-off, and 5 minutes away from them starts a new one.
        val inWatchedApp = nudgeForeground in TakeABreak.watchedApps(configuration, settings)
        val activeBefore = session.activeMs
        session.onTick(now, screenOn && inWatchedApp)
        if (session.activeMs < activeBefore) TakeABreak.onSessionReset(this)
        if (now - breakSessionSavedAtMs >= BREAK_SESSION_SAVE_MS) {
            breakSessionSavedAtMs = now
            TakeABreak.saveSession(this, session)
        }
        val due = session.activeMs >= TakeABreak.thresholdMs(settings, breakOverPreferred)
        // 5 minutes away answers an unanswered suggestion too.
        if (!due && TakeABreak.isPending(this)) TakeABreak.clearPending(this)
        if (screenOn && inWatchedApp && (TakeABreak.timerRunning(this, now) || TakeABreak.isPending(this))) {
            returnToBreak(now)
            return
        }
        if (!screenOn || !inWatchedApp || !due) return
        if (now < TakeABreak.snoozedUntil(this) || TakeABreak.isBreakRunning(this)) return
        // An app in its amber or red zone keeps pendingNudge set for as long as
        // it stays open; only a nudge actually on screen defers the break.
        if (overlayView != null || lastBlockedAppKey != null || nudgeView != null) return
        val foreground = nudgeForeground
        if (foreground == packageName || !FocusTracePermissions.hasOverlayPermission(this)) return
        val audioMode = (getSystemService(Context.AUDIO_SERVICE) as android.media.AudioManager).mode
        if (TakeABreak.isCriticalMoment(foreground, audioMode)) return
        TakeABreak.markSuggested(this, session.activeMs, now)
        BreakActivity.start(this)
    }

    /**
     * An app opened while the break timer runs, or while a suggestion waits
     * for an answer, brings the break screen back on top. Nothing is blocked: End break is one tap away. The home screen
     * and critical moments are left alone.
     */
    private fun returnToBreak(now: Long) {
        val foreground = nudgeForeground ?: return
        if (BreakActivity.isVisible || foreground == packageName || foreground == homePackage()) return
        if (overlayView != null || lastBlockedAppKey != null || nudgeView != null) return
        if (now - breakReturnedAtMs < BREAK_RETURN_RETRY_MS) return
        val audioMode = (getSystemService(Context.AUDIO_SERVICE) as android.media.AudioManager).mode
        if (TakeABreak.isCriticalMoment(foreground, audioMode)) return
        breakReturnedAtMs = now
        BreakActivity.start(this)
    }

    private fun homePackage(): String? = packageManager.resolveActivity(
        Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_HOME),
        PackageManager.MATCH_DEFAULT_ONLY,
    )?.activityInfo?.packageName

    /**
     * The running break in the notification shade: a countdown that ticks by
     * itself and a progress bar in the theme's main colour, refreshed every
     * few seconds (Android rate-limits faster updates).
     */
    private fun showBreakProgress(now: Long) {
        if (now - breakProgressPostedAtMs < BREAK_PROGRESS_REFRESH_MS) return
        val (start, end) = TakeABreak.breakWindow(this) ?: return
        breakProgressPostedAtMs = now
        val total = ((end - start) / 1000).toInt()
        val done = ((now - start) / 1000).toInt().coerceIn(0, total)
        val builder = notificationBuilder(BREAK_RUNNING_CHANNEL_ID)
            .setContentTitle(FocusTraceLocale.getString(this, R.string.break_running_title))
            .setContentText(FocusTraceLocale.getString(this, R.string.break_running_body))
            .setContentIntent(BreakActivity.notificationIntent(this))
            .setSmallIcon(R.drawable.ic_launcher)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setWhen(end)
            .setShowWhen(true)
            .setUsesChronometer(true)
            .setCategory(Notification.CATEGORY_PROGRESS)
            .setGroup(BREAK_RUNNING_CHANNEL_ID) // its own group: never folded with the service one
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) builder.setChronometerCountDown(true)
        val color = TakeABreak.breakColor(this)
        color?.let(builder::setColor)
        if (color != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val views = android.widget.RemoteViews(packageName, R.layout.notification_break_progress).apply {
                setTextViewText(R.id.break_title, FocusTraceLocale.getString(this@BlockerService, R.string.break_running_title))
                setTextViewText(R.id.break_body, FocusTraceLocale.getString(this@BlockerService, R.string.break_running_body))
                setProgressBar(R.id.break_progress, total, done, false)
                val tint = android.content.res.ColorStateList.valueOf(color)
                setColorStateList(R.id.break_progress, "setProgressTintList", tint)
                setColorStateList(
                    R.id.break_progress,
                    "setProgressBackgroundTintList",
                    tint.withAlpha(0x40),
                )
            }
            builder.setStyle(Notification.DecoratedCustomViewStyle())
                .setCustomContentView(views)
                .setCustomBigContentView(views)
        } else {
            builder.setProgress(total, done, false) // the stock bar, in the system's colour
        }
        (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager)
            .notify(BreakActivity.BREAK_RUNNING_NOTIFICATION_ID, builder.build())
    }

    private fun cancelBreakProgress() {
        if (breakProgressPostedAtMs == 0L) return
        breakProgressPostedAtMs = 0L
        (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager)
            .cancel(BreakActivity.BREAK_RUNNING_NOTIFICATION_ID)
    }

    private fun showBreakCompleteNotification(now: Long) {
        val notification = notificationBuilder(BREAK_CHANNEL_ID)
            .setContentTitle(FocusTraceLocale.getString(this, R.string.break_complete_title))
            .setContentText(FocusTraceLocale.getString(this, R.string.break_complete_body))
            .setContentIntent(BreakActivity.notificationIntent(this))
            .setSmallIcon(R.drawable.ic_launcher)
            .setWhen(now)
            .setAutoCancel(true)
            .build()
        try {
            (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager)
                .notify(BreakActivity.BREAK_NOTIFICATION_ID, notification)
        } catch (_: SecurityException) {
            // Notifications denied: the break screen still says it is over.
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

    /**
     * A soft edge glow and a time label that fade away; touches pass through.
     * On opening the app, [awareness] swaps the label for the central icon and
     * usage lines, and in red adds a Leave now button in its own small window.
     */
    private fun showNudge(nudge: PreferredNudge, awareness: AwarenessTime?) {
        removeNudge()
        val density = resources.displayMetrics.density
        val color = if (nudge.red) NUDGE_RED_COLOR else NUDGE_AMBER_COLOR
        val glowSize = (NUDGE_GLOW_DP * density).toInt()
        // Drawn fully opaque from the first frame. While FocusTrace is in the
        // background its process gets no further frames, so an in-app fade
        // never progressed and the nudge stayed invisible. The system fades
        // the window in and out instead (see nudgeParams).
        val root = FrameLayout(this)
        val edges = mutableListOf<View>()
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
                    edges += this
                },
                FrameLayout.LayoutParams(
                    if (isHorizontal) FrameLayout.LayoutParams.MATCH_PARENT else glowSize,
                    if (isHorizontal) glowSize else FrameLayout.LayoutParams.MATCH_PARENT,
                    gravity,
                ),
            )
        }
        val palette = awareness?.let { AwarenessPalette.of(nudge.red, isAppThemeDark()) }
        val content = awareness?.let { awarenessCard(it, nudge.red, palette!!) }
        if (content != null) {
            root.addView(content, FrameLayout.LayoutParams(
                awarenessCardWidth(),
                FrameLayout.LayoutParams.WRAP_CONTENT,
                Gravity.CENTER,
            ))
        } else root.addView(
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
        nudgeAppKey = nudge.appKey
        if (nudge.red) playRedNudgeHaptic()
        var windowHoldMs = NUDGE_HOLD_MS
        if (content != null) {
            val contentHoldMs = if (nudge.red) AWARENESS_RED_HOLD_MS else AWARENESS_AMBER_HOLD_MS
            content.alpha = 0f
            content.animate().alpha(1f).setDuration(AWARENESS_FADE_IN_MS).withEndAction {
                content.animate().alpha(0f).setStartDelay(contentHoldMs).setDuration(AWARENESS_FADE_OUT_MS)
            }
            if (contentHoldMs + AWARENESS_FADE_OUT_MS > windowHoldMs) {
                // The border keeps its own time; only the content stays longer.
                for (edge in edges) {
                    edge.animate().alpha(0f).setStartDelay(NUDGE_HOLD_MS).setDuration(AWARENESS_FADE_OUT_MS)
                }
                windowHoldMs = AWARENESS_FADE_IN_MS + contentHoldMs + AWARENESS_FADE_OUT_MS
            }
            if (nudge.red) {
                showLeaveButton(content, palette!!)
                handler.postDelayed(hideLeaveButton, AWARENESS_FADE_IN_MS + contentHoldMs)
            }
        }
        // On the handler: no frame or animation is needed to take it down.
        handler.postDelayed(hideNudge, windowHoldMs)
    }

    /**
     * The awareness card: icon, time line and usage line on a softly tinted
     * surface; in red, room below for Leave now. It sits in the touch-through
     * nudge window, so it never takes a tap.
     */
    private fun awarenessCard(time: AwarenessTime, red: Boolean, palette: AwarenessPalette): LinearLayout {
        val density = resources.displayMetrics.density
        fun text(size: Float, color: Int, medium: Boolean) = TextView(this).apply {
            textSize = size
            setTextColor(color)
            gravity = Gravity.CENTER
            if (medium) typeface = android.graphics.Typeface.create("sans-serif-medium", android.graphics.Typeface.NORMAL)
        }
        return LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER_HORIZONTAL
            val padding = (AWARENESS_CARD_PADDING_DP * density).toInt()
            setPadding(padding, padding, padding, padding)
            background = GradientDrawable().apply {
                setColor(palette.surface)
                setStroke(density.toInt().coerceAtLeast(1), palette.border)
                cornerRadius = AWARENESS_CARD_RADIUS_DP * density
            }
            elevation = AWARENESS_CARD_ELEVATION_DP * density
            val iconSize = (AWARENESS_ICON_DP * density).toInt()
            addView(
                ImageView(this@BlockerService).apply {
                    setImageResource(if (red) R.drawable.ic_awareness_lock else R.drawable.ic_awareness_clock)
                    setColorFilter(palette.accent)
                },
                LinearLayout.LayoutParams(iconSize, iconSize).apply { bottomMargin = (12 * density).toInt() },
            )
            val fullWidth = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT,
            )
            addView(text(23f, palette.text, medium = true).apply { text = awarenessPrimary(time) }, fullWidth)
            addView(
                text(14f, palette.secondaryText, medium = false).apply {
                    text = FocusTraceLocale.getString(
                        this@BlockerService,
                        R.string.awareness_used,
                        time.usedMinutes,
                        time.limitMinutes,
                    )
                },
                LinearLayout.LayoutParams(fullWidth).apply { topMargin = (2 * density).toInt() },
            )
            if (red) {
                // The button itself lives in its own touchable window; this
                // empty slot holds its place inside the card.
                addView(View(this@BlockerService), LinearLayout.LayoutParams(
                    1,
                    (AWARENESS_BUTTON_HEIGHT_DP * density).toInt(),
                ).apply { topMargin = (AWARENESS_BUTTON_GAP_DP * density).toInt() })
            }
        }
    }

    private fun awarenessCardWidth(): Int {
        val metrics = resources.displayMetrics
        return minOf(
            (metrics.widthPixels * AWARENESS_CARD_WIDTH_FRACTION).toInt(),
            (AWARENESS_CARD_MAX_WIDTH_DP * metrics.density).toInt(),
        )
    }

    /**
     * Whether the theme picked in FocusTrace is a dark one. Read from the
     * Flutter settings table only when a card shows (at most once per app per
     * cooldown); any failure falls back to Midnight, the default dark theme.
     */
    private fun isAppThemeDark(): Boolean = try {
        android.database.sqlite.SQLiteDatabase.openDatabase(
            getDatabasePath(FLUTTER_DATABASE).path,
            null,
            android.database.sqlite.SQLiteDatabase.OPEN_READONLY,
        ).use { db ->
            db.rawQuery("SELECT value FROM settings WHERE key = 'app_theme'", null).use { cursor ->
                if (cursor.moveToFirst()) cursor.getString(0) !in LIGHT_THEMES else true
            }
        }
    } catch (_: Exception) {
        true
    }

    private fun awarenessPrimary(time: AwarenessTime): String {
        fun duration(): String {
            val hours = time.minutes / 60
            val minutes = time.minutes % 60
            return when {
                hours == 0L -> FocusTraceLocale.getString(this, R.string.awareness_minutes, minutes)
                minutes == 0L -> FocusTraceLocale.getString(this, R.string.awareness_hours, hours)
                else -> FocusTraceLocale.getString(this, R.string.awareness_hours_minutes, hours, minutes)
            }
        }
        return when (time.kind) {
            AwarenessTime.Kind.Left -> FocusTraceLocale.getString(this, R.string.awareness_left, duration())
            AwarenessTime.Kind.UnderAMinuteLeft ->
                FocusTraceLocale.getString(this, R.string.awareness_under_a_minute_left)
            AwarenessTime.Kind.Reached -> FocusTraceLocale.getString(this, R.string.awareness_reached)
            AwarenessTime.Kind.UnderAMinuteOver ->
                FocusTraceLocale.getString(this, R.string.awareness_under_a_minute_over)
            AwarenessTime.Kind.Over -> FocusTraceLocale.getString(this, R.string.awareness_over, duration())
        }
    }

    /**
     * Leave now in a window just the button's size, so it is the only place
     * the overlay takes touches; everywhere else reaches the app underneath.
     */
    private fun showLeaveButton(content: View, palette: AwarenessPalette) {
        val density = resources.displayMetrics.density
        content.measure(
            View.MeasureSpec.makeMeasureSpec(awarenessCardWidth(), View.MeasureSpec.EXACTLY),
            View.MeasureSpec.makeMeasureSpec(0, View.MeasureSpec.UNSPECIFIED),
        )
        val buttonHeight = (AWARENESS_BUTTON_HEIGHT_DP * density).toInt()
        val button = TextView(this).apply {
            text = FocusTraceLocale.getString(this@BlockerService, R.string.awareness_leave_now)
            setTextColor(palette.text)
            textSize = 15f
            typeface = android.graphics.Typeface.create("sans-serif-medium", android.graphics.Typeface.NORMAL)
            gravity = Gravity.CENTER
            minWidth = (AWARENESS_BUTTON_MIN_WIDTH_DP * density).toInt()
            val padding = (24 * density).toInt()
            setPadding(padding, 0, padding, 0)
            // Outline only: the card surface shows through, as in the mockup.
            background = GradientDrawable().apply {
                setColor(Color.TRANSPARENT)
                setStroke((1.2f * density).toInt().coerceAtLeast(1), palette.accent)
                cornerRadius = buttonHeight / 2f
            }
            setOnClickListener {
                // The home screen, as the block overlay's Leave does. The app
                // keeps running; the cooldown already started when this showed.
                removeNudge()
                startActivity(
                    Intent(Intent.ACTION_MAIN)
                        .addCategory(Intent.CATEGORY_HOME)
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                )
            }
        }
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            buttonHeight,
            overlayType(),
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS,
            PixelFormat.TRANSLUCENT,
        ).apply {
            gravity = Gravity.CENTER
            // Drawn at the card's opacity so the two read as one piece.
            alpha = NUDGE_WINDOW_ALPHA
            // Same spot as the empty slot at the bottom of the centred card.
            y = content.measuredHeight / 2 - content.paddingBottom - buttonHeight / 2
            windowAnimations = android.R.style.Animation_Toast
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                layoutInDisplayCutoutMode =
                    WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
            }
        }
        try {
            windowManager.addView(button, params)
            leaveButtonView = button
        } catch (_: Exception) {
        }
    }

    private fun removeLeaveButton() {
        handler.removeCallbacks(hideLeaveButton)
        val view = leaveButtonView ?: return
        leaveButtonView = null
        try {
            windowManager.removeView(view)
        } catch (_: Exception) {
        }
    }

    private fun removeNudge() {
        handler.removeCallbacks(hideNudge)
        removeLeaveButton()
        nudgeAppKey = null
        val view = nudgeView ?: return
        nudgeView = null
        // Pending fades would otherwise hold the detached views until they end.
        (view as FrameLayout).run { for (i in 0 until childCount) getChildAt(i).animate().cancel() }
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
        notificationManager.deleteNotificationChannel(OLD_BREAK_CHANNEL_ID)
        notificationManager.createNotificationChannel(
            NotificationChannel(
                BREAK_CHANNEL_ID,
                FocusTraceLocale.getString(this, R.string.break_channel_name),
                NotificationManager.IMPORTANCE_DEFAULT,
            ).apply { enableVibration(false) }
        )
        notificationManager.createNotificationChannel(
            NotificationChannel(
                BREAK_RUNNING_CHANNEL_ID,
                FocusTraceLocale.getString(this, R.string.break_running_channel_name),
                // Default, not low: low folds it into the silent section with
                // the service notification, where the bar is hidden.
                NotificationManager.IMPORTANCE_DEFAULT,
            ).apply {
                setShowBadge(false)
                setSound(null, null)
                enableVibration(false)
            }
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

    companion object {
        /** Restrictions, preferred limits or Take a break need the service. */
        fun shouldRun(context: Context, configuration: RestrictionConfiguration): Boolean =
            !configuration.isEmpty || TakeABreak.settings(context).enabled

        /** Starts or stops the service to match what is configured now. */
        fun sync(context: Context) {
            val json = context.getSharedPreferences(RestrictionRules.PREFS_NAME, Context.MODE_PRIVATE)
                .getString(RestrictionRules.PREFS_RULES_KEY, null)
            val intent = Intent(context, BlockerService::class.java)
            if (shouldRun(context, RestrictionRules.parseConfiguration(json)) &&
                FocusTracePermissions.hasOverlayPermission(context) &&
                FocusTracePermissions.hasUsageAccess(context)
            ) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    context.startForegroundService(intent)
                } else {
                    context.startService(intent)
                }
            } else {
                context.stopService(intent)
            }
        }

        private const val POLL_INTERVAL_MS = 1000L
        private const val BREAK_SESSION_SAVE_MS = 60_000L
        private const val BREAK_RETURN_RETRY_MS = 3_000L
        private const val BREAK_PROGRESS_REFRESH_MS = 5_000L
        private const val BREAK_RUNNING_CHANNEL_ID = "focustrace_break_progress"
        private const val OLD_BREAK_CHANNEL_ID = "focustrace_take_a_break"
        // The end buzz is played directly (respecting Vibration in Settings),
        // so this channel stays silent of vibration; renamed from the first
        // dev builds' channel, which vibrated on its own.
        private const val BREAK_CHANNEL_ID = "focustrace_break_done"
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
        // Awareness content on opening an app; the cooldown is in RestrictionRules.
        const val AWARENESS_FADE_IN_MS = 200L
        const val AWARENESS_FADE_OUT_MS = 300L
        const val AWARENESS_AMBER_HOLD_MS = 2000L
        const val AWARENESS_RED_HOLD_MS = 5000L
        const val AWARENESS_ICON_DP = 44
        const val AWARENESS_BUTTON_HEIGHT_DP = 48
        const val AWARENESS_BUTTON_MIN_WIDTH_DP = 160
        const val AWARENESS_BUTTON_GAP_DP = 18
        const val AWARENESS_CARD_PADDING_DP = 22
        const val AWARENESS_CARD_RADIUS_DP = 24
        const val AWARENESS_CARD_ELEVATION_DP = 6
        const val AWARENESS_CARD_WIDTH_FRACTION = 0.76f
        const val AWARENESS_CARD_MAX_WIDTH_DP = 360
        const val FLUTTER_DATABASE = "focus_trace.db"
        /** AppThemeChoice names with a light surface; every other theme is dark. */
        val LIGHT_THEMES = setOf("paper", "sage")
        val TIKTOK_PACKAGES = setOf(
            "com.zhiliaoapp.musically",
            "com.ss.android.ugc.trill",
        )
    }
}

/**
 * Semantic colours for the awareness card, one light and one dark treatment
 * per state, following the FocusTrace theme rather than the app underneath.
 */
internal data class AwarenessPalette(
    val surface: Int,
    val accent: Int,
    val text: Int,
    val secondaryText: Int,
) {
    /** A softer line than the icon, in the same colour. */
    val border: Int
        get() = (accent and 0x00FFFFFF) or (0xA0 shl 24)

    companion object {
        fun of(red: Boolean, dark: Boolean): AwarenessPalette = when {
            !red && !dark -> AwarenessPalette(0xFFFFF5E1.toInt(), 0xFFA86400.toInt(), 0xFF3B2810.toInt(), 0xFF664A28.toInt())
            !red && dark -> AwarenessPalette(0xFF2A2417.toInt(), 0xFFFFC94D.toInt(), 0xFFFFF5E8.toInt(), 0xFFE6D6BE.toInt())
            red && !dark -> AwarenessPalette(0xFFFFECE8.toInt(), 0xFFD0433A.toInt(), 0xFF4A1A20.toInt(), 0xFF76363C.toInt())
            else -> AwarenessPalette(0xFF2C1D20.toInt(), 0xFFFF7366.toInt(), 0xFFFFF0EE.toInt(), 0xFFEDCDC9.toInt())
        }
    }
}
