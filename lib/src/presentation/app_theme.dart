import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/datasources/focus_trace_local_data_source.dart';

/// User-selectable colour themes. Midnight is the original look and default.
enum AppThemeChoice {
  midnight,
  paper,
  peachRose;

  static AppThemeChoice fromStorage(String? value) =>
      AppThemeChoice.values.firstWhere(
        (c) => c.name == value,
        orElse: () => AppThemeChoice.midnight,
      );
}

/// Colours the shared ColorScheme has no slot for, read with [AppPalette.of].
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.ink,
    required this.sheet,
    required this.navStrip,
    required this.selectedChip,
    required this.bubbleShadow,
    this.bubbleGradients,
  });

  /// Strong text and icon colour (pure white in Midnight).
  final Color ink;

  /// Section cards, sheets and tooltips. App rows (Card, which paints
  /// surfaceContainerLow) must differ from it, or the rows disappear.
  final Color sheet;

  /// Semi-transparent bottom navigation strip.
  final Color navStrip;

  /// Accent of the selected "All" filter chip.
  final Color selectedChip;

  /// Multiplier on the coloured glow under usage bubbles.
  final double bubbleShadow;

  /// Replaces the brand bubble gradients, picked stably per app name.
  /// Null keeps the brand gradients (Midnight and Paper).
  final List<List<Color>>? bubbleGradients;

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ?? _midnightPalette;

  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(AppPalette? other, double t) =>
      t < 0.5 || other == null ? this : other;
}

const _midnightPalette = AppPalette(
  ink: Colors.white,
  sheet: Color(0xFF0D111A),
  navStrip: Color(0xB3070A10),
  selectedChip: Colors.white,
  bubbleShadow: 1,
);

ThemeData buildAppTheme(AppThemeChoice choice) {
  switch (choice) {
    case AppThemeChoice.midnight:
      const background = Color(0xFF070A10);
      return ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF5BC0EB),
          brightness: Brightness.dark,
          surface: background,
        ),
        scaffoldBackgroundColor: background,
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: Colors.white,
        ),
        extensions: const [_midnightPalette],
        useMaterial3: true,
      );
    case AppThemeChoice.paper:
      // Near-white page, white section and row cards told apart by hairline
      // borders rather than blue-grey fills.
      return _flatTheme(
        brightness: Brightness.light,
        background: const Color(0xFFF5F7FA),
        sheet: const Color(0xFFFFFFFF),
        card: const Color(0xFFFFFFFF),
        raised: const Color(0xFFEDF1F5),
        track: const Color(0xFFCBD4DE),
        text: const Color(0xFF182330),
        muted: const Color(0xFF526070),
        accent: const Color(0xFF096B89),
        secondary: const Color(0xFF096B89),
        border: const Color(0xFFDDE4EC),
        bubbleShadow: 0.45,
      );
    case AppThemeChoice.peachRose:
      // Ypo's palette for background, raised, text and accents; the section
      // and row tones are new steps between them so rows read as cards.
      return _flatTheme(
        brightness: Brightness.dark,
        background: const Color(0xFF211A1D),
        sheet: const Color(0xFF292025),
        card: const Color(0xFF362A31),
        raised: const Color(0xFF403037),
        track: const Color(0xFF5E4B56),
        text: const Color(0xFFF5E8E7),
        muted: const Color(0xFFC4ADB5),
        accent: const Color(0xFFE7B49C),
        secondary: const Color(0xFFDCA3B2),
        border: const Color(0xFF493B45),
        bubbleShadow: 0.7,
        bubbleGradients: const [
          [Color(0xFFE9B4C7), Color(0xFFAD6685)], // rose
          [Color(0xFFC3DBC2), Color(0xFF729985)], // sage
          [Color(0xFFD3C5ED), Color(0xFF9380B4)], // lavender
          [Color(0xFFFFD1B9), Color(0xFFC98D76)], // peach
          [Color(0xFFB8D4E9), Color(0xFF7399BA)], // dusty blue
        ],
      );
  }
}

ThemeData _flatTheme({
  required Brightness brightness,
  required Color background,
  required Color sheet,
  required Color card,
  required Color raised,
  required Color track,
  required Color text,
  required Color muted,
  required Color accent,
  required Color secondary,
  required Color border,
  required double bubbleShadow,
  List<List<Color>>? bubbleGradients,
}) {
  final isLight = brightness == Brightness.light;
  final scheme = ColorScheme.fromSeed(seedColor: accent, brightness: brightness)
      .copyWith(
        primary: accent,
        secondary: secondary,
        surface: background,
        onSurface: text,
        onSurfaceVariant: muted,
        surfaceContainerLowest: background,
        surfaceContainerLow: card,
        surfaceContainer: raised,
        surfaceContainerHigh: raised,
        surfaceContainerHighest: track,
        outline: muted,
        outlineVariant: border,
      );
  return ThemeData(
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: background,
    appBarTheme: AppBarTheme(
      backgroundColor: background,
      foregroundColor: text,
      // No grey scrolled-under band: the header stays the page colour.
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      systemOverlayStyle: isLight
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
    ),
    // On white, cards need a hairline; on Peach Rose the tone step is enough.
    cardTheme: isLight
        ? CardThemeData(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: border),
            ),
          )
        : null,
    extensions: [
      AppPalette(
        ink: text,
        sheet: sheet,
        navStrip: background.withValues(alpha: 0.9),
        selectedChip: accent,
        bubbleShadow: bubbleShadow,
        bubbleGradients: bubbleGradients,
      ),
    ],
    useMaterial3: true,
  );
}

/// Persists the chosen theme in the local settings table. Falls back to
/// Midnight if storage fails, so theming can never block the app.
class AppThemeNotifier extends StateNotifier<AppThemeChoice> {
  AppThemeNotifier(this._localDataSource) : super(AppThemeChoice.midnight) {
    _load();
  }

  static const _key = 'app_theme';
  final FocusTraceLocalDataSource _localDataSource;

  Future<void> _load() async {
    try {
      state = AppThemeChoice.fromStorage(
        await _localDataSource.readSetting(_key),
      );
    } catch (_) {}
  }

  Future<void> select(AppThemeChoice choice) async {
    state = choice;
    try {
      await _localDataSource.writeSetting(_key, choice.name);
    } catch (_) {}
  }

  /// Clearing local data wipes the settings table; keep the current choice.
  Future<void> restoreAfterDataClear() => select(state);
}
