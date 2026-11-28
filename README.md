
# FocusTrace

[![CI](https://github.com/sneri12pic/FocusTrace/actions/workflows/ci.yml/badge.svg)](https://github.com/sneri12pic/FocusTrace/actions/workflows/ci.yml)

FocusTrace is a transparent, local-first screen-time tracker for Android and Windows, built with Flutter, Riverpod, SQLite, and native Kotlin integration on Android.

## Demo
<p align="center">
  <img src="docs/images/demo/demo-1.png" width="260" alt="Usage Bubbles dashboard in the Peach Rose theme, where bigger bubbles mean more time spent" />
  <img src="docs/images/demo/demo-12.png" width="260" alt="Usage Bubbles dashboard in the light Paper theme" />
  <img src="docs/images/demo/demo-13.png" width="260" alt="Usage Bubbles dashboard in the dark Midnight theme" />
</p>

<p align="center">
  <img src="docs/images/demo/demo-2.png" width="260" alt="Usage by category breakdown with time and share of the day per category" />
  <img src="docs/images/demo/demo-3.png" width="260" alt="Current list of apps with usage time, launch counts, category tags and day, week and month trend badges" />
</p>
<p align="center">
  <img src="docs/images/demo/demo-4.png" width="260" alt="App detail for TikTok with monthly totals, daily average, app opens and longest session" />
  <img src="docs/images/demo/demo-5.png" width="260" alt="24-hour clock timeline of when an app was used, above a weekly bar chart with a trend line" />
  <img src="docs/images/demo/demo-6.png" width="260" alt="Monthly calendar heatmap coloured by daily usage" />
</p>
<p align="center">
  <img src="docs/images/demo/demo-7.png" width="260" alt="Restrictions screen with active daily limits and apps to limit ranked by average use" />
  <img src="docs/images/demo/demo-8.png" width="260" alt="Daily limit sheet with duration presets, comparison to the daily average and unblocking difficulty" />
  <img src="docs/images/demo/demo-9.png" width="260" alt="Schedule sheet with a clock dial for blocking an app from 21:00 to 07:00" />
</p>
<p align="center">
  <img src="docs/images/demo/demo-10.png" width="260" alt="Preferred usage time with gentle daily targets for a category and an app" />
  <img src="docs/images/demo/demo-11.png" width="260" alt="Weekly report with totals, usage by time of day and habit formation insights" />
</p>
<p align="center">
  <img src="docs/images/demo/demo-14.png" width="260" alt="Amber screen edge and a 4 min left pill over TikTok as preferred usage time runs out" />
  <img src="docs/images/demo/demo-15.png" width="260" alt="Red screen edge and a 59 min over pill over TikTok after passing the preferred usage time" />
</p>
<p align="center"><em>Gentle nudges: an amber edge when you're close to your preferred time, red once you're past it. Nothing is blocked.</em></p>

## Features

- Android usage summaries through Android Usage Access and `UsageStatsManager`
- Windows active-window tracking while the app is open
- Local SQLite storage for usage sessions and settings
- A dashboard for today's tracked usage, including a usage bubble chart where bigger bubbles mean more time spent
- Cached Android dashboard content that stays visible during refresh, with independent icon loading and cached bubble animation layouts
- [Swipeable app-detail charts](docs/usage-detail-charts.md) with smooth usage curves and a remembered chart choice
- Android app blocking through immediate restrictions, schedules, and daily limits
- App routines with optional shared daily allowances, per-app inclusion controls, usage progress, and limit warnings
- A settings screen to configure the Windows tracking interval and idle timeout, and to clear local data
- In-app language switching with translated Flutter and Android blocker UI
- Portable JSON export/import for local history, settings, and restrictions

FocusTrace does not implement hidden monitoring, keylogging, screenshots, clipboard reading, browser history reading, or content monitoring.

## Platforms

- Android: reads today's app usage after the user grants Usage Access.
- Windows: tracks the active desktop window only while FocusTrace is open and tracking is manually started.

iOS, macOS, and Linux are not part of the MVP, but the architecture keeps platform data sources isolated so they can be added later.

## Languages

FocusTrace can follow the device language or use a language selected in Settings. The initial language pack includes English, Spanish, French, German, Brazilian Portuguese, Japanese, and Ukrainian. The choice is stored locally and is preserved when usage data is cleared.

## Android Usage Access

Android protects app-usage data behind the Usage Access settings screen. FocusTrace checks whether this access is granted and shows a permission card when it is missing.

The app declares:

```xml
<uses-permission android:name="android.permission.PACKAGE_USAGE_STATS" tools:ignore="ProtectedPermissions" />
```

FocusTrace opens the system Usage Access settings when you press **Open Usage Access Settings**. After granting access, return to the app and refresh.

## Windows Tracking

Windows tracking is manual and session-based:

1. Open FocusTrace.
2. Press **Start Tracking**.
3. FocusTrace periodically reads the foreground window title and process name. The polling interval (default 5 seconds) and idle timeout (default 60 seconds) can be changed on the Settings screen.
4. Press **Stop Tracking** to end the current session.

Tracking stops when the app is closed. Background startup and tray tracking are not implemented in the MVP.

## Run

Install dependencies:

```sh
flutter pub get
```

Run on Android:

```sh
flutter run -d android
```

Run on Windows:

```sh
flutter run -d windows
```

## Tests

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

Android JVM tests, lint, and a debug APK build:

```powershell
cd android
.\gradlew.bat :app:testDebugUnitTest :app:lintDebug :app:assembleDebug --no-daemon
```

[CI](.github/workflows/ci.yml) runs the Flutter, Android and backend checks on every push and on pull requests to `master` and `develop`. The [case study](docs/performance/README.md#verification) links the regression coverage; [benchmark instructions](benchmark/README.md) explain how to inspect or repeat the measurements.

## Privacy

All usage data is stored locally in SQLite on the device, and it stays there unless you create an account and turn on cloud sync. **Clear Local Data** on the Settings screen removes stored usage sessions and settings from the local database.

Cloud sync is optional, off by default, and present only in builds configured with a sync server (`FOCUSTRACE_SYNC_BASE_URL`; release builds accept `https://` only). Tracking, restrictions and blocking never depend on it.

- Creating an account or signing in sends the email address and password to the sync server, which stores the email and an Argon2id hash of the password.
- With **Sync this device** on, the app uploads per-app daily totals (date, time zone, package name, app name, seconds used, launch count), a device name (the phone model) and a random app-generated installation id, on **Sync now** and about every six hours in the background.
- Never uploaded: window titles, session-level or interval data, icons, restrictions, schedules, settings, hardware or advertising identifiers.
- Turn it off with **Settings → Account & sync → Sync this device** or **Log out**; data already synced stays on the server.
- **Settings → Account & sync → Delete account**, confirmed with the password, deletes the account and everything synced to it. Local history is kept, and **Clear Local Data** does not delete server data.

See the [privacy policy](docs/privacy.html) and the [account deletion page](docs/delete-account.html).

Portable backups can be created and restored from **Settings → Backup and
restore**. The JSON file remains under the user's control and should be treated
as private because it contains usage history and settings.

## Measured engineering improvements

Performance work reduced repeated Android event processing and made the dashboard useful sooner. These are recorded **physical-device debug-build results**, with raw measurements and regression tests in this repository.

| Measurement (median / p50) | Before | After | Reduction |
|---|---:|---:|---:|
| Android UsageStats query and iteration time per blocker tick | 35.026 ms | 3.626 ms | **89.6%** |
| Total blocker tick time | 59.044 ms | 32.977 ms | **44.1%** |
| UsageEvents processed per blocker tick | 3,432 | 4 | **99.9%** |
| Dashboard open to first graph frame | 1,340.781 ms | 790.883 ms | **41.0%** |
| Icon placeholder duration, process-cold launch | 1,027.124 ms | 576.696 ms | **43.9%** |

Measured on one Samsung SM-A366B running Android 16, on 21 and 27 August 2026. The blocker comparison includes 90 baseline / 97 optimized ticks; the dashboard comparison includes 30 opens per version; the cold-icon comparison includes 15 per version. Each row compares its own experiment's baseline and follow-up.

The dashboard result requires a saved same-day snapshot and starts at the Flutter dashboard screen, excluding earlier activity/engine startup. Fresh usage completion became slower in that experiment (683.059 → 1,220.135 ms median): cached content is shown first while live data refreshes. Battery life and release-build performance were not measured.

**[Read the engineering case study, evidence, and CV-ready accomplishments →](docs/performance/README.md)**

### Older-device baseline

On 7 September 2026, a Samsung SM-M135F running Android 14 (32-bit ARM) completed
five process-cold and five activity-warm dashboard captures using imported history:
42 stored days, 926 daily records, and 5,214 usage intervals.

| Measurement (median / p50) | Process cold | Activity warm |
|---|---:|---:|
| Dashboard open to first graph frame | 3,471.035 ms | 3,480.474 ms |
| Icon placeholder duration | 1,181.067 ms | 888.940 ms |

All ten captures completed with all six dashboard icons available. These are
debug-build measurements of today's dashboard with imported history in storage;
graph timing excludes activity/engine startup. They are a separate device baseline,
not a controlled comparison with the August results or release-mode FPS.
See the [full report, p95 timings, and raw captures](benchmark/android/results/2026-09-07-sm-m135f-imported/README.md).

## Play update recovery

If Google Play reports that FocusTrace cannot be updated because an existing
package conflicts or has a different signature, do not uninstall before saving
the local data. Follow the verified diagnosis and recovery procedure in
[docs/releases/PLAY_SIGNING_RECOVERY.md](docs/releases/PLAY_SIGNING_RECOVERY.md).

## Roadmap

- macOS support using `NSWorkspace.frontmostApplication`
- iOS support using Screen Time APIs where possible
- App categories
- Weekly and monthly reports
- Optional CSV reporting export
