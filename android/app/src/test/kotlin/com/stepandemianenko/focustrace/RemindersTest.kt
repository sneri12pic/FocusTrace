package com.stepandemianenko.focustrace

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.util.Calendar

class RemindersTest {
    private val min = 60_000L

    private fun at(year: Int, month: Int, day: Int, hour: Int, minute: Int): Long =
        Calendar.getInstance().apply {
            clear()
            set(year, month - 1, day, hour, minute)
        }.timeInMillis

    @Test
    fun quietHoursWrapPastMidnight() {
        assertTrue(ReminderMath.inWindow(23 * 60 + 30, 23 * 60, 7 * 60))
        assertTrue(ReminderMath.inWindow(3 * 60, 23 * 60, 7 * 60))
        assertFalse(ReminderMath.inWindow(7 * 60, 23 * 60, 7 * 60))
        assertFalse(ReminderMath.inWindow(12 * 60, 23 * 60, 7 * 60))
        assertTrue(ReminderMath.inWindow(13 * 60, 9 * 60, 17 * 60))
        assertFalse(ReminderMath.inWindow(13 * 60, 9 * 60, 9 * 60))
    }

    @Test
    fun usageUpNeedsBothPercentAndThirtyMinutes() {
        val usual = listOf(60 * min, 60 * min, 60 * min, 0L)
        assertEquals(30 * min, ReminderMath.usageUpExtraMs(90 * min, usual, 50))
        assertNull(ReminderMath.usageUpExtraMs(89 * min, usual, 50)) // under 30 min more
        assertNull(ReminderMath.usageUpExtraMs(110 * min, usual, 100)) // under +100%
        // 20 vs 10 min is +100% but too small to matter.
        assertNull(ReminderMath.usageUpExtraMs(20 * min, listOf(10 * min, 10 * min, 10 * min), 25))
        // Too few days with data: no baseline, no reminder.
        assertNull(ReminderMath.usageUpExtraMs(300 * min, listOf(60 * min, 60 * min, 0L, 0L), 25))
    }

    @Test
    fun nextScheduleStartHonoursWeekdays() {
        val rule = RestrictionRule("tiktok", "TikTok", RestrictionRuleType.Schedule,
            startMinute = 14 * 60, endMinute = 16 * 60, weekdays = listOf(3)) // Wednesday
        val wed = at(2026, 12, 9, 13, 55) // a Wednesday
        assertEquals(at(2026, 12, 9, 14, 0), ReminderMath.nextScheduleStartMs(rule, wed))
        assertNull(ReminderMath.nextScheduleStartMs(rule, at(2026, 12, 10, 13, 55)))
        // Already started today: next is tomorrow (Thursday), not on its days.
        assertNull(ReminderMath.nextScheduleStartMs(rule, at(2026, 12, 9, 14, 0)))
    }

    @Test
    fun weekKeyIsMondayAndBedtimeLooksBack() {
        assertEquals("2026-12-07", ReminderMath.weekKey(at(2026, 12, 13, 20, 0))) // Sunday
        assertEquals("2026-12-07", ReminderMath.weekKey(at(2026, 12, 7, 0, 5)))
        assertEquals(at(2026, 12, 8, 23, 0), ReminderMath.lastBedtimeMs(at(2026, 12, 9, 1, 0), 23 * 60))
        assertEquals(at(2026, 12, 9, 23, 0), ReminderMath.lastBedtimeMs(at(2026, 12, 9, 23, 30), 23 * 60))
    }

    @Test
    fun reopenCountsOnlyReturnsWithinTenMinutes() {
        val tracker = ReopenTracker()
        var now = 0L
        assertEquals(1, tracker.onForeground("ig", now))
        assertEquals(0, tracker.onForeground("ig", now + 1000)) // still in front
        repeat(4) {
            now += min
            tracker.onForeground(null, now) // home or screen off
            now += min
            assertEquals(it + 2, tracker.onForeground("ig", now))
        }
        now += 11 * min
        tracker.onForeground("chrome", now)
        assertEquals(1, tracker.onForeground("ig", now + 1))
    }
}
