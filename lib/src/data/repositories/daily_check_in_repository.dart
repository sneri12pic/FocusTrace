import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/models/weekly_reflection.dart';
import '../datasources/focus_trace_local_data_source.dart';

/// One day's self-reported feeling, with an optional private note.
class DailyCheckIn {
  const DailyCheckIn({required this.mood, this.note = ''});

  final ReflectionMood mood;
  final String note;
}

/// One editable check-in per local calendar day, in the existing SQLite
/// settings store. Like the weekly reflection, never part of usage sync.
class DailyCheckInRepository {
  const DailyCheckInRepository(this._source);

  final FocusTraceLocalDataSource _source;

  // Android's evening reminder skips days that already have a check-in.
  static const _channel = MethodChannel('focustrace/usage');

  static String _key(DateTime day) {
    final month = day.month.toString().padLeft(2, '0');
    final date = day.day.toString().padLeft(2, '0');
    return 'daily_check_in_${day.year}-$month-$date';
  }

  Future<DailyCheckIn?> load(DateTime day) async {
    final raw = await _source.readSetting(_key(day));
    if (raw == null) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final mood = ReflectionMood.fromStorage(map['mood'] as String?);
      if (mood == null) return null;
      return DailyCheckIn(mood: mood, note: map['note'] as String? ?? '');
    } catch (_) {
      return null;
    }
  }

  /// Monday to Sunday of the week starting [weekStart]; null for days
  /// without a check-in.
  Future<List<DailyCheckIn?>> loadWeek(DateTime weekStart) => Future.wait([
    for (var i = 0; i < 7; i++)
      load(DateTime(weekStart.year, weekStart.month, weekStart.day + i)),
  ]);

  Future<void> save(DateTime day, DailyCheckIn checkIn) async {
    await _source.writeSetting(
      _key(day),
      jsonEncode({'mood': checkIn.mood.name, 'note': checkIn.note.trim()}),
    );
    try {
      await _channel.invokeMethod<void>('checkInSaved');
    } catch (_) {
      // No native reminder outside Android.
    }
  }
}
