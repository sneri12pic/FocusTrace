import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../application/services/report_generation_service.dart';
import '../../domain/models/usage_report.dart';
import '../../domain/repositories/report_repository.dart';

class ReportsState {
  const ReportsState({
    this.period = UsageReportPeriod.weekly,
    this.offset = 0,
    this.report,
    this.isLoading = false,
    this.errorMessage,
  });

  final UsageReportPeriod period;

  /// Periods back from the current one: 0 is this week/month/year, -1 the
  /// one before. Never positive, the future has no usage.
  final int offset;
  final UsageReport? report;
  final bool isLoading;
  final String? errorMessage;

  ReportsState copyWith({
    UsageReportPeriod? period,
    int? offset,
    UsageReport? report,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ReportsState(
      period: period ?? this.period,
      offset: offset ?? this.offset,
      report: report ?? this.report,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }
}

class ReportsViewModel extends StateNotifier<ReportsState> {
  ReportsViewModel({
    required ReportRepository repository,
    ReportGenerationService generationService = const ReportGenerationService(),
    DateTime Function()? now,
  }) : _repository = repository,
       _generationService = generationService,
       _now = now ?? DateTime.now,
       super(const ReportsState());

  final ReportRepository _repository;
  final ReportGenerationService _generationService;
  final DateTime Function() _now;
  int _generation = 0;

  Future<void> load({UsageReportPeriod? period, int? offset}) async {
    final selectedPeriod = period ?? state.period;
    final selectedOffset = offset ?? state.offset;
    final generation = ++_generation;
    final sameSelection =
        selectedPeriod == state.period && selectedOffset == state.offset;
    // A different period drops the old report, so the range, totals and
    // chart on screen never belong to another period. Refresh keeps it.
    state = ReportsState(
      period: selectedPeriod,
      offset: selectedOffset,
      report: sameSelection ? state.report : null,
      isLoading: true,
    );
    final now = _anchor(selectedPeriod, selectedOffset, _now());
    final from = selectedPeriod.startDate(now);
    final to = DateTime(now.year, now.month, now.day + 1);
    final previous = selectedPeriod.startDate(
      DateTime(from.year, from.month, from.day - 1),
    );
    try {
      final source = await _repository.loadSourceData(previous, to);
      if (generation != _generation) {
        return;
      }
      state = ReportsState(
        period: selectedPeriod,
        offset: selectedOffset,
        report: _generationService.generate(
          period: selectedPeriod,
          now: now,
          dailyUsage: source.dailyUsage,
          periodInProgress: selectedOffset == 0,
          intervals: source.intervals,
          restrictionEvents: source.restrictionEvents,
        ),
      );
    } catch (error) {
      if (generation == _generation) {
        state = ReportsState(
          period: selectedPeriod,
          offset: selectedOffset,
          errorMessage: error.toString(),
        );
      }
    }
  }

  /// The current period ends today; a past one ends on its last day.
  static DateTime _anchor(UsageReportPeriod period, int offset, DateTime now) {
    if (offset == 0) {
      return now;
    }
    final start = period.startDate(now);
    return switch (period) {
      UsageReportPeriod.weekly => DateTime(
        start.year,
        start.month,
        start.day + 7 * offset + 6,
      ),
      UsageReportPeriod.monthly => DateTime(
        start.year,
        start.month + offset + 1,
        0,
      ),
      UsageReportPeriod.yearly => DateTime(start.year + offset, 12, 31),
    };
  }

  Future<void> showPrevious() => load(offset: state.offset - 1);

  Future<void> showNext() =>
      state.offset >= 0 ? Future<void>.value() : load(offset: state.offset + 1);

  Future<void> selectPeriod(UsageReportPeriod period) {
    if (period == state.period && state.report != null) {
      return Future<void>.value();
    }
    return load(period: period, offset: 0);
  }
}
