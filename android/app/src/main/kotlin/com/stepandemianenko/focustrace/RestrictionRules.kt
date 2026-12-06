package com.stepandemianenko.focustrace

import org.json.JSONArray
import org.json.JSONObject
import java.util.Calendar

enum class RestrictionRuleType(val jsonName: String) {
    BlockNow("blockNow"),
    DailyLimit("dailyLimit"),
    Schedule("schedule"),
    RoutineBlock("routineBlock");

    companion object {
        fun fromJsonName(value: String?): RestrictionRuleType? {
            return values().firstOrNull { it.jsonName == value }
        }
    }
}

data class RestrictionRule(
    val appKey: String,
    val appName: String,
    val type: RestrictionRuleType,
    val untilMs: Long? = null,
    val limitMinutes: Int? = null,
    val startMinute: Int? = null,
    val endMinute: Int? = null,
    val difficulty: String = "easy",
    val weekdays: List<Int> = (1..7).toList(),
)

data class RoutineMember(
    val appKey: String,
    val appName: String,
    val isIncludedInLimit: Boolean,
    /** Optional cap for this app alone; it never reserves shared time. */
    val limitMinutes: Int? = null,
)

data class RoutineLimit(
    val id: String,
    val name: String,
    val limitMinutes: Int,
    val apps: List<RoutineMember>,
) {
    val includedApps: List<RoutineMember>
        get() = apps.filter { it.isIncludedInLimit }

    /** Each member counted once, whatever its cap. */
    fun usageSeconds(usageByAppKey: Map<String, Long>): Long =
        includedApps.sumOf { usageByAppKey[it.appKey] ?: 0L }

    fun isReached(usageByAppKey: Map<String, Long>): Boolean =
        usageSeconds(usageByAppKey) >= limitMinutes * 60L

    fun isAppCapReached(appKey: String, usageByAppKey: Map<String, Long>): Boolean {
        val cap = apps.firstOrNull { it.appKey == appKey }?.limitMinutes ?: return false
        return (usageByAppKey[appKey] ?: 0L) >= cap * 60L
    }
}

/** A soft daily limit over one app or a category's apps. It never blocks. */
data class PreferredLimit(
    val limitMinutes: Int,
    val appKeys: Set<String>,
) {
    fun usedSeconds(usageByAppKey: Map<String, Long>): Long =
        appKeys.sumOf { usageByAppKey[it] ?: 0L }

    fun secondsLeft(usageByAppKey: Map<String, Long>): Long =
        limitMinutes * 60L - usedSeconds(usageByAppKey)
}

/**
 * A gentle reminder for [appKey]. [minutesLeft] rounds up while time remains,
 * is 0 in the first minute at the limit, and goes negative once over it.
 */
data class PreferredNudge(
    val appKey: String,
    val minutesLeft: Int,
) {
    /** Within [RestrictionRules.NUDGE_RED_MINUTES] of the limit, or past it. */
    val red: Boolean
        get() = minutesLeft <= RestrictionRules.NUDGE_RED_MINUTES
}

/**
 * Decides when a nudge shows, so it stays rare enough to be noticed:
 * - on every return to the app while it is in the amber or red zone;
 * - live, once, when usage crosses into a zone while the app stays open;
 * - every [RestrictionRules.NUDGE_RED_REPEAT_MS] while the app stays open in red.
 *
 * A return means a different app (or the launcher) was in front in between.
 * Windows that are not activities, such as the notification shade, the
 * keyboard or this nudge, never change the foreground app, and a null
 * foreground (screen off, mid-transition) is not a different app.
 */
internal class NudgeSchedule {
    private var frontApp: String? = null
    private var frontZoneRed: Boolean? = null
    private var shownAtMs = 0L
    private var entered = false
    private val awarenessShownAtMs = mutableMapOf<String, Long>()

    /**
     * Set by [isDue]: the due nudge comes from opening the app, not from a
     * live crossing or the red repeat, and the app's
     * [RestrictionRules.AWARENESS_COOLDOWN_MS] has passed. Such a nudge also
     * shows the central awareness content.
     */
    var awareness = false
        private set

