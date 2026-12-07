package com.stepandemianenko.focustrace

import android.content.Context
import android.media.AudioManager
import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [35])
class TakeABreakTest {
    private val context: Context = RuntimeEnvironment.getApplication()

    @Before
    fun setUp() {
        TakeABreak.prefs(context).edit().clear().commit()
    }

    @Test
    fun watchesManagedAppsPlusExtrasAndHalvesWhenOverPreferred() {
        TakeABreak.saveSettings(context, mapOf("thresholdMinutes" to 30, "extraApps" to listOf("reddit")))
        val settings = TakeABreak.settings(context)
        val configuration = RestrictionConfiguration(preferredLimits = listOf(PreferredLimit(30, setOf("tiktok"))))
        assertEquals(setOf("tiktok", "reddit"), TakeABreak.watchedApps(configuration, settings))
        assertEquals(30 * 60_000L, TakeABreak.thresholdMs(settings, overPreferred = false))
        assertEquals(15 * 60_000L, TakeABreak.thresholdMs(settings, overPreferred = true))
    }

    @Test
    fun appSwitchesAndTickJitterKeepCounting() {
        val session = ContinuousSession()
        var now = 0L
        session.onTick(now, screenOn = true)
        repeat(600) { now += 1_000; session.onTick(now, screenOn = true) }
        now += 2_500 // a slow tick still counts
        session.onTick(now, screenOn = true)
        assertEquals(602_500L, session.activeMs)
    }

    @Test
    fun briefScreenOffPausesAndFiveMinutesResets() {
        val session = ContinuousSession(activeMs = 20 * 60_000L, lastOnMs = 0L)
        session.onTick(4 * 60_000L, screenOn = true) // 4 min off: paused
        assertEquals(20 * 60_000L, session.activeMs)
        session.onTick(4 * 60_000L + 1_000, screenOn = true)
        assertEquals(20 * 60_000L + 1_000, session.activeMs)
        session.onTick(9 * 60_000L + 1_000, screenOn = true) // exactly 5 min off
        assertEquals(0L, session.activeMs)
    }

    @Test
    fun offTicksNeverCount() {
        val session = ContinuousSession(activeMs = 1_000L, lastOnMs = 0L)
        session.onTick(1_000, screenOn = false)
        session.onTick(2_000, screenOn = false)
        assertEquals(1_000L, session.activeMs)
        assertEquals(0L, session.lastOnMs)
    }

    @Test
    fun offByDefaultAndOnlyOfferedValuesAreStored() {
        assertEquals(TakeABreak.Settings(), TakeABreak.settings(context))
        assertFalse(TakeABreak.settings(context).enabled)
        TakeABreak.saveSettings(context, mapOf("enabled" to true, "thresholdMinutes" to 20, "breakMinutes" to 10))
        val saved = TakeABreak.settings(context)
        assertTrue(saved.enabled)
        assertEquals(30, saved.thresholdMinutes) // 20 is not offered
        assertEquals(10, saved.breakMinutes)
    }

    @Test
    fun aSuggestionHoldsOffAMinuteAndLaterSnoozesThirtyMinutes() {
        TakeABreak.markSuggested(context, 31 * 60_000L, nowMs = 1_000)
        assertEquals(1_000 + TakeABreak.RETRY_MS, TakeABreak.snoozedUntil(context))
        TakeABreak.later(context, nowMs = 5_000)
        assertEquals(5_000 + TakeABreak.SNOOZE_MS, TakeABreak.snoozedUntil(context))
    }

    @Test
    fun onlyScreenOffInsideTheBreakCountsAsAway() {
        TakeABreak.markScreenOff(context, T)
        TakeABreak.startBreak(context, 5, nowMs = T + 60_000) // started with screen off at 1 min
        TakeABreak.markScreenOn(context, T + 3 * 60_000) // 2 min of the break away
        TakeABreak.markScreenOff(context, T + 5 * 60_000)
        // The timer ends at 6 min; off until 10 min counts only to the end.
        assertEquals(3 * 60_000L, TakeABreak.awayMs(context, T + 10 * 60_000))
        TakeABreak.markScreenOn(context, T + 10 * 60_000)
        assertEquals(3 * 60_000L, TakeABreak.awayMs(context, T + 11 * 60_000))
    }

