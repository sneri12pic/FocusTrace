import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../domain/models/usage_item.dart';
import '../app_theme.dart';
import '../localization/app_localizations_x.dart';
import '../view_models/screen_time_patterns.dart';
import 'app_category_widgets.dart';

/// "Screen time patterns" at the top of Restrictions: a soft period selector,
/// a timeline panel (one day, a week of rows, or a month grid), category
/// totals and two insight cards. Every colour comes from [AppPalette] or
/// [UsageCategoryColor.colorIn], so all four themes share one implementation.
class ScreenTimePatternsCard extends ConsumerStatefulWidget {
  const ScreenTimePatternsCard({super.key});

  @override
  ConsumerState<ScreenTimePatternsCard> createState() =>
      _ScreenTimePatternsCardState();
}

class _ScreenTimePatternsCardState
    extends ConsumerState<ScreenTimePatternsCard> {
  UsageCategory? _focus;
  UsageCategory? _previousFocus;
  DateTime? _selectedDay;
  PatternSegment? _openSegment;

  void _reset() => setState(() {
    _focus = null;
    _previousFocus = null;
    _selectedDay = null;
  });

  void _toggleFocus(UsageCategory category) => setState(() {
    _previousFocus = _focus;
    _focus = _focus == category ? null : category;
  });

  Future<void> _openDetails(PatternSegment segment) async {
    setState(() => _openSegment = segment);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppPalette.of(context).sheet,
      builder: (_) => _SegmentSheet(segment: segment),
    );
    if (mounted) setState(() => _openSegment = null);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final period = ref.watch(patternPeriodProvider);
    final anchor = ref.watch(patternAnchorProvider);
    final patterns = ref.watch(screenTimePatternsProvider((period, anchor)));
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final (from, to) = patternRange(period, anchor);

    void move(int step) {
      ref.read(patternAnchorProvider.notifier).state = shiftAnchor(
        period,
        anchor,
        step,
      );
      _reset();
    }

    final heading = switch (period) {
      PatternPeriod.day =>
        DateUtils.isSameDay(from, today)
            ? l.stpTimelineToday
            : l.stpTimelineDay,
      PatternPeriod.week => l.stpTimelineWeek,
      PatternPeriod.month => l.stpTimelineMonth,
    };

    return Column(
      key: const ValueKey('screen-time-patterns'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.stpTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          l.stpSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        _SoftSegmented(
          selected: period.index,
          labels: [l.dashboardDayToday, l.rxWeek, l.stpThisMonth],
          onSelected: (index) {
            ref.read(patternPeriodProvider.notifier).state =
                PatternPeriod.values[index];
            // Each tab opens on the period holding today.
            ref.read(patternAnchorProvider.notifier).state = today;
            _reset();
          },
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: theme.brightness == Brightness.light
                ? BorderSide(color: theme.colorScheme.outlineVariant)
                : BorderSide.none,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        heading,
                        maxLines: 2,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _DatePill(
                      label: _rangeLabel(context, period, from, to),
                      onPrevious: () => move(-1),
                      onNext: to.isAfter(today) ? null : () => move(1),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                patterns.when(
                  // Steady height while a period loads.
                  loading: () => const SizedBox(
                    height: 140,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (_, _) => Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.commonUnexpectedError),
                      TextButton.icon(
                        onPressed: () => refreshScreenTimePatterns(ref),
                        icon: const Icon(Icons.refresh),
                        label: Text(l.commonRetry),
                      ),
                    ],
                  ),
                  data: (data) => data.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 28),
                          child: Text(
                            l.stpEmpty,
                            key: const ValueKey('stp-empty'),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        )
                      : _animatedPanel(period, data, today),
                ),
              ],
            ),
          ),
        ),
        if (patterns.asData?.value case final data? when !data.isEmpty) ...[
          const SizedBox(height: 12),
          _Insights(data: data),
        ],
      ],
    );
  }

  /// Crossfades segment emphasis when a category is (de)selected.
  Widget _animatedPanel(
    PatternPeriod period,
    ScreenTimePatterns data,
    DateTime today,
  ) => TweenAnimationBuilder<double>(
    key: ValueKey(_focus),
    tween: Tween(begin: 0, end: 1),
    duration: const Duration(milliseconds: 220),
    curve: Curves.easeOut,
    builder: (context, t, _) {
      double emphasis(UsageCategory c) {
        double of(UsageCategory? f) => f == null || f == c ? 1 : 0.16;
        return lerpDouble(of(_previousFocus), of(_focus), t)!;
      }

      final days = data.days;
      final selected =
          _selectedDay ??
          (period == PatternPeriod.day
              ? days.single.start
              : days
                    .where((d) => DateUtils.isSameDay(d.start, today))
                    .firstOrNull
                    ?.start);
      final selectedDay = days.where((d) => d.start == selected).firstOrNull;
      void select(PatternDay day) => setState(() => _selectedDay = day.start);

      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (period == PatternPeriod.week)
            _WeekRows(
              days: days,
              until: data.until,
              today: today,
              selected: selected,
              emphasis: emphasis,
              onSelect: select,
            ),
          if (period == PatternPeriod.month)
            _MonthGrid(
              days: days,
              until: data.until,
              today: today,
              selected: selected,
              emphasis: emphasis,
              onSelect: select,
            ),
          if (period != PatternPeriod.day) const SizedBox(height: 12),
          if (selectedDay != null)
            _DayTimeline(
              key: ValueKey(selectedDay.start),
              day: selectedDay,
              until: data.until,
              showDate: period != PatternPeriod.day,
              emphasis: emphasis,
              openSegment: _openSegment,
              onTap: _openDetails,
            )
          else
            Text(
              context.l10n.stpSelectDay,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: 10),
          Divider(
            height: 1,
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
          const SizedBox(height: 4),
          for (final (category, seconds) in data.categorySeconds)
            _CategoryRow(
              category: category,
              seconds: seconds,
              selected: _focus == category,
              dimmed: _focus != null && _focus != category,
              onTap: () => _toggleFocus(category),
            ),
        ],
      );
    },
  );
}

