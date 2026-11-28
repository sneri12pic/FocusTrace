import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../haptics.dart';
import '../localization/app_localizations_x.dart';
import '../providers.dart';

/// The rows under Settings > Interactions: vibration and notifications.
class InteractionsCard extends ConsumerWidget {
  const InteractionsCard({super.key});

  static const _channel = MethodChannel('focustrace/usage');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final hasNotifications = ref
        .watch(platformCapabilitiesProvider)
        .notificationsPermission;
    return Card(
      elevation: 0,
      child: Column(
        children: [
          SwitchListTile(
            key: const ValueKey('settings-vibration'),
            secondary: const Icon(Icons.vibration),
            title: Text(l10n.settingsVibrationTitle),
            subtitle: Text(l10n.settingsVibrationSubtitle),
            value: ref.watch(hapticsEnabledProvider),
            onChanged: ref.read(hapticsEnabledProvider.notifier).setEnabled,
          ),
          if (hasNotifications)
            ListTile(
              key: const ValueKey('settings-notifications'),
              leading: const Icon(Icons.notifications_outlined),
              title: Text(l10n.settingsNotificationsTitle),
              subtitle: Text(l10n.settingsNotificationsSubtitle),
              trailing: const Icon(Icons.open_in_new),
              // ponytail: the system screen already has per-channel sound,
              // vibration and on/off; no need to copy it here.
              onTap: () => _channel
                  .invokeMethod<void>('openNotificationSettings')
                  .catchError((_) {}),
            ),
        ],
      ),
    );
  }
}