    @Test
    fun completionIsReportedOnceAndOnlyAfterTheTimer() {
        TakeABreak.startBreak(context, 2, nowMs = T)
        assertTrue(TakeABreak.isBreakRunning(context, nowMs = T))
        assertFalse(TakeABreak.takeCompletion(context, T + 119_999))
        assertTrue(TakeABreak.takeCompletion(context, T + 120_000))
        assertFalse(TakeABreak.takeCompletion(context, T + 121_000))
        TakeABreak.finishBreak(context, T + 130_000)
        assertFalse(TakeABreak.isBreakRunning(context, nowMs = T + 130_000))
        assertTrue(TakeABreak.sessionResetRequested)
        TakeABreak.sessionResetRequested = false
    }

    @Test
    fun aSuggestionWaitsForAnAnswer() {
        TakeABreak.markSuggested(context, 31 * 60_000L, nowMs = T)
        assertTrue(TakeABreak.isPending(context))
        TakeABreak.later(context, nowMs = T)
        assertFalse(TakeABreak.isPending(context))
        TakeABreak.markSuggested(context, 31 * 60_000L, nowMs = T)
        TakeABreak.startBreak(context, 2, nowMs = T)
        assertFalse(TakeABreak.isPending(context))
    }

    @Test
    fun maybeLaterIsOfferedOncePerSession() {
        assertTrue(TakeABreak.breakState(context).canLater)
        TakeABreak.later(context, nowMs = T)
        assertFalse(TakeABreak.breakState(context).canLater)
        TakeABreak.onSessionReset(context)
        assertTrue(TakeABreak.breakState(context).canLater)
        TakeABreak.later(context, nowMs = T)
        TakeABreak.startBreak(context, 2, nowMs = T)
        TakeABreak.finishBreak(context, nowMs = T + 1)
        assertTrue(TakeABreak.breakState(context).canLater)
    }

    @Test
    fun turningBreaksOffEndsARunningBreak() {
        TakeABreak.saveSettings(context, mapOf("enabled" to true))
        TakeABreak.startBreak(context, 5, nowMs = T, color = 0xFF112233.toInt())
        assertEquals(0xFF112233.toInt(), TakeABreak.breakColor(context))
        TakeABreak.saveSettings(context, mapOf("enabled" to false))
        assertFalse(TakeABreak.timerRunning(context, T + 1))
        assertFalse(TakeABreak.takeCompletion(context, T + 10 * 60_000))
    }

    @Test
    fun theTimerRunsOnlyBetweenStartAndEnd() {
        assertFalse(TakeABreak.timerRunning(context, T))
        TakeABreak.startBreak(context, 2, nowMs = T)
        assertTrue(TakeABreak.timerRunning(context, T + 60_000))
        assertFalse(TakeABreak.timerRunning(context, T + 2 * 60_000))
        TakeABreak.finishBreak(context, T + 60_000)
        assertFalse(TakeABreak.timerRunning(context, T + 60_000))
    }

    @Test
    fun anAbandonedBreakStopsHoldingBackSuggestions() {
        TakeABreak.startBreak(context, 10, nowMs = T)
        assertFalse(TakeABreak.isBreakRunning(context, nowMs = T + 10 * 60_000 + TakeABreak.SNOOZE_MS))
    }

    @Test
    fun callsNavigationAndSystemScreensAreCritical() {
        assertTrue(TakeABreak.isCriticalMoment("com.instagram.android", AudioManager.MODE_IN_CALL))
        assertTrue(TakeABreak.isCriticalMoment("com.google.android.apps.maps", AudioManager.MODE_NORMAL))
        assertTrue(TakeABreak.isCriticalMoment("com.android.settings", AudioManager.MODE_NORMAL))
        assertTrue(TakeABreak.isCriticalMoment(null, AudioManager.MODE_NORMAL))
        assertFalse(TakeABreak.isCriticalMoment("com.instagram.android", AudioManager.MODE_NORMAL))
    }

    @Test
    fun takeABreakAloneKeepsTheServiceRunning() {
        assertFalse(BlockerService.shouldRun(context, RestrictionConfiguration()))
        TakeABreak.saveSettings(context, mapOf("enabled" to true))
        assertTrue(BlockerService.shouldRun(context, RestrictionConfiguration()))
    }

    private companion object {
        const val T = 1_800_000_000_000L
    }
}
