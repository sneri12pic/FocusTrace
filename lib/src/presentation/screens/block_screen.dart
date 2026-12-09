import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../app_theme.dart';
import '../haptics.dart';
import '../localization/app_localizations_x.dart';
import '../providers.dart';
import '../widgets/app_icon_avatar.dart';
import '../widgets/quiet_path_logo.dart';
import '../widgets/routine_app_picker.dart';

/// An app the user would rather open than the blocked one.
class BlockAlternative {
  const BlockAlternative({
    required this.appKey,
    required this.appName,
    this.iconBytes,
    this.category = -1,
  });

  factory BlockAlternative.fromMap(Map<Object?, Object?> map) =>
      BlockAlternative(
        appKey: map['packageName'] as String? ?? '',
        appName: map['appName'] as String? ?? '',
        iconBytes: map['iconBytes'] as Uint8List?,
        category: map['category'] as int? ?? -1,
      );

  final String appKey;
  final String appName;
  final Uint8List? iconBytes;

  /// Android's ApplicationInfo.category, -1 when unknown.
  final int category;
}

/// What BlockActivity was started for.
class BlockState {
  const BlockState({
    required this.appKey,
    required this.appName,
    required this.reason,
    this.appIcon,
    this.until,
    this.alternatives = const [],
  });

  factory BlockState.fromMap(Map<Object?, Object?> map) => BlockState(
    appKey: map['appKey'] as String? ?? '',
    appName: map['appName'] as String? ?? '',
    appIcon: map['appIcon'] as Uint8List?,
    reason: map['reason'] as String? ?? '',
    until: map['untilMs'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch((map['untilMs']! as num).toInt()),
    alternatives: _alternatives(map['alternatives']),
  );

  final String appKey;
  final String appName;
  final Uint8List? appIcon;

  /// Every active reason, one per line, already localised natively.
  final String reason;
  final DateTime? until;
  final List<BlockAlternative> alternatives;

  BlockState withAlternatives(List<BlockAlternative> alternatives) =>
      BlockState(
        appKey: appKey,
        appName: appName,
        appIcon: appIcon,
        reason: reason,
        until: until,
        alternatives: alternatives,
      );
}

List<BlockAlternative> _alternatives(Object? raw) => [
  for (final row in (raw as List?) ?? const [])
    if (row is Map) BlockAlternative.fromMap(row),
];

class BlockScreenChannel {
  const BlockScreenChannel([
    this.channel = const MethodChannel('focustrace/block'),
  ]);

  final MethodChannel channel;

  static const maxAlternatives = 3;

  Future<BlockState> state() async => BlockState.fromMap(
    await channel.invokeMapMethod<Object?, Object?>('state') ?? const {},
  );

  Future<List<BlockAlternative>> setAlternatives(List<String> appKeys) async =>
      _alternatives(
        await channel.invokeListMethod<Object?>('setAlternatives', appKeys),
      );

  Future<void> launch(String appKey) =>
      channel.invokeMethod<void>('launch', appKey);

  Future<void> home() => channel.invokeMethod<void>('home');

  Future<void> openFocusTrace() => channel.invokeMethod<void>('openFocusTrace');
}

/// The app BlockActivity runs: just the block screen, in the chosen theme
/// and language.
class BlockScreenApp extends ConsumerWidget {
  const BlockScreenApp({super.key, this.channel = const BlockScreenChannel()});

  final BlockScreenChannel channel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(appLanguageViewModelProvider);
    final theme = ref.watch(appThemeProvider);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => context.l10n.blockTitle,
      locale: language.language.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      localeListResolutionCallback: resolveLocale,
      theme: buildAppTheme(theme),
      home: language.isLoading
          ? const SizedBox.shrink()
          : BlockScreen(channel: channel, theme: theme),
    );
  }
}

class BlockScreen extends ConsumerStatefulWidget {
  const BlockScreen({super.key, required this.channel, required this.theme});

  final BlockScreenChannel channel;
  final AppThemeChoice theme;

  /// The themed hippo, cut from Ypo's block screen sheet.
  static String hippo(AppThemeChoice theme) =>
      'assets/break/paused-${switch (theme) {
        AppThemeChoice.midnight => 'midnight',
        AppThemeChoice.peachRose => 'peach-rose',
        AppThemeChoice.paper => 'paper',
        AppThemeChoice.sage => 'sage',
      }}.webp';

  @override
  ConsumerState<BlockScreen> createState() => _BlockScreenState();
}