typedef _Emphasis = double Function(UsageCategory category);

String _rangeLabel(
  BuildContext context,
  PatternPeriod period,
  DateTime from,
  DateTime to,
) {
  final locale = Localizations.localeOf(context).toString();
  final short = DateFormat.MMMd(locale);
  return switch (period) {
    PatternPeriod.day => short.format(from),
    PatternPeriod.week =>
      '${short.format(from)} – '
          '${short.format(DateTime(to.year, to.month, to.day - 1))}',
    PatternPeriod.month => DateFormat.yMMM(locale).format(from),
  };
}

String _clock(BuildContext context, DateTime time) {
  final locale = Localizations.localeOf(context).toString();
  return (MediaQuery.alwaysUse24HourFormatOf(context)
          ? DateFormat.Hm(locale)
          : DateFormat.jm(locale))
      .format(time);
}

String _hour(BuildContext context, DateTime time) {
  final locale = Localizations.localeOf(context).toString();
  return (MediaQuery.alwaysUse24HourFormatOf(context)
          ? DateFormat.H(locale)
          : DateFormat.j(locale))
      .format(time);
}

/// Tinted track with a filled pill that slides to the selected option.
class _SoftSegmented extends StatelessWidget {
  const _SoftSegmented({
    required this.selected,
    required this.labels,
    required this.onSelected,
  });

