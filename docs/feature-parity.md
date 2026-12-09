# Feature parity

One row per user-facing feature, one column per platform. Update the row in the
same change that adds, removes or ports a feature, so this table never needs a
separate catch-up pass. Details belong in the linked stage documents, not here.

Status values: **Done**, **Partial** (note says what is missing), **Not started**,
**Not possible** (platform does not allow it; note says why).

Platform capabilities in code: `lib/src/domain/models/platform_capabilities.dart`.

## Shipped on develop

| Feature | Android | iOS | Windows | Notes |
| --- | --- | --- | --- | --- |
| Per-app usage tracking | Done | Not started | Done | iOS will draw usage in a DeviceActivityReport extension; Flutter never sees numbers. Windows tracks the active window. |
| Usage dashboard, calendar and detail charts | Done | Not started | Partial | Windows shows tracked data; no OS history. See `docs/usage-detail-charts.md`. |
| App categories | Done | Not started | Done | `docs/categories/` |
| OS usage history import | Done | Not possible | Not possible | Android UsageStats only. `docs/history-import/` |
| Daily app limits, schedules, block now | Done | Not started | Not started | iOS phase 2 (Screen Time shields). `docs/restrictions/` |
| Routines (grouped limits) | Done | Not started | Not started | |
| Unblock difficulty (easy, moderate, hard) | Done | Not started | Not started | Moderate is a 5-minute native cooldown. |
| Block screen | Done | Partial | Not started | Android: one Flutter screen (`BlockActivity`, entry `blockScreenMain`) for every blocked app, replacing the old overlay; as a real activity it pauses autoplaying video. Themed logo, "<App> is paused" pill, the limit reason, a hippo per theme, up to 3 user-chosen alternative apps with real icons that open in one tap (picked from the edit button, stored natively) and Go to home screen. iOS shield is a static placeholder; Apple draws it and it cannot launch apps. |
| Limit-approaching notifications | Done | Not started | Not started | |
| Vibration feedback | Done | Partial | Not possible | Flutter `HapticFeedback` for saves, toggles, refusals and picking apps (Android, iOS). Android block screen ticks natively. iOS shield cannot vibrate. Desktop has no haptics. Toggle: Settings > Vibration. |
| Home screen widget | Done | Not started | Not possible | `UsageWidgetProvider.kt` |
| Data export and import | Done | Not started | Not started | |
| Health Connect workouts import | Done | Not possible | Not possible | iOS equivalent would be HealthKit; not planned. `docs/health-connect/` |
| Cloud sync (optional) | Partial | Not started | Not started | `docs/backend/` |
| Localization (7 languages) | Done | Done | Done | Flutter strings; Android native strings for block reasons and notifications. |
| Onboarding | Done | Partial | Done | iOS needs the Screen Time authorization step. |

## In progress, not on develop yet