    fun isDue(foregroundApp: String?, nudge: PreferredNudge?, nowMs: Long): Boolean {
        awareness = false
        val app = foregroundApp?.takeUnless { it in RestrictionRules.NUDGE_IGNORED_FOREGROUND }
        if (app != null && app != frontApp) {
            // A return: forgetting the zone makes it show again.
            frontApp = app
            frontZoneRed = null
            entered = true
        }
        // Only the first decision after an entry is the entry; an app that
        // crosses into a zone later while staying open gets the border only.
        val entry = entered && app != null
        if (app != null) entered = false
        if (nudge == null || nudge.appKey != frontApp) {
            if (nudge == null && app != null) frontZoneRed = null
            return false
        }
        val crossed = frontZoneRed != nudge.red
        val repeat = nudge.red && nowMs - shownAtMs >= RestrictionRules.NUDGE_RED_REPEAT_MS
        frontZoneRed = nudge.red
        if (!crossed && !repeat) return false
        shownAtMs = nowMs
        val lastAwarenessMs = awarenessShownAtMs[nudge.appKey]
        if (entry && (lastAwarenessMs == null ||
                nowMs - lastAwarenessMs >= RestrictionRules.AWARENESS_COOLDOWN_MS)
        ) {
            awarenessShownAtMs[nudge.appKey] = nowMs
            awareness = true
        }
        return true
    }
}

/**
 * The awareness overlay's time line. Minutes left round up and minutes over
 * round down, with used minutes rounded down, so "4 min left" always pairs
 * with "26 of 30" and nothing ever reads "0 min" or a negative time.
 */
data class AwarenessTime(val kind: Kind, val minutes: Long, val usedMinutes: Long, val limitMinutes: Int) {
    enum class Kind { Left, UnderAMinuteLeft, Reached, UnderAMinuteOver, Over }

    companion object {
        fun of(limit: PreferredLimit, usageByAppKey: Map<String, Long>): AwarenessTime {
            val used = limit.usedSeconds(usageByAppKey)
            val left = limit.limitMinutes * 60L - used
            val (kind, minutes) = when {
                left >= 60 -> Kind.Left to (left + 59) / 60
                left > 0 -> Kind.UnderAMinuteLeft to 0L
                left == 0L -> Kind.Reached to 0L
                left > -60 -> Kind.UnderAMinuteOver to 0L
                else -> Kind.Over to -left / 60
            }
            return AwarenessTime(kind, minutes, used / 60, limit.limitMinutes)
        }
    }
}

/** One active reason an app is blocked. An app may have several at once. */
data class BlockReason(
    val kind: Kind,
    val untilMs: Long?,
    val rule: RestrictionRule? = null,
    val routine: RoutineLimit? = null,
) {
    enum class Kind { BlockNow, DailyLimit, Schedule, RoutineBlock, RoutineShared, RoutineApp }

    val eventName: String
        get() = when (kind) {
            Kind.RoutineShared -> "routineLimit:${routine?.id}"
            Kind.RoutineApp -> "routineAppLimit:${routine?.id}"
            else -> rule?.type?.jsonName ?: kind.name
        }
}

