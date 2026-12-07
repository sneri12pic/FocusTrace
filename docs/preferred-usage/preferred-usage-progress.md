# Preferred usage time — progress

Date: 2026-12-07
Agent: Codex
Goal: regroup preferred usage with Take a break, and provide a dedicated break
settings screen without changing either reminder engine.

Completed: Digital wellbeing section, compact break summary, themed break
settings page, existing duration/notification preferences, and an in-memory
preview of the actual break overlay. Preferred usage keeps its existing route.
Files materially changed: `settings_screen.dart`, `take_a_break_settings.dart`,
localizations and `test/take_a_break_settings_test.dart`.
Verification: ARB key/placeholder parity and git diff --check passed.
Flutter analysis/format/widget tests unavailable (SDK initialization blocked).
Decisions made: preview uses a separate in-memory channel; native break
settings and engine remain unchanged.
Remaining: run Flutter checks and compare all four themes on device.
Risks / unresolved questions: parallel overlay edits may require merging
shared localization files.
Relevant commit: none yet.

Date: 2026-11-01
Agent: Claude
Goal: finer time options than 15 minute steps, and a better editor.

Completed: replaced the slider dialog with a bottom sheet: large time readout,
quick presets and hour and minute wheels at one-minute precision.
Files materially changed: `preferred_limits_editor.dart`, new
`test/preferred_minutes_sheet_test.dart`.
Decisions made: see the architecture document, "Setting a time".
Remaining: device check of the sheet and the wheels.
Relevant commit: none yet.

Date: 2026-10-30
Agent: Claude
Goal: replace the permanent outline with a brief, calmer nudge.

Completed: edge glow and time label, `NudgeSchedule`, native strings for all
seven languages, tests.
Files materially changed: `BlockerService.kt`, `RestrictionRules.kt`, `res/values*/strings.xml`.
Decisions made: see the architecture document; no accessibility permission.
Remaining: device check of the nudge.
Relevant commit: none yet.

Date: 2026-10-30
Agent: Claude
Goal: preferred usage time per category or app, with a red outline and no blocking.

Completed: model and storage, native outline, onboarding page, Settings screen,
translations for all seven languages, tests.
Files materially changed: `preferred_limit.dart`, `restrictions_view_model.dart`,
`preferred_limits_editor.dart`, `onboarding_screen.dart`, `settings_screen.dart`,
`BlockerService.kt`, `RestrictionRules.kt`.
Verification: `flutter analyze` no issues; `flutter test` all passed;
`gradlew :app:testDebugUnitTest` for restriction tests passed.
Decisions made: close threshold is 90%; new onboarding page sits before the
existing "Choose what to limit" page, which still creates blocking daily limits.
Remaining: device check of the outline.
Risks / unresolved questions: the two onboarding pages overlap in purpose.
Relevant commit: none yet.
