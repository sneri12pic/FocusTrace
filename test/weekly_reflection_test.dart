import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrace/l10n/generated/app_localizations.dart';
import 'package:focustrace/src/data/datasources/focus_trace_local_data_source.dart';
import 'package:focustrace/src/data/repositories/weekly_reflection_repository.dart';
import 'package:focustrace/src/domain/models/usage_report.dart';
import 'package:focustrace/src/domain/models/weekly_reflection.dart';
import 'package:focustrace/src/presentation/app_theme.dart';
import 'package:focustrace/src/presentation/screens/weekly_reflection_screen.dart';

class _Store implements FocusTraceLocalDataSource {
  final settings = <String, String>{};
  bool failWrites = false;
  bool failReads = false;

  @override
  Future<String?> readSetting(String key) async {
    if (failReads) throw StateError("Disk unavailable");
    return settings[key];
  }

  @override
  Future<void> writeSetting(String key, String value) async {
    if (failWrites) throw StateError('Disk unavailable');
    settings[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _monday = DateTime(2026, 12, 7);

UsageReport _report({bool empty = false}) => UsageReport(
  period: UsageReportPeriod.weekly,
  fromInclusive: _monday,
  toExclusive: DateTime(2026, 12, 10),
  totalDurationSeconds: empty ? 0 : 7200,
  averageDailyDurationSeconds: empty ? 0 : 3600,
  activeDays: empty ? 0 : 2,
  hourlyDurationSeconds: List.filled(24, 0),
  topApps: const [],
  firstUseSamples: const [],
  averageFirstUseMinute: null,
  firstUseVariationMinutes: null,
  mostCommonFirstAppName: null,
  restrictionEvents: const [],
);

Future<void> _pump(
  WidgetTester tester,
  AppThemeChoice choice,
  WeeklyReflectionRepository repository, {
  double width = 412,
  double scale = 1,
  bool empty = false,
  bool reducedMotion = false,
}) async {
  tester.view.physicalSize = Size(width, 1100);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(choice),
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: reducedMotion,
        ),
        child: child!,
      ),
      home: WeeklyReflectionScreen(
        report: _report(empty: empty),
        repository: repository,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Finder _tile(ReflectionMood mood) =>
    find.byKey(ValueKey('reflection-mood-${mood.name}'));
final _save = find.byKey(const ValueKey('reflection-save'));

void main() {
  test('reflections are editable and isolated by calendar week', () async {
    final repository = WeeklyReflectionRepository(_Store());
    expect(await repository.load(_monday), isNull);
    await repository.save(_monday, ReflectionMood.calm);
    expect(await repository.load(DateTime(2026, 12, 13)), ReflectionMood.calm);
    expect(await repository.load(DateTime(2026, 12, 14)), isNull);
    await repository.save(_monday, ReflectionMood.overwhelmed);
    expect(await repository.load(_monday), ReflectionMood.overwhelmed);
  });

  for (final choice in AppThemeChoice.values) {
    testWidgets('${choice.name}: all moods, artwork and save', (tester) async {
      final repository = WeeklyReflectionRepository(_Store());
      await _pump(tester, choice, repository);
      expect(tester.widget<FilledButton>(_save).onPressed, isNull);
      expect(find.byKey(const ValueKey('reflection-total')), findsOneWidget);
      for (final mood in ReflectionMood.values) {
        await tester.ensureVisible(_tile(mood));
        await tester.pumpAndSettle();
        await tester.tap(_tile(mood));
        await tester.pumpAndSettle();
        final image = tester.widget<Image>(find.byKey(ValueKey(mood)));
        expect(
          (image.image as AssetImage).assetName,
          'assets/reflection/${mood.name}.webp',
        );
        for (final other in ReflectionMood.values) {
          final tile = tester.widget<OutlinedButton>(_tile(other));
          final side = tile.style!.side!.resolve({});
          expect(side!.width, other == mood ? 2 : 1);
        }
      }
      await tester.ensureVisible(_save);
      await tester.pumpAndSettle();
      await tester.tap(_save);
      await tester.pumpAndSettle();
      expect(await repository.load(_monday), ReflectionMood.overwhelmed);
      expect(tester.widget<FilledButton>(_save).onPressed, isNull);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpAndSettle();
      await _pump(tester, choice, repository);
      expect(
        find.byKey(const ValueKey(ReflectionMood.overwhelmed)),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('empty report and narrow 200% text remain usable', (
    tester,
  ) async {
    await _pump(
      tester,
      AppThemeChoice.sage,
      WeeklyReflectionRepository(_Store()),
      width: 320,
      scale: 2,
      empty: true,
    );
    expect(find.byKey(const ValueKey('reflection-total')), findsNothing);
    await tester.ensureVisible(_tile(ReflectionMood.calm));
    await tester.pumpAndSettle();
    await tester.tap(_tile(ReflectionMood.calm));
    await tester.pumpAndSettle();
    await tester.ensureVisible(_save);
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(_save).onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('failed load blocks editing until retry restores saved mood', (
    tester,
  ) async {
    final store = _Store();
    final repository = WeeklyReflectionRepository(store);
    await repository.save(_monday, ReflectionMood.calm);
    store.failReads = true;
    await _pump(tester, AppThemeChoice.midnight, repository);
    expect(_tile(ReflectionMood.calm), findsNothing);
    expect(tester.widget<FilledButton>(_save).onPressed, isNull);
    store.failReads = false;
    await tester.ensureVisible(find.text('Retry'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey(ReflectionMood.calm)), findsOneWidget);
    expect(tester.widget<FilledButton>(_save).onPressed, isNull);
  });

  testWidgets(
    'unknown mood stays unselected and reduced motion disables crossfade',
    (tester) async {
      final store = _Store()
        ..settings['weekly_reflection_2026-12-07'] = 'unknown';
      await _pump(
        tester,
        AppThemeChoice.paper,
        WeeklyReflectionRepository(store),
        reducedMotion: true,
      );
      expect(tester.widget<FilledButton>(_save).onPressed, isNull);
      final switcher = find.ancestor(
        of: find.byKey(const ValueKey(ReflectionMood.balanced)),
        matching: find.byType(AnimatedSwitcher),
      );
      expect(tester.widget<AnimatedSwitcher>(switcher).duration, Duration.zero);
      expect(store.settings['weekly_reflection_2026-12-07'], 'unknown');
    },
  );

  testWidgets('failed save does not report success and is retryable', (
    tester,
  ) async {
    final store = _Store()..failWrites = true;
    final repository = WeeklyReflectionRepository(store);
    await _pump(tester, AppThemeChoice.paper, repository);
    await tester.tap(_tile(ReflectionMood.calm));
    await tester.pumpAndSettle();
    await tester.tap(_save);
    await tester.pumpAndSettle();
    expect(await repository.load(_monday), isNull);
    expect(tester.widget<FilledButton>(_save).onPressed, isNotNull);
    store.failWrites = false;
    await tester.tap(_save);
    await tester.pumpAndSettle();
    expect(await repository.load(_monday), ReflectionMood.calm);
  });
}
