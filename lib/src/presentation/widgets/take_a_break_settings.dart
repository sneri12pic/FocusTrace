import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/take_a_break_channel.dart';
import '../app_theme.dart';
import '../localization/app_localizations_x.dart';
import '../providers.dart';
import '../screens/take_a_break_screen.dart';
import 'routine_app_picker.dart';

final takeABreakChannelProvider = Provider<TakeABreakChannel>(
  (ref) => const TakeABreakChannel(),
);

/// The native settings remain authoritative. Both settings destinations read
/// this provider; invalidating it after a save refreshes the parent summary.
final _breakSettingsProvider = FutureProvider.autoDispose<BreakSettings>(
  (ref) => ref.watch(takeABreakChannelProvider).settings(),
);

/// Compact entry under Settings > Digital wellbeing.
class TakeABreakSettingsTile extends ConsumerWidget {
  const TakeABreakSettingsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final settings = ref.watch(_breakSettingsProvider).valueOrNull;
    return ListTile(
      key: const ValueKey('settings-break-open'),
      leading: const Icon(Icons.coffee_outlined),
      title: Text(l.settingsBreakSection),
      subtitle: Text(
        settings == null
            ? l.settingsBreakEnableSubtitle
            : settings.enabled
            ? l.settingsBreakSummary(
                l.breakMinutes(settings.thresholdMinutes),
                l.breakMinutes(settings.breakMinutes),
              )
            : l.settingsBreakDisabled,
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () async {
        await Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (context) => const TakeABreakSettingsScreen(),
          ),
        );
        if (context.mounted) ref.invalidate(_breakSettingsProvider);
      },
    );
  }
}

/// Dedicated settings page, with only the existing break preferences.
class TakeABreakSettingsScreen extends ConsumerStatefulWidget {
  const TakeABreakSettingsScreen({super.key});

  @override
  ConsumerState<TakeABreakSettingsScreen> createState() =>
      _TakeABreakSettingsScreenState();
}

