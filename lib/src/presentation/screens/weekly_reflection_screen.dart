import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/repositories/daily_check_in_repository.dart';
import '../../data/repositories/weekly_reflection_repository.dart';
import '../../domain/models/usage_report.dart';
import '../../domain/models/weekly_reflection.dart';
import '../haptics.dart';
import '../localization/app_localizations_x.dart';
import '../widgets/usage_card_theme.dart';

class WeeklyReflectionScreen extends StatefulWidget {
  WeeklyReflectionScreen({
    super.key,
    required this.report,
    required this.repository,
    this.checkIns,
  }) : assert(report.period == UsageReportPeriod.weekly);

  final UsageReport report;
  final WeeklyReflectionRepository repository;

  /// The week's daily check-ins, shown above the question.
  final DailyCheckInRepository? checkIns;

  @override
  State<WeeklyReflectionScreen> createState() => _WeeklyReflectionScreenState();
}

class _WeeklyReflectionScreenState extends State<WeeklyReflectionScreen> {
  ReflectionMood? _mood;
  ReflectionMood? _saved;
  bool _loading = true;
  bool _saving = false;
  bool _loadFailed = false;
  List<DailyCheckIn?> _week = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadFailed = false;
    });
    try {
      final saved = await widget.repository.load(widget.report.fromInclusive);
      final week =
          await widget.checkIns?.loadWeek(widget.report.fromInclusive) ??
          const <DailyCheckIn?>[];
      if (!mounted) return;
      setState(() {
        _saved = saved;
        _week = week;
        // An unsaved week starts from the feeling checked in most often.
        _mood = saved ?? _mostCommon(week);
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadFailed = true;
        _loading = false;
      });
    }
  }

  static ReflectionMood? _mostCommon(List<DailyCheckIn?> week) {
    final counts = <ReflectionMood, int>{};
    for (final checkIn in week) {
      if (checkIn != null) {
        counts[checkIn.mood] = (counts[checkIn.mood] ?? 0) + 1;
      }
    }
    if (counts.isEmpty) return null;
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }

  Future<void> _save() async {
    final mood = _mood;
    if (mood == null || _saving || _loading || _loadFailed) return;
    setState(() => _saving = true);
    try {
      await widget.repository.save(widget.report.fromInclusive, mood);
      if (!mounted) return;
      setState(() => _saved = mood);
      Haptics.confirm();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.reflectionSaved)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.commonUnexpectedError)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final l10n = context.l10n;
    final report = widget.report;
    final dateFormat = DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    );
    final end = DateTime(
      report.toExclusive.year,
      report.toExclusive.month,
      report.toExclusive.day - 1,
    );
    final enabled = !_loading && !_saving && !_loadFailed;
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Expanded(
              child: Text(l10n.appTitle, overflow: TextOverflow.ellipsis),
            ),
          ],
        ),
      ),
      body: UsageCardTheme(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.reflectionTitle,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.reflectionSubtitle,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${dateFormat.format(report.fromInclusive)} – ${dateFormat.format(end)}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              _ReflectionScene(mood: _mood ?? ReflectionMood.balanced),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.reflectionRecordedUsage,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (report.activeDays == 0)
                        Text(l10n.reportsEmpty)
                      else ...[
                        Text(
                          l10n.compactDuration(
                            Duration(seconds: report.totalDurationSeconds),
                          ),
                          key: const ValueKey('reflection-total'),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _MetricRow(
                          label: l10n.reportsDailyAverage,
                          value: l10n.compactDuration(
                            Duration(
                              seconds: report.averageDailyDurationSeconds,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        _MetricRow(
                          label: l10n.reportsActiveDays,
                          value: '${report.activeDays}',
                        ),
                      ],
                      const SizedBox(height: 16),
                      Divider(height: 1, color: colors.outlineVariant),
                      const SizedBox(height: 16),
                      if (_week.any((day) => day != null)) ...[
                        Text(
                          l10n.checkInWeekTitle,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _CheckInWeek(
                          weekStart: report.fromInclusive,
                          week: _week,
                        ),
                        const SizedBox(height: 16),
                        Divider(height: 1, color: colors.outlineVariant),
                        const SizedBox(height: 16),
                      ],
                      Text(
                        l10n.reflectionQuestion,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_loading)
                        const Center(child: CircularProgressIndicator())
                      else if (_loadFailed) ...[
                        Text(l10n.commonUnexpectedError),
                        TextButton(
                          onPressed: _load,
                          child: Text(l10n.commonRetry),
                        ),
                      ] else
                        ReflectionMoodPicker(
                          mood: _mood,
                          enabled: enabled,
                          onChanged: (mood) => setState(() => _mood = mood),
                        ),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        key: const ValueKey('reflection-save'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                          shape: const StadiumBorder(),
                        ),
                        onPressed: enabled && _mood != null && _mood != _saved
                            ? _save
                            : null,
                        icon: _saving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.check_rounded),
                        label: Text(
                          _saved != null && _saved == _mood
                              ? l10n.reflectionSaved
                              : l10n.reflectionSave,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

class _ReflectionScene extends StatelessWidget {
  const _ReflectionScene({required this.mood});

  final ReflectionMood mood;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 300);
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: AspectRatio(
        aspectRatio: 1.7,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedSwitcher(
              duration: duration,
              child: Image.asset(
                'assets/reflection/${mood.name}.webp',
                key: ValueKey(mood),
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
                excludeFromSemantics: true,
              ),
            ),
            // The same artwork blends into every active palette without
            // replacing the character or implying a mood from usage.
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      colors.surface,
                      colors.surface.withValues(alpha: 0.0),
                      colors.primary.withValues(alpha: 0.06),
                    ],
                    stops: const [0, 0.24, 1],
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

/// Calm, Balanced and Overwhelmed side by side; stacked when text is large.
/// Shared by the weekly reflection and the daily check-in.
class ReflectionMoodPicker extends StatelessWidget {
  const ReflectionMoodPicker({
    super.key,
    required this.mood,
    required this.enabled,
    required this.onChanged,
  });

  final ReflectionMood? mood;
  final bool enabled;
  final ValueChanged<ReflectionMood> onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final tiles = [
          for (final value in ReflectionMood.values)
            _MoodTile(
              mood: value,
              selected: mood == value,
              enabled: enabled,
              onTap: () {
                if (mood == value) return;
                Haptics.tick();
                onChanged(value);
              },
            ),
        ];
        if (constraints.maxWidth / scale < 280) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) const SizedBox(height: 8),
                tiles[i],
              ],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: tiles[i]),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _MoodTile extends StatelessWidget {
  const _MoodTile({
    required this.mood,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final ReflectionMood mood;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final icon = reflectionMoodIcon(mood);
    final label = reflectionMoodLabel(context, mood);
    return Semantics(
      selected: selected,
      button: true,
      child: OutlinedButton(
        key: ValueKey('reflection-mood-${mood.name}'),
        onPressed: enabled ? onTap : null,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(88),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          foregroundColor: selected ? colors.primary : colors.onSurface,
          backgroundColor: selected
              ? colors.primary.withValues(alpha: 0.12)
              : colors.surfaceContainer,
          side: BorderSide(
            color: selected ? colors.primary : colors.outlineVariant,
            width: selected ? 2 : 1,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 24),
                if (selected) ...[
                  const SizedBox(width: 4),
                  const Icon(Icons.check, size: 16),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

IconData reflectionMoodIcon(ReflectionMood mood) => switch (mood) {
  ReflectionMood.calm => Icons.eco_outlined,
  ReflectionMood.balanced => Icons.wb_sunny_outlined,
  ReflectionMood.overwhelmed => Icons.cloud_outlined,
};

String reflectionMoodLabel(BuildContext context, ReflectionMood mood) =>
    switch (mood) {
      ReflectionMood.calm => context.l10n.reflectionCalm,
      ReflectionMood.balanced => context.l10n.reflectionBalanced,
      ReflectionMood.overwhelmed => context.l10n.reflectionOverwhelmed,
    };

/// Monday to Sunday: the weekday over the day's check-in icon, or a muted
/// dash for days without one.
class _CheckInWeek extends StatelessWidget {
  const _CheckInWeek({required this.weekStart, required this.week});

  final DateTime weekStart;
  final List<DailyCheckIn?> week;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final narrow = DateFormat.E(locale);
    final full = DateFormat.EEEE(locale);
    return Row(
      children: [
        for (var i = 0; i < week.length; i++)
          Expanded(
            child: Builder(
              builder: (context) {
                final day = DateTime(
                  weekStart.year,
                  weekStart.month,
                  weekStart.day + i,
                );
                final checkIn = week[i];
                return Semantics(
                  label: checkIn == null
                      ? '${full.format(day)}, —'
                      : '${full.format(day)}, ${reflectionMoodLabel(context, checkIn.mood)}',
                  excludeSemantics: true,
                  child: Column(
                    children: [
                      Text(
                        narrow.format(day),
                        maxLines: 1,
                        overflow: TextOverflow.clip,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        height: 24,
                        child: checkIn == null
                            ? Center(
                                child: Text(
                                  '—',
                                  style: TextStyle(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              )
                            : Icon(
                                reflectionMoodIcon(checkIn.mood),
                                size: 22,
                                color: colors.primary,
                              ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
