import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrace/l10n/generated/app_localizations.dart';
import 'package:focustrace/src/domain/models/app_usage_interval.dart';
import 'package:focustrace/src/domain/models/app_usage_summary.dart';
import 'package:focustrace/src/domain/models/daily_app_usage.dart';
import 'package:focustrace/src/domain/models/usage_item.dart';
import 'package:focustrace/src/domain/models/restriction_event.dart';
import 'package:focustrace/src/domain/repositories/report_repository.dart';
import 'package:focustrace/src/domain/repositories/settings_repository.dart';
import 'package:focustrace/src/presentation/app_theme.dart';
import 'package:focustrace/src/presentation/providers.dart';
import 'package:focustrace/src/presentation/widgets/screen_time_patterns_card.dart';
import 'package:focustrace/src/presentation/view_models/screen_time_patterns.dart';
import 'package:focustrace/src/presentation/view_models/screen_time_patterns_fixture.dart';

AppUsageInterval _i(String name, DateTime start, Duration length) =>
    AppUsageInterval(
      id: '$name${start.millisecondsSinceEpoch}',
      appKey: name.toLowerCase(),
      appName: name,
      startedAt: start,
      endedAt: start.add(length),
    );

void main() {
  cardTests();
  fallbackTest();
  insightTests();

  test('ranges: Monday weeks, month steps from day 1', () {
    final (wFrom, wTo) = patternRange(
      PatternPeriod.week,
      DateTime(2026, 12, 4),
    );
    expect(wFrom, DateTime(2026, 11, 30));
    expect(wTo, DateTime(2026, 12, 7));
    expect(
      shiftAnchor(PatternPeriod.month, DateTime(2026, 1, 31), 1),
      DateTime(2026, 2),
    );
    expect(
      patternRange(PatternPeriod.month, DateTime(2026, 2, 10)).$2,
      DateTime(2026, 3),
    );
  });

  test('timeline merges short gaps, keeps real gaps, trims overlaps, '
      'splits at midnight and stops at now', () {
    final from = DateTime(2026, 12, 3);
    final to = DateTime(2026, 12, 5);
    final now = DateTime(2026, 12, 4, 12);
    final source = UsageReportSourceData(
      dailyUsage: [
        DailyAppUsage(
          day: DateTime(2026, 12, 3),
          summary: const AppUsageSummary(
            appName: 'YouTube',
            packageName: 'youtube',
            totalDurationSeconds: 1800,
            percentageOfTotal: 100,
          ),
        ),
        DailyAppUsage(
          day: DateTime(2026, 12, 4),
          summary: const AppUsageSummary(
            appName: 'Notes',
            packageName: 'notes',
            totalDurationSeconds: 600,
            percentageOfTotal: 100,
          ),
        ),
        // Outside the range: not counted.
        DailyAppUsage(
          day: DateTime(2026, 12, 2),
          summary: const AppUsageSummary(
            appName: 'YouTube',
            packageName: 'youtube',
            totalDurationSeconds: 999,
            percentageOfTotal: 100,
          ),
        ),
      ],
      intervals: [
        _i('YouTube', DateTime(2026, 12, 3, 9), const Duration(minutes: 10)),
        // 30 s later, same category: merges, Instagram listed inside.
        _i(
          'Instagram',
          DateTime(2026, 12, 3, 9, 10, 30),
          const Duration(minutes: 5),
        ),
        // Overlaps the previous interval by 2 minutes: trimmed, not doubled.
        _i(
          'YouTube',
          DateTime(2026, 12, 3, 9, 13, 30),
          const Duration(minutes: 4),
        ),
        // 20 minutes later: a genuine gap, its own segment.
        _i(
          'YouTube',
          DateTime(2026, 12, 3, 9, 37, 30),
          const Duration(minutes: 5),
        ),
        // Crosses midnight into the 4th.
        _i(
          'Chrome',
          DateTime(2026, 12, 3, 23, 50),
          const Duration(minutes: 20),
        ),
        // Still open past now: clipped at now.
        _i('Notes', DateTime(2026, 12, 4, 11, 50), const Duration(hours: 1)),
      ],
      restrictionEvents: const [],
    );

    final result = ScreenTimePatterns.fromSource(source, from, to, now, const {
      'notes': UsageCategory.productivity,
    });

    expect(result.days, hasLength(2));
    final first = result.days[0].segments;
    expect(first.map((s) => s.category), [
      UsageCategory.entertainment,
      UsageCategory.entertainment,
      UsageCategory.web,
    ]);
    expect(first[0].start, DateTime(2026, 12, 3, 9));
    expect(first[0].end, DateTime(2026, 12, 3, 9, 17, 30));
    expect(first[0].apps, {'YouTube': 600 + 120, 'Instagram': 300});
    expect(first[2].end, DateTime(2026, 12, 4));

    final second = result.days[1].segments;
    expect(second.first.category, UsageCategory.web);
    expect(second.first.start, DateTime(2026, 12, 4));
    expect(second.first.seconds, 600);
    expect(second.last.category, UsageCategory.productivity);
    expect(second.last.end, now);

    expect(result.categorySeconds, [
      (UsageCategory.entertainment, 1800),
      (UsageCategory.productivity, 600),
    ]);
    expect(result.isEmpty, false);
  });

  test('a period with nothing recorded is empty', () {
    final result = ScreenTimePatterns.fromSource(
      const UsageReportSourceData(
        dailyUsage: [],
        intervals: [],
        restrictionEvents: [],
      ),
      DateTime(2026, 12, 1),
      DateTime(2026, 12, 2),
      DateTime(2026, 12, 2),
      const {},
    );
    expect(result.isEmpty, true);
    expect(result.days.single.segments, isEmpty);
  });
}

