import '../../domain/models/weekly_reflection.dart';
import '../datasources/focus_trace_local_data_source.dart';

/// One editable reflection per local calendar week, in the existing SQLite
/// settings store. This is never part of the usage-sync payload.
class WeeklyReflectionRepository {
  const WeeklyReflectionRepository(this._source);

  final FocusTraceLocalDataSource _source;

  static String _key(DateTime weekStart) {
    final monday = DateTime(
      weekStart.year,
      weekStart.month,
      weekStart.day - (weekStart.weekday - DateTime.monday),
    );
    final month = monday.month.toString().padLeft(2, '0');
    final day = monday.day.toString().padLeft(2, '0');
    return 'weekly_reflection_${monday.year}-$month-$day';
  }

  Future<ReflectionMood?> load(DateTime weekStart) async =>
      ReflectionMood.fromStorage(await _source.readSetting(_key(weekStart)));

  Future<void> save(DateTime weekStart, ReflectionMood mood) =>
      _source.writeSetting(_key(weekStart), mood.name);
}
