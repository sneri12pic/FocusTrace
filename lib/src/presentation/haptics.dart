import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/datasources/focus_trace_local_data_source.dart';
import 'providers.dart';

/// Subtle vibration feedback, off when the user turns Vibration off in
/// Settings. Flutter's HapticFeedback works on Android and iOS and does
/// nothing on desktop, so callers need no platform checks.
abstract final class Haptics {
  // ponytail: a global flag so any widget can tick without a ref; it mirrors
  // hapticsEnabledProvider, which owns persistence.
  static bool enabled = true;

  /// Selecting or toggling something.
  static void tick() {
    if (enabled) HapticFeedback.selectionClick();
  }

  /// A change was saved.
  static void confirm() {
    if (enabled) HapticFeedback.lightImpact();
  }

  /// A change was refused, such as a locked or cooling-down restriction.
  static void refuse() {
    if (enabled) HapticFeedback.heavyImpact();
  }
}

class HapticsEnabledNotifier extends StateNotifier<bool> {
  HapticsEnabledNotifier(this._source) : super(true) {
    _load();
  }

  static const settingKey = 'haptics_enabled';
  // Android's block screen reads the same preference natively.
  static const _channel = MethodChannel('focustrace/usage');

  final FocusTraceLocalDataSource _source;

  Future<void> _load() async {
    try {
      final enabled = await _source.readSetting(settingKey) != 'false';
      if (!mounted) return;
      state = Haptics.enabled = enabled;
      // Re-push an off setting in case native storage was reset or restored.
      if (!enabled) await _pushToNative(false);
    } catch (_) {
      // Vibration is decoration; keep the default when storage is unavailable.
    }
  }

  Future<void> setEnabled(bool enabled) async {
    state = Haptics.enabled = enabled;
    if (enabled) Haptics.tick();
    try {
      await _source.writeSetting(settingKey, '$enabled');
    } catch (_) {}
    await _pushToNative(enabled);
  }

  Future<void> _pushToNative(bool enabled) async {
    try {
      await _channel.invokeMethod<void>('setHapticsEnabled', enabled);
    } catch (_) {
      // iOS and Windows have no native vibration of their own yet.
    }
  }
}

final hapticsEnabledProvider =
    StateNotifierProvider<HapticsEnabledNotifier, bool>(
      (ref) => HapticsEnabledNotifier(ref.watch(localDataSourceProvider)),
    );
