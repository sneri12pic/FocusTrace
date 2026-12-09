import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/repositories/daily_check_in_repository.dart';
import '../../data/repositories/weekly_reflection_repository.dart';
import '../../domain/models/restriction_event.dart';
import '../../domain/models/usage_report.dart';
import '../localization/app_localizations_x.dart';
import '../providers.dart';
import '../widgets/app_icon_avatar.dart';
import '../widgets/usage_card_theme.dart';
import 'restrictions_screen.dart' show restrictedAppIconsProvider;
import 'weekly_reflection_screen.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(reportsViewModelProvider);
    final viewModel = ref.read(reportsViewModelProvider.notifier);
    final report = state.report;
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.reportsTitle)),
      body: UsageCardTheme(
        child: SafeArea(
          child: RefreshIndicator(
            onRefresh: viewModel.load,
            child: ListView(
              key: const ValueKey('reports-scroll-view'),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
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
                    Card(
                      child: ListTile(
                        key: const ValueKey('reports-weekly-reflection'),
                        leading: const Icon(Icons.eco_outlined),
                        title: Text(context.l10n.reflectionTitle),
                        subtitle: Text(context.l10n.reflectionSubtitle),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => WeeklyReflectionScreen(
                              report: report,
                              repository: WeeklyReflectionRepository(
                                ref.read(localDataSourceProvider),
                              ),
                              checkIns: DailyCheckInRepository(
                                ref.read(localDataSourceProvider),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (report.isEmpty)
                    _MessageCard(
                      icon: Icons.insights_outlined,
                      text: context.l10n.reportsEmpty,
                    )
                  else ...[
                    _UsageSummary(report: report),
                    const SizedBox(height: 20),
                    _TimeOfDaySection(report: report),
                    const SizedBox(height: 20),
                    if (report.topApps.isNotEmpty) ...[
                      _TopAppsCard(report: report),
                      const SizedBox(height: 12),
                    ],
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
    );
  }
}

class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({required this.selected, required this.onSelected});

  final UsageReportPeriod selected;
  final ValueChanged<UsageReportPeriod> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<UsageReportPeriod>(
        key: const ValueKey('report-period-selector'),
        segments: [
          ButtonSegment(
            value: UsageReportPeriod.weekly,
            label: Text(context.l10n.reportsWeekly),
          ),
          ButtonSegment(
            value: UsageReportPeriod.monthly,
            label: Text(context.l10n.reportsMonthly),
          ),
          ButtonSegment(
            value: UsageReportPeriod.yearly,
            label: Text(context.l10n.reportsYearly),
          ),
        ],
        selected: {selected},
        showSelectedIcon: false,
        onSelectionChanged: (selection) => onSelected(selection.single),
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
            style: theme.textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: colors.onSurface,
              height: 1.05,
            ),
          ),
        ),
        Text(
          l10n.reportsScreenTime,
          style: theme.textTheme.titleMedium?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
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
        const SizedBox(height: 12),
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
          child: Icon(icon, size: 22, color: colors.onSurfaceVariant),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: colors.onSurface,
                ),
              ),
              Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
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
      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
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
        _PeakRow(peakHour: peakHour),
        const SizedBox(height: 16),
        title,
        const SizedBox(height: 12),
        _HourlyChart(
          values: report.hourlyDurationSeconds.sublist(_chartFirstHour),
          peakIndex: peakHour - _chartFirstHour,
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 4,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bar_chart_rounded, size: 20, color: colors.primary),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    context.l10n.reportsPeakUsage,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            Text(
              '${_clockHour(peakHour)} – ${_clockHour(peakHour + 1)}',
              key: const ValueKey('report-peak-interval'),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HourlyChart extends StatelessWidget {
  const _HourlyChart({required this.values, required this.peakIndex});

  final List<int> values;
  final int peakIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final step = _gridStepSeconds(values.fold<int>(0, math.max));
    final top = step * 4;
    final axisStyle = theme.textTheme.labelSmall?.copyWith(
      color: colors.onSurfaceVariant,
    );
    return Column(
      children: [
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
                            triggerMode: TooltipTriggerMode.longPress,
                            message:
                                '${_clockHour(index + _chartFirstHour)} · '
                                '${l10n.compactDuration(Duration(seconds: seconds))}',
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 1.5,
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.bottomCenter,
                                heightFactor: seconds / top,
                                child: DecoratedBox(
                                  key: index == peakIndex
                                      ? const ValueKey('report-peak-bar')
                                      : null,
                                  decoration: BoxDecoration(
                                    color: index == peakIndex
                                        ? colors.primary
                                        : colors.primary.withValues(alpha: 0.5),
                                    borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(3),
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
            for (var hour = _chartFirstHour; hour < 24; hour += 4)
              Expanded(
                flex: 4,
                child: Text(
                  hour.toString().padLeft(2, '0'),
                  style: axisStyle,
                  maxLines: 1,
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

class _HabitCard extends StatelessWidget {
  const _HabitCard({required this.report});

  final UsageReport report;

  @override
  Widget build(BuildContext context) {
    final peakHour = report.peakUsageHour;
    final firstUseMinute = report.averageFirstUseMinute;
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _CardTitle(context.l10n.reportsHabitTitle),
            ListTile(
              leading: const Icon(Icons.schedule_outlined),
              title: Text(context.l10n.reportsPeakTime),
              trailing: Text(
                peakHour == null
                    ? '—'
                    : '${_clockHour(peakHour)}–${_clockHour(peakHour + 1)}',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.wb_sunny_outlined),
              title: Text(context.l10n.reportsFirstUse),
              trailing: Text(
                firstUseMinute == null ? '—' : _clockMinute(firstUseMinute),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.apps_outlined),
              title: Text(context.l10n.reportsFirstApp),
              trailing: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 150),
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
              trailing: Text(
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
    );
  }
}

class _TopAppsCard extends ConsumerWidget {
  const _TopAppsCard({required this.report});

  final UsageReport report;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final apps = report.topApps;
    // Stored daily rows carry no icons; look them up like Restrictions does.
    // Until they arrive, or if they never do, the letter avatar stays.
    final icons =
        ref
            .watch(
              restrictedAppIconsProvider(
                apps.map((app) => app.appKey).join(','),
              ),
            )
            .valueOrNull ??
        const <String, Uint8List>{};
    return Card(
      key: const ValueKey('report-top-apps'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.reportsTopApps,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            for (var index = 0; index < apps.length; index++) ...[
              if (index > 0)
                Divider(
                  height: 1,
                  indent: 52,
                  color: colors.outlineVariant.withValues(alpha: 0.7),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    AppIconAvatar(
                      appName: apps[index].appName,
                      iconBytes:
                          apps[index].iconBytes ?? icons[apps[index].appKey],
                      size: 36,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        apps[index].appName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      context.l10n.compactDuration(apps[index].totalDuration),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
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
                  Expanded(
                    child: _EventCount(
                      label: context.l10n.reportsManualUnblocks,
                      count: report.unblockedCount,
                    ),
                  ),
                ],
              ),
            ),
            for (final event in report.restrictionEvents.take(5))
              ListTile(
                dense: true,
                leading: Icon(
                  event.type == RestrictionEventType.blocked
                      ? Icons.lock_outline
                      : Icons.lock_open_outlined,
                ),
                title: Text(event.appName),
                subtitle: Text(
                  event.type == RestrictionEventType.blocked
                      ? context.l10n.reportsBlocked
                      : context.l10n.reportsUnblocked,
                ),
                trailing: Text(
                  DateFormat.MMMd(
                    Localizations.localeOf(context).toString(),
                  ).add_Hm().format(event.occurredAt),
                  style: Theme.of(context).textTheme.bodySmall,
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
        ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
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