  final int selected;
  final List<String> labels;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final count = labels.length;
    return Container(
      key: const ValueKey('stp-period'),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.segmentTrack,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              alignment: Alignment(-1 + 2 * selected / (count - 1), 0),
              child: FractionallySizedBox(
                widthFactor: 1 / count,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: palette.segmentThumb,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: palette.segmentThumb.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < count; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == selected,
                    child: InkWell(
                      key: ValueKey('stp-period-$i'),
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => onSelected(i),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 44),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 6,
                            ),
                            child: AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: theme.textTheme.labelLarge!.copyWith(
                                fontWeight: FontWeight.w700,
                                color: i == selected
                                    ? palette.onSegmentThumb
                                    : theme.colorScheme.onSurface,
                              ),
                              textAlign: TextAlign.center,
                              child: Text(labels[i], maxLines: 2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DatePill extends StatelessWidget {
  const _DatePill({
    required this.label,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final VoidCallback onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    Widget arrow(Key key, IconData icon, String tip, VoidCallback? onTap) =>
        IconButton(
          key: key,
          tooltip: tip,
          onPressed: onTap,
          iconSize: 20,
          visualDensity: VisualDensity.compact,
          constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          icon: Icon(icon),
        );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppPalette.of(context).segmentTrack,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          arrow(
            const ValueKey('stp-previous'),
            Icons.chevron_left,
            l.stpPreviousPeriod,
            onPrevious,
          ),
          Text(
            label,
            key: const ValueKey('stp-range'),
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          arrow(
            const ValueKey('stp-next'),
            Icons.chevron_right,
            l.stpNextPeriod,
            onNext,
          ),
        ],
      ),
    );
  }
}

/// Paints one day's usage between [start] and [end]: a quiet track for
/// time with no use, hatching for time not reached yet, rounded category
/// blocks at their exact positions, and optional hour guides.
class _BarPainter extends CustomPainter {
  _BarPainter({
    required this.start,
    required this.end,
    required this.until,
    required this.segments,
    required this.colors,
    required this.emphasis,
    required this.palette,
    required this.guideColor,
    this.guides = const [],
    this.missing = false,
    this.totalsOnly = false,
    this.hatchFuture = true,
    this.selected,
  });

  final DateTime start;
  final DateTime end;
  final DateTime until;
  final List<PatternSegment> segments;
  final Map<UsageCategory, Color> colors;
  final _Emphasis emphasis;
  final AppPalette palette;
  final Color guideColor;
  final List<double> guides;
  final bool missing;

  /// Totals were stored but no timeline: dotted, so it never reads as a
  /// day without use.
  final bool totalsOnly;

  /// Small month strips keep upcoming time as a plain faint fill.
  final bool hatchFuture;
  final PatternSegment? selected;

  double _x(DateTime t, double width) =>
      (t.difference(start).inMilliseconds /
              end.difference(start).inMilliseconds)
          .clamp(0.0, 1.0) *
      width;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final bar = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(math.min(h / 2, 10)),
    );
    if (missing) {
      // No records at all: a dashed line, not an empty (inactive) track.
      final paint = Paint()
        ..color = guideColor
        ..strokeWidth = math.min(2, h / 3)
        ..strokeCap = StrokeCap.round;
      for (var x = 2.0; x < size.width - 2; x += 7) {
        canvas.drawLine(Offset(x, h / 2), Offset(x + 3, h / 2), paint);
      }
      return;
    }
    canvas.drawRRect(bar, Paint()..color = palette.timelineTrack);
    canvas.save();
    canvas.clipRRect(bar);
    if (until.isBefore(end)) {
      final fx = _x(until, size.width);
      final future = Rect.fromLTRB(fx, 0, size.width, h);
      canvas.drawRect(future, Paint()..color = palette.timelineFuture);
    }
    if (until.isBefore(end) && hatchFuture) {
      final fx = _x(until, size.width);
      final future = Rect.fromLTRB(fx, 0, size.width, h);
      final hatch = Paint()
        ..color = guideColor.withValues(alpha: 0.35)
        ..strokeWidth = 1;
      canvas.save();
      canvas.clipRect(future);
      for (var x = fx - h; x < size.width; x += 6) {
        canvas.drawLine(Offset(x, h), Offset(x + h, 0), hatch);
      }
      canvas.restore();
    }
    if (totalsOnly) {
      final dot = Paint()..color = guideColor;
      final r = math.min(1.5, h / 5);
      for (var x = h / 2 + 2; x < size.width - 2; x += 6) {
        canvas.drawCircle(Offset(x, h / 2), r, dot);
      }
    }
    final guide = Paint()
      ..color = guideColor.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    for (final g in guides) {
      final x = (g * size.width).roundToDouble() + 0.5;
      canvas.drawLine(Offset(x, 0), Offset(x, h), guide);
    }
    final paint = Paint();
    Rect? selectedRect;
    for (final s in segments) {
      var x0 = _x(s.start, size.width);
      var x1 = _x(s.end, size.width);
      if (x1 <= 0 || x0 >= size.width) continue;
      // Hairline gap between neighbours; never wider than the block itself.
      if (x1 - x0 > 4) {
        x0 += 0.75;
        x1 -= 0.75;
      }
      // Visibility floor only: positions stay exact, a sliver is 2px wide.
      if (x1 - x0 < 2) x1 = x0 + 2;
      final rect = Rect.fromLTRB(x0, 0, x1, h);
      paint.color = colors[s.category]!.withValues(alpha: emphasis(s.category));
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          rect,
          Radius.circular(math.min(math.min(h * 0.3, 6), (x1 - x0) / 2)),
        ),
        paint,
      );
      if (identical(s, selected)) selectedRect = rect;
    }
    canvas.restore();
    if (selectedRect != null) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          selectedRect.inflate(2),
          const Radius.circular(6),
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = palette.ink,
      );
    }
  }

  @override
  bool shouldRepaint(_BarPainter old) => true;
}

