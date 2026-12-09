package com.stepandemianenko.focustrace

import android.content.Context
import android.content.Intent
import android.content.pm.ApplicationInfo
import android.graphics.Bitmap
import android.graphics.Canvas
import android.os.Build
import android.view.HapticFeedbackConstants
import android.view.View
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream

/**
 * The block screen, drawn by Flutter (lib/main.dart blockScreenMain) so it
 * shares the app's themes, strings, logo and hippo. A real foreground
 * activity: it pauses the blocked app (stopping autoplaying video) and colours
 * the system bars, which an overlay cannot. Back goes home, never back into
 * the blocked app.
 */
class BlockActivity : FlutterActivity() {
    override fun getDartEntrypointFunctionName() = "blockScreenMain"

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
    }

    override fun onFlutterUiDisplayed() {
        super.onFlutterUiDisplayed()
        playBlockHaptic()
        BlockerPerformance.logFirstDraw(window.decorView, performancePresentation())
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "state" -> background(result) { state() }
                "setAlternatives" -> {
                    val keys = (call.arguments as? List<*>)?.filterIsInstance<String>().orEmpty()
                    saveAlternatives(this, keys)
                    background(result) { alternatives() }
                }
                "launch" -> {
                    val pkg = call.arguments as? String
                    val launch = pkg?.let(packageManager::getLaunchIntentForPackage)
                    if (launch != null) {
                        startActivity(launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                        finish()
                    }
                    result.success(launch != null)
                }
                "openFocusTrace" -> {
                    startActivity(
                        Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                    )
                    finish()
                    result.success(null)
                }
                "home" -> {
                    goHome()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
        // The alternatives picker reuses the app's installed-apps list.
        MethodChannel(messenger, USAGE_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getInstalledApps") background(result) { installedApps() } else result.notImplemented()
        }
    }

    private fun state(): Map<String, Any?> {
        val appKey = intent.getStringExtra(EXTRA_APP_KEY).orEmpty()
        return mapOf(
            "appKey" to appKey,
            "appName" to (intent.getStringExtra(EXTRA_APP_NAME) ?: appKey),
            "appIcon" to appIconPng(appKey),
            "reason" to intent.getStringExtra(EXTRA_REASON).orEmpty(),
            "untilMs" to intent.getLongExtra(EXTRA_UNTIL_MS, -1L).takeIf { it > 0L },
            "alternatives" to alternatives(),
        )
    }

    /** The chosen apps still installed, in the order they were picked. */
    private fun alternatives(): List<Map<String, Any?>> = alternativeKeys(this)
        .filter { packageManager.getLaunchIntentForPackage(it) != null }
        .map { pkg ->
            mapOf(
                "packageName" to pkg,
                "appName" to UsageStats.appLabelFor(this, pkg),
                "iconBytes" to appIconPng(pkg),
                "category" to appCategory(pkg),
            )
        }

    private fun installedApps(): List<Map<String, Any?>> = packageManager.getInstalledApplications(0)
        .map { it.packageName }
        .filter { it != packageName && UsageStats.isUserFacingApp(this, it) }
        .map { pkg -> pkg to UsageStats.appLabelFor(this, pkg) }
        .sortedBy { it.second.lowercase() }
        .map { (pkg, label) -> mapOf("packageName" to pkg, "appName" to label, "iconBytes" to appIconPng(pkg)) }

    private fun appCategory(pkg: String): Int = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        try {
            packageManager.getApplicationInfo(pkg, 0).category
        } catch (_: Exception) {
            ApplicationInfo.CATEGORY_UNDEFINED
        }
    } else {
        -1
    }

    private fun background(result: MethodChannel.Result, work: () -> Any?) {
        Thread {
            try {
                val value = work()
                runOnUiThread { result.success(value) }
            } catch (e: Exception) {
                runOnUiThread { result.error("BLOCK_SCREEN_FAILED", e.message, null) }
            }
        }.start()
    }

    private fun performancePresentation(): BlockerPerformance.Presentation? {
        val tickId = intent.getLongExtra(EXTRA_PERFORMANCE_TICK_ID, -1L)
        if (tickId < 0L) return null
        return BlockerPerformance.Presentation(
            tickId = tickId,
            action = BlockerPerformance.Action.BlockActivity,
            decisionAtNs = intent.getLongExtra(EXTRA_PERFORMANCE_DECISION_NS, -1L)
                .takeIf { it >= 0L },
            foregroundEventMs = intent.getLongExtra(EXTRA_PERFORMANCE_EVENT_MS, -1L)
                .takeIf { it >= 0L },
        )
    }

    private fun goHome() {
        startActivity(
            Intent(Intent.ACTION_MAIN)
                .addCategory(Intent.CATEGORY_HOME)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        )
        finish()
    }

    companion object {
        private const val CHANNEL = "focustrace/block"
        private const val USAGE_CHANNEL = "focustrace/usage"
        private const val ALTERNATIVES_KEY = "block_alternatives"
        const val MAX_ALTERNATIVES = 3
        private const val EXTRA_APP_KEY = "app_key"
        private const val EXTRA_APP_NAME = "app_name"
        private const val EXTRA_REASON = "reason"
        private const val EXTRA_UNTIL_MS = "until_ms"
        private const val EXTRA_PERFORMANCE_TICK_ID = "performance_tick_id"
        private const val EXTRA_PERFORMANCE_DECISION_NS = "performance_decision_ns"
        private const val EXTRA_PERFORMANCE_EVENT_MS = "performance_event_ms"

        // Package names never contain commas, so one string keeps the order.
        fun alternativeKeys(context: Context): List<String> =
            context.getSharedPreferences(RestrictionRules.PREFS_NAME, Context.MODE_PRIVATE)
                .getString(ALTERNATIVES_KEY, null)
                ?.split(',')?.filter { it.isNotBlank() }.orEmpty().take(MAX_ALTERNATIVES)

        fun saveAlternatives(context: Context, keys: List<String>) {
            context.getSharedPreferences(RestrictionRules.PREFS_NAME, Context.MODE_PRIVATE).edit()
                .putString(ALTERNATIVES_KEY, keys.distinct().take(MAX_ALTERNATIVES).joinToString(","))
                .apply()
        }

        internal fun start(
            context: Context,
            appKey: String,
            appName: String,
            reason: String,
            untilMs: Long?,
            performance: BlockerPerformance.Presentation?,
        ) {
            val intent = Intent(context, BlockActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_NO_ANIMATION)
                .putExtra(EXTRA_APP_KEY, appKey)
                .putExtra(EXTRA_APP_NAME, appName)
                .putExtra(EXTRA_REASON, reason)
                .putExtra(EXTRA_UNTIL_MS, untilMs ?: -1L)
            if (performance != null) {
                intent.putExtra(EXTRA_PERFORMANCE_TICK_ID, performance.tickId)
                    .putExtra(EXTRA_PERFORMANCE_DECISION_NS, performance.decisionAtNs ?: -1L)
                    .putExtra(EXTRA_PERFORMANCE_EVENT_MS, performance.foregroundEventMs ?: -1L)
            }
            context.startActivity(intent)
        }
    }
}

