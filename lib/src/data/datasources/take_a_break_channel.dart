import 'package:flutter/services.dart';

/// Take a break settings, kept natively where BlockerService reads them.
class BreakSettings {
  const BreakSettings({
    this.enabled = false,
    this.thresholdMinutes = 30,
    this.breakMinutes = 5,
    this.notifyOnComplete = false,
    this.extraApps = const {},
    this.managedApps = const {},
  });

  factory BreakSettings.fromMap(Map<Object?, Object?> map) => BreakSettings(
    enabled: map['enabled'] as bool? ?? false,
    thresholdMinutes: map['thresholdMinutes'] as int? ?? 30,
    breakMinutes: map['breakMinutes'] as int? ?? 5,
    notifyOnComplete: map['notifyOnComplete'] as bool? ?? false,
    extraApps: {...?(map['extraApps'] as List?)?.whereType<String>()},
    managedApps: {...?(map['managedApps'] as List?)?.whereType<String>()},
  );

  static const thresholdOptions = [15, 30, 45, 60];
  static const breakOptions = [2, 5, 10];

  final bool enabled;
  final int thresholdMinutes;
  final int breakMinutes;
  final bool notifyOnComplete;

  /// Apps the user added just for breaks.
  final Set<String> extraApps;

  /// Apps with a restriction or a preferred limit: always watched, read-only.
  final Set<String> managedApps;

  Set<String> get watchedApps => {...managedApps, ...extraApps};

  Map<String, Object> toMap() => {
    'enabled': enabled,
    'thresholdMinutes': thresholdMinutes,
    'breakMinutes': breakMinutes,
    'notifyOnComplete': notifyOnComplete,
    'extraApps': extraApps.toList(),
  };

  BreakSettings copyWith({
    bool? enabled,
    int? thresholdMinutes,
    int? breakMinutes,
    bool? notifyOnComplete,
    Set<String>? extraApps,
  }) => BreakSettings(
    enabled: enabled ?? this.enabled,
    thresholdMinutes: thresholdMinutes ?? this.thresholdMinutes,
    breakMinutes: breakMinutes ?? this.breakMinutes,
    notifyOnComplete: notifyOnComplete ?? this.notifyOnComplete,
    extraApps: extraApps ?? this.extraApps,
    managedApps: managedApps,
  );
}

/// What the break screen shows, read from BreakActivity.
class BreakState {
  const BreakState({
    required this.now,
    required this.suggestedContinuous,
    required this.breakMinutes,
    this.start,
    this.end,
    this.away = Duration.zero,
    this.canLater = true,
  });

  factory BreakState.fromMap(Map<Object?, Object?> map) {
    DateTime? time(String key) => map[key] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch((map[key]! as num).toInt());
    return BreakState(
      now: time('nowMs') ?? DateTime.now(),
      suggestedContinuous: Duration(
        milliseconds: (map['suggestedContinuousMs'] as num? ?? 0).toInt(),
      ),
      breakMinutes: map['breakMinutes'] as int? ?? 5,
      start: time('startMs'),
      end: time('endMs'),
      away: Duration(milliseconds: (map['awayMs'] as num? ?? 0).toInt()),
      canLater: map['canLater'] as bool? ?? true,
    );
  }

  final DateTime now;
  final Duration suggestedContinuous;
  final int breakMinutes;
  final DateTime? start;
  final DateTime? end;

  /// Screen-off time inside the break, as the service measured it.
  final Duration away;

  /// Maybe later is offered once per long session.
  final bool canLater;
}

class TakeABreakChannel {
  const TakeABreakChannel({
    this.settingsChannel = const MethodChannel('focustrace/usage'),
    this.breakChannel = const MethodChannel('focustrace/break'),
  });

  final MethodChannel settingsChannel;
  final MethodChannel breakChannel;

  Future<BreakSettings> settings() async => BreakSettings.fromMap(
    await settingsChannel.invokeMapMethod<Object?, Object?>(
          'getBreakSettings',
        ) ??
        const {},
  );

  Future<BreakSettings> save(BreakSettings settings) async =>
      BreakSettings.fromMap(
        await settingsChannel.invokeMapMethod<Object?, Object?>(
              'setBreakSettings',
              settings.toMap(),
            ) ??
            const {},
      );

  Future<BreakState> state() async => BreakState.fromMap(
    await breakChannel.invokeMapMethod<Object?, Object?>('state') ?? const {},
  );

  /// [color] is the theme's main colour, for the progress notification.
  Future<void> start(int minutes, {required Color color}) =>
      breakChannel.invokeMethod<void>('start', {
        'minutes': minutes,
        'color': color.toARGB32(),
      });

  /// Ends the break, early or after the timer, and closes the screen.
  Future<void> finish() => breakChannel.invokeMethod<void>('finish');

  /// Maybe later: closes the screen and snoozes for 30 minutes.
  Future<void> later() => breakChannel.invokeMethod<void>('later');
}
