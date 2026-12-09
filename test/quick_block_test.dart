import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrace/focus_trace.dart';
import 'package:focustrace/l10n/generated/app_localizations.dart';
import 'package:focustrace/src/presentation/app_theme.dart';
import 'package:focustrace/src/presentation/widgets/quick_block.dart';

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

class _Settings implements SettingsRepository {
  final rules = <RestrictionRule>[];
  @override
  Future<List<RestrictionRule>> restrictionRules() async => List.of(rules);
  @override
  Future<void> saveRestrictionRule(RestrictionRule rule) async => rules
    ..removeWhere((r) => r.appKey == rule.appKey && r.type == rule.type)
    ..add(rule);
  @override
  Future<List<BlockRoutine>> blockRoutines() async => const [];
  @override
  Future<List<PreferredLimit>> preferredLimits() async => const [];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Platform implements PlatformUsageDataSource {
  @override
  Future<void> syncRestrictions(String json) async {}
  @override
  Future<bool> hasOverlayPermission() async => true;
  @override
  Future<bool> hasNotificationsPermission() async => true;
  @override
  Future<bool> requestNotificationsPermission() async => true;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  for (final choice in AppThemeChoice.values) {
    testWidgets('quick block swipe, tap and hold in ${choice.name}', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final store = _Store();
      final settings = _Settings();
      final theme = buildAppTheme(choice);
      var cardTaps = 0;
      Widget card(String name) => Card(
        margin: EdgeInsets.zero,
        child: InkWell(
          onTap: () => cardTaps++,
          child: SizedBox(height: 90, child: Center(child: Text(name))),
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            localDataSourceProvider.overrideWithValue(store),
            restrictionsViewModelProvider.overrideWith(
              (ref) => RestrictionsViewModel(
                settingsRepository: settings,
                platformDataSource: _Platform(),
                platform: UsagePlatform.android,
              ),
            ),
          ],
          child: MaterialApp(
            theme: theme,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  for (final name in ['TikTok', 'YouTube'])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: QuickBlockSwipe(
                        appKey: name.toLowerCase(),
                        appName: name,
                        child: card(name),
                      ),
                    ),
                  const SizedBox(height: 1200),
                ],
              ),
            ),
          ),
        ),
      );
      final lock = find.byIcon(Icons.lock_outline);
      Finder lockOf(String name) => find.descendant(
        of: find.ancestor(
          of: find.text(name),
          matching: find.byType(QuickBlockSwipe),
        ),
        matching: lock,
      );
      Future<void> swipe(String name, double dx) async {
        // An open card absorbs pointers for itself, so the hit lands on the
        // swipe detector around it, which is the point.
        await tester.drag(find.text(name), Offset(dx, 0), warnIfMissed: false);
        await tester.pumpAndSettle();
      }

      double offsetOf(String name) =>
          tester.getTopLeft(find.byType(Card).at(name == 'TikTok' ? 0 : 1)).dx;

      // A normal tap still reaches the card; nothing is revealed.
      await tester.tap(find.text('TikTok'));
      expect(cardTaps, 1);
      expect(offsetOf('TikTok'), 16);

      // Vertical scrolling still scrolls the list.
      await tester.drag(find.text('TikTok'), const Offset(0, -60));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('TikTok')).dy, lessThan(40));
      await tester.drag(find.text('TikTok'), const Offset(0, 60));
      await tester.pumpAndSettle();

      // A full swipe reveals the lock and stays put, but never blocks.
      await swipe('TikTok', -300);
      expect(offsetOf('TikTok'), 16 - QuickBlockSwipe.revealWidth);
      expect(settings.rules, isEmpty);
      final icon = tester.widget<Icon>(lockOf('TikTok'));
      expect(icon.color, theme.colorScheme.primary);
      final tint = tester
          .widgetList<DecoratedBox>(
            find.ancestor(
              of: lockOf('TikTok'),
              matching: find.byType(DecoratedBox),
            ),
          )
          .map((b) => b.decoration)
          .whereType<ShapeDecoration>()
          .single;
      expect(tint.color, quickBlockTint(theme));
      expect(quickBlockTint(theme).a, lessThan(0.35));

      // Only one card open at a time.
      await swipe('YouTube', -300);
      expect(offsetOf('YouTube'), 16 - QuickBlockSwipe.revealWidth);
      expect(offsetOf('TikTok'), 16);
      // Swiping right restores it; tapping an open card closes it.
      await swipe('YouTube', 300);
      expect(offsetOf('YouTube'), 16);
      await swipe('YouTube', -300);
      await tester.tap(find.text('YouTube'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(offsetOf('YouTube'), 16);
      expect(cardTaps, 1);

      // Tap: blocks right away for the 30 minute default.
      await swipe('TikTok', -300);
      final before = DateTime.now();
      await tester.tap(lockOf('TikTok'));
      await tester.pumpAndSettle();
      final rule = settings.rules.single;
      expect(rule.type, RestrictionRuleType.blockNow);
      expect(
        rule.untilMs! - before.millisecondsSinceEpoch,
        closeTo(30 * 60000, 5000),
      );
      expect(find.text('TikTok blocked for 30 minutes'), findsOneWidget);
      expect(offsetOf('TikTok'), 16);

      // Hold: pick 1 hour, which blocks and becomes the new default.
      await swipe('YouTube', -300);
      await tester.longPress(lockOf('YouTube'));
      await tester.pumpAndSettle();
      expect(find.text('Block YouTube for'), findsOneWidget);
      // Near the top of the screen there is no room above the lock, so the
      // bubble opens below it, right edges lined up with the tile.
      final title = tester.getRect(find.text('Block YouTube for'));
      final lockRect = tester.getRect(lockOf('YouTube'));
      expect(title.top, greaterThan(lockRect.bottom));
      expect(title.right, lessThan(320 - 16));
      for (final label in ['15 minutes', '30 minutes', '1 hour', '2 hours']) {
        expect(find.text(label), findsOneWidget);
      }
      await tester.tap(find.text('1 hour'));
      await tester.pumpAndSettle();
      expect(store.settings[QuickBlockMinutesNotifier.settingKey], '60');
      expect(
        settings.rules.singleWhere((r) => r.appKey == 'youtube').untilMs! -
            before.millisecondsSinceEpoch,
        closeTo(60 * 60000, 5000),
      );
      expect(find.text('YouTube blocked for 1 hour'), findsOneWidget);

      // Tapping outside dismisses the menu without blocking.
      await swipe('TikTok', -300);
      await tester.longPress(lockOf('TikTok'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(160, 650));
      await tester.pumpAndSettle();
      expect(find.text('Block TikTok for'), findsNothing);

      // Tapping again with the 1 hour default extends TikTok's block.
      final kept = settings.rules.singleWhere((r) => r.appKey == 'tiktok');
      await swipe('TikTok', 300);
      await swipe('TikTok', -300);
      await tester.tap(lockOf('TikTok'));
      await tester.pumpAndSettle();
      expect(
        settings.rules.singleWhere((r) => r.appKey == 'tiktok').untilMs,
        greaterThan(kept.untilMs!),
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('saved default survives a restart', (tester) async {
    final store = _Store()
      ..settings[QuickBlockMinutesNotifier.settingKey] = '120';
    final container = ProviderContainer(
      overrides: [localDataSourceProvider.overrideWithValue(store)],
    );
    addTearDown(container.dispose);
    expect(container.read(quickBlockMinutesProvider), 30);
    await tester.pump();
    expect(container.read(quickBlockMinutesProvider), 120);
  });
}
