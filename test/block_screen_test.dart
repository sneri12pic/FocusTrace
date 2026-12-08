import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrace/l10n/generated/app_localizations.dart';
import 'package:focustrace/src/presentation/app_theme.dart';
import 'package:focustrace/src/presentation/screens/block_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const methodChannel = MethodChannel('test/block');
  const channel = BlockScreenChannel(methodChannel);
  final calls = <MethodCall>[];

  Map<String, Object?> state({bool alternatives = true}) => {
    'appKey': 'com.zhiliaoapp.musically',
    'appName': 'TikTok',
    'reason': 'You’ve reached your 30 min limit.',
    'alternatives': alternatives
        ? [
            {'packageName': 'piano', 'appName': 'Perfect Piano', 'category': 0},
            {'packageName': 'hevy', 'appName': 'Hevy', 'category': 7},
            {'packageName': 'chess', 'appName': 'Chess', 'category': -1},
          ]
        : const [],
  };

  void stub(Map<String, Object?> value) {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(methodChannel, (call) async {
          calls.add(call);
          return call.method == 'state' ? value : null;
        });
  }

  Future<void> pump(
    WidgetTester tester,
    AppThemeChoice theme, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: buildAppTheme(theme),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(textScale),
            ),
            child: BlockScreen(channel: channel, theme: theme),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('every theme lays out at 320 wide and double text size', (
    tester,
  ) async {
    for (final theme in AppThemeChoice.values) {
      stub(state());
      await pump(tester, theme, size: const Size(320, 640), textScale: 2);
      expect(tester.takeException(), isNull, reason: theme.name);
      expect(find.text('TikTok is paused'), findsOneWidget);
      expect(find.text('A little change of plans.'), findsOneWidget);
      expect(find.text('You’ve reached your 30 min limit.'), findsOneWidget);
      expect(find.text('Play a little'), findsOneWidget);
      expect(find.text('Get something done'), findsOneWidget);
      expect(find.text('Open instead'), findsOneWidget);
    }
  });

  testWidgets('an alternative opens that app', (tester) async {
    stub(state());
    await pump(tester, AppThemeChoice.sage);
    await tester.ensureVisible(find.text('Hevy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hevy'));
    await tester.pump();
    expect(calls.last.method, 'launch');
    expect(calls.last.arguments, 'hevy');
  });

  testWidgets('the home button reaches the activity', (tester) async {
    stub(state());
    await pump(tester, AppThemeChoice.paper);
    await tester.tap(find.byKey(const ValueKey('block-go-home')));
    await tester.pump();
    expect(calls.last.method, 'home');
  });

  testWidgets('no alternatives yet offers to choose some', (tester) async {
    stub(state(alternatives: false));
    await pump(tester, AppThemeChoice.peachRose);
    expect(find.byKey(const ValueKey('block-choose-apps')), findsOneWidget);
    expect(find.text('Choose apps'), findsOneWidget);
  });
}
