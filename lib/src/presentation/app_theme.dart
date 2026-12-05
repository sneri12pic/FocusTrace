import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/datasources/focus_trace_local_data_source.dart';

/// User-selectable colour themes. Midnight is the original look and default.
enum AppThemeChoice {
  midnight,
  paper,
  peachRose,
  sage;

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
    required this.segmentTrack,
    required this.segmentThumb,
    required this.onSegmentThumb,
    required this.timelineTrack,
    required this.timelineFuture,
    required this.insightTints,
    this.bubbleGradients,
    this.categoryColors,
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

  /// Soft segmented selector: the tinted track, the filled active pill and
  /// the label colour on that pill.
  final Color segmentTrack;
  final Color segmentThumb;
  final Color onSegmentThumb;

  /// Screen time timeline: time with no recorded use, and time not yet
  /// reached (hatched over this fill).
  final Color timelineTrack;
  final Color timelineFuture;

  /// Two soft surfaces for side-by-side insight cards (first: time,
  /// second: entertainment), each a gentle wash of the theme.
  final List<Color> insightTints;

  /// Replaces the brand bubble gradients, picked stably per app name.
  /// Null keeps the brand gradients (Midnight only).
  final List<List<Color>>? bubbleGradients;

  /// Category colours in UsageCategory order, dark enough for text on the
  /// theme's light surfaces. Null keeps the shared dark-theme shades. Every
  /// theme keeps one identity per category: entertainment yellow,
  /// productivity purple, web blue, communication green, system grey,
  /// activity orange (pills, Reports and the Screen time patterns timeline).
  final List<Color>? categoryColors;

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
  segmentTrack: Color(0xFF161D29),
  segmentThumb: Color(0xFF5BC0EB),
  onSegmentThumb: Color(0xFF04131C),
  timelineTrack: Color(0xFF1B2330),
  timelineFuture: Color(0xFF121822),
  insightTints: [Color(0xFF152536), Color(0xFF2A2617)],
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
        segmentTrack: const Color(0xFFEDF1F5),
        segmentThumb: const Color(0xFF096B89),
        onSegmentThumb: const Color(0xFFFFFFFF),
        timelineTrack: const Color(0xFFE4EAF0),
        timelineFuture: const Color(0xFFF3F6F9),
        insightTints: const [Color(0xFFE4F0F5), Color(0xFFFBF1DC)],
        bubbleGradients: const [
          [Color(0xFFB5DCE8), Color(0xFF4F97B0)], // teal
          [Color(0xFFC4D3EC), Color(0xFF7A93C2)], // dusty blue
          [Color(0xFFBFE0D6), Color(0xFF66A894)], // sea green
          [Color(0xFFD5CFEC), Color(0xFF8D84BD)], // lavender
          [Color(0xFFEEDCC6), Color(0xFFC09C78)], // sand
        ],
        categoryColors: const [
          Color(0xFF7D6420), // entertainment
          Color(0xFF65589A), // productivity
          Color(0xFF096B89), // web
          Color(0xFF2F7A45), // communication
          Color(0xFF526070), // system
          Color(0xFF9A5038), // activity
        ],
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
        segmentTrack: const Color(0xFF3A2D34),
        segmentThumb: const Color(0xFFE7B49C),
        onSegmentThumb: const Color(0xFF2A1C1F),
        timelineTrack: const Color(0xFF443640),
        timelineFuture: const Color(0xFF30252B),
        insightTints: const [Color(0xFF4A3036), Color(0xFF3A3A2E)],
        bubbleGradients: const [
          [Color(0xFFE9B4C7), Color(0xFFAD6685)], // rose
          [Color(0xFFC3DBC2), Color(0xFF729985)], // sage
          [Color(0xFFD3C5ED), Color(0xFF9380B4)], // lavender
          [Color(0xFFFFD1B9), Color(0xFFC98D76)], // peach
          [Color(0xFFB8D4E9), Color(0xFF7399BA)], // dusty blue
        ],
      );
    case AppThemeChoice.sage:
      // Ypo's mockup (2026-12-02): cream page, sage-tinted section cards,
      // forest green actions, sage secondary for bars and icons.
      return _flatTheme(
        brightness: Brightness.light,
        background: const Color(0xFFF4EFE6),
        sheet: const Color(0xFFEAE9DC),
        card: const Color(0xFFFBF8F1),
        raised: const Color(0xFFDCE8D5),
        track: const Color(0xFFC9D3BE),
        text: const Color(0xFF1E2A22),
        muted: const Color(0xFF5A6A5E),
        accent: const Color(0xFF1F5E3F),
        secondary: const Color(0xFF7FA67C),
        border: const Color(0xFFD6DDCB),
        bubbleShadow: 0.45,
        segmentTrack: const Color(0xFFE4E7D8),
        segmentThumb: const Color(0xFF1F5E3F),
        onSegmentThumb: const Color(0xFFFFFFFF),
        timelineTrack: const Color(0xFFE2E5D7),
        timelineFuture: const Color(0xFFF1EEE5),
        insightTints: const [Color(0xFFF2DFD3), Color(0xFFDCE8D5)],
        bubbleGradients: const [
          [Color(0xFFC3D8BE), Color(0xFF7FA67C)], // sage
          [Color(0xFFA8C9AE), Color(0xFF4F8A5F)], // forest
          [Color(0xFFDCD9AE), Color(0xFFA3A06A)], // olive
          [Color(0xFFB9D6CF), Color(0xFF6E9C91)], // moss
          [Color(0xFFEBCFB5), Color(0xFFC39A78)], // clay
        ],
        categoryColors: const [
          Color(0xFF6E6420), // entertainment
          Color(0xFF6A4F9E), // productivity
          Color(0xFF2F5F94), // web
          Color(0xFF2E7A3E), // communication
          Color(0xFF56665A), // system
          Color(0xFF94573A), // activity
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
  required Color segmentTrack,
  required Color segmentThumb,
  required Color onSegmentThumb,
  required Color timelineTrack,
  required Color timelineFuture,
  required List<Color> insightTints,
  List<List<Color>>? bubbleGradients,
  List<Color>? categoryColors,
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
        segmentTrack: segmentTrack,
        segmentThumb: segmentThumb,
        onSegmentThumb: onSegmentThumb,
        timelineTrack: timelineTrack,
        timelineFuture: timelineFuture,
        insightTints: insightTints,
        bubbleGradients: bubbleGradients,
        categoryColors: categoryColors,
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