class _BlockScreenState extends ConsumerState<BlockScreen> {
  BlockState? _state;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Started again for another app while in the background: re-read it.
    _lifecycle = AppLifecycleListener(onResume: _load);
    _load();
    // Fetches the picker's app list in the background now, so the pencil
    // opens it without a wait.
    ref.read(installedAppsProvider.future).ignore();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final state = await widget.channel.state();
      if (mounted) setState(() => _state = state);
    } catch (_) {
      if (mounted && _state == null) {
        setState(
          () => _state = const BlockState(appKey: '', appName: '', reason: ''),
        );
      }
    }
  }

  Future<void> _editAlternatives() async {
    final state = _state!;
    final installed = await ref.read(installedAppsProvider.future);
    if (!mounted) return;
    final apps = installed.where((app) => app.appKey != state.appKey).toList();
    var selected = [for (final app in state.alternatives) app.appKey];
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) => SizedBox(
        height: MediaQuery.sizeOf(context).height * .8,
        child: StatefulBuilder(
          builder: (context, setSheetState) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
                child: Text(
                  context.l10n.blockPickerHint(
                    BlockScreenChannel.maxAlternatives,
                  ),
                ),
              ),
              Expanded(
                child: RoutineAppPicker(
                  apps: apps,
                  selected: selected.toSet(),
                  onChanged: (keys) {
                    // Keeps the order things were picked in; past the cap,
                    // a new tick is refused rather than dropping an old one.
                    final next = [
                      ...selected.where(keys.contains),
                      ...keys.where((k) => !selected.contains(k)),
                    ];
                    if (next.length > BlockScreenChannel.maxAlternatives) {
                      Haptics.refuse();
                      return;
                    }
                    setSheetState(() => selected = next);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
    try {
      final saved = await widget.channel.setAlternatives(selected);
      if (mounted) setState(() => _state = _state!.withAlternatives(saved));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    return PopScope(
      canPop: false,
      // Back goes home, never back into the blocked app.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) widget.channel.home().catchError((_) {});
      },
      child: Scaffold(
        body: SafeArea(
          child: state == null
              ? const SizedBox.expand()
              : _content(context, state),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, BlockState state) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final hippoHeight = (MediaQuery.sizeOf(context).height * 0.26).clamp(
      120.0,
      300.0,
    );
    final image = ExcludeSemantics(
      child: Image.asset(BlockScreen.hippo(widget.theme), fit: BoxFit.contain),
    );
    // One screen, no scrolling: the hippo is the only part that gives way,
    // shrinking only when the rest would not fit. Very large text scrolls
    // instead, with a smaller hippo.
    final fits = MediaQuery.textScalerOf(context).scale(10) <= 13;
    final hippo = fits
        ? Flexible(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: hippoHeight),
              child: image,
            ),
          )
        : SizedBox(height: 120, child: image);
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(
          onHome: () => widget.channel.openFocusTrace().catchError((_) {}),
        ),
        const SizedBox(height: 4),
        Center(child: _PausedPill(state: state)),
        const SizedBox(height: 12),
        Semantics(
          header: true,
          child: Text(
            l.blockTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
        ),
        if (state.reason.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            state.reason,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(color: muted),
          ),
        ],
        const SizedBox(height: 8),
        hippo,
        const SizedBox(height: 8),
        _AlternativesHeader(onEdit: _editAlternatives),
        const SizedBox(height: 8),
        if (state.alternatives.isEmpty)
          _EmptyAlternatives(onChoose: _editAlternatives)
        else
          for (final app in state.alternatives)
            _AlternativeRow(
              app: app,
              onTap: () => widget.channel.launch(app.appKey).catchError((_) {}),
            ),
        TextButton(
          key: const ValueKey('block-go-home'),
          style: TextButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          onPressed: () => widget.channel.home().catchError((_) {}),
          child: Text(l.blockGoHome),
        ),
      ],
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          child: fits ? column : SingleChildScrollView(child: column),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onHome});

  final VoidCallback onHome;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        ExcludeSemantics(
          child: QuietPathLogo(
            size: MediaQuery.textScalerOf(context).scale(30),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'FocusTrace',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        IconButton(
          tooltip: context.l10n.blockOpenFocusTrace,
          onPressed: onHome,
          icon: const Icon(Icons.home_outlined),
        ),
      ],
    );
  }
}

class _PausedPill extends StatelessWidget {
  const _PausedPill({required this.state});

  final BlockState state;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: theme.colorScheme.surfaceContainerHigh,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: AppIconAvatar(
                appName: state.appName,
                iconBytes: state.appIcon,
                size: 28,
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                context.l10n.blockPaused(state.appName),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlternativesHeader extends StatelessWidget {
  const _AlternativesHeader({required this.onEdit});

  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l.blockGoElsewhere,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                l.blockAlternativesSubtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          key: const ValueKey('block-edit-alternatives'),
          tooltip: l.blockEditAlternatives,
          color: theme.colorScheme.primary,
          onPressed: onEdit,
          icon: const Icon(Icons.edit_outlined),
        ),
      ],
    );
  }
}

class _AlternativeRow extends StatelessWidget {
  const _AlternativeRow({required this.app, required this.onTap});

  final BlockAlternative app;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Row(
            children: [
              ExcludeSemantics(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox.square(
                    dimension: 38,
                    child: app.iconBytes == null
                        ? AppIconAvatar(appName: app.appName, size: 38)
                        : Image.memory(
                            app.iconBytes!,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.appName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      _tagline(context.l10n, app.category),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.north_east, color: scheme.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  /// A nudge in the spirit of the app's Play Store category.
  static String _tagline(AppLocalizations l, int category) =>
      switch (category) {
        0 => l.blockTagGame,
        1 => l.blockTagAudio,
        2 => l.blockTagVideo,
        3 => l.blockTagImage,
        4 => l.blockTagSocial,
        5 => l.blockTagNews,
        6 => l.blockTagMaps,
        7 => l.blockTagProductivity,
        _ => l.blockTagOther,
      };
}

class _EmptyAlternatives extends StatelessWidget {
  const _EmptyAlternatives({required this.onChoose});

  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.blockEmptyAlternatives,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                key: const ValueKey('block-choose-apps'),
                style: OutlinedButton.styleFrom(minimumSize: const Size(0, 48)),
                onPressed: onChoose,
                icon: const Icon(Icons.add),
                label: Text(context.l10n.blockChooseApps),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