/**
 * A 128 px PNG of an app's launcher icon, or null if it is gone. Shares
 * MainActivity's disk cache (cacheDir/app_icons, keyed by package update
 * time), so the picker reads files instead of drawing every icon.
 */
@Suppress("DEPRECATION")
internal fun Context.appIconPng(packageName: String): ByteArray? = try {
    val updated = packageManager.getPackageInfo(packageName, 0).lastUpdateTime
    val file = java.io.File(java.io.File(cacheDir, "app_icons"), "$packageName-$updated.png")
    if (file.exists()) {
        file.readBytes()
    } else {
        val drawable = packageManager.getApplicationIcon(packageName)
        val bitmap = Bitmap.createBitmap(128, 128, Bitmap.Config.ARGB_8888)
        drawable.setBounds(0, 0, 128, 128)
        drawable.draw(Canvas(bitmap))
        val bytes = ByteArrayOutputStream()
            .also { bitmap.compress(Bitmap.CompressFormat.PNG, 100, it) }
            .toByteArray()
        bitmap.recycle()
        try {
            file.parentFile?.mkdirs()
            file.writeBytes(bytes)
        } catch (_: Exception) {
            // The cache is an optimisation only.
        }
        bytes
    }
} catch (_: Exception) {
    null
}

/** One firm tick as a block appears; see [View.playBlockHaptic]. */
internal fun android.app.Activity.playBlockHaptic() = window.decorView.playBlockHaptic()