data class RestrictionConfiguration(
    val rules: List<RestrictionRule> = emptyList(),
    val routines: List<RoutineLimit> = emptyList(),
    val preferredLimits: List<PreferredLimit> = emptyList(),
) {
    val isEmpty: Boolean
        get() = rules.isEmpty() && routines.isEmpty() && preferredLimits.isEmpty()

    val appKeys: Set<String>
        get() = buildSet {
            addAll(rules.map { it.appKey })
            routines.forEach { routine ->
                addAll(routine.includedApps.map { it.appKey })
                addAll(routine.apps.filter { it.limitMinutes != null }.map { it.appKey })
            }
            preferredLimits.forEach { addAll(it.appKeys) }
        }

    /**
     * The reminder for [appKey] from its tightest limit, the one with the least
     * time left; null while more than [RestrictionRules.NUDGE_AMBER_MINUTES] remain.
     */
    fun preferredNudge(appKey: String, usageByAppKey: Map<String, Long>): PreferredNudge? {
        val secondsLeft = tightestPreferredLimit(appKey, usageByAppKey)
            ?.secondsLeft(usageByAppKey) ?: return null
        if (secondsLeft > RestrictionRules.NUDGE_AMBER_MINUTES * 60L) return null
        val minutesLeft = if (secondsLeft > 0) (secondsLeft + 59) / 60 else secondsLeft / 60
        return PreferredNudge(appKey, minutesLeft.toInt())
    }

    fun tightestPreferredLimit(appKey: String, usageByAppKey: Map<String, Long>): PreferredLimit? =
        preferredLimits
            .filter { appKey in it.appKeys }
            .minByOrNull { it.secondsLeft(usageByAppKey) }

    fun blockingRoutine(
        appKey: String,
        usageByAppKey: Map<String, Long>,
    ): RoutineLimit? = routines.firstOrNull { routine ->
        routine.includedApps.any { it.appKey == appKey } &&
            routine.isReached(usageByAppKey)
    }

    /**
     * Every restriction blocking [appKey] now. Any one is enough to block;
     * removing one never unblocks the app while another remains.
     */
    fun blockReasons(
        appKey: String,
        nowMs: Long,
        usageByAppKey: Map<String, Long>,
    ): List<BlockReason> = buildList {
        val usage = usageByAppKey[appKey] ?: 0L
        for (rule in rules) {
            if (rule.appKey != appKey || !RestrictionRules.isBlocked(rule, nowMs, usage)) continue
            val kind = when (rule.type) {
                RestrictionRuleType.BlockNow -> BlockReason.Kind.BlockNow
                RestrictionRuleType.DailyLimit -> BlockReason.Kind.DailyLimit
                RestrictionRuleType.Schedule -> BlockReason.Kind.Schedule
                RestrictionRuleType.RoutineBlock -> BlockReason.Kind.RoutineBlock
            }
            add(BlockReason(kind, RestrictionRules.blockedUntilMs(rule, nowMs, usage), rule = rule))
        }
        val midnight = RestrictionRules.startOfTomorrowMs(nowMs)
        for (routine in routines) {
            val member = routine.apps.firstOrNull { it.appKey == appKey } ?: continue
            if (member.isIncludedInLimit && routine.isReached(usageByAppKey)) {
                add(BlockReason(BlockReason.Kind.RoutineShared, midnight, routine = routine))
            }
            if (routine.isAppCapReached(appKey, usageByAppKey)) {
                add(BlockReason(BlockReason.Kind.RoutineApp, midnight, routine = routine))
            }
        }
    }
}

/**
 * The blocker reads the stored rules every tick, but they change only when the
 * user edits them. Parses only when the stored JSON differs from the last one;
 * block-now expiry is still decided against [nowMs] on every call, and
 * schedules and limits stay time-dependent in [RestrictionRules.isBlocked].
 */
internal class RestrictionConfigurationCache(
    private val parse: (String?) -> RestrictionConfiguration = RestrictionRules::parseConfiguration,
) {
    private var json: String? = null
    private var parsed: RestrictionConfiguration? = null

    fun at(json: String?, nowMs: Long): RestrictionConfiguration {
        val configuration = parsed?.takeIf { json == this.json }
            ?: parse(json).also {
                this.json = json
                parsed = it
            }
        return configuration.copy(
            rules = configuration.rules.filter {
                it.type != RestrictionRuleType.BlockNow ||
                    (it.untilMs != null && it.untilMs > nowMs)
            },
        )
    }
}

object RestrictionRules {
    const val PREFS_NAME = "focustrace_restrictions"
    const val PREFS_RULES_KEY = "rules_json"
    /** Amber from this many minutes left. */
    const val NUDGE_AMBER_MINUTES = 5

    /** Red from this many minutes left, and once over the limit. */
    const val NUDGE_RED_MINUTES = 1
    const val NUDGE_RED_REPEAT_MS = 10 * 60 * 1000L

    /** The central awareness content shows at most once per app in this time. */
    const val AWARENESS_COOLDOWN_MS = 30_000L