| Feature | Where | Notes |
| --- | --- | --- |
| Preferred usage limits with nudges | `feature/preferred-usage-themes` | Android edge overlays (amber, red). Red vibrates with two swelling buzzes (VIBRATE permission). |
| App opening awareness overlay | `feature/awareness-overlay` | Android only. On opening an app in the amber or red preferred-usage zone, the edge glow also shows a central card (clock or lock icon, time left or over, minutes used; light or dark to match the FocusTrace theme); red adds a Leave now button (home screen, app keeps running). 30 s per-app cooldown; reuses the BlockerService 1 s loop, no new permission. iOS would need a Screen Time shield; not started. |
| Take a break (continuous-use break reminders) | `feature/take-a-break` | Android only, off by default. BlockerService counts continuous screen-on, unlocked time from its 1 s loop (PowerManager and KeyguardManager, no extra UsageStats query); app switches keep counting, brief screen-off pauses, 5 min off resets. At 15/30/45/60 min it opens BreakActivity (Flutter entry `takeABreakMain`): hippo and scenery per theme, 2/5/10 min countdown that survives locking and process death. Maybe later (a 3 s hold, once per session) snoozes 30 min; End break is a 3 s hold; Back does nothing; leaving with Home or locking is no answer, so the screen returns on the next app opened, as it does while a break timer runs. A running break shows an ongoing notification with a countdown and a bar in the theme colour (custom view on Android 12+), and its end plays a double buzz. Turning breaks off asks first and ends a running break. Lowest priority: never shown over a block, a preferred-usage nudge, calls, navigation or system screens. Only screen-off time inside the break is reported as time away. Optional completion notification (inexact alarm, no exact-alarm permission). Settings > Digital wellbeing opens a dedicated themed break settings page with the existing options and an isolated, in-memory preview. iOS: not started. |
| Color themes (Midnight, Paper, Peach Rose, Sage) | `feature/preferred-usage-themes`; Sage on `feature/sage-theme` | The block screen follows the theme on `feature/block-screen`. Onboarding follows the chosen theme on `feature/onboarding-redesign`. |
| Onboarding redesign (six pages) | `feature/onboarding-redesign` | Welcome with live theme picker, time preview, preferred time and nudges, three permissions, pick apps (real icons, per-app preferred time, search, category chips, see all), goal with suggested defaults and an off-by-default pause toggle. Health Connect page removed from onboarding for v1 (still in Settings). |
| Weekly reflection | Shared Flutter Reports route | Android and Windows use local recorded metrics; iOS data integration not verified. Explicit editable mood per week in local settings, three bundled hippo scenes, all four themes. No mood inference or cloud sync. |
| Daily check-in | Shared Flutter home banner and route; Android evening reminder | Home banner with themed hippo (today only), mood + optional note per day in local settings, shown in the weekly reflection. Its evening reminder is part of the reminder engine (row below). No cloud sync. |
| Reminder engine | `feature/reminder-engine` | Android only; iOS and Windows not started. Settings > Digital wellbeing > Reminders: six opt-in notifications, all off by default. Evening check-in at a picked time (default 21:00), skipped once checked in. More screen time than usual: today vs the average of the last 7 days up to the same time of day (days without data left out, at least 3 needed), from +25/50/100% and always at least 30 min more, checked hourly, once a day. Weekly reflection: Sunday from 18:00 unless saved, opens Reports. Wind down: 20 min of screen time after bedtime, names the top app, once a night. Schedule starting soon: 10 min before a schedule rule starts, once per start. Reopening the same app: 5 opens in 10 min, once per app per hour, not for blocked apps or apps already showing a preferred-usage nudge. Engine rules: quiet hours from bedtime to wake up (default 23:00-07:00; only wind down and the check-in ignore them), at most 3 reminders a day, one notification channel. Time-based reminders run in a 15 min WorkManager job; schedule and reopen run in BlockerService's 1 s loop, which now also starts for them. Replaces the dev 94-98 fixed 9 PM check-in job and keeps its on/off state. |
| Reports redesign | `feature/preferred-usage-themes` | `docs/reports/` |
| Screen time patterns on Restrictions | `feature/screen-time-patterns` (on top of the onboarding redesign) | Category timeline for today, a week or a month from stored usage intervals, plus category totals from the daily snapshots. Week rows and a month matrix open a day's detail; the day bar zooms to active hours; tap a block for its apps, times and active versus elapsed time; tap a category to highlight it. Longest session and peak entertainment hour insight cards. No records, totals only and upcoming time are drawn differently. A dev-only fixture (`--dart-define=FOCUSTRACE_PATTERN_FIXTURE=true`, never in release) supplies sample days. Category colours come from each theme's `AppPalette.categoryColors`. Android only until iOS can read intervals (Windows sessions feed it too but untested there). |
| Usage card comparison panel | `feature/usage-card-comparison` | App rows on the dashboard: launches beside the category ("10 launches"), "54% of total" under the duration, the bar moved above one neutral panel with Yesterday (Previous day for past dates), Last 7 days and Last 30 days. Arrows and values carry the trend colour; productivity apps invert it as on the details screen. States: 0%, a neutral dash captioned "No usage" (no earlier use) or "No data" (too little history), >999% with the exact value spoken. Shared Flutter widget, so every platform that shows the dashboard gets it. Known calculation caveat: on the current day the comparison uses a partial day against complete earlier days, so "Yesterday" leans towards a decrease until the day ends. |
| Opt-in analytics | `feature/opt-in-analytics`, local commits | |
| Custom sounds | not started | Planned as opt-in, off by default; not possible on the iOS shield. |
