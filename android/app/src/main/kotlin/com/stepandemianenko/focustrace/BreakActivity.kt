package com.stepandemianenko.focustrace

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * The Take a breather screen, drawn by Flutter (lib/main.dart takeABreakMain)
 * so it shares the app's themes, strings and logo. Started by BlockerService
 * over whatever app is open; every exit is voluntary and costs nothing.
 */
class BreakActivity : FlutterActivity() {
    override fun getDartEntrypointFunctionName() = "takeABreakMain"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // The completion notification, tapped after the break was closed.
        if (intent.getBooleanExtra(EXTRA_FROM_NOTIFICATION, false) &&
            TakeABreak.breakState(this).startMs == null
        ) close()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            val now = System.currentTimeMillis()
            when (call.method) {
                "state" -> {
                    val state = TakeABreak.breakState(this)
                    result.success(
                        mapOf(
                            "nowMs" to now,
                            "suggestedContinuousMs" to state.suggestedContinuousMs,
                            "startMs" to state.startMs,
                            "endMs" to state.endMs,
                            "awayMs" to state.awayMs,
                            "breakMinutes" to TakeABreak.settings(this).breakMinutes,
                            "canLater" to state.canLater,
                        )
                    )
                }
                "start" -> {
                    val args = call.arguments as? Map<*, *>
                    TakeABreak.startBreak(
                        this,
                        (args?.get("minutes") as? Number)?.toInt() ?: 0,
                        now,
                        (args?.get("color") as? Number)?.toInt(),
                    )
                    TakeABreak.breakState(this).endMs?.let(::wakeAt)
                    result.success(null)
                }
                // End early, or Done after the timer: no penalty either way.
                "finish" -> {
                    cancelBreakExtras(this)
                    TakeABreak.finishBreak(this, now)
                    close()
                    result.success(null)
                }
                "later" -> {
                    TakeABreak.later(this, now)
                    close()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onResume() {
        super.onResume()
        // Breaks were turned off in Settings while this sat in the background.
        if (!TakeABreak.settings(this).enabled) {
            close()
            return
        }
        isVisible = true
    }

    override fun onPause() {
        isVisible = false
        super.onPause()
    }

    override fun onDestroy() {
        // Swiped away after the timer ran out: the break is over.
        val end = TakeABreak.breakState(this).endMs
        if (!isChangingConfigurations && end != null && System.currentTimeMillis() >= end) {
            TakeABreak.finishBreak(this, System.currentTimeMillis())
        }
        super.onDestroy()
    }

    private fun close() {
        finishAndRemoveTask()
    }

    /**
     * Wakes BlockerService when the timer ends even if the phone is asleep,
     * for the completion notification. Inexact by a few seconds at most;
     * needs no exact-alarm permission.
     */
    private fun wakeAt(endMs: Long) {
        (getSystemService(Context.ALARM_SERVICE) as AlarmManager)
            .setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, endMs, wakeIntent())
    }

    private fun wakeIntent(): PendingIntent = wakeIntent(this)

    companion object {
        private const val CHANNEL = "focustrace/break"
        private const val WAKE_REQUEST_CODE = 7302
        const val BREAK_NOTIFICATION_ID = 7302
        const val BREAK_RUNNING_NOTIFICATION_ID = 7303

        private fun wakeIntent(context: Context): PendingIntent = PendingIntent.getService(
            context,
            WAKE_REQUEST_CODE,
            Intent(context, BlockerService::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

        /** The wake alarm and both break notifications: the break is over. */
        fun cancelBreakExtras(context: Context) {
            (context.getSystemService(Context.ALARM_SERVICE) as AlarmManager).cancel(wakeIntent(context))
            (context.getSystemService(Context.NOTIFICATION_SERVICE) as android.app.NotificationManager).apply {
                cancel(BREAK_NOTIFICATION_ID)
                cancel(BREAK_RUNNING_NOTIFICATION_ID)
            }
        }
        private const val EXTRA_FROM_NOTIFICATION = "fromNotification"

        fun notificationIntent(context: Context): PendingIntent = PendingIntent.getActivity(
            context,
            0,
            Intent(context, BreakActivity::class.java)
                .putExtra(EXTRA_FROM_NOTIFICATION, true)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

        /** Read by BlockerService: no completion notification over the screen itself. */
        @Volatile
        var isVisible = false
            private set

        fun start(context: Context) {
            try {
                context.startActivity(
                    Intent(context, BreakActivity::class.java)
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_NO_ANIMATION)
                )
            } catch (_: Exception) {
                // Background start refused: the suggestion is snoozed already.
            }
        }
    }
}
