import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../haptics.dart';
import '../localization/app_localizations_x.dart';
import '../providers.dart';
import '../widgets/take_a_break_settings.dart' show SettingsValueTile;

const _channel = MethodChannel('focustrace/usage');

/// Mirrors Android's reminder settings, which stay authoritative.
class ReminderSettings {
  const ReminderSettings(this.values);

  static const kinds = [
    'checkIn',
    'usageUp',
    'windDown',
    'scheduleSoon',
    'weeklyReflection',
    'rapidReopen',
  ];

  final Map<String, Object?> values;

  bool on(String kind) => values[kind] == true;
  int minute(String key, int fallback) => (values[key] as int?) ?? fallback;
  int get enabledCount => kinds.where(on).length;

  ReminderSettings copyWith(String key, Object value) =>
      ReminderSettings({...values, key: value});
}

class RemindersNotifier extends StateNotifier<ReminderSettings?> {
  RemindersNotifier(this._ref) : super(null) {
    _load();
  }

  final Ref _ref;

  Future<void> _load() async {
    try {
      final map = await _channel.invokeMapMethod<String, Object?>(
        'getReminders',
      );
      if (mounted) state = ReminderSettings(map ?? const {});
    } catch (_) {
      if (mounted) state = const ReminderSettings({});
    }
  }

  Future<void> set(String key, Object value) async {
    final current = state;
    if (current == null) return;
    if (value == true) {
      final granted = await _ref
          .read(platformDataSourceProvider)
          .requestNotificationsPermission()
          .catchError((_) => false);
      if (!granted) return;
    }
    Haptics.tick();
    state = current.copyWith(key, value);
    try {
      final map = await _channel.invokeMapMethod<String, Object?>(
        'setReminders',
        {key: value},
      );
      if (mounted && map != null) state = ReminderSettings(map);
    } catch (_) {}
  }
}

final remindersProvider =
    StateNotifierProvider<RemindersNotifier, ReminderSettings?>(
      (ref) => RemindersNotifier(ref),
    );

/// What a tapped reminder asked to open ('check_in', 'reports'), once.
Future<String?> consumeReminderLaunch() async {
  try {
    return await _channel.invokeMethod<String>('consumeReminderLaunch');
  } catch (_) {
    return null;
  }
}

/// Entry under Settings > Digital wellbeing.
class RemindersSettingsTile extends ConsumerWidget {
  const RemindersSettingsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final count = ref.watch(remindersProvider)?.enabledCount ?? 0;
    return ListTile(
      key: const ValueKey('settings-reminders'),
      leading: const Icon(Icons.notifications_none_outlined),
      title: Text(l.remindersTitle),
      subtitle: Text(count == 0 ? l.remindersOff : l.remindersOnCount(count)),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => Navigator.of(context).push<void>(
        MaterialPageRoute(builder: (_) => const RemindersSettingsScreen()),
      ),
    );
  }
}

class RemindersSettingsScreen extends ConsumerWidget {
  const RemindersSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final settings = ref.watch(remindersProvider);
    final notifier = ref.read(remindersProvider.notifier);

    Widget toggle(String kind, IconData icon, String title, String subtitle) =>
        SwitchListTile(
          key: ValueKey('reminder-$kind'),
          secondary: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle),
          value: settings!.on(kind),
          onChanged: (on) => notifier.set(kind, on),
        );

    Widget time(String key, int fallback, IconData icon, String title) =>
        SettingsValueTile(
          key: ValueKey('reminder-$key'),
          icon: icon,
          title: title,
          value: _format(context, settings!.minute(key, fallback)),
          onTap: () async {
            final minute = settings.minute(key, fallback);
            final picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
            );
            if (picked != null) {
              await notifier.set(key, picked.hour * 60 + picked.minute);
            }
          },
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.remindersTitle)),
      body: settings == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
              children: [
                Text(
                  l.remindersIntro,
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
                const SizedBox(height: 16),
                _Header(l.remindersDailySection),
                Card(
                  elevation: 0,
                  child: Column(
                    children: [
                      toggle(
                        'checkIn',
                        Icons.nightlight_outlined,
                        l.checkInReminderTitle,
                        l.reminderCheckInSubtitle,
                      ),
                      if (settings.on('checkIn')) ...[
                        const _Divider(),
                        time(
                          'checkInMinute',
                          21 * 60,
                          Icons.schedule_outlined,
                          l.reminderTime,
                        ),
                      ],
                      const _Divider(),
                      toggle(
                        'usageUp',
                        Icons.trending_up,
                        l.reminderUsageUpTitle,
                        l.reminderUsageUpSubtitle,
                      ),
                      if (settings.on('usageUp')) ...[
                        const _Divider(),
                        SettingsValueTile(
                          key: const ValueKey('reminder-usageUpPercent'),
                          icon: Icons.percent,
                          title: l.reminderUsageUpThreshold,
                          value: '+${settings.minute('usageUpPercent', 50)}%',
                          onTap: () => _choosePercent(context, ref, settings),
                        ),
                      ],
                      const _Divider(),
                      toggle(
                        'weeklyReflection',
                        Icons.auto_awesome_outlined,
                        l.reminderWeeklyTitle,
                        l.reminderWeeklySubtitle,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _Header(l.remindersMomentSection),
                Card(
                  elevation: 0,
                  child: Column(
                    children: [
                      toggle(
                        'scheduleSoon',
                        Icons.lock_clock_outlined,
                        l.reminderScheduleTitle,
                        l.reminderScheduleSubtitle,
                      ),
                      const _Divider(),
                      toggle(
                        'rapidReopen',
                        Icons.replay_outlined,
                        l.reminderReopenTitle,
                        l.reminderReopenSubtitle,
                      ),
                      const _Divider(),
                      toggle(
                        'windDown',
                        Icons.bedtime_outlined,
                        l.reminderWindDownTitle,
                        l.reminderWindDownSubtitle,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                _Header(l.remindersQuietSection),
                Card(
                  elevation: 0,
                  child: Column(
                    children: [
                      time(
                        'bedtimeMinute',
                        23 * 60,
                        Icons.bedtime_outlined,
                        l.reminderBedtime,
                      ),
                      const _Divider(),
                      time(
                        'wakeMinute',
                        7 * 60,
                        Icons.wb_sunny_outlined,
                        l.reminderWakeUp,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l.remindersQuietNote,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ),
    );
  }

  static String _format(BuildContext context, int minute) =>
      MaterialLocalizations.of(context).formatTimeOfDay(
        TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
        alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
      );

  static Future<void> _choosePercent(
    BuildContext context,
    WidgetRef ref,
    ReminderSettings settings,
  ) async {
    final current = settings.minute('usageUpPercent', 50);
    final picked = await showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(context.l10n.reminderUsageUpThreshold),
        children: [
          for (final percent in const [25, 50, 100])
            RadioListTile<int>(
              value: percent,
              groupValue: current,
              title: Text('+$percent%'),
              onChanged: (value) => Navigator.of(context).pop(value),
            ),
        ],
      ),
    );
    if (picked != null && picked != current) {
      await ref.read(remindersProvider.notifier).set('usageUpPercent', picked);
    }
  }
}

class _Header extends StatelessWidget {
  const _Header(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) =>
      const Divider(height: 1, indent: 16, endIndent: 16);
}
