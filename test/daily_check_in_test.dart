import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrace/l10n/generated/app_localizations.dart';
import 'package:focustrace/src/data/datasources/focus_trace_local_data_source.dart';
import 'package:focustrace/src/data/repositories/daily_check_in_repository.dart';
import 'package:focustrace/src/domain/models/weekly_reflection.dart';
import 'package:focustrace/src/presentation/app_theme.dart';
import 'package:focustrace/src/presentation/providers.dart';
import 'package:focustrace/src/presentation/screens/daily_check_in_screen.dart';

class _Store implements FocusTraceLocalDataSource {
  final settings = <String, String>{};

  @override
  Future<String?> readSetting(String key) async => settings[key];

  @override
  Future<void> writeSetting(String key, String value) async =>
      settings[key] = value;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

String _todayKey() {
  final now = DateTime.now();
  return 'daily_check_in_${now.year}-${now.month.toString().padLeft(2, '0')}-'
      '${now.day.toString().padLeft(2, '0')}';
}

Future<void> _pump(
  WidgetTester tester,
  _Store store,
  AppThemeChoice choice,
  Widget home, {
  double width = 412,
  double scale = 1,
}) async {
  tester.view.physicalSize = Size(width, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        localDataSourceProvider.overrideWithValue(store),
        checkInScreenTimeProvider.overrideWithValue(4 * 3600 + 42 * 60),
      ],
      child: MaterialApp(
        theme: buildAppTheme(choice),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: home,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final choice in AppThemeChoice.values) {
    testWidgets('check-in fits 320 dp at 2x text in ${choice.name}', (
      tester,
    ) async {
      await _pump(
        tester,
        _Store(),
        choice,
        const DailyCheckInScreen(),
        width: 320,
        scale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Daily check-in'), findsOneWidget);
    });

    testWidgets('banner shows the ${choice.name} hippo', (tester) async {
      final store = _Store()..settings['app_theme'] = choice.name;
      await _pump(
        tester,
        store,
        choice,
        const Scaffold(body: DailyCheckInBanner()),
      );
      expect(find.text('How did today feel?'), findsOneWidget);
      final image = tester.widget<Image>(find.byType(Image));
      expect(
        (image.image as AssetImage).assetName,
        DailyCheckInBanner.hippo(choice),
      );
    });
  }

  testWidgets('saving stores the mood and the trimmed note', (tester) async {
    final store = _Store();
    await _pump(
      tester,
      store,
      AppThemeChoice.peachRose,
      const DailyCheckInScreen(),
    );
    expect(find.text('4h 42m'), findsOneWidget);
    final save = find.byKey(const ValueKey('check-in-save'));
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    await tester.tap(find.byKey(const ValueKey('reflection-mood-calm')));
    await tester.enterText(
      find.byKey(const ValueKey('check-in-note')),
      ' Walked instead of scrolling ',
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pump(const Duration(milliseconds: 100)); // spinner spins

    expect(jsonDecode(store.settings[_todayKey()]!), {
      'mood': 'calm',
      'note': 'Walked instead of scrolling',
    });
  });

  testWidgets('banner says when today is checked in', (tester) async {
    final store = _Store()
      ..settings[_todayKey()] = jsonEncode({'mood': 'overwhelmed'});
    await _pump(
      tester,
      store,
      AppThemeChoice.sage,
      const Scaffold(body: DailyCheckInBanner()),
    );
    expect(find.text('Checked in: Overwhelmed'), findsOneWidget);
  });

  test('loadWeek returns Monday to Sunday with gaps', () async {
    final store = _Store();
    final repository = DailyCheckInRepository(store);
    await repository.save(
      DateTime(2026, 12, 9),
      const DailyCheckIn(mood: ReflectionMood.balanced),
    );
    store.settings['daily_check_in_2026-12-13'] = 'not json';
    final week = await repository.loadWeek(DateTime(2026, 12, 7));
    expect(week.length, 7);
    expect(week[2]?.mood, ReflectionMood.balanced);
    expect(week.where((day) => day != null).length, 1);
  });
}
