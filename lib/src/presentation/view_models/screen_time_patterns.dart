import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/app_usage_interval.dart';
import '../../domain/models/usage_item.dart';
import '../../domain/repositories/report_repository.dart';
import '../providers.dart';
import 'screen_time_patterns_fixture.dart';

enum PatternPeriod { day, week, month }

/// Which period the Screen time patterns card shows, and the day it is
/// anchored on (any day inside the period).
final patternPeriodProvider = StateProvider<PatternPeriod>(
  (ref) => PatternPeriod.day,
);
final patternAnchorProvider = StateProvider<DateTime>((ref) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
});

typedef _PatternKey = (PatternPeriod, DateTime);

/// Reads stored usage for the period once; the timeline is derived below, so
/// a category change or a rebuild never queries the database again.
final _patternSourceProvider = FutureProvider.autoDispose
    .family<(UsageReportSourceData, DateTime), _PatternKey>((ref, key) async {
      final (from, to) = patternRange(key.$1, key.$2);
      final now = DateTime.now();
      final until = to.isAfter(now) ? now : to;
      if (patternFixtureEnabled) return (patternFixture(from, until), until);
      final source = await ref
          .watch(reportRepositoryProvider)
          .loadSourceData(from, until.isAfter(from) ? until : from);
      return (source, until);
    });

final screenTimePatternsProvider = Provider.autoDispose
    .family<AsyncValue<ScreenTimePatterns>, _PatternKey>((ref, key) {
      final overrides =
          ref.watch(appCategoriesViewModelProvider).asData?.value ??
          const <String, UsageCategory>{};
      final (from, to) = patternRange(key.$1, key.$2);
      return ref
          .watch(_patternSourceProvider(key))
          .whenData(
            (data) => ScreenTimePatterns.fromSource(
              data.$1,
              from,
              to,
              data.$2,
              overrides,
            ),
          );
    });

/// Pull-to-refresh on Restrictions reloads the shown period.
void refreshScreenTimePatterns(WidgetRef ref) =>
    ref.invalidate(_patternSourceProvider);

/// [from, to) of the period holding [anchor]; weeks start on Monday, matching
/// the Restrictions "This week" insights.
(DateTime, DateTime) patternRange(PatternPeriod period, DateTime anchor) =>
    switch (period) {
      PatternPeriod.day => (
        DateTime(anchor.year, anchor.month, anchor.day),
        DateTime(anchor.year, anchor.month, anchor.day + 1),
      ),
      PatternPeriod.week => (
        DateTime(anchor.year, anchor.month, anchor.day - anchor.weekday + 1),
        DateTime(anchor.year, anchor.month, anchor.day - anchor.weekday + 8),
      ),
      PatternPeriod.month => (
        DateTime(anchor.year, anchor.month),
        DateTime(anchor.year, anchor.month + 1),
      ),
    };

/// The same position one period earlier or later.
DateTime shiftAnchor(PatternPeriod period, DateTime anchor, int step) =>
    switch (period) {
      PatternPeriod.day => DateTime(
        anchor.year,
        anchor.month,
        anchor.day + step,
      ),
      PatternPeriod.week => DateTime(
        anchor.year,
        anchor.month,
        anchor.day + 7 * step,
      ),
      // Day 1 so Jan 31 + 1 month is February, not March 3.
      PatternPeriod.month => DateTime(anchor.year, anchor.month + step),
    };

/// A stretch of continuous use of one category. Consecutive intervals of the
/// same category merge across gaps up to [mergeGap]; longer gaps stay empty.
class PatternSegment {
  PatternSegment(this.category, this.start, this.end, this.apps);

  final UsageCategory category;
  final DateTime start;
  DateTime end;

  /// Seconds per app name inside the segment, in first-use order.
  final Map<String, int> apps;

  int get seconds => apps.values.fold(0, (sum, s) => sum + s);
}

/// One local calendar day of the timeline: [start, end) is that day's real
/// length, so 23 and 25 hour DST days still draw edge to edge.
class PatternDay {
  PatternDay(this.start, this.end, this.segments, {this.hasTotals = false});

  final DateTime start;
  final DateTime end;
  final List<PatternSegment> segments;

  /// The day has a stored totals snapshot. With no segments either, nothing
  /// was recorded at all ("No records"), which is not the same as no use.
  final bool hasTotals;

  bool get hasRecords => hasTotals || segments.isNotEmpty;
}

/// The longest stretch of one app in the foreground: its intervals joined
/// across gaps up to [ScreenTimePatterns.mergeGap].
class LongestSession {
  const LongestSession(this.appName, this.category, this.start, this.seconds);

  final String appName;
  final UsageCategory category;
  final DateTime start;
  final int seconds;
}

/// The local clock hour holding the most entertainment use across the period.
class PeakHour {
  const PeakHour(this.hour, this.seconds);

  final int hour;
  final int seconds;
}

class ScreenTimePatterns {
  const ScreenTimePatterns({
    required this.days,
    required this.categorySeconds,
    required this.until,
    this.longestSession,
    this.peakEntertainment,
  });

  final List<PatternDay> days;

  /// Time after this has not happened yet (drawn as upcoming, not inactive).
  final DateTime until;

  /// Null below [minimumInsightSeconds]: a few seconds is not an insight.
  final LongestSession? longestSession;
  final PeakHour? peakEntertainment;

  static const minimumInsightSeconds = 5 * 60;