class _Reports implements ReportRepository {
  _Reports(this.source);
  final UsageReportSourceData source;
  @override
  Future<UsageReportSourceData> loadSourceData(DateTime f, DateTime t) async =>
      source;
  @override
  Future<void> recordRestrictionEvent(RestrictionEvent event) async {}
}

class _Settings implements SettingsRepository {
  @override
  Future<Map<String, UsageCategory>> appCategoryOverrides() async => const {};
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void cardTests() {
  for (final choice in AppThemeChoice.values) {
    testWidgets('card renders, selects and highlights in ${choice.name}', (
      tester,
    ) async {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final source = UsageReportSourceData(
        dailyUsage: [
          DailyAppUsage(
            day: today,
            summary: const AppUsageSummary(
              appName: 'YouTube',
              packageName: 'youtube',
              totalDurationSeconds: 600,
              percentageOfTotal: 100,
            ),
          ),
        ],
        // Midnight onwards, so the segment exists however early "now" is.
        intervals: [_i('YouTube', today, const Duration(minutes: 10))],
        restrictionEvents: const [],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            reportRepositoryProvider.overrideWithValue(_Reports(source)),
            settingsRepositoryProvider.overrideWithValue(_Settings()),
          ],
          child: MaterialApp(
            theme: buildAppTheme(choice),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: SingleChildScrollView(child: ScreenTimePatternsCard()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Screen time patterns'), findsOneWidget);
      expect(find.text('Entertainment'), findsOneWidget);
      expect(find.text('10m'), findsWidgets);
      expect(find.byKey(const ValueKey('stp-insight-longest')), findsOneWidget);

      // The block sits at the far left of the 24-hour bar; its details
      // open in a sheet, not inline.
      final bar = tester.getRect(find.byKey(const ValueKey('stp-bar')).first);
      await tester.tapAt(bar.centerLeft + const Offset(2, 0));
      await tester.pumpAndSettle();
      final sheet = find.byKey(const ValueKey('stp-details'));
      expect(sheet, findsOneWidget);
      expect(
        find.descendant(of: sheet, matching: find.text('YouTube')),
        findsOneWidget,
      );
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(sheet, findsNothing);

      final row = find.byKey(const ValueKey('stp-category-entertainment'));
      await tester.ensureVisible(row);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(tester.getSemantics(row), containsSemantics(isSelected: true));
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(tester.getSemantics(row), containsSemantics(isSelected: false));

      await tester.tap(find.byKey(const ValueKey('stp-period-1')));
      await tester.pumpAndSettle();
      expect(find.text('Weekly timeline'), findsOneWidget);
      expect(find.byKey(ValueKey('stp-week-${today.weekday}')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('stp-period-2')));
      await tester.pumpAndSettle();
      expect(find.text('Monthly timeline'), findsOneWidget);
      expect(find.byKey(ValueKey('stp-month-${today.day}')), findsOneWidget);
      // Today is selected by default and opens below the grid.
      expect(find.byKey(const ValueKey('stp-day-bar')), findsOneWidget);
    });
  }
}

void fallbackTest() {
  test('a day without stored totals counts its timeline', () {
    final result = ScreenTimePatterns.fromSource(
      UsageReportSourceData(
        dailyUsage: const [],
        intervals: [
          _i('Chrome', DateTime(2026, 12, 1, 8), const Duration(minutes: 3)),
        ],
        restrictionEvents: const [],
      ),
      DateTime(2026, 12, 1),
      DateTime(2026, 12, 2),
      DateTime(2026, 12, 2),
      const {},
    );
    expect(result.categorySeconds, [(UsageCategory.web, 180)]);
  });
}

void insightTests() {
  test('longest session joins one app across short gaps; peak is the '
      'busiest entertainment hour; tiny use gives no insight', () {
    final result = ScreenTimePatterns.fromSource(
      UsageReportSourceData(
        dailyUsage: const [],
        intervals: [
          _i(
            'Docs Editor',
            DateTime(2026, 12, 1, 9),
            const Duration(minutes: 20),
          ),
          // 30 s pause: the same session continues.
          _i(
            'Docs Editor',
            DateTime(2026, 12, 1, 9, 20, 30),
            const Duration(minutes: 15),
          ),
          _i(
            'YouTube',
            DateTime(2026, 12, 1, 20, 50),
            const Duration(minutes: 30),
          ),
          _i(
            'Netflix',
            DateTime(2026, 12, 1, 21, 30),
            const Duration(minutes: 10),
          ),
        ],
        restrictionEvents: const [],
      ),
      DateTime(2026, 12, 1),
      DateTime(2026, 12, 2),
      DateTime(2026, 12, 2),
      const {},
    );
    expect(result.longestSession!.appName, 'Docs Editor');
    expect(result.longestSession!.seconds, 35 * 60);
    expect(result.longestSession!.category, UsageCategory.productivity);
    // 20:50-21:20 YouTube puts 20 min in 21:00, plus Netflix 10 min.
    expect(result.peakEntertainment!.hour, 21);
    expect(result.peakEntertainment!.seconds, 30 * 60);

    final sparse = ScreenTimePatterns.fromSource(
      UsageReportSourceData(
        dailyUsage: const [],
        intervals: [
          _i('YouTube', DateTime(2026, 12, 1, 8), const Duration(minutes: 2)),
        ],
        restrictionEvents: const [],
      ),
      DateTime(2026, 12, 1),
      DateTime(2026, 12, 2),
      DateTime(2026, 12, 2),
      const {},
    );
    expect(sparse.longestSession, isNull);
    expect(sparse.peakEntertainment, isNull);
  });

  test('records: a day with nothing stored is not the same as no use', () {
    final result = ScreenTimePatterns.fromSource(
      UsageReportSourceData(
        dailyUsage: [
          DailyAppUsage(
            day: DateTime(2026, 12, 2),
            summary: const AppUsageSummary(
              appName: 'Chrome',
              packageName: 'chrome',
              totalDurationSeconds: 60,
              percentageOfTotal: 100,
            ),
          ),
        ],
        intervals: const [],
        restrictionEvents: const [],
      ),
      DateTime(2026, 12, 1),
      DateTime(2026, 12, 3),
      DateTime(2026, 12, 3),
      const {},
    );
    expect(result.days[0].hasRecords, false);
    expect(result.days[1].hasRecords, true);
    expect(result.days[1].segments, isEmpty);
  });

  test('fixture is off by default', () {
    expect(patternFixtureEnabled, false);
  });
}
