import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrace/focus_trace.dart';
import 'package:focustrace/l10n/generated/app_localizations.dart';
import 'package:focustrace/src/presentation/app_theme.dart';

/// Usage at 08:00 (30 min) and 18:00 (90 min) today, so 18:00 is the peak.
class _Repository implements ReportRepository {
  _Repository({this.withIntervals = true});

  final bool withIntervals;
  final requests = <DateTime>[];

  @override
  Future<UsageReportSourceData> loadSourceData(
    DateTime fromInclusive,
    DateTime toExclusive,
  ) async {
    requests.add(fromInclusive);
    final now = DateTime.now();
    final day = DateTime(now.year, now.month, now.day);
    AppUsageInterval interval(int hour, int minutes) {
      final start = DateTime(day.year, day.month, day.day, hour);
      return AppUsageInterval(
        id: 'reader:$hour',
        appKey: 'reader',
        appName: 'Reader',
        startedAt: start,
        endedAt: start.add(Duration(minutes: minutes)),
      );
    }

    return UsageReportSourceData(
      dailyUsage: [
        DailyAppUsage(
          day: day,
          summary: const AppUsageSummary(
            appName: 'Reader',
            packageName: 'reader',
            totalDurationSeconds: 7200,
            percentageOfTotal: 0.75,
          ),
        ),
        DailyAppUsage(
          day: day,
          summary: const AppUsageSummary(
            appName: 'Maps',
            packageName: 'maps',
            totalDurationSeconds: 2400,
            percentageOfTotal: 0.25,
          ),
        ),
      ],
      intervals: withIntervals ? [interval(8, 30), interval(18, 90)] : [],
      restrictionEvents: const [],
    );
  }

  @override
  Future<void> recordRestrictionEvent(RestrictionEvent event) async {}
}

Future<void> _pumpReports(
  WidgetTester tester, {
  required ThemeData theme,
  ReportRepository? repository,
  double width = 412,
  double textScale = 1,
}) async {
  tester.view.physicalSize = Size(width, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        reportRepositoryProvider.overrideWithValue(repository ?? _Repository()),
      ],
      child: MaterialApp(
        theme: theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: const ReportsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final choice in AppThemeChoice.values) {
    testWidgets('report uses the ${choice.name} theme roles', (tester) async {
      final theme = buildAppTheme(choice);
      final colors = theme.colorScheme;
      await _pumpReports(tester, theme: theme);

      expect(find.text('Screen time'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('report-total')))
            .style
            ?.color,
        colors.onSurface,
      );
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('report-peak-interval')))
            .data,
        '18:00 – 19:00',
      );
      final peakBar = tester.widget<DecoratedBox>(
        find.byKey(const ValueKey('report-peak-bar')),
      );
      expect((peakBar.decoration as BoxDecoration).color, colors.primary);
      final peakRow = tester.widget<Container>(
        find.byKey(const ValueKey('report-peak-row')),
      );
      expect(
        (peakRow.decoration as BoxDecoration).color,
        colors.primary.withValues(alpha: 0.2),
      );

      // Real ranking, top apps above the existing details.
      final reader = tester.getTopLeft(find.text('Reader').first).dy;
      final maps = tester.getTopLeft(find.text('Maps')).dy;
      expect(reader, lessThan(maps));
      expect(maps, lessThan(tester.getTopLeft(find.text('Habit patterns')).dy));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('rankings drill down within the selected report', (tester) async {
    await _pumpReports(tester, theme: buildAppTheme(AppThemeChoice.sage));
    await tester.tap(find.text('View all').first);
    await tester.pumpAndSettle();
    final category = find.byType(ListTile).first;
    await tester.tap(category);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ListTile).first);
    await tester.pumpAndSettle();
    expect(find.byType(UsageDetailsScreen), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('report-total')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('reflection is offered only for weekly reports', (tester) async {
    await _pumpReports(tester, theme: buildAppTheme(AppThemeChoice.sage));
    final reflection = find.byKey(const ValueKey('reports-weekly-reflection'));
    expect(reflection, findsOneWidget);
    await tester.tap(find.text('Month'));
    await tester.pumpAndSettle();
    expect(reflection, findsNothing);
    await tester.tap(find.text('Week'));
    await tester.pumpAndSettle();
    expect(reflection, findsOneWidget);
  });

  testWidgets('no hourly data shows a compact state and no peak claim', (
    tester,
  ) async {
    await _pumpReports(
      tester,
      theme: buildAppTheme(AppThemeChoice.paper),
      repository: _Repository(withIntervals: false),
    );

    expect(find.byKey(const ValueKey('report-hourly-empty')), findsOneWidget);
    expect(find.byKey(const ValueKey('report-peak-row')), findsNothing);
    expect(find.byKey(const ValueKey('report-peak-bar')), findsNothing);
  });

  testWidgets('narrow phone at large text stacks the summary', (tester) async {
    await _pumpReports(
      tester,
      theme: buildAppTheme(AppThemeChoice.peachRose),
      width: 320,
      textScale: 2,
    );

    expect(
      find.byKey(const ValueKey('report-summary-stacked')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('previous and next move between real periods', (tester) async {
    final repository = _Repository();
    await _pumpReports(
      tester,
      theme: buildAppTheme(AppThemeChoice.midnight),
      repository: repository,
    );
    final nextButton = find.byKey(const ValueKey('report-next-period'));
    expect(tester.widget<IconButton>(nextButton).onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('report-previous-period')));
    await tester.pumpAndSettle();

    expect(
      repository.requests.last,
      DateTime(
        repository.requests.first.year,
        repository.requests.first.month,
        repository.requests.first.day - 7,
      ),
    );
    // Today's usage is outside last week.
    expect(find.textContaining('not enough local data'), findsOneWidget);
    expect(tester.widget<IconButton>(nextButton).onPressed, isNotNull);

    await tester.tap(nextButton);
    await tester.pumpAndSettle();
    expect(repository.requests.last, repository.requests.first);
    expect(find.byKey(const ValueKey('report-total')), findsOneWidget);
  });
}
