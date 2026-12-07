import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrace/l10n/generated/app_localizations.dart';
import 'package:focustrace/src/domain/models/usage_item.dart';
import 'package:focustrace/src/presentation/widgets/bubble_tooltip.dart';

void main() {
  const item = UsageItem(
    id: 'com.example.app',
    name: 'Example',
    totalDurationSeconds: 3600,
    percentageOfTotal: 0.5,
    category: UsageCategory.activity,
    initials: 'EX',
  );

  Future<void> pump(WidgetTester tester, VoidCallback? onOpenDetails) =>
      tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 164,
                child: BubbleTooltip(item: item, onOpenDetails: onOpenDetails),
              ),
            ),
          ),
        ),
      );

  testWidgets('Details button opens the app details', (tester) async {
    var opened = 0;
    await pump(tester, () => opened++);
    await tester.tap(find.text('Details'));
    expect(opened, 1);
  });

  testWidgets('no Details button without a handler', (tester) async {
    await pump(tester, null);
    expect(find.text('Details'), findsNothing);
  });
}
