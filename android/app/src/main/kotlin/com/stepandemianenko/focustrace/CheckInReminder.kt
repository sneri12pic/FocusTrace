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

/**
 * Optional evening nudge to do the daily check-in. Off by default. WorkManager
 * keeps the daily job across reboots and updates, so BootReceiver needs nothing.
 */
object CheckInReminder {
    const val LAUNCH_EXTRA = "open_daily_check_in"
    private const val ENABLED_KEY = "check_in_reminder_enabled"
    private const val LAST_SAVED_DAY_KEY = "check_in_last_saved_day"
    private const val WORK_NAME = "focustrace_check_in_reminder"
    private const val CHANNEL_ID = "focustrace_daily_check_in"
    private const val NOTIFICATION_ID = 7301
    private const val REMINDER_HOUR = 21

    // java.time needs API 26; minSdk is 24.
    private fun today(): String {
        val now = Calendar.getInstance()
        return "${now.get(Calendar.YEAR)}-${now.get(Calendar.DAY_OF_YEAR)}"
    }

    private fun prefs(context: Context) =
        context.getSharedPreferences(RestrictionRules.PREFS_NAME, Context.MODE_PRIVATE)

    fun isEnabled(context: Context) = prefs(context).getBoolean(ENABLED_KEY, false)

    fun setEnabled(context: Context, enabled: Boolean) {
        prefs(context).edit().putBoolean(ENABLED_KEY, enabled).apply()
        val work = WorkManager.getInstance(context.applicationContext)
        if (!enabled) {
            work.cancelUniqueWork(WORK_NAME)
            return
        }
        // ponytail: a 24 h periodic job may drift by its flex window; the
        // worker only posts in the evening, so a late run is skipped.
        val now = Calendar.getInstance()
        val next = (now.clone() as Calendar).apply {
            set(Calendar.HOUR_OF_DAY, REMINDER_HOUR)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
            if (!after(now)) add(Calendar.DAY_OF_MONTH, 1)
        }
        val request = PeriodicWorkRequestBuilder<CheckInReminderWorker>(1, TimeUnit.DAYS)
            .setInitialDelay(next.timeInMillis - now.timeInMillis, TimeUnit.MILLISECONDS)
            .build()
        work.enqueueUniquePeriodicWork(WORK_NAME, ExistingPeriodicWorkPolicy.UPDATE, request)
    }

    fun markSavedToday(context: Context) {
        prefs(context).edit().putString(LAST_SAVED_DAY_KEY, today()).apply()
        (context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager)
            .cancel(NOTIFICATION_ID)
    }

    fun shouldRemindNow(context: Context): Boolean {
        val hour = Calendar.getInstance().get(Calendar.HOUR_OF_DAY)
        return isEnabled(context) &&
            hour in 20..23 &&
            prefs(context).getString(LAST_SAVED_DAY_KEY, null) != today()
    }

    fun post(context: Context) {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    FocusTraceLocale.getString(context, R.string.check_in_channel_name),
                    NotificationManager.IMPORTANCE_DEFAULT,
                )
            )
            Notification.Builder(context, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context)
        }
        val open = PendingIntent.getActivity(
            context,
            NOTIFICATION_ID,
            Intent(context, MainActivity::class.java)
                .putExtra(LAUNCH_EXTRA, true)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val notification = builder
            .setSmallIcon(R.drawable.ic_launcher)
            .setContentTitle(FocusTraceLocale.getString(context, R.string.check_in_title))
            .setContentText(FocusTraceLocale.getString(context, R.string.check_in_body))
            .setContentIntent(open)
            .setAutoCancel(true)
            .build()
        try {
            manager.notify(NOTIFICATION_ID, notification)
        } catch (_: SecurityException) {
            // Notifications denied after the reminder was turned on.
        }
    }
}

class CheckInReminderWorker(
    appContext: Context,
    params: WorkerParameters,
) : Worker(appContext, params) {
    override fun doWork(): Result {
        if (CheckInReminder.shouldRemindNow(applicationContext)) {
            CheckInReminder.post(applicationContext)
        }
        return Result.success()
    }
}