internal const val HAPTICS_ENABLED_KEY = "haptics_enabled"

/**
 * One firm tick as a block appears, unless Vibration is off in FocusTrace's
 * Settings. performHapticFeedback needs no VIBRATE permission and also honours
 * the system's own touch-vibration switch.
 */
internal fun View.playBlockHaptic() {
    val enabled = context.getSharedPreferences(RestrictionRules.PREFS_NAME, Context.MODE_PRIVATE)
        .getBoolean(HAPTICS_ENABLED_KEY, true)
    if (enabled) post { performHapticFeedback(HapticFeedbackConstants.LONG_PRESS) }
}

/**
 * A double buzz when a preferred-usage nudge turns red. The nudge window
 * takes no touches, so this vibrates directly instead of through a View.
 */
@Suppress("DEPRECATION")
internal fun Context.playRedNudgeHaptic() {
    val enabled = getSharedPreferences(RestrictionRules.PREFS_NAME, Context.MODE_PRIVATE)
        .getBoolean(HAPTICS_ENABLED_KEY, true)
    if (!enabled) return
    val vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
        getSystemService(android.os.VibratorManager::class.java)?.defaultVibrator
    } else {
        getSystemService(Context.VIBRATOR_SERVICE) as? android.os.Vibrator
    }
    if (vibrator?.hasVibrator() != true) return
    try {
        // Two swelling buzzes, weak to strong, so it reads as a warning and
        // not as the short flat tap of a message notification.
        when {
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && vibrator.hasAmplitudeControl() ->
                vibrator.vibrate(
                    android.os.VibrationEffect.createWaveform(RED_NUDGE_TIMINGS, RED_NUDGE_AMPLITUDES, -1),
                )
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.O ->
                vibrator.vibrate(android.os.VibrationEffect.createWaveform(RED_NUDGE_PATTERN, -1))
            else -> vibrator.vibrate(RED_NUDGE_PATTERN, -1)
        }
    } catch (_: SecurityException) {
        // Vibration is decoration; never let it break the nudge.
    }
}

/** "Bz bz" when a break's timer runs out: two short, even buzzes. */
@Suppress("DEPRECATION")
internal fun Context.playBreakEndHaptic() {
    val enabled = getSharedPreferences(RestrictionRules.PREFS_NAME, Context.MODE_PRIVATE)
        .getBoolean(HAPTICS_ENABLED_KEY, true)
    if (!enabled) return
    val vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
        getSystemService(android.os.VibratorManager::class.java)?.defaultVibrator
    } else {
        getSystemService(Context.VIBRATOR_SERVICE) as? android.os.Vibrator
    }
    if (vibrator?.hasVibrator() != true) return
    try {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator.vibrate(android.os.VibrationEffect.createWaveform(BREAK_END_PATTERN, -1))
        } else {
            vibrator.vibrate(BREAK_END_PATTERN, -1)
        }
    } catch (_: SecurityException) {
    }
}

// Buzz 120 ms, pause 110 ms, buzz 120 ms. Tune here.
private val BREAK_END_PATTERN = longArrayOf(0, 120, 110, 120)

// Each buzz swells over 450 ms, then a 200 ms gap. Tune here.
private val RED_NUDGE_TIMINGS = longArrayOf(0, 90, 90, 90, 90, 90, 200, 90, 90, 90, 90, 90)
private val RED_NUDGE_AMPLITUDES = intArrayOf(0, 50, 100, 150, 210, 255, 0, 50, 100, 150, 210, 255)
// Phones without strength control: off, buzz, pause, buzz (ms).
private val RED_NUDGE_PATTERN = longArrayOf(0, 450, 200, 450)