Map<UsageCategory, Color> _colors(BuildContext context) => {
  for (final c in UsageCategory.values) c: c.colorIn(context),
};

/// The detailed timeline of one day, with exact time markers, optional zoom
/// to the active hours, and tappable blocks (generous hit area for slivers).
class _DayTimeline extends StatefulWidget {
  const _DayTimeline({
    super.key,
    required this.day,
    required this.until,
    required this.showDate,
    required this.emphasis,
    required this.openSegment,
    required this.onTap,
  });

  final PatternDay day;
  final DateTime until;
  final bool showDate;
  final _Emphasis emphasis;
  final PatternSegment? openSegment;
  final ValueChanged<PatternSegment> onTap;

  @override
  State<_DayTimeline> createState() => _DayTimelineState();
}

class _DayTimelineState extends State<_DayTimeline> {
  var _zoomed = false;

  /// Whole clock hours around the day's use, at least three hours wide.
  (DateTime, DateTime)? _activeRange() {
    final segments = widget.day.segments;
    if (segments.isEmpty) return null;
    final first = segments.first.start;
    final last = segments.last.end;
    var start = DateTime(first.year, first.month, first.day, first.hour);
    var end = DateTime(last.year, last.month, last.day, last.hour + 1);
    if (end.isAfter(widget.day.end)) end = widget.day.end;
    while (end.difference(start) < const Duration(hours: 3)) {
      if (start.isAfter(widget.day.start)) {
        start = start.subtract(const Duration(hours: 1));
      } else if (end.isBefore(widget.day.end)) {
        end = end.add(const Duration(hours: 1));
      } else {
        break;
      }
    }
    // Not worth zooming when use already spans most of the day.
    if (end.difference(start) > const Duration(hours: 18)) return null;
    return (start, end);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final day = widget.day;
    final active = _activeRange();
    final (start, end) = _zoomed && active != null
        ? active
        : (day.start, day.end);
    final hours = end.difference(start).inMinutes / 60;
    final step = hours <= 4
        ? 1
        : hours <= 8
        ? 2
        : hours <= 12
        ? 3
        : 6;
    final ticks = <DateTime>[
      for (
        var t = start;
        !t.isAfter(end);
        t = DateTime(t.year, t.month, t.day, t.hour + step)
      )
        t,
    ];
    double fraction(DateTime t) =>
        t.difference(start).inMilliseconds /
        end.difference(start).inMilliseconds;
    final future = !day.start.isBefore(widget.until);
    final missing = !future && !day.hasRecords;
    final locale = Localizations.localeOf(context).toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.showDate)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              DateFormat.MMMEd(locale).format(day.start),
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        Semantics(
          label: _daySemantics(context, day),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return GestureDetector(
                key: const ValueKey('stp-day-bar'),
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) {
                  final hit = _hit(
                    day.segments,
                    details.localPosition.dx / width,
                    start,
                    end,
                    12 / width,
                  );
                  if (hit != null) widget.onTap(hit);
                },
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 44,
                      width: double.infinity,
                      child: CustomPaint(
                        key: const ValueKey('stp-bar'),
                        painter: _BarPainter(
                          start: start,
                          end: end,
                          until: widget.until,
                          segments: day.segments,
                          colors: _colors(context),
                          emphasis: widget.emphasis,
                          palette: palette,
                          guideColor: theme.colorScheme.outline.withValues(
                            alpha: 0.5,
                          ),
                          guides: [
                            for (final t in ticks.skip(1))
                              if (t.isBefore(end)) fraction(t),
                          ],
                          missing: missing,
                          selected: widget.openSegment,
                        ),
                      ),
                    ),
                    if (missing || future || day.segments.isEmpty)
                      Text(
                        future
                            ? l.stpUpcoming
                            : missing
                            ? l.stpNoRecords
                            : day.hasTotals
                            ? l.stpTotalsOnlyShort
                            : l.stpEmpty,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: muted,
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        _Axis(ticks: [for (final t in ticks) (fraction(t), _hour(context, t))]),
        Row(
          children: [
            Expanded(
              child: Text(
                day.segments.isEmpty && day.hasTotals
                    ? l.stpTotalsOnly
                    : l.stpTapHint,
                key: day.segments.isEmpty && day.hasTotals
                    ? const ValueKey('stp-totals-only')
                    : null,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ),
            if (active != null)
              TextButton.icon(
                key: const ValueKey('stp-zoom'),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  textStyle: theme.textTheme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: () => setState(() => _zoomed = !_zoomed),
                icon: Icon(
                  _zoomed ? Icons.zoom_out_map : Icons.zoom_in,
                  size: 18,
                ),
                label: Text(_zoomed ? l.stpZoomFullDay : l.stpZoomActive),
              )
            else
              const SizedBox(height: 40),
          ],
        ),
      ],
    );
  }

  /// Screen readers get the day's blocks in order, not just colour.
  String _daySemantics(BuildContext context, PatternDay day) {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final parts = [
      for (final s in day.segments)
        '${l.usageCategoryLabel(s.category)} ${_clock(context, s.start)}, '
            '${l.compactDuration(Duration(seconds: s.seconds))}',
    ];
    return '${DateFormat.MMMEd(locale).format(day.start)}: '
        '${parts.isEmpty ? l.stpEmpty : parts.join('; ')}';
  }
}