    /** Never counted as a different app in front, so they cannot fake a return. */
    val NUDGE_IGNORED_FOREGROUND = setOf("com.android.systemui")

    fun parseRules(json: String?): List<RestrictionRule> {
        return parseConfiguration(json).rules
    }

    fun parseConfiguration(json: String?): RestrictionConfiguration {
        if (json.isNullOrBlank()) return RestrictionConfiguration()
        return try {
            val root = JSONObject(json)
            val rules = root.optJSONArray("rules") ?: JSONArray()
            val routines = root.optJSONArray("routines") ?: JSONArray()
            val preferredLimits = root.optJSONArray("preferredLimits") ?: JSONArray()
            RestrictionConfiguration(
                rules = buildList {
                    for (index in 0 until rules.length()) {
                        parseRule(rules.optJSONObject(index))?.let(::add)
                    }
                },
                routines = buildList {
                    for (index in 0 until routines.length()) {
                        parseRoutine(routines.optJSONObject(index))?.let(::add)
                    }
                },
                preferredLimits = buildList {
                    for (index in 0 until preferredLimits.length()) {
                        parsePreferredLimit(preferredLimits.optJSONObject(index))?.let(::add)
                    }
                },
            )
        } catch (_: Exception) {
            RestrictionConfiguration()
        }
    }

    fun isBlocked(rule: RestrictionRule, nowMs: Long, usageSecondsToday: Long): Boolean {
        return when (rule.type) {
            RestrictionRuleType.BlockNow -> {
                val until = rule.untilMs ?: return false
                nowMs < until
            }
            RestrictionRuleType.DailyLimit -> {
                val limit = rule.limitMinutes ?: return false
                usageSecondsToday >= limit * 60L
            }
            RestrictionRuleType.Schedule -> isScheduleActive(rule, nowMs)
            RestrictionRuleType.RoutineBlock -> true
        }
    }

    fun blockedUntilMs(
        rule: RestrictionRule,
        nowMs: Long,
        usageSecondsToday: Long,
    ): Long? {
        if (!isBlocked(rule, nowMs, usageSecondsToday)) return null
        return when (rule.type) {
            RestrictionRuleType.BlockNow -> rule.untilMs
            RestrictionRuleType.DailyLimit -> startOfTomorrow(nowMs)
            RestrictionRuleType.Schedule -> scheduleEndMs(rule, nowMs)
            RestrictionRuleType.RoutineBlock -> null
        }
    }

    fun hasRules(json: String?): Boolean = !parseConfiguration(json).isEmpty

    private fun parseRule(row: JSONObject?): RestrictionRule? {
        if (row == null) return null
        val appKey = row.optString("appKey").takeIf { it.isNotBlank() } ?: return null
        val appName = row.optString("appName").takeIf { it.isNotBlank() } ?: return null
        val type = RestrictionRuleType.fromJsonName(row.optString("type")) ?: return null
        val untilMs = optionalLong(row, "untilMs")
        val limitMinutes = optionalInt(row, "limitMinutes")
        val startMinute = optionalMinute(row, "startMinute")
        val endMinute = optionalMinute(row, "endMinute")

        when (type) {
            RestrictionRuleType.BlockNow -> if (untilMs == null) return null
            RestrictionRuleType.DailyLimit -> if (limitMinutes == null || limitMinutes <= 0) return null
            RestrictionRuleType.Schedule -> {
                if (startMinute == null || endMinute == null || startMinute == endMinute) {
                    return null
                }
            }
            RestrictionRuleType.RoutineBlock -> Unit
        }

        return RestrictionRule(
            appKey = appKey,
            appName = appName,
            type = type,
            untilMs = untilMs,
            limitMinutes = limitMinutes,
            startMinute = startMinute,
            endMinute = endMinute,
            difficulty = row.optString("difficulty", "easy"),
            weekdays = row.optJSONArray("weekdays")?.let { days ->
                (0 until days.length()).map { days.optInt(it) }.filter { it in 1..7 }.distinct()
            } ?: (1..7).toList(),
        )
    }

