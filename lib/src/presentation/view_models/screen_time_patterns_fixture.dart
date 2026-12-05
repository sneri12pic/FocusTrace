import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../domain/models/app_usage_interval.dart';
import '../../domain/models/app_usage_summary.dart';
import '../../domain/models/daily_app_usage.dart';
import '../../domain/repositories/report_repository.dart';

/// Development-only sample usage for the Screen time patterns card, so its
/// layouts can be judged with realistic days. Off unless the build passes
/// `--dart-define=FOCUSTRACE_PATTERN_FIXTURE=true`, and never in release
/// builds. Nothing is written anywhere: the card reads it instead of the
/// repository, so real records are never touched.
const patternFixtureEnabled =
    bool.fromEnvironment('FOCUSTRACE_PATTERN_FIXTURE') && !kReleaseMode;

/// Deterministic per day. Some days have no records at all, and some only
/// have totals (as imported OS history does), to exercise those states.
UsageReportSourceData patternFixture(DateTime from, DateTime until) {
  final intervals = <AppUsageInterval>[];
  final daily = <DailyAppUsage>[];
  for (
    var day = DateTime(from.year, from.month, from.day - 1);
    day.isBefore(until);
    day = DateTime(day.year, day.month, day.day + 1)
  ) {
    if (day.day % 9 == 2) continue; // no records
    final dayIntervals = _day(day, until);
    final totals = <String, int>{};
    for (final i in dayIntervals) {
      totals[i.appName] = (totals[i.appName] ?? 0) + i.durationSeconds;
    }
    final sum = totals.values.fold(0, (a, b) => a + b);
    for (final e in totals.entries) {
      daily.add(
        DailyAppUsage(
          day: day,
          summary: AppUsageSummary(
            appName: e.key,
            packageName: e.key.toLowerCase().replaceAll(' ', '.'),
            totalDurationSeconds: e.value,
            percentageOfTotal: sum == 0 ? 0 : e.value / sum * 100,
          ),
        ),
      );
    }
    if (day.day % 10 != 3) intervals.addAll(dayIntervals); // else totals only
  }
  return UsageReportSourceData(
    dailyUsage: daily,
    intervals: intervals,
    restrictionEvents: const [],
  );
}

List<AppUsageInterval> _day(DateTime day, DateTime until) {
  final rnd = Random(day.year * 10000 + day.month * 100 + day.day);
  final weekend = day.weekday >= DateTime.saturday;
  final out = <AppUsageInterval>[];
  int j(int base, int spread) => base + rnd.nextInt(spread + 1);

  // (start minute of day, [(app, minutes, gap after)])
  final blocks = <(int, List<(String, int, int)>)>[
    (
      j(6 * 60 + 50, 40),
      [
        ('WhatsApp', j(3, 4), 1),
        ('Chrome', j(5, 8), 0),
        ('Gmail', j(2, 4), 6),
        ('Instagram', j(4, 8), 0),
      ],
    ),
    if (day.weekday.isOdd) (j(8 * 60, 20), [('Strava', j(15, 20), 0)]),
    if (!weekend)
      (
        j(9 * 60 + 20, 20),
        [
          ('Docs Editor', j(25, 25), 2),
          ('Slack', j(2, 4), 0),
          ('Docs Editor', j(30, 20), 8),
          ('Chrome', j(6, 10), 0),
          ('Slack', j(3, 4), 15),
          ('Docs Editor', j(20, 20), 0),
        ],
      ),
    (
      j(12 * 60 + 25, 15),
      [('YouTube', j(12, 15), 0), ('WhatsApp', j(2, 3), 0)],
    ),
    if (!weekend)
      (
        j(13 * 60 + 40, 20),
        [
          ('Docs Editor', j(35, 30), 3),
          ('Chrome', j(8, 12), 0),
          ('Slack', j(2, 3), 20),
          ('Docs Editor', j(25, 25), 0),
        ],
      )
    else
      (
        j(14 * 60, 60),
        [
          ('YouTube', j(25, 30), 10),
          ('Chrome', j(10, 15), 0),
          ('Instagram', j(8, 10), 0),
        ],
      ),
    (
      j(17 * 60 + 30, 30),
      [('Settings', j(1, 2), 4), ('Instagram', j(6, 10), 0)],
    ),
    (
      j(19 * 60 + 20, 40),
      [
        ('Netflix', j(35, 40), 4),
        ('WhatsApp', j(3, 4), 0),
        ('Instagram', j(5, 10), 12),
        ('YouTube', j(15, 30), 0),
      ],
    ),
    if (rnd.nextBool()) (j(22 * 60 + 30, 30), [('Instagram', j(5, 12), 0)]),
  ];

  for (final (startMinute, sessions) in blocks) {
    var t = DateTime(day.year, day.month, day.day, 0, startMinute);
    for (final (app, minutes, gap) in sessions) {
      var end = t.add(Duration(minutes: minutes));
      if (!t.isBefore(until)) return out;
      if (end.isAfter(until)) end = until;
      out.add(
        AppUsageInterval(
          id: 'fixture:$app:${t.millisecondsSinceEpoch}',
          appKey: app.toLowerCase().replaceAll(' ', '.'),
          appName: app,
          startedAt: t,
          endedAt: end,
        ),
      );
      t = end.add(Duration(minutes: gap, seconds: 20));
    }
  }
  return out;
}
