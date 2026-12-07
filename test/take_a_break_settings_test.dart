import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrace/l10n/generated/app_localizations.dart';
import 'package:focustrace/src/data/datasources/focus_trace_local_data_source.dart';
import 'package:focustrace/src/data/datasources/platform_usage_data_source.dart';
import 'package:focustrace/src/data/datasources/take_a_break_channel.dart';
import 'package:focustrace/src/domain/models/app_usage_summary.dart';
import 'package:focustrace/src/presentation/app_theme.dart';
import 'package:focustrace/src/presentation/providers.dart';
import 'package:focustrace/src/presentation/widgets/take_a_break_settings.dart';

void main() {
  Future<void> pumpPage(
    WidgetTester tester,
    AppThemeChoice choice,
    _SettingsChannel channel, {
    Size size = const Size(360, 960),
    double textScale = 1,
    _Platform? platform,
    List<AppUsageSummary> installed = const [],
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appThemeProvider.overrideWith(
            (ref) => AppThemeNotifier(_ThemeStorage(choice)),
          ),
          takeABreakChannelProvider.overrideWithValue(channel),
          platformDataSourceProvider.overrideWithValue(platform ?? _Platform()),
          installedAppsProvider.overrideWith((ref) async => installed),
        ],
        child: MaterialApp(
          theme: buildAppTheme(choice),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
          home: const Scaffold(body: TakeABreakSettingsTile()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('settings-break-open')));
    await tester.pumpAndSettle();
  }

  testWidgets('break settings fit all themes at 320dp and 200% text', (
    tester,
  ) async {
    for (final choice in AppThemeChoice.values) {
      await pumpPage(
        tester,
        choice,
        _SettingsChannel(const BreakSettings(enabled: true)),
        size: const Size(320, 640),
        textScale: 2,
      );
      await open(tester);
      expect(find.text('A moment for yourself'), findsOneWidget);
      expect(tester.takeException(), isNull, reason: choice.name);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('settings-break-preview')),
        120,
        scrollable: find.byType(Scrollable),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: choice.name);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
    }
  });

  testWidgets('duration selection persists and refreshes the parent summary', (
    tester,
  ) async {
    final channel = _SettingsChannel(const BreakSettings(enabled: true));
    await pumpPage(tester, AppThemeChoice.peachRose, channel);
    expect(find.text('Every 30 min · 5 min break'), findsOneWidget);
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('settings-break-after')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-break-after-15')));
    await tester.pumpAndSettle();
    expect(channel.value.thresholdMinutes, 15);
    await tester.tap(find.byKey(const ValueKey('settings-break-length')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('settings-break-length-2')));
    await tester.pumpAndSettle();
    expect(channel.value.breakMinutes, 2);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Every 15 min · 2 min break'), findsOneWidget);
  });

  testWidgets('extra apps exclude the ones limits already watch', (
    tester,
  ) async {
    AppUsageSummary app(String name, String key) => AppUsageSummary(
      appName: name,
      packageName: key,
      totalDurationSeconds: 0,
      percentageOfTotal: 0,
    );
    final channel = _SettingsChannel(
      const BreakSettings(enabled: true, managedApps: {'tiktok'}),
    );
    await pumpPage(
      tester,
      AppThemeChoice.sage,
      channel,
      installed: [app('TikTok', 'tiktok'), app('Reddit', 'reddit')],
    );
    await open(tester);
    expect(find.text('1 app'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('settings-break-apps')));
    await tester.pumpAndSettle();
    expect(find.text('TikTok'), findsNothing);
    await tester.tap(find.text('Reddit'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10)); // close the sheet
    await tester.pumpAndSettle();
    expect(channel.value.extraApps, {'reddit'});
    expect(find.text('2 apps'), findsOneWidget);
  });

  testWidgets('turning reminders off still requires confirmation', (
    tester,
  ) async {
    final channel = _SettingsChannel(const BreakSettings(enabled: true));
    await pumpPage(tester, AppThemeChoice.paper, channel);
    await open(tester);
    await tester.tap(find.byKey(const ValueKey('settings-break-enabled')));
    await tester.pumpAndSettle();
    expect(channel.value.enabled, isTrue);
    await tester.tap(find.byKey(const ValueKey('settings-break-off-confirm')));
    await tester.pumpAndSettle();
    expect(channel.value.enabled, isFalse);
    expect(
      find.byKey(const ValueKey('settings-break-preview')),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Off'), findsOneWidget);
  });

  testWidgets('denied notification permission leaves the setting off', (
    tester,
  ) async {
    final channel = _SettingsChannel(const BreakSettings(enabled: true));
    final platform = _Platform(notificationsGranted: false);
    await pumpPage(tester, AppThemeChoice.paper, channel, platform: platform);
    await open(tester);
    final toggle = find.byKey(const ValueKey('settings-break-notify'));
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(platform.notificationRequests, 1);
    expect(channel.value.notifyOnComplete, isFalse);
  });

  testWidgets('preview works while reminders are off without native calls', (
    tester,
  ) async {
    final channel = _SettingsChannel(const BreakSettings());
    await pumpPage(tester, AppThemeChoice.sage, channel);
    await open(tester);
    await tester.ensureVisible(
      find.byKey(const ValueKey('settings-break-preview')),
    );
    await tester.tap(find.byKey(const ValueKey('settings-break-preview')));
    await tester.pumpAndSettle();
    expect(find.text('Take a breather'), findsOneWidget);
    await tester.ensureVisible(find.byKey(const ValueKey('break-start')));
    await tester.tap(find.byKey(const ValueKey('break-start')));
    await tester.pump();
    expect(find.text('Enjoy your breather'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(channel.saves, 0);
    expect(channel.nativePreviewCalls, 0);
    expect(channel.value.enabled, isFalse);
    expect(find.byType(TakeABreakSettingsScreen), findsOneWidget);
  });
}

class _SettingsChannel extends TakeABreakChannel {
  _SettingsChannel(this.value);

  BreakSettings value;
  int saves = 0;
  int nativePreviewCalls = 0;

  @override
  Future<BreakSettings> settings() async => value;

  @override
  Future<BreakSettings> save(BreakSettings settings) async {
    saves++;
    return value = settings;
  }

  @override
  Future<BreakState> state() async => _unexpectedPreviewCall();

  @override
  Future<void> start(int minutes, {required Color color}) async =>
      _unexpectedPreviewCall();

  @override
  Future<void> finish() async => _unexpectedPreviewCall();

  @override
  Future<void> later() async => _unexpectedPreviewCall();

  Never _unexpectedPreviewCall() {
    nativePreviewCalls++;
    throw StateError('Native preview called');
  }
}

class _Platform extends UnsupportedPlatformUsageDataSource {
  _Platform({this.notificationsGranted = true});

  final bool notificationsGranted;
  int notificationRequests = 0;

  @override
  Future<bool> requestNotificationsPermission() async {
    notificationRequests++;
    return notificationsGranted;
  }

  @override
  Future<bool> hasUsageAccess() async => true;

  @override
  Future<bool> hasOverlayPermission() async => true;
}

class _ThemeStorage implements FocusTraceLocalDataSource {
  _ThemeStorage(this.choice);

  final AppThemeChoice choice;

  @override
  Future<String?> readSetting(String key) async => choice.name;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