/// The block under a tap, or the nearest one within [slack] (a fraction of
/// the width), so a one-minute session can still be opened.
PatternSegment? _hit(
  List<PatternSegment> segments,
  double at,
  DateTime start,
  DateTime end,
  double slack,
) {
  final span = end.difference(start).inMilliseconds;
  PatternSegment? best;
  var bestDistance = slack;
  for (final s in segments) {
    final x0 = s.start.difference(start).inMilliseconds / span;
    final x1 = s.end.difference(start).inMilliseconds / span;
    final distance = at < x0 ? x0 - at : (at > x1 ? at - x1 : 0.0);
    if (distance <= bestDistance) {
      best = s;
      bestDistance = distance;
    }
  }
  return best;
}

/// Hour labels centred on their tick; the first and last hug the edges so
/// nothing is clipped.
class _Axis extends StatelessWidget {
  const _Axis({required this.ticks});

  final List<(double, String)> ticks;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    const labelWidth = 56.0;
    return SizedBox(
      height: MediaQuery.textScalerOf(context).scale(16),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final (f, label) in ticks)
                Positioned(
                  left: (f * w - labelWidth / 2).clamp(0.0, w - labelWidth),
                  width: labelWidth,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: style,
                    textAlign: f * w < labelWidth / 2
                        ? TextAlign.left
                        : f * w > w - labelWidth / 2
                        ? TextAlign.right
                        : TextAlign.center,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Seven compact 24-hour rows on one shared scale; today is marked, and the
/// selected day opens below in full.
class _WeekRows extends StatelessWidget {
  const _WeekRows({
    required this.days,
    required this.until,
    required this.today,
    required this.selected,
    required this.emphasis,
    required this.onSelect,
  });

  final List<PatternDay> days;
  final DateTime until;
  final DateTime today;
  final DateTime? selected;
  final _Emphasis emphasis;
  final ValueChanged<PatternDay> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final locale = Localizations.localeOf(context).toString();
    final colors = _colors(context);
    final labelWidth = MediaQuery.textScalerOf(context).scale(40);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final day in days)
          Builder(
            builder: (context) {
              final isToday = DateUtils.isSameDay(day.start, today);
              final isSelected = day.start == selected;
              final future = !day.start.isBefore(until);
              return Semantics(
                button: true,
                selected: isSelected,
                label: DateFormat.MMMMEEEEd(locale).format(day.start),
                child: InkWell(
                  key: ValueKey('stp-week-${day.start.weekday}'),
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onSelect(day),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? palette.segmentTrack
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: labelWidth,
                          child: Text(
                            DateFormat.E(locale).format(day.start),
                            maxLines: 1,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: isToday || isSelected
                                  ? FontWeight.w800
                                  : FontWeight.w500,
                              color: isToday
                                  ? theme.colorScheme.primary
                                  : future
                                  ? theme.colorScheme.onSurfaceVariant
                                        .withValues(alpha: 0.6)
                                  : theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        Expanded(
                          child: SizedBox(
                            height: 14,
                            child: CustomPaint(
                              painter: _BarPainter(
                                start: day.start,
                                end: day.end,
                                until: until,
                                segments: day.segments,
                                colors: colors,
                                emphasis: emphasis,
                                palette: palette,
                                guideColor: theme.colorScheme.outline
                                    .withValues(alpha: 0.5),
                                missing: !future && !day.hasRecords,
                                totalsOnly:
                                    day.hasTotals && day.segments.isEmpty,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        const SizedBox(height: 4),
        Padding(
          padding: EdgeInsetsDirectional.only(start: labelWidth + 6, end: 6),
          child: _Axis(
            ticks: [
              for (final h in const [0, 6, 12, 18, 24])
                (h / 24, _hour(context, DateTime(2000, 1, 1, h % 24))),
            ],
          ),
        ),
      ],
    );
  }
}

/// A calendar of mini timelines, one week per row: compact enough to keep
/// the restrictions below in reach. Tap a day to open it in full.
class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.days,
    required this.until,
    required this.today,
    required this.selected,
    required this.emphasis,
    required this.onSelect,
  });

  final List<PatternDay> days;
  final DateTime until;
  final DateTime today;
  final DateTime? selected;
  final _Emphasis emphasis;
  final ValueChanged<PatternDay> onSelect;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final locale = Localizations.localeOf(context).toString();
    final colors = _colors(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final guide = theme.colorScheme.outline.withValues(alpha: 0.5);
    final lead = days.first.start.weekday - 1;
    final cells = <PatternDay?>[
      ...List.filled(lead, null),
      ...days,
      ...List.filled((7 - (lead + days.length) % 7) % 7, null),
    ];
    final narrow = DateFormat('EEEEE', locale);
    // 0: no records, 1: totals only, 2: upcoming.
    Widget legend(int kind, String label) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 18,
          height: 6,
          child: CustomPaint(
            painter: _BarPainter(
              start: DateTime(2000),
              end: DateTime(2000, 1, 2),
              until: kind == 2 ? DateTime(2000) : DateTime(2000, 1, 2),
              segments: const [],
              colors: colors,
              emphasis: (_) => 1,
              palette: palette,
              guideColor: guide,
              missing: kind == 0,
              totalsOnly: kind == 1,
              hatchFuture: false,
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: muted)),
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Text(
                  narrow.format(DateTime(2024, 1, 1 + i)), // a Monday
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelSmall?.copyWith(color: muted),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var row = 0; row < cells.length; row += 7)
          Row(
            children: [
              for (final day in cells.sublist(row, row + 7))
                Expanded(
                  child: day == null
                      ? const SizedBox.shrink()
                      : _MonthCell(
                          day: day,
                          isToday: DateUtils.isSameDay(day.start, today),
                          isSelected: day.start == selected,
                          future: !day.start.isBefore(until),
                          painter: _BarPainter(
                            start: day.start,
                            end: day.end,
                            until: until,
                            segments: day.segments,
                            colors: colors,
                            emphasis: emphasis,
                            palette: palette,
                            guideColor: guide,
                            missing:
                                day.start.isBefore(until) && !day.hasRecords,
                            totalsOnly: day.hasTotals && day.segments.isEmpty,
                            hatchFuture: false,
                          ),
                          onTap: () => onSelect(day),
                        ),
                ),
            ],
          ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 16,
          runSpacing: 4,
          children: [
            legend(0, l.stpNoRecords),
            legend(1, l.stpTotalsOnlyShort),
            legend(2, l.stpUpcoming),
          ],
        ),
      ],
    );
  }
}

class _MonthCell extends StatelessWidget {
  const _MonthCell({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.future,
    required this.painter,
    required this.onTap,
  });

  final PatternDay day;
  final bool isToday;
  final bool isSelected;
  final bool future;
  final _BarPainter painter;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    return Semantics(
      button: true,
      selected: isSelected,
      label: DateFormat.MMMMEEEEd(locale).format(day.start),
      excludeSemantics: true,
      child: InkWell(
        key: ValueKey('stp-month-${day.start.day}'),
        borderRadius: BorderRadius.circular(10),
        onTap: future ? null : onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(1.5),
          padding: const EdgeInsets.fromLTRB(4, 5, 4, 7),
          decoration: BoxDecoration(
            color: isSelected
                ? AppPalette.of(context).segmentTrack
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: isToday
                ? Border.all(color: theme.colorScheme.primary, width: 1.5)
                : null,
          ),
          child: Column(
            children: [
              Text(
                '${day.start.day}',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: isToday || isSelected
                      ? FontWeight.w800
                      : FontWeight.w500,
                  color: future
                      ? theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.45,
                        )
                      : theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              SizedBox(
                height: 6,
                width: double.infinity,
                child: CustomPaint(painter: painter),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.seconds,
    required this.selected,
    required this.dimmed,
    required this.onTap,
  });

  final UsageCategory category;
  final int seconds;
  final bool selected;
  final bool dimmed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final color = category.colorIn(context);
    final text = dimmed
        ? theme.colorScheme.onSurfaceVariant
        : theme.colorScheme.onSurface;
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        key: ValueKey('stp-category-${category.name}'),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: 0.14)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              AnimatedOpacity(
                duration: const Duration(milliseconds: 200),
                opacity: dimmed ? 0.4 : 1,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  l.usageCategoryLabel(category),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: text,
                  ),
                ),
              ),
              Text(
                l.compactDuration(Duration(seconds: seconds)),
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: text,
                ),
              ),
              if (selected) ...[
                const SizedBox(width: 6),
                Icon(Icons.close_rounded, size: 16, color: text),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Two tinted cards: the longest single-app session and the hour holding
/// the most entertainment use. Neutral wording, and an honest "not enough
/// data" rather than a guess.
class _Insights extends StatelessWidget {
  const _Insights({required this.data});

  final ScreenTimePatterns data;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final longest = data.longestSession;
    final peak = data.peakEntertainment;
    final cards = [
      _InsightCard(
        key: const ValueKey('stp-insight-longest'),
        tint: palette.insightTints[0],
        icon: Icons.schedule_rounded,
        iconColor: theme.colorScheme.primary,
        label: l.stpLongestSession,
        value: longest == null
            ? null
            : l.compactDuration(Duration(seconds: longest.seconds)),
        caption: longest == null
            ? null
            : '${longest.appName} · ${l.usageCategoryLabel(longest.category)}',
      ),
      _InsightCard(
        key: const ValueKey('stp-insight-peak'),
        tint: palette.insightTints[1],
        icon: UsageCategory.entertainment.icon,
        iconColor: UsageCategory.entertainment.colorIn(context),
        label: l.stpPeakEntertainment,
        value: peak == null
            ? null
            : '${_hour(context, DateTime(2000, 1, 1, peak.hour))}'
                  '–${_hour(context, DateTime(2000, 1, 1, peak.hour + 1))}',
        caption: peak == null
            ? null
            : l.stpPeakTotal(
                l.compactDuration(Duration(seconds: peak.seconds)),
              ),
      ),
    ];
    if (MediaQuery.textScalerOf(context).scale(1) > 1.3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          IntrinsicHeight(child: cards[0]),
          const SizedBox(height: 10),
          IntrinsicHeight(child: cards[1]),
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: cards[0]),
          const SizedBox(width: 10),
          Expanded(child: cards[1]),
        ],
      ),
    );
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({
    super.key,
    required this.tint,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.caption,
  });

