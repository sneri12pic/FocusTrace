import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrace/l10n/generated/app_localizations.dart';
import 'package:focustrace/src/data/datasources/take_a_break_channel.dart';
import 'package:focustrace/src/presentation/app_theme.dart';
import 'package:focustrace/src/presentation/screens/take_a_break_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const breakChannel = MethodChannel('test/break');
  const channel = TakeABreakChannel(breakChannel: breakChannel);
  final now = DateTime(2026, 12, 6, 20);
  final calls = <MethodCall>[];

  void stub(Map<String, Object?> state) {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(breakChannel, (call) async {
          calls.add(call);
          return call.method == 'state' ? state : null;
        });
  }

  Future<void> pump(
    WidgetTester tester,
    AppThemeChoice theme, {
    Size size = const Size(360, 780),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox()); // a fresh screen, a fresh load
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(theme),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(
            size: size,
            textScaler: TextScaler.linear(textScale),
          ),
          child: TakeABreakScreen(
            channel: channel,
            theme: theme,
            clock: () => now,
          ),
        ),
      ),
    );
    await tester.pump();
  }

  final suggestion = {
    'nowMs': now.millisecondsSinceEpoch,
    'suggestedContinuousMs': 47 * 60000,
    'breakMinutes': 5,
  };

  testWidgets('every theme lays out at 320 wide and double text size', (
    tester,
  ) async {
    for (final theme in AppThemeChoice.values) {
      stub(suggestion);
      await pump(tester, theme, size: const Size(320, 640), textScale: 2);
      expect(tester.takeException(), isNull, reason: theme.name);
      expect(find.text('Take a breather'), findsOneWidget);
      expect(
        find.text("You've been on your phone for 47 min without a pause."),
        findsOneWidget,
      );
    }
  });

  testWidgets('Start my break starts the chosen length', (tester) async {
    stub(suggestion);
    await pump(tester, AppThemeChoice.midnight);
    expect(find.text('05:00'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('break-length-2')));
    await tester.pump();
    expect(find.text('10:00'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('break-start')));
    await tester.tap(find.byKey(const ValueKey('break-start')));
    await tester.pump();
    expect(calls.last.method, 'start');
    expect((calls.last.arguments as Map)['minutes'], 10);
    expect((calls.last.arguments as Map)['color'], isA<int>());
    expect(find.text('Enjoy your breather'), findsOneWidget);
    expect(find.byKey(const ValueKey('break-end')), findsOneWidget);
  });

  Future<void> hold(WidgetTester tester, String key, Duration time) async {
    final finder = find.byKey(ValueKey(key));
    await tester.ensureVisible(finder);
    final gesture = await tester.startGesture(tester.getCenter(finder));
    await tester.pump();
    await tester.pump(time);
    await tester.pump();
    await gesture.up();
    await tester.pump();
  }

  testWidgets('Maybe later needs a 2-second hold; a tap or Back does nothing', (
    tester,
  ) async {
    stub(suggestion);
    await pump(tester, AppThemeChoice.paper);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await hold(tester, 'break-later', const Duration(seconds: 1));
    expect(calls.map((c) => c.method), isNot(contains('later')));
    await hold(tester, 'break-later', const Duration(milliseconds: 2200));
    expect(calls.last.method, 'later');
  });

  testWidgets('sliding keeps a hold; letting go drains it slowly', (
    tester,
  ) async {
    stub(suggestion);
    await pump(tester, AppThemeChoice.paper);
    final finder = find.byKey(const ValueKey('break-later'));
    await tester.ensureVisible(finder);
    final gesture = await tester.startGesture(tester.getCenter(finder));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await gesture.moveBy(const Offset(80, 0)); // past the tap slop
    await tester.pump(const Duration(milliseconds: 800));
    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(calls.map((c) => c.method), isNot(contains('later')));
    // 1.5 s held, 0.3 s drained: 0.9 s more finishes it, a fresh hold would not.
    await hold(tester, 'break-later', const Duration(milliseconds: 900));
    expect(calls.last.method, 'later');
  });

  testWidgets('a second suggestion in one session offers no Maybe later', (
    tester,
  ) async {
    stub({...suggestion, 'canLater': false});
    await pump(tester, AppThemeChoice.sage);
    expect(find.byKey(const ValueKey('break-later')), findsNothing);
    expect(find.byKey(const ValueKey('break-later-used')), findsOneWidget);
  });

  testWidgets('a running break counts down from its stored end', (
    tester,
  ) async {
    stub({
      ...suggestion,
      'startMs': now
          .subtract(const Duration(minutes: 3))
          .millisecondsSinceEpoch,
      'endMs': now.add(const Duration(seconds: 125)).millisecondsSinceEpoch,
    });
    await pump(tester, AppThemeChoice.sage);
    expect(find.text('02:05'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await hold(tester, 'break-end', const Duration(seconds: 1));
    expect(calls.map((c) => c.method), isNot(contains('finish')));
    await hold(tester, 'break-end', const Duration(milliseconds: 2200));
    expect(calls.last.method, 'finish');
  });

  testWidgets('done only claims time away the screen was off', (tester) async {
    final finished = {
      ...suggestion,
      'startMs': now
          .subtract(const Duration(minutes: 6))
          .millisecondsSinceEpoch,
      'endMs': now.subtract(const Duration(minutes: 1)).millisecondsSinceEpoch,
    };
    stub({...finished, 'awayMs': 0});
    await pump(tester, AppThemeChoice.peachRose);
    expect(find.text('Your 5-minute timer has finished.'), findsOneWidget);

    stub({...finished, 'awayMs': 4 * 60000 + 40000});
    await pump(tester, AppThemeChoice.peachRose);
    expect(
      find.text('Your screen was off for 5 min of your break.'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('break-done')));
    await tester.pump();
    expect(calls.last.method, 'finish');
  });
}