  /// Category totals from the per-day app totals every other screen uses, so
  /// the numbers match Home and Reports; a day with no stored totals falls
  /// back to its timeline. Longest first, zero rows left out.
  final List<(UsageCategory, int)> categorySeconds;

  bool get isEmpty =>
      categorySeconds.isEmpty && days.every((d) => d.segments.isEmpty);

  static const mergeGap = Duration(minutes: 1);

  factory ScreenTimePatterns.fromSource(
    UsageReportSourceData source,
    DateTime from,
    DateTime to,
    DateTime until,
    Map<String, UsageCategory> overrides,
  ) {
    UsageCategory categoryOf(String appKey, String appName) =>
        overrides[appKey] ?? automaticUsageCategory(appName);

    final totals = <UsageCategory, int>{};
    final daysWithTotals = <DateTime>{};
    for (final row in source.dailyUsage) {
      final day = DateTime(row.day.year, row.day.month, row.day.day);
      if (day.isBefore(from) || !day.isBefore(to)) continue;
      daysWithTotals.add(day);
      final category = resolveUsageCategory(row.summary, overrides);
      totals[category] =
          (totals[category] ?? 0) + row.summary.totalDurationSeconds;
    }

    final days = <PatternDay>[];
    for (
      var start = from;
      start.isBefore(to);
      start = DateTime(start.year, start.month, start.day + 1)
    ) {
      days.add(
        PatternDay(
          start,
          DateTime(start.year, start.month, start.day + 1),
          <PatternSegment>[],
          hasTotals: daysWithTotals.contains(start),
        ),
      );
    }

    // Only one app is in the foreground at a time, so where stored intervals
    // overlap (a re-imported day, a session row next to an OS interval) the
    // earlier one wins and the later one starts where it ends. Nothing is
    // counted twice.
    final intervals = [...source.intervals]
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    var cursor = from;
    var dayIndex = 0;
    final entertainmentByHour = List.filled(24, 0);
    LongestSession? longest;
    String? sessionApp;
    String? sessionKey;
    DateTime? sessionStart;
    DateTime? sessionEnd;
    var sessionSeconds = 0;
    void closeSession() {
      if (sessionApp != null &&
          (longest == null || sessionSeconds > longest!.seconds)) {
        longest = LongestSession(
          sessionApp,
          categoryOf(sessionKey!, sessionApp),
          sessionStart!,
          sessionSeconds,
        );
      }
    }

    for (final AppUsageInterval interval in intervals) {
      var start = interval.startedAt.isBefore(cursor)
          ? cursor
          : interval.startedAt;
      // Open or future-dated rows never draw past now.
      final end = interval.endedAt.isAfter(until) ? until : interval.endedAt;
      if (!end.isAfter(start)) continue;
      cursor = end;
      final category = categoryOf(interval.appKey, interval.appName);
      if (sessionApp == interval.appName &&
          start.difference(sessionEnd!) <= mergeGap) {
        sessionSeconds += end.difference(start).inSeconds;
      } else {
        closeSession();
        sessionApp = interval.appName;
        sessionKey = interval.appKey;
        sessionStart = start;
        sessionSeconds = end.difference(start).inSeconds;
      }
      sessionEnd = end;
      if (category == UsageCategory.entertainment) {
        // Split at clock hours: actual intervals, never distributed totals.
        for (var t = start; t.isBefore(end);) {
          var next = DateTime(t.year, t.month, t.day, t.hour + 1);
          // Guards a repeated DST hour from looping on the same instant.
          if (!next.isAfter(t)) next = t.add(const Duration(hours: 1));
          final stop = next.isBefore(end) ? next : end;
          entertainmentByHour[t.hour] += stop.difference(t).inSeconds;
          t = stop;
        }
      }
      // Split at local midnights so each day row owns its part.
      while (start.isBefore(end)) {
        while (dayIndex < days.length && !start.isBefore(days[dayIndex].end)) {
          dayIndex++;
        }
        if (dayIndex == days.length) break;
        final day = days[dayIndex];
        final stop = end.isBefore(day.end) ? end : day.end;
        final seconds = stop.difference(start).inSeconds;
        final last = day.segments.lastOrNull;
        if (last != null &&
            last.category == category &&
            start.difference(last.end) <= mergeGap) {
          last.end = stop;
          last.apps[interval.appName] =
              (last.apps[interval.appName] ?? 0) + seconds;
        } else {
          day.segments.add(
            PatternSegment(category, start, stop, {interval.appName: seconds}),
          );
        }
        start = stop;
      }
    }
    // A day whose totals snapshot is not written yet (a fresh install, the
    // first minutes after midnight) counts its timeline instead of nothing.
    for (final day in days) {
      if (daysWithTotals.contains(day.start)) continue;
      for (final segment in day.segments) {
        totals[segment.category] =
            (totals[segment.category] ?? 0) + segment.seconds;
      }
    }
    final categorySeconds = [
      for (final e in totals.entries)
        if (e.value > 0) (e.key, e.value),
    ]..sort((a, b) => b.$2.compareTo(a.$2));
    closeSession();
    var peak = 0;
    for (var h = 1; h < 24; h++) {
      if (entertainmentByHour[h] > entertainmentByHour[peak]) peak = h;
    }
    return ScreenTimePatterns(
      days: days,
      categorySeconds: categorySeconds,
      until: until,
      longestSession: (longest?.seconds ?? 0) >= minimumInsightSeconds
          ? longest
          : null,
      peakEntertainment: entertainmentByHour[peak] >= minimumInsightSeconds
          ? PeakHour(peak, entertainmentByHour[peak])
          : null,
    );
  }
}