  final Color tint;
  final IconData icon;
  final Color iconColor;
  final String label;
  final String? value;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Semantics(
      container: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
        decoration: BoxDecoration(
          color: tint,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 22, color: iconColor),
            const SizedBox(height: 8),
            Text(
              label,
              maxLines: 2,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            // Values line up across both cards whatever the label length.
            const Spacer(),
            const SizedBox(height: 6),
            if (value == null)
              Text(
                context.l10n.stpNotEnoughData,
                style: theme.textTheme.bodyMedium?.copyWith(color: muted),
              )
            else ...[
              Text(
                value!,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
              if (caption != null) ...[
                const SizedBox(height: 2),
                Text(
                  caption!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet for one block: when, how long it was actually used versus
/// how long it spanned, and each contributing app.
class _SegmentSheet extends StatelessWidget {
  const _SegmentSheet({required this.segment});

  final PatternSegment segment;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final color = segment.category.colorIn(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final apps = segment.apps.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final active = Duration(seconds: segment.seconds);
    final elapsed = segment.end.difference(segment.start);
    final top = apps.first.value;
    return SafeArea(
      child: SingleChildScrollView(
        key: const ValueKey('stp-details'),
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                CategoryPill(segment.category),
                const Spacer(),
                Text(
                  l.compactDuration(active),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${DateFormat.MMMEd(locale).format(segment.start)} · '
              '${_clock(context, segment.start)} – '
              '${_clock(context, segment.end)}',
              style: theme.textTheme.titleSmall,
            ),
            // Merged blocks can hold short pauses: say so instead of
            // presenting the span as use.
            if (elapsed - active >= const Duration(minutes: 1))
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  l.stpActiveOf(
                    l.compactDuration(active),
                    l.compactDuration(elapsed),
                  ),
                  style: theme.textTheme.bodySmall?.copyWith(color: muted),
                ),
              ),
            const SizedBox(height: 16),
            Text(
              l.stpApps,
              style: theme.textTheme.labelLarge?.copyWith(color: muted),
            ),
            const SizedBox(height: 6),
            for (final app in apps)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            app.key,
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                        Text(
                          l.compactDuration(Duration(seconds: app.value)),
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: top == 0 ? 0 : app.value / top,
                        minHeight: 5,
                        color: color,
                        backgroundColor: AppPalette.of(context).timelineTrack,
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
