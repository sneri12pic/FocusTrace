import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/take_a_break_channel.dart';
import '../localization/app_localizations_x.dart';
import '../providers.dart';
import 'soft_segmented.dart';

final takeABreakChannelProvider = Provider<TakeABreakChannel>(
  (ref) => const TakeABreakChannel(),
);

/// Settings > Take a break. Off by default; every row saves at once.
class TakeABreakSettingsCard extends ConsumerStatefulWidget {
  const TakeABreakSettingsCard({super.key});

  @override
  ConsumerState<TakeABreakSettingsCard> createState() =>
      _TakeABreakSettingsCardState();
}

class _TakeABreakSettingsCardState
    extends ConsumerState<TakeABreakSettingsCard> {
  BreakSettings? _settings;
  bool _missingAccess = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final channel = ref.read(takeABreakChannelProvider);
    final platform = ref.read(platformDataSourceProvider);
    try {
      final settings = await channel.settings();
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
    setState(() => _settings = next);
    try {
      final saved = await ref.read(takeABreakChannelProvider).save(next);
      if (mounted) setState(() => _settings = saved);
    } catch (_) {}
  }

  /// Two taps, never one: turning breaks off also ends a running break.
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
    await _save(_settings!.copyWith(notifyOnComplete: on));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final settings = _settings;
    if (settings == null) return const SizedBox(height: 72);
    final muted = theme.colorScheme.onSurfaceVariant;
    Widget label(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Text(text, style: theme.textTheme.titleSmall),
      ),
    );
    return Card(
      elevation: 0,
      child: Column(
        children: [
          SwitchListTile(
            key: const ValueKey('settings-break-enabled'),
            secondary: const Icon(Icons.self_improvement_outlined),
            title: Text(l.settingsBreakEnable),
            subtitle: Text(
              settings.enabled && _missingAccess
                  ? l.settingsBreakNeedsAccess
                  : l.settingsBreakEnableSubtitle,
            ),
            value: settings.enabled,
            onChanged: (on) async {
              if (!on && !await _confirmOff()) return;
              await _save(settings.copyWith(enabled: on));
            },
          ),
          if (settings.enabled) ...[
            label(l.settingsBreakRemindAfter),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SoftSegmented(
                keyPrefix: 'settings-break-after',
                selected: BreakSettings.thresholdOptions.indexOf(
                  settings.thresholdMinutes,
                ),
                labels: [
                  for (final m in BreakSettings.thresholdOptions)
                    l.breakMinutes(m),
                ],
                onSelected: (i) => _save(
                  settings.copyWith(
                    thresholdMinutes: BreakSettings.thresholdOptions[i],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            label(l.settingsBreakDuration),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SoftSegmented(
                keyPrefix: 'settings-break-length',
                selected: BreakSettings.breakOptions.indexOf(
                  settings.breakMinutes,
                ),
                labels: [
                  for (final m in BreakSettings.breakOptions) l.breakMinutes(m),
                ],
                onSelected: (i) => _save(
                  settings.copyWith(
                    breakMinutes: BreakSettings.breakOptions[i],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              key: const ValueKey('settings-break-notify'),
              secondary: const Icon(Icons.notifications_none_outlined),
              title: Text(l.settingsBreakNotify),
              subtitle: Text(l.settingsBreakNotifySubtitle),
              value: settings.notifyOnComplete,
              onChanged: _setNotify,
            ),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            child: Text(
              l.settingsBreakNote,
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ),
        ],
      ),
    );
  }
}
