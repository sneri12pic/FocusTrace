import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrace/l10n/generated/app_localizations.dart';
import 'package:focustrace/src/domain/models/daily_app_usage.dart';
import 'package:focustrace/src/presentation/app_theme.dart';
import 'package:focustrace/src/presentation/widgets/summary_tile.dart';
import 'package:focustrace/src/presentation/widgets/trend_color.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance(), lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

UsageTrendChange _change(int current, int previous) => UsageTrendChange.compare(
  currentSeconds: current,
  previousSeconds: previous,
  previousWindowCovered: true,
);

void main() {
  test('trend values and labels reach 4.5:1 on the panel in every theme', () {
    for (final choice in AppThemeChoice.values) {
      final theme = buildAppTheme(choice);
      final card =
          theme.cardTheme.color ?? theme.colorScheme.surfaceContainerLow;
      final panel = Color.alphaBlend(
        UsageComparisonPanel.surfaceOf(theme),
        card,
      );
      final colors = {
        'increase': trendColor(theme, isFlat: false, isIncrease: true),
        'decrease': trendColor(theme, isFlat: false, isIncrease: false),
        'neutral': theme.colorScheme.onSurfaceVariant,
      };
      for (final MapEntry(:key, :value) in colors.entries) {
        final ratio = _contrast(value, panel);
        // ignore: avoid_print
        print('${choice.name} $key ${ratio.toStringAsFixed(2)}:1');
        expect(ratio, greaterThanOrEqualTo(4.5), reason: '${choice.name} $key');
      }
    }
  });

  testWidgets('panel shows every comparison state with spoken descriptions', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    Future<void> pump(UsageTrend trend, {bool isToday = true}) =>
        tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SizedBox(
                width: 320,
                child: UsageComparisonPanel(
                  trend: trend,
                  isToday: isToday,
                  isGood: false,
                ),
              ),
            ),
          ),
        );

    await pump(
      UsageTrend(
        day: _change(96, 100),
        week: _change(129, 100),
        month: _change(100, 100),
      ),
    );
    expect(find.text('Yesterday'), findsOneWidget);
    expect(find.text('Last 7 days'), findsOneWidget);
    expect(find.text('4%'), findsOneWidget);
    expect(find.text('29%'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);

    expect(
      find.bySemanticsLabel('Yesterday: usage decreased by 4%'),
      findsOneWidget,
    );

    await pump(
      UsageTrend(day: _change(600, 0), week: _change(100000, 100)),
      isToday: false,
    );
    expect(find.text('Previous day'), findsOneWidget);
    expect(find.text('No usage'), findsOneWidget);
    expect(find.text('No data'), findsOneWidget);
    expect(find.text('>999%'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(2));
    // The cap is presentational; the exact value is still spoken.
    expect(
      find.bySemanticsLabel('Last 7 days: usage increased by 99900%'),
      findsOneWidget,
    );
    handle.dispose();
  });
}