    private fun parseRoutine(row: JSONObject?): RoutineLimit? {
        if (row == null) return null
        if (!row.optBoolean("isEnabled", true)) return null
        val id = row.optString("id").takeIf { it.isNotBlank() } ?: return null
        val name = row.optString("name").takeIf { it.isNotBlank() } ?: return null
        val limitMinutes = optionalInt(row, "dailyLimitMinutes")
            ?.takeIf { it > 0 } ?: return null
        val rawApps = row.optJSONArray("apps") ?: return null
        val apps = buildList {
            for (index in 0 until rawApps.length()) {
                val app = rawApps.optJSONObject(index) ?: continue
                val appKey = app.optString("appKey").takeIf { it.isNotBlank() } ?: continue
                val appName = app.optString("appName").takeIf { it.isNotBlank() } ?: continue
                add(
                    RoutineMember(
                        appKey = appKey,
                        appName = appName,
                        isIncludedInLimit = app.optBoolean("isIncludedInLimit", true),
                        limitMinutes = optionalInt(app, "limitMinutes")?.takeIf { it > 0 },
                    )
                )
            }
        }.distinctBy { it.appKey }
        if (apps.none { it.isIncludedInLimit }) return null
        return RoutineLimit(
            id = id,
            name = name,
            limitMinutes = limitMinutes,
            apps = apps,
        )
    }

    private fun parsePreferredLimit(row: JSONObject?): PreferredLimit? {
        if (row == null) return null
        val limitMinutes = optionalInt(row, "limitMinutes")?.takeIf { it > 0 } ?: return null
        val apps = row.optJSONArray("apps") ?: return null
        val appKeys = (0 until apps.length()).map { apps.optString(it) }.filter { it.isNotBlank() }
        return PreferredLimit(limitMinutes, appKeys.toSet()).takeIf { appKeys.isNotEmpty() }
    }

    fun startOfTomorrowMs(nowMs: Long): Long = startOfTomorrow(nowMs)

    private fun isScheduleActive(rule: RestrictionRule, nowMs: Long): Boolean {
        val start = rule.startMinute ?: return false
        val end = rule.endMinute ?: return false
        if (start == end) return false
        val calendar = Calendar.getInstance().apply { timeInMillis = nowMs }
        val current = calendar.get(Calendar.HOUR_OF_DAY) * 60 + calendar.get(Calendar.MINUTE)
        if (end < start && current < end) calendar.add(Calendar.DAY_OF_YEAR, -1)
        val isoDay = (calendar.get(Calendar.DAY_OF_WEEK) + 5) % 7 + 1
        if (isoDay !in rule.weekdays) return false
        return if (end < start) {
            current >= start || current < end
        } else {
            current >= start && current < end
        }
    }

    private fun scheduleEndMs(rule: RestrictionRule, nowMs: Long): Long? {
        val end = rule.endMinute ?: return null
        val calendar = Calendar.getInstance().apply {
            timeInMillis = nowMs
            set(Calendar.HOUR_OF_DAY, end / 60)
            set(Calendar.MINUTE, end % 60)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
        }
        if (calendar.timeInMillis <= nowMs) {
            calendar.add(Calendar.DAY_OF_YEAR, 1)
        }
        return calendar.timeInMillis
    }

    private fun startOfTomorrow(nowMs: Long): Long {
        return Calendar.getInstance().apply {
            timeInMillis = nowMs
            set(Calendar.HOUR_OF_DAY, 0)
            set(Calendar.MINUTE, 0)
            set(Calendar.SECOND, 0)
            set(Calendar.MILLISECOND, 0)
            add(Calendar.DAY_OF_YEAR, 1)
        }.timeInMillis
    }

    private fun optionalLong(row: JSONObject, key: String): Long? {
        return if (row.has(key) && !row.isNull(key)) row.optLong(key) else null
    }

    private fun optionalInt(row: JSONObject, key: String): Int? {
        return if (row.has(key) && !row.isNull(key)) row.optInt(key) else null
    }

    private fun optionalMinute(row: JSONObject, key: String): Int? {
        val value = optionalInt(row, key) ?: return null
        return value.takeIf { it in 0 until 24 * 60 }
    }
}
