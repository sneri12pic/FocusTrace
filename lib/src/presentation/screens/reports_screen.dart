import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/repositories/daily_check_in_repository.dart';
import '../../data/repositories/weekly_reflection_repository.dart';
import '../../domain/models/app_usage_summary.dart';
import '../../domain/models/usage_item.dart';
import '../../domain/models/daily_app_usage.dart';
import '../widgets/app_category_widgets.dart';
import '../widgets/trend_color.dart';
import '../view_models/app_usage_details_view_model.dart';
import 'usage_details_screen.dart';
import '../../domain/models/usage_report.dart';
import '../localization/app_localizations_x.dart';
import '../providers.dart';
import '../app_theme.dart';
import '../widgets/app_icon_avatar.dart';
import '../widgets/usage_card_theme.dart';
import 'restrictions_screen.dart' show restrictedAppIconsProvider;
import 'weekly_reflection_screen.dart';
import '../../domain/models/weekly_reflection.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(reportsViewModelProvider);
    final viewModel = ref.read(reportsViewModelProvider.notifier);
    final report = state.report;
    final hourlyKey = GlobalKey();
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.reportsTitle)),
      body: UsageCardTheme(
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: viewModel.load,
            child: SingleChildScrollView(
              key: const ValueKey('reports-scroll-view'),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _PeriodSelector(
                    selected: state.period,
                    onSelected: viewModel.selectPeriod,
                  ),
                  const SizedBox(height: 8),
                  _PeriodNavigator(
                    report: report,
                    canGoForward: state.offset < 0,
                    onPrevious: viewModel.showPrevious,
                    onNext: viewModel.showNext,
                  ),
                  const SizedBox(height: 8),
                  if (state.isLoading && report == null)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 64),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (state.errorMessage != null)
                    _MessageCard(
                      icon: Icons.error_outline,
                      text: context.l10n.commonUnexpectedError,
                      onRetry: viewModel.load,
                    )
                  else if (report != null) ...[
                    if (report.period == UsageReportPeriod.weekly) ...[
                      _ReflectionCard(report: report),
                      const SizedBox(height: 12),
                    ],
                    if (report.isEmpty)
                      _MessageCard(
                        icon: Icons.insights_outlined,
                        text: context.l10n.reportsEmpty,
                      )
                    else ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _UsageSummary(report: report),
                              _PeriodChart(report: report),
                              if (report.peakUsageHour case final hour?)
                                InkWell(
                                  onTap: () => Scrollable.ensureVisible(
                                    hourlyKey.currentContext!,
                                    duration: const Duration(milliseconds: 250),
                                  ),
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minHeight: 48,
                                    ),
                                    child: _PeakRow(peakHour: hour),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      if (report.topApps.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        _Rankings(report: report, categories: true),
                        const SizedBox(height: 12),
                        _Rankings(report: report),
                      ],
                      const SizedBox(height: 12),
                      Card(
                        key: hourlyKey,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: _TimeOfDaySection(report: report),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _HabitCard(report: report),
                      const SizedBox(height: 12),
                      _RestrictionActivityCard(report: report),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({required this.selected, required this.onSelected});

  final UsageReportPeriod selected;
  final ValueChanged<UsageReportPeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final onSurface = Theme.of(context).colorScheme.onSurface;
    final periods = {
      UsageReportPeriod.weekly: context.l10n.reportsWeekly,
      UsageReportPeriod.monthly: context.l10n.reportsMonthly,
      UsageReportPeriod.yearly: context.l10n.reportsYearly,
    };
    final keys = periods.keys.toList();
    final index = keys.indexOf(selected);
    // Mockup: a pill track, a filled pill thumb and thin dividers between
    // the unselected segments.
    return Container(
      key: const ValueKey('report-period-selector'),
      height: 40,
      padding: const EdgeInsets.all(4),
      decoration: ShapeDecoration(
        color: palette.segmentTrack,
        shape: const StadiumBorder(),
      ),
      child: Row(
        children: [
          for (var i = 0; i < keys.length; i++) ...[
            if (i > 0)
              Container(
                width: 1,
                height: 20,
                color: i == index || i - 1 == index
                    ? Colors.transparent
                    : onSurface.withValues(alpha: 0.15),
              ),
            Expanded(
              child: Semantics(
                button: true,
                selected: i == index,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  curve: Curves.easeOutCubic,
                  decoration: ShapeDecoration(
                    color: i == index ? palette.segmentThumb : null,
                    shape: const StadiumBorder(),
                  ),
                  child: InkWell(
                    customBorder: const StadiumBorder(),
                    onTap: () => onSelected(keys[i]),
                    child: Center(
                      child: Text(
                        periods[keys[i]]!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: i == index
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: i == index
                              ? palette.onSegmentThumb
                              : onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PeriodNavigator extends StatelessWidget {
  const _PeriodNavigator({
    required this.report,
    required this.canGoForward,
    required this.onPrevious,
    required this.onNext,
  });

  /// Null while a different period loads: no range rather than a stale one.
  final UsageReport? report;
  final bool canGoForward;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    final report = this.report;
    return Row(
      children: [
        IconButton(
          key: const ValueKey('report-previous-period'),
          tooltip: material.previousPageTooltip,
          icon: const Icon(Icons.chevron_left),
          onPressed: onPrevious,
        ),
        Expanded(
          child: report == null
              ? const SizedBox.shrink()
              : Text(
                  _rangeLabel(context, report),
                  key: const ValueKey('report-range'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
        ),
        IconButton(
          key: const ValueKey('report-next-period'),
          tooltip: material.nextPageTooltip,
          icon: const Icon(Icons.chevron_right),
          onPressed: canGoForward ? onNext : null,
        ),
      ],
    );
  }
}

String _rangeLabel(BuildContext context, UsageReport report) {
  final locale = Localizations.localeOf(context).toString();
  final from = report.fromInclusive;
  final lastDay = report.toExclusive.subtract(const Duration(days: 1));
  return switch (report.period) {
    UsageReportPeriod.yearly => DateFormat.y(locale).format(from),
    UsageReportPeriod.monthly => DateFormat.yMMMM(locale).format(from),
    UsageReportPeriod.weekly =>
      '${(from.year == lastDay.year ? DateFormat.MMMd(locale) : DateFormat.yMMMd(locale)).format(from)}'
          ' – ${DateFormat.yMMMd(locale).format(lastDay)}',
  };
}

class _UsageSummary extends StatelessWidget {
  const _UsageSummary({required this.report});

  final UsageReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final total = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.reportsScreenTime,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: colors.onSurface,
          ),
        ),
        // One line, shrunk to fit when hours and minutes are both long.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            l10n.compactDuration(
              Duration(seconds: report.totalDurationSeconds),
            ),
            key: const ValueKey('report-total'),
            maxLines: 1,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.onSurface,
              height: 1.05,
            ),
          ),
        ),
        _Comparison(report: report),
      ],
    );
    final metrics = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        _Metric(
          icon: Icons.schedule_outlined,
          value: l10n.compactDuration(
            Duration(seconds: report.averageDailyDurationSeconds),
          ),
          label: l10n.reportsDailyAverage,
        ),
        const SizedBox(height: 8),
        _Metric(
          icon: Icons.calendar_today_outlined,
          value: '${report.activeDays}',
          label: l10n.reportsActiveDays,
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Side by side while both halves fit; stacked on narrow screens
          // and at large text sizes.
          final textScale = MediaQuery.textScalerOf(context).scale(1);
          if (constraints.maxWidth / textScale < 330) {
            return Column(
              key: const ValueKey('report-summary-stacked'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                total,
                const SizedBox(height: 12),
                Divider(color: colors.outlineVariant, height: 1),
                const SizedBox(height: 12),
                metrics,
              ],
            );
          }
          return IntrinsicHeight(
            child: Row(
              children: [
                Expanded(child: total),
                VerticalDivider(
                  color: colors.outlineVariant,
                  width: 32,
                  indent: 4,
                  endIndent: 4,
                ),
                Expanded(child: metrics),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.value, required this.label});

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(icon, size: 20, color: colors.onSurfaceVariant),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.onSurface,
                ),
              ),
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// First hour the chart shows; the peak hour uses the same window.
const _chartFirstHour = 4;
const _chartHeight = 140.0;
const _axisWidth = 40.0;

class _TimeOfDaySection extends StatelessWidget {
  const _TimeOfDaySection({required this.report});

  final UsageReport report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final peakHour = report.peakUsageHour;
    final title = Text(
      context.l10n.reportsTimeOfDayTitle,
      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
    );
    if (peakHour == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title,
          const SizedBox(height: 8),
          Row(
            key: const ValueKey('report-hourly-empty'),
            children: [
              Icon(
                Icons.bar_chart_rounded,
                size: 20,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.l10n.reportsNoHourlyData,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        title,
        Text(
          context.l10n.reportPeakLabel(
            '${_clockHour(peakHour)}–${_clockHour(peakHour + 1)}',
          ),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        _ReportChart(
          values: report.hourlyDurationSeconds.sublist(_chartFirstHour),
          peakIndex: peakHour - _chartFirstHour,
          peakBubble:
              '${_clockHour(peakHour)}–${_clockHour(peakHour + 1)} · '
              '${context.l10n.compactDuration(Duration(seconds: report.hourlyDurationSeconds[peakHour]))}',
        ),
      ],
    );
  }
}

class _PeakRow extends StatelessWidget {
  const _PeakRow({required this.peakHour});

  final int peakHour;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      width: double.infinity,
      key: const ValueKey('report-peak-row'),
      decoration: BoxDecoration(
        color: colors.primary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.schedule_outlined,
                  size: 20,
                  color: colors.onSurface,
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    context.l10n.reportsPeakUsage,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    '${_clockHour(peakHour)} – ${_clockHour(peakHour + 1)}',
                    key: const ValueKey('report-peak-interval'),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, size: 20, color: colors.onSurface),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ReportChart extends StatelessWidget {
  const _ReportChart({
    required this.values,
    required this.peakIndex,
    this.labels,
    this.axisLabels,
    this.missing = const {},
    this.peakBubble,
    this.peakKey = const ValueKey('report-peak-bar'),
  });

  final Key peakKey;

  final List<int> values;
  final int peakIndex;

  /// A callout above the peak bar, as in "09:00–10:00 · 48m".
  final String? peakBubble;
  final List<String>? labels;
  final List<String>? axisLabels;
  final Set<int> missing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final step = _gridStepSeconds(values.fold<int>(0, math.max));
    final top = step * 4;
    final stride = axisLabels == null
        ? 4
        : math.max(1, (values.length / 7).ceil());
    final axisStyle = theme.textTheme.labelSmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    final bubble = peakBubble;
    return Column(
      children: [
        if (bubble != null && peakIndex >= 0)
          _PeakBubble(
            text: bubble,
            fraction: (peakIndex + 0.5) / values.length,
          ),
        SizedBox(
          height: _chartHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: _axisWidth,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    for (var tick = 0; tick <= 4; tick++)
                      Positioned(
                        left: 0,
                        right: 6,
                        top: _chartHeight * (1 - tick / 4) - 8,
                        height: 16,
                        child: FittedBox(
                          alignment: Alignment.centerRight,
                          fit: BoxFit.scaleDown,
                          child: Text(
                            // compactDuration(0) reads "<1m"; the axis needs 0.
                            tick == 0
                                ? '0'
                                : l10n.compactDuration(
                                    Duration(seconds: step * tick),
                                  ),
                            style: axisStyle,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: CustomPaint(
                  painter: _GridPainter(
                    colors.outlineVariant.withValues(alpha: 0.6),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (index, seconds) in values.indexed)
                        Expanded(
                          child: Tooltip(
                            triggerMode: TooltipTriggerMode.tap,
                            message:
                                '${labels?[index] ?? _clockHour(index + _chartFirstHour)} · '
                                '${missing.contains(index) ? l10n.usageTrendNoData : Duration(seconds: seconds).toString().split('.').first}',
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 1.5,
                              ),
                              // Slim bars like the app details chart, even
                              // when a week leaves wide slots.
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 20,
                                  ),
                                  child: FractionallySizedBox(
                                    alignment: Alignment.bottomCenter,
                                    widthFactor: 1,
                                    heightFactor: seconds / top,
                                    child: DecoratedBox(
                                      key: index == peakIndex ? peakKey : null,
                                      decoration: BoxDecoration(
                                        color: index == peakIndex
                                            ? colors.primary
                                            : colors.primary.withValues(
                                                alpha: 0.35,
                                              ),
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(6),
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const SizedBox(width: _axisWidth),
            for (var index = 0; index < values.length; index += stride)
              Expanded(
                flex: math.min(stride, values.length - index),
                child: Text(
                  axisLabels?[index] ??
                      _clockHour(index + _chartFirstHour).substring(0, 2),
                  style: axisStyle,
                  textAlign: stride == 1 ? TextAlign.center : null,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// A round axis step so four gridlines cover [maxSeconds].
int _gridStepSeconds(int maxSeconds) {
  const stepMinutes = [1, 5, 10, 15, 30, 60, 120, 180, 300, 600, 1200, 3000];
  for (final minutes in stepMinutes) {
    if (minutes * 60 * 4 >= maxSeconds) {
      return minutes * 60;
    }
  }
  return (maxSeconds / 4).ceil();
}

class _GridPainter extends CustomPainter {
  const _GridPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var tick = 0; tick <= 4; tick++) {
      final y = size.height * (1 - tick / 4);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => oldDelegate.color != color;
}

class _HabitCard extends ConsumerWidget {
  const _HabitCard({required this.report});

  final UsageReport report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final first = report.topApps
        .where((a) => a.appKey == report.firstAppKey)
        .firstOrNull;
    final peakHour = report.peakUsageHour;
    final firstUseMinute = report.averageFirstUseMinute;
    return Card(
      elevation: 0,
      child: _RowValues(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: _CardTitle(context.l10n.reportsHabitTitle)),
                  IconButton(
                    tooltip: MaterialLocalizations.of(
                      context,
                    ).moreButtonTooltip,
                    icon: const Icon(Icons.info_outline),
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(context.l10n.reportsHabitTitle),
                        content: Text(context.l10n.reportsWakeHeuristic),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(
                              MaterialLocalizations.of(
                                context,
                              ).closeButtonLabel,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              ListTile(
                leading: const Icon(Icons.schedule_outlined),
                title: Text(context.l10n.reportsPeakTime),
                trailing: _HabitValue(
                  peakHour == null
                      ? '—'
                      : '${_clockHour(peakHour)}–${_clockHour(peakHour + 1)}',
                ),
              ),
              ListTile(
                leading: const Icon(Icons.wb_sunny_outlined),
                title: Text(context.l10n.reportsFirstUse),
                trailing: _HabitValue(
                  firstUseMinute == null ? '—' : _clockMinute(firstUseMinute),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.apps_outlined),
                title: Text(context.l10n.reportsFirstApp),
                onTap: first == null
                    ? null
                    : () => _openApp(context, ref, report, first),
                trailing: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: Text(
                    report.mostCommonFirstAppName ?? '—',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.timeline_outlined),
                title: Text(context.l10n.reportsConsistency),
                trailing: _HabitValue(
                  report.firstUseVariationMinutes == null
                      ? '—'
                      : context.l10n.reportsVariationMinutes(
                          report.firstUseVariationMinutes!,
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(
                  context.l10n.reportsWakeHeuristic,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Comparison extends StatelessWidget {
  const _Comparison({required this.report});
  final UsageReport report;
  @override
  Widget build(BuildContext context) {
    final trend = report.trend;
    if (trend.state != UsageTrendState.change &&
        trend.state != UsageTrendState.unchanged) {
      return const SizedBox.shrink();
    }
    final percent = NumberFormat.percentPattern(
      Localizations.localeOf(context).toString(),
    ).format((trend.percent ?? 0) / 100);
    final up = (trend.percent ?? 0) > 0;
    final color = trendColor(
      Theme.of(context),
      isFlat: trend.state == UsageTrendState.unchanged,
      isIncrease: up,
    );
    return Text.rich(
      TextSpan(
        children: [
          if (trend.state == UsageTrendState.change)
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Icon(
                up ? Icons.arrow_upward : Icons.arrow_downward,
                size: 14,
                color: color,
              ),
            ),
          TextSpan(
            text:
                ' ${percent.replaceFirst('-', '')} · ${context.l10n.reportComparison}',
          ),
        ],
      ),
      style: Theme.of(context).textTheme.bodySmall?.copyWith(
        color: color,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

class _PeriodChart extends StatelessWidget {
  const _PeriodChart({required this.report, this.appKeys});
  final UsageReport report;
  final Set<String>? appKeys;
  @override
  Widget build(BuildContext context) {
    final byMonth = report.period == UsageReportPeriod.yearly;
    final from = report.fromInclusive;
    // Days still to come show as empty columns, like the rest of the year.
    final end = switch (report.period) {
      UsageReportPeriod.weekly => DateTime(from.year, from.month, from.day + 7),
      UsageReportPeriod.monthly => DateTime(from.year, from.month + 1),
      UsageReportPeriod.yearly => report.toExclusive,
    };
    final dates = <DateTime>[];
    for (
      var d = from;
      d.isBefore(end);
      d = byMonth
          ? DateTime(d.year, d.month + 1)
          : DateTime(d.year, d.month, d.day + 1)
    ) {
      dates.add(d);
    }
    final totals = <DateTime, int>{};
    for (final row in report.dailyUsage) {
      final key = DateTime(
        row.day.year,
        row.day.month,
        byMonth ? 1 : row.day.day,
      );
      totals.putIfAbsent(key, () => 0);
      if (appKeys != null && !appKeys!.contains(row.summary.appKey)) continue;
      totals.update(
        key,
        (v) => v + row.summary.totalDurationSeconds,
        ifAbsent: () => row.summary.totalDurationSeconds,
      );
    }
    final locale = Localizations.localeOf(context).toString();
    final format = byMonth ? DateFormat.yMMM(locale) : DateFormat.MMMd(locale);
    final axis = byMonth
        ? DateFormat.MMM(locale)
        : report.period == UsageReportPeriod.weekly
        ? DateFormat.EEEEE(locale)
        : DateFormat.d(locale);
    final values = [for (final d in dates) totals[d] ?? 0];
    final busiest = values.fold<int>(0, math.max);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: _ReportChart(
        values: values,
        // The busiest day stands out; none while every day is empty.
        peakIndex: busiest == 0 ? -1 : values.indexOf(busiest),
        peakKey: const ValueKey('report-busiest-bar'),
        missing: {
          for (var i = 0; i < dates.length; i++)
            if (!totals.containsKey(dates[i])) i,
        },
        labels: [for (final d in dates) format.format(d)],
        axisLabels: [
          for (var i = 0; i < dates.length; i++) axis.format(dates[i]),
        ],
      ),
    );
  }
}

void _openApp(
  BuildContext context,
  WidgetRef ref,
  UsageReport report,
  AppUsageSummary app,
) {
  final platform = ref.read(usagePlatformProvider);
  final rows =
      report.dailyUsage.where((r) => r.summary.appKey == app.appKey).toList()
        ..sort((a, b) => b.day.compareTo(a.day));
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (context) => UsageDetailsScreen(
        request: AppUsageDetailsRequest(
          summary: app,
          selectedDate: report.toExclusive.subtract(const Duration(seconds: 1)),
          platform: platform,
        ),
        reportContent: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_rangeLabel(context, report)),
            Text(
              context.l10n.compactDuration(app.totalDuration),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            AppCategoryTag(app),
            _PeriodChart(report: report, appKeys: {app.appKey}),
            for (final row in rows)
              ListTile(
                title: Text(
                  DateFormat.yMMMd(
                    Localizations.localeOf(context).toString(),
                  ).format(row.day),
                ),
                subtitle: Text(
                  context.l10n.compactDuration(row.summary.totalDuration),
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => UsageDetailsScreen(
                      request: AppUsageDetailsRequest(
                        summary: row.summary,
                        selectedDate: row.day,
                        platform: platform,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _Rankings extends ConsumerWidget {
  const _Rankings({
    required this.report,
    this.categories = false,
    this.all = false,
    this.filter,
  });
  final UsageReport report;
  final bool categories, all;
  final UsageCategory? filter;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final overrides =
        ref.watch(appCategoriesViewModelProvider).valueOrNull ??
        const <String, UsageCategory>{};
    final apps = report.topApps
        .where(
          (a) => filter == null || resolveUsageCategory(a, overrides) == filter,
        )
        .toList();
    final groups = <UsageCategory, int>{};
    for (final app in apps) {
      groups.update(
        resolveUsageCategory(app, overrides),
        (n) => n + app.totalDurationSeconds,
        ifAbsent: () => app.totalDurationSeconds,
      );
    }
    final sorted = groups.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final count = categories ? sorted.length : apps.length;
    final shown = all ? count : math.min(count, 3);
    final icons = categories
        ? const <String, Uint8List>{}
        : ref
                  .watch(
                    restrictedAppIconsProvider(
                      apps.take(shown).map((a) => a.appKey).join(','),
                    ),
                  )
                  .valueOrNull ??
              const <String, Uint8List>{};
    final heading = filter != null
        ? context.l10n.usageCategoryLabel(filter!)
        : categories
        ? context.l10n.reportBreakdown
        : context.l10n.reportsTopApps;
    void open({UsageCategory? category}) {
      Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (context) => Scaffold(
            appBar: AppBar(
              title: Text(
                category == null
                    ? heading
                    : context.l10n.usageCategoryLabel(category),
              ),
            ),
            body: UsageCardTheme(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(_rangeLabel(context, report)),
                  if (category != null)
                    _PeriodChart(
                      report: report,
                      appKeys: {
                        for (final a in apps)
                          if (resolveUsageCategory(a, overrides) == category)
                            a.appKey,
                      },
                    ),
                  _Rankings(
                    report: report,
                    categories: category == null && categories,
                    filter: category,
                    all: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!all)
          Row(
            children: [
              Expanded(
                child: Text(
                  heading,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(onPressed: open, child: Text(context.l10n.reportAll)),
            ],
          ),
        Card(
          child: _RowValues(
            child: Column(
              children: [
                for (var i = 0; i < shown; i++)
                  Builder(
                    builder: (context) {
                      final app = categories ? null : apps[i];
                      final cat = app == null
                          ? sorted[i].key
                          : resolveUsageCategory(app, overrides);
                      final seconds =
                          app?.totalDurationSeconds ?? sorted[i].value;
                      return ListTile(
                        onTap: () => app == null
                            ? open(category: cat)
                            : _openApp(context, ref, report, app),
                        leading: app == null
                            ? CategoryIcon(cat, size: 32)
                            : AppIconAvatar(
                                appName: app.appName,
                                iconBytes: app.iconBytes ?? icons[app.appKey],
                                size: 40,
                              ),
                        title: Text(
                          app?.appName ?? context.l10n.usageCategoryLabel(cat),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            LinearProgressIndicator(
                              minHeight: 5,
                              borderRadius: BorderRadius.circular(8),
                              value: report.totalDurationSeconds == 0
                                  ? 0
                                  : seconds / report.totalDurationSeconds,
                              color: cat.colorIn(context),
                            ),
                            if (MediaQuery.textScalerOf(context).scale(1) > 1.3)
                              Text(
                                context.l10n.compactDuration(
                                  Duration(seconds: seconds),
                                ),
                              ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (MediaQuery.textScalerOf(context).scale(1) <=
                                1.3)
                              Text(
                                context.l10n.compactDuration(
                                  Duration(seconds: seconds),
                                ),
                              ),
                            const Icon(Icons.chevron_right),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A habit value: shrinks to fit at large text instead of crowding out
/// the row's title.
class _HabitValue extends StatelessWidget {
  const _HabitValue(this.text);
  final String text;
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 120),
    child: FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1)),
  );
}

/// Row values (durations, times) at one readable size; ListTile's default
/// trailing style is labelSmall, far smaller than the row's title.
class _RowValues extends StatelessWidget {
  const _RowValues({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTileTheme(
      data: ListTileTheme.of(context).copyWith(
        leadingAndTrailingTextStyle: theme.textTheme.bodyMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: theme.colorScheme.onSurface,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
      child: child,
    );
  }
}

class _RestrictionActivityCard extends StatelessWidget {
  const _RestrictionActivityCard({required this.report});

  final UsageReport report;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardTitle(context.l10n.reportsRestrictionsTitle),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: _EventCount(
                      label: context.l10n.reportsBlockedAttempts,
                      count: report.blockedCount,
                    ),
                  ),
                  SizedBox(
                    height: 48,
                    child: VerticalDivider(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                  Expanded(
                    child: _EventCount(
                      label: context.l10n.reportsManualUnblocks,
                      count: report.unblockedCount,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EventCount extends StatelessWidget {
  const _EventCount({required this.label, required this.count});

  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$count',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _MessageCard extends StatelessWidget {
  const _MessageCard({required this.icon, required this.text, this.onRetry});
  final VoidCallback? onRetry;

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(icon, size: 32),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (onRetry != null)
              TextButton(
                onPressed: onRetry,
                child: Text(context.l10n.commonRetry),
              ),
          ],
        ),
      ),
    );
  }
}

String _clockHour(int hour) => '${hour.toString().padLeft(2, '0')}:00';

String _clockMinute(int minuteOfDay) {
  final hour = minuteOfDay ~/ 60;
  final minute = minuteOfDay % 60;
  return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}

/// The calm, balanced and overwhelmed scenes from the weekly reflection,
/// overlapping like a small stack of cards.
/// Opens the weekly reflection; shows the week's mood once one is chosen.
class _ReflectionCard extends ConsumerStatefulWidget {
  const _ReflectionCard({required this.report});
  final UsageReport report;
  @override
  ConsumerState<_ReflectionCard> createState() => _ReflectionCardState();
}

class _ReflectionCardState extends ConsumerState<_ReflectionCard> {
  ReflectionMood? _mood;

  WeeklyReflectionRepository get _repository =>
      WeeklyReflectionRepository(ref.read(localDataSourceProvider));

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(_ReflectionCard old) {
    super.didUpdateWidget(old);
    if (old.report.fromInclusive != widget.report.fromInclusive) _load();
  }

  Future<void> _load() async {
    final week = widget.report.fromInclusive;
    final mood = await _repository.load(week);
    if (mounted && week == widget.report.fromInclusive) {
      setState(() => _mood = mood);
    }
  }

  Future<void> _open() async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => WeeklyReflectionScreen(
          report: widget.report,
          repository: _repository,
          checkIns: DailyCheckInRepository(ref.read(localDataSourceProvider)),
        ),
      ),
    );
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_mood case final mood?) return _sceneCard(context, mood);
    return Card(
      child: ListTile(
        key: const ValueKey('reports-weekly-reflection'),
        title: Text(context.l10n.reflectionTitle),
        subtitle: Text(context.l10n.reportLookBack),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [const _ReflectionMoods(), const Icon(Icons.chevron_right)],
        ),
        onTap: _open,
      ),
    );
  }

  /// The chosen mood's scene fills the card; a soft shade on the left keeps
  /// the white text readable.
  Widget _sceneCard(BuildContext context, ReflectionMood mood) {
    const white = Colors.white;
    final text = Theme.of(context).textTheme;
    return Card(
      key: const ValueKey('reports-weekly-reflection'),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/reflection/${mood.name}.webp'),
            fit: BoxFit.cover,
            alignment: const Alignment(0, 0.3),
          ),
        ),
        child: InkWell(
          onTap: _open,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.black.withValues(alpha: 0.55),
                  Colors.black.withValues(alpha: 0),
                ],
                stops: const [0, 0.7],
              ),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 84),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            context.l10n.reflectionTitle,
                            style: text.titleMedium?.copyWith(
                              color: white,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            context.l10n.reportLookBack,
                            style: text.bodyMedium?.copyWith(color: white),
                          ),
                        ],
                      ),
                    ),
                    // The right side belongs to the hippo.
                    const Spacer(flex: 2),
                    const Icon(Icons.chevron_right, color: white),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReflectionMoods extends StatelessWidget {
  const _ReflectionMoods();

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    final moods = compact ? const [ReflectionMood.calm] : ReflectionMood.values;
    const width = 60.0, height = 56.0, step = 40.0;
    final border = Theme.of(context).colorScheme.surface;
    return ExcludeSemantics(
      child: SizedBox(
        width: width + step * (moods.length - 1),
        height: height,
        child: Stack(
          children: [
            // Later tiles go underneath, so each hippo (right of its
            // scene) stays in view.
            for (var i = moods.length - 1; i >= 0; i--)
              Positioned(
                left: step * i,
                child: Container(
                  width: width,
                  height: height,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: border, width: 2),
                    image: DecorationImage(
                      image: AssetImage(
                        'assets/reflection/${moods[i].name}.webp',
                      ),
                      fit: BoxFit.cover,
                      alignment: const Alignment(0.8, 0.5),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The pill above the hourly chart's peak bar, with a small pointer.
class _PeakBubble extends StatelessWidget {
  const _PeakBubble({required this.text, required this.fraction});

  final String text;

  /// Where the peak bar's centre sits across the bars, 0 to 1.
  final double fraction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(left: _axisWidth, bottom: 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final x = constraints.maxWidth * fraction;
          return SizedBox(
            height: 34,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  child: Align(
                    // Centred over the bar, but kept inside the card.
                    alignment: Alignment(
                      (fraction * 2 - 1).clamp(-1.0, 1.0),
                      0,
                    ),
                    child: DecoratedBox(
                      key: const ValueKey('report-peak-bubble'),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: colors.primary),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        child: Text(
                          text,
                          maxLines: 1,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: x - 5,
                  bottom: 0,
                  child: CustomPaint(
                    size: const Size(10, 6),
                    painter: _PointerPainter(colors.primary),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PointerPainter extends CustomPainter {
  const _PointerPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(size.width, 0);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_PointerPainter oldDelegate) => oldDelegate.color != color;
}