class _TakeABreakSettingsScreenState
    extends ConsumerState<TakeABreakSettingsScreen> {
  BreakSettings? _settings;
  bool _missingAccess = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final platform = ref.read(platformDataSourceProvider);
    try {
      final settings = await ref.read(_breakSettingsProvider.future);
      final access =
          await platform.hasUsageAccess() &&
          await platform.hasOverlayPermission();
      if (mounted) {
        setState(() {
          _settings = settings;
          _missingAccess = !access;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _settings = const BreakSettings());
    }
  }

  Future<void> _save(BreakSettings next) async {
    if (!mounted || _saving) return;
    final previous = _settings;
    setState(() {
      _settings = next;
      _saving = true;
    });
    try {
      final saved = await ref.read(takeABreakChannelProvider).save(next);
      if (!mounted) return;
      setState(() => _settings = saved);
      ref.invalidate(_breakSettingsProvider);
    } catch (_) {
      if (!mounted) return;
      setState(() => _settings = previous);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.commonUnexpectedError)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Turning breaks off still requires confirmation and ends an active break.
  Future<bool> _confirmOff() async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.settingsBreakOffTitle),
        content: Text(l.settingsBreakOffBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
          ),
          TextButton(
            key: const ValueKey('settings-break-off-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.settingsBreakOffConfirm),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _setNotify(bool on) async {
    if (on) {
      try {
        on = await ref
            .read(platformDataSourceProvider)
            .requestNotificationsPermission();
      } catch (_) {}
    }
    if (mounted) await _save(_settings!.copyWith(notifyOnComplete: on));
  }

  /// Apps with a limit are always watched, so the picker offers only the
  /// rest; whatever is ticked there is saved as the extra apps.
  Future<void> _chooseApps() async {
    final settings = _settings!;
    final installed = await ref.read(installedAppsProvider.future);
    if (!mounted) return;
    final apps = installed
        .where((app) => !settings.managedApps.contains(app.appKey))
        .toList();
    var selected = settings.extraApps;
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
                child: Text(context.l10n.settingsBreakAppsSheet),
              ),
              Expanded(
                child: RoutineAppPicker(
                  apps: apps,
                  selected: selected,
                  onChanged: (keys) => setSheetState(() => selected = keys),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (mounted && !setEquals(selected, settings.extraApps)) {
      await _save(_settings!.copyWith(extraApps: selected));
    }
  }

  Future<void> _chooseMinutes({required bool threshold}) async {
    final settings = _settings!;
    final l = context.l10n;
    final options = threshold
        ? BreakSettings.thresholdOptions
        : BreakSettings.breakOptions;
    final current = threshold
        ? settings.thresholdMinutes
        : settings.breakMinutes;
    final selected = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  threshold ? l.settingsBreakRemindAfter : l.breakLengthLabel,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              for (final minutes in options)
                ListTile(
                  key: ValueKey(
                    threshold
                        ? 'settings-break-after-$minutes'
                        : 'settings-break-length-$minutes',
                  ),
                  title: Text(l.breakMinutes(minutes)),
                  selected: minutes == current,
                  trailing: minutes == current ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(context, minutes),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || selected == null || selected == current) return;
    await _save(
      threshold
          ? _settings!.copyWith(thresholdMinutes: selected)
          : _settings!.copyWith(breakMinutes: selected),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final settings = _settings;
    final muted = theme.colorScheme.onSurfaceVariant;
    final appTheme = ref.watch(appThemeProvider);
    return PopScope(
      // Avoid leaving while a settings write is in flight, so the summary
      // cannot reload before the native settings are persisted.
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(l.settingsBreakSection)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          children: [
            _BreakSettingsHero(scene: BreakScene.of(appTheme)),
            Semantics(
              header: true,
              child: Text(
                l.settingsBreakHeroTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l.settingsBreakEnableSubtitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: muted),
            ),
            const SizedBox(height: 20),
            if (settings == null)
              const Center(child: CircularProgressIndicator())
            else ...[
              Card(
                elevation: 0,
                child: Column(
                  children: [
                    SwitchListTile(
                      key: const ValueKey('settings-break-enabled'),
                      secondary: const Icon(Icons.self_improvement_outlined),
                      title: Text(l.settingsBreakEnable),
                      subtitle: settings.enabled && _missingAccess
                          ? Text(l.settingsBreakNeedsAccess)
                          : null,
                      value: settings.enabled,
                      onChanged: _saving
                          ? null
                          : (on) async {
                              if (!on && !await _confirmOff()) return;
                              if (mounted) {
                                await _save(settings.copyWith(enabled: on));
                              }
                            },
                    ),
                    if (settings.enabled) ...[
                      const _SettingsDivider(),
                      ListTile(
                        key: const ValueKey('settings-break-apps'),
                        leading: const Icon(Icons.apps_outlined),
                        title: Text(l.settingsBreakApps),
                        subtitle: Text(
                          settings.watchedApps.isEmpty
                              ? l.settingsBreakAppsNone
                              : l.settingsBreakAppsCount(
                                  settings.watchedApps.length,
                                ),
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: _saving ? null : _chooseApps,
                      ),
                      const _SettingsDivider(),
                      SettingsValueTile(
                        key: const ValueKey('settings-break-after'),
                        icon: Icons.schedule_outlined,
                        title: l.settingsBreakRemindAfter,
                        value: l.breakMinutes(settings.thresholdMinutes),
                        onTap: _saving
                            ? null
                            : () => _chooseMinutes(threshold: true),
                      ),
                      const _SettingsDivider(),
                      SettingsValueTile(
                        key: const ValueKey('settings-break-length'),
                        icon: Icons.coffee_outlined,
                        title: l.breakLengthLabel,
                        value: l.breakMinutes(settings.breakMinutes),
                        onTap: _saving
                            ? null
                            : () => _chooseMinutes(threshold: false),
                      ),
                      const _SettingsDivider(),
                      SwitchListTile(
                        key: const ValueKey('settings-break-notify'),
                        secondary: const Icon(
                          Icons.notifications_none_outlined,
                        ),
                        title: Text(l.settingsBreakNotify),
                        value: settings.notifyOnComplete,
                        onChanged: _saving ? null : _setNotify,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                key: const ValueKey('settings-break-preview'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  side: BorderSide(color: theme.colorScheme.primary),
                ),
                onPressed: _saving
                    ? null
                    : () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (context) => _BreakPreview(
                            minutes: settings.breakMinutes,
                            theme: appTheme,
                          ),
                        ),
                      ),
                child: Row(
                  children: [
                    const Icon(Icons.play_arrow_outlined),
                    const SizedBox(width: 12),
                    Expanded(child: Text(l.settingsBreakPreview)),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              l.settingsBreakNote,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, indent: 16, endIndent: 16);
}

/// A settings row with its value on the right, or under the title when space
/// is short (320dp or large text).
class SettingsValueTile extends StatelessWidget {
  const SettingsValueTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final stack =
          constraints.maxWidth < 300 ||
          MediaQuery.textScalerOf(context).scale(16) > 20;
      final valueText = Text(
        value,
        style: TextStyle(color: Theme.of(context).colorScheme.primary),
      );
      return ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: stack ? valueText : null,
        trailing: stack
            ? const Icon(Icons.chevron_right)
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  valueText,
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right),
                ],
              ),
        onTap: onTap,
        enabled: onTap != null,
      );
    },
  );
}

/// Settings-only hero, using the existing scene mapping and assets without
/// depending on any private widgets in the concurrently edited overlay.
class _BreakSettingsHero extends StatelessWidget {
  const _BreakSettingsHero({required this.scene});

  final BreakScene scene;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: AspectRatio(
          aspectRatio: 836 / 470,
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (rect) => const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black,
                Colors.black,
                Colors.transparent,
              ],
              stops: [0, 0.10, 0.80, 1],
            ).createShader(rect),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(scene.scenery, fit: BoxFit.cover),
                Align(
                  alignment: const Alignment(0, 1.25),
                  child: FractionallySizedBox(
                    widthFactor: 0.57,
                    child: Image.asset(scene.hippo, fit: BoxFit.contain),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

/// A preview of the actual overlay: all actions use an in-memory channel,
/// never the native reminder service, saved settings or usage records.
class _BreakPreview extends StatefulWidget {
  const _BreakPreview({required this.minutes, required this.theme});

  final int minutes;
  final AppThemeChoice theme;

  @override
  State<_BreakPreview> createState() => _BreakPreviewState();
}

class _BreakPreviewState extends State<_BreakPreview> {
  late final _PreviewChannel _channel = _PreviewChannel(
    minutes: widget.minutes,
    close: () {
      if (mounted) Navigator.of(context).pop();
    },
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      automaticallyImplyLeading: false,
      leading: IconButton(
        tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(Icons.close),
      ),
      title: Text(context.l10n.settingsBreakPreview),
    ),
    body: TakeABreakScreen(channel: _channel, theme: widget.theme),
  );
}

class _PreviewChannel extends TakeABreakChannel {
  _PreviewChannel({required int minutes, required this.close})
    : _minutes = minutes;

  final VoidCallback close;
  int _minutes;
  DateTime? _start;
  DateTime? _end;

  @override
  Future<BreakSettings> settings() async =>
      BreakSettings(breakMinutes: _minutes);

  @override
  Future<BreakSettings> save(BreakSettings settings) async {
    _minutes = settings.breakMinutes;
    return settings;
  }

  @override
  Future<BreakState> state() async => BreakState(
    now: DateTime.now(),
    suggestedContinuous: Duration.zero,
    breakMinutes: _minutes,
    start: _start,
    end: _end,
  );

  @override
  Future<void> start(int minutes, {required Color color}) async {
    _minutes = minutes;
    _start = DateTime.now();
    _end = _start!.add(Duration(minutes: minutes));
  }

  @override
  Future<void> finish() async => close();

  @override
  Future<void> later() async => close();
}
