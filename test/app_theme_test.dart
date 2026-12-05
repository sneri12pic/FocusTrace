import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focustrace/src/domain/models/usage_item.dart';
import 'package:focustrace/src/presentation/app_theme.dart';

void main() {
  test('unknown or missing stored theme falls back to Midnight', () {
    expect(AppThemeChoice.fromStorage(null), AppThemeChoice.midnight);
    expect(AppThemeChoice.fromStorage('neon'), AppThemeChoice.midnight);
    expect(AppThemeChoice.fromStorage('paper'), AppThemeChoice.paper);
  });

  test('each theme carries its palette', () {
    final paper = buildAppTheme(AppThemeChoice.paper);
    expect(paper.brightness, Brightness.light);
    expect(paper.scaffoldBackgroundColor, const Color(0xFFF5F7FA));
    expect(paper.extension<AppPalette>()!.ink, const Color(0xFF182330));

    final rose = buildAppTheme(AppThemeChoice.peachRose);
    expect(rose.colorScheme.primary, const Color(0xFFE7B49C));
    expect(rose.extension<AppPalette>()!.bubbleGradients, hasLength(5));

    final sage = buildAppTheme(AppThemeChoice.sage);
    expect(sage.brightness, Brightness.light);
    expect(sage.scaffoldBackgroundColor, const Color(0xFFF4EFE6));
    expect(sage.colorScheme.primary, const Color(0xFF1F5E3F));

    // Light themes bring their own bubble and category colours.
    for (final light in [paper, sage]) {
      final palette = light.extension<AppPalette>()!;
      expect(palette.bubbleGradients, isNotEmpty);
      expect(palette.categoryColors, hasLength(UsageCategory.values.length));
    }

    final midnight = buildAppTheme(AppThemeChoice.midnight);
    expect(midnight.extension<AppPalette>()!.ink, Colors.white);
  });
  test('app row cards stand apart from their section card', () {
    // Rows paint surfaceContainerLow; sections paint AppPalette.sheet. When
    // they matched, Paper and Peach Rose lost their app-row cards.
    for (final choice in AppThemeChoice.values) {
      final theme = buildAppTheme(choice);
      final sheet = theme.extension<AppPalette>()!.sheet;
      final row = theme.colorScheme.surfaceContainerLow;
      final bordered =
          theme.cardTheme.shape is RoundedRectangleBorder &&
          (theme.cardTheme.shape! as RoundedRectangleBorder).side !=
              BorderSide.none;
      expect(row != sheet || bordered, isTrue, reason: choice.name);
    }
  });
}
