import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrace/l10n/generated/app_localizations.dart';
import 'package:focustrace/src/data/datasources/platform_usage_data_source.dart';
import 'package:focustrace/src/presentation/app_theme.dart';
import 'package:focustrace/src/presentation/providers.dart';
import 'package:focustrace/src/presentation/screens/reminders_settings_screen.dart';

class _Platform extends UnsupportedPlatformUsageDataSource {
  @override
  Future<bool> requestNotificationsPermission() async => true;
}

void main() {
  const channel = MethodChannel('focustrace/usage');
  late Map<String, Object?> native;
  late List<MethodCall> calls;

  setUp(() {
    native = {'checkIn': true, 'checkInMinute': 21 * 60};
    calls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          if (call.method == 'setReminders') {
            native.addAll(Map<String, Object?>.from(call.arguments as Map));
          }
          return native;
        });
  });

  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null),
  );

  Future<void> pump(
    WidgetTester tester,
    AppThemeChoice choice, {
    double width = 412,
    double scale = 1,
  }) async {
    tester.view.physicalSize = Size(width, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [platformDataSourceProvider.overrideWithValue(_Platform())],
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
          home: const RemindersSettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final choice in AppThemeChoice.values) {
    testWidgets('lays out at 320dp and 2x text in ${choice.name}', (
      tester,
    ) async {
      await pump(tester, choice, width: 320, scale: 2);
      expect(tester.takeException(), isNull);
      expect(find.text('Evening check-in'), findsOneWidget);
    });
  }

  testWidgets('a switch saves only its own key to Android', (tester) async {
    await pump(tester, AppThemeChoice.peachRose);
    // Check-in is on, so its time row shows; usage-up's threshold does not.
    expect(find.text('9:00 PM'), findsOneWidget);
    expect(find.text('Remind me from'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('reminder-usageUp')));
    await tester.pumpAndSettle();

    final set = calls.lastWhere((c) => c.method == 'setReminders');
    expect(set.arguments, {'usageUp': true});
    expect(find.text('Remind me from'), findsOneWidget);
  });
}
