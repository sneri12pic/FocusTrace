import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_theme.dart';
import '../../domain/models/app_usage_summary.dart';
import '../../domain/models/daily_app_usage.dart';
import '../../domain/models/platform_capabilities.dart';
import '../../domain/models/restriction_rule.dart';
import '../../domain/models/usage_item.dart';
import '../localization/app_localizations_x.dart';
import '../providers.dart';
import '../screens/restriction_editor_sheet.dart';
import '../screens/usage_details_screen.dart';
import '../view_models/app_usage_details_view_model.dart';
import 'app_icon_avatar.dart';
import 'app_category_widgets.dart';
import 'quick_block.dart';
import 'trend_color.dart';

class SummaryTile extends ConsumerWidget {
  const SummaryTile(
    this.summary, {
    required this.isToday,
    this.trend,
    super.key,
  });

  final AppUsageSummary summary;
  final bool isToday;
  final UsageTrend? trend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final category = resolveUsageCategory(
      summary,
      ref.watch(appCategoriesViewModelProvider).asData?.value ?? const {},
    );
    final percentage = (summary.percentageOfTotal * 100).clamp(0, 100);
    final restrictionState = ref.watch(restrictionsViewModelProvider);
    final isBlocked =
        isToday &&
        isAppBlocked(
          appKey: summary.appKey,
          rules: restrictionState.rules,
          now: DateTime.now(),
          usageSecondsToday: summary.totalDurationSeconds,
        );

    // Productivity apps are "good": more use reads as green, as on the
    // details screen.
    final isGood = category == UsageCategory.productivity;
    const tabular = [FontFeature.tabularFigures()];

    // Quick Block: today's list only, where the platform can block, and never
    // FocusTrace itself (the blocker never blocks it either).
    final canQuickBlock =
        isToday &&
        PlatformCapabilities.forPlatform(
          restrictionState.platform,
        ).appBlocking &&
        !summary.appKey.startsWith('com.stepandemianenko.focustrace');

    final card = Card(
      elevation: 0,
      margin: canQuickBlock
          ? EdgeInsets.zero
          : const EdgeInsets.only(bottom: 10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _openUsageDetails(context, ref),
        onLongPress: isToday ? () => _showActions(context, ref) : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AppIconAvatar(
                        appName: summary.appName,
                        iconBytes: summary.iconBytes,
                        size: 36,
                      ),
                      if (isBlocked) const _LockBadge(),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          summary.appName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        // Launches sit beside the category and wrap under it
                        // when the name column is too narrow.
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            CategoryPill(category, compact: true),
                            if (summary.launchCount > 0)
                              Text(
                                context.l10n.summaryLaunchCount(
                                  summary.launchCount,
                                ),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        context.l10n.compactDuration(summary.totalDuration),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 19,
                          fontWeight: FontWeight.w700,
                          fontFeatures: tabular,
                        ),
                      ),
                      Text(
                        context.l10n.summaryShareOfTotal(
                          percentage.toStringAsFixed(0),
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontFeatures: tabular,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: summary.percentageOfTotal.clamp(0, 1),
                minHeight: 5,
                borderRadius: BorderRadius.circular(8),
                color: theme.colorScheme.primary,
                backgroundColor: theme.colorScheme.onSurface.withValues(
                  alpha: 0.08,
                ),
              ),
              if (trend?.hasData ?? false) ...[
                const SizedBox(height: 12),
                UsageComparisonPanel(
                  trend: trend!,
                  isToday: isToday,
                  isGood: isGood,
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (!canQuickBlock) return card;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: QuickBlockSwipe(
        key: ValueKey('quick-block-${summary.appKey}'),
        appKey: summary.appKey,
        appName: summary.appName,
        child: card,
      ),
    );
  }

  Future<void> _openUsageDetails(BuildContext context, WidgetRef ref) =>
      openUsageDetails(context, ref, summary);

  Future<void> _showActions(BuildContext context, WidgetRef ref) async {
    final restrictionState = ref.read(restrictionsViewModelProvider);
    final isBlocked = isAppBlocked(
      appKey: summary.appKey,
      rules: restrictionState.rules,
      now: DateTime.now(),
      usageSecondsToday: summary.totalDurationSeconds,
    );
    final action = await showModalBottomSheet<_SummaryAction>(
      context: context,
      backgroundColor: AppPalette.of(context).sheet,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SheetHeader(title: summary.appName),
            if (isBlocked)
              ListTile(
                leading: const Icon(Icons.lock_open_outlined),
                title: Text(context.l10n.actionUnblockNow),
                subtitle: Text(context.l10n.actionUnblockNowDescription),
                onTap: () =>
                    Navigator.of(context).pop(_SummaryAction.unblockNow),
              ),
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: Text(context.l10n.actionRestrictApp),
              subtitle: Text(context.l10n.actionRestrictAppDescription),
              onTap: () => Navigator.of(context).pop(_SummaryAction.restrict),
            ),
            ListTile(
              leading: const Icon(Icons.visibility_off_outlined),
              title: Text(context.l10n.actionRemoveFromToday),
              subtitle: Text(context.l10n.actionRemoveFromTodayDescription),
              onTap: () =>
                  Navigator.of(context).pop(_SummaryAction.removeFromToday),
            ),
            ListTile(
              leading: const Icon(Icons.block_outlined),
              title: Text(context.l10n.actionExcludeFromTracking),
              subtitle: Text(context.l10n.actionExcludeFromTrackingDescription),
              onTap: () => Navigator.of(context).pop(_SummaryAction.exclude),
            ),
          ],
        ),
      ),
    );
    if (action == null || !context.mounted) {
      return;
    }

    final dashboardViewModel = ref.read(dashboardViewModelProvider.notifier);
    switch (action) {
      case _SummaryAction.unblockNow:
        await ref
            .read(restrictionsViewModelProvider.notifier)
            .unblockAppNow(
              appKey: summary.appKey,
              usageSecondsToday: summary.totalDurationSeconds,
            );
      case _SummaryAction.restrict:
        await createRestrictionForApp(
          context,
          ref,
          appKey: summary.appKey,
          appName: summary.appName,
        );
      case _SummaryAction.removeFromToday:
        await dashboardViewModel.hideAppForToday(summary);
      case _SummaryAction.exclude:
        final confirmed = await _confirmExclude(context);
        if (confirmed) {
          await dashboardViewModel.excludeApp(summary);
          // Keep the settings screen's excluded-apps list in sync.
          await ref.read(settingsViewModelProvider.notifier).load();
        }
    }
  }

  Future<bool> _confirmExclude(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text(context.l10n.excludeAppDialogTitle(summary.appName)),
              content: Text(context.l10n.excludeAppDialogBody),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(context.l10n.commonCancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(context.l10n.actionExclude),
                ),
              ],
            );
          },
        ) ??
        false;
  }
}

/// One neutral surface with the previous day, 7-day and 30-day comparisons
/// in equal columns. Only the arrows and values carry trend colour. When large
/// text leaves a column too narrow for its label, the comparisons stack into
/// rows instead of breaking words.
class UsageComparisonPanel extends StatelessWidget {
  const UsageComparisonPanel({
    required this.trend,
    required this.isToday,
    required this.isGood,
    super.key,
  });

  final UsageTrend trend;
  final bool isToday;

  /// More use is the desired direction, so increases read green.
  final bool isGood;

  /// Panel fill: a faint wash of the text colour over the card, so it stays
  /// neutral in every theme and reads as part of the card, not a nested one.
  static Color surfaceOf(ThemeData theme) => theme.colorScheme.onSurface
      .withValues(alpha: theme.brightness == Brightness.light ? 0.045 : 0.06);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final lineColor = theme.colorScheme.onSurfaceVariant.withValues(
      alpha: 0.28,
    );
    final entries = [
      (
        isToday
            ? l10n.usageComparePreviousDayToday
            : l10n.usageComparePreviousDay,
        trend.day,
      ),
      (l10n.usageCompareWeek, trend.week),
      (l10n.usageCompareMonth, trend.month),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: surfaceOf(theme),
        borderRadius: BorderRadius.circular(10),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // ponytail: 84dp of scaled text is "Last 30 days" plus margin in
          // English; a longer translation ellipsizes before it stacks.
          final stacked =
              constraints.maxWidth / 3 <
              MediaQuery.textScalerOf(context).scale(84);
          final cells = [
            for (final (period, change) in entries)
              _ComparisonCell(
                period: period,
                change: change,
                isGood: isGood,
                stacked: stacked,
              ),
          ];
          if (stacked) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  for (var i = 0; i < cells.length; i++) ...[
                    if (i > 0) Divider(height: 1, color: lineColor),
                    cells[i],
                  ],
                ],
              ),
            );
          }
          final divider = VerticalDivider(
            width: 1,
            thickness: 1,
            indent: 6,
            endIndent: 6,
            color: lineColor,
          );
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < cells.length; i++) ...[
                    if (i > 0) divider,
                    Expanded(child: cells[i]),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ComparisonCell extends StatelessWidget {
  const _ComparisonCell({
    required this.period,
    required this.change,
    required this.isGood,
    required this.stacked,
  });

  final String period;
  final UsageTrendChange change;
  final bool isGood;
  final bool stacked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final muted = theme.colorScheme.onSurfaceVariant;
    final magnitude = change.displayMagnitude;
    final percent = change.percent ?? 0;
    final isChange = change.state == UsageTrendState.change && magnitude != 0;
    final isIncrease = isChange && percent > 0;
    final color = isChange
        ? trendColor(
            theme,
            isFlat: false,
            isIncrease: isGood ? !isIncrease : isIncrease,
          )
        : muted;
    // The screen reader hears the exact change even when the label is capped.
    final exact = percent.abs().round();
    final (String value, String semanticLabel) = switch (change.state) {
      UsageTrendState.unavailable => ('—', l10n.usageTrendUnavailable(period)),
      UsageTrendState.newUsage => ('—', l10n.usageTrendNewLabel(period)),
      _ when !isChange => ('0%', l10n.usageTrendUnchanged(period)),
      _ when isIncrease => (
        change.exceedsDisplayCap
            ? '>${UsageTrendChange.maxDisplayPercent}%'
            : '$magnitude%',
        l10n.usageTrendIncrease(period, exact),
      ),
      _ => ('$magnitude%', l10n.usageTrendDecrease(period, exact)),
    };
    // No baseline: a neutral dash with a caption, never a percentage.
    final caption = switch (change.state) {
      UsageTrendState.unavailable => l10n.usageTrendNoData,
      UsageTrendState.newUsage => l10n.usageTrendNoUsage,
      _ => null,
    };
    final scaler = MediaQuery.textScalerOf(context);
    final valueStyle = theme.textTheme.titleSmall?.copyWith(
      color: color,
      fontSize: 15,
      fontWeight: FontWeight.w600,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final align = stacked ? TextAlign.end : TextAlign.center;

    final label = Text(
      period,
      maxLines: stacked ? null : 1,
      overflow: stacked ? null : TextOverflow.ellipsis,
      textAlign: stacked ? TextAlign.start : TextAlign.center,
      style: theme.textTheme.labelSmall?.copyWith(color: muted, fontSize: 11.5),
    );
    final captionStyle = theme.textTheme.labelSmall?.copyWith(
      color: muted,
      fontSize: 10.5,
      fontWeight: FontWeight.w400,
      height: 1.15,
    );
    // Columns put the caption under the dash; stacked rows keep it inline.
    final Widget valueWidget = caption != null && stacked
        ? Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '$value  ', style: valueStyle),
                TextSpan(text: caption, style: captionStyle),
              ],
            ),
          )
        : caption != null
        ? Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(value, style: valueStyle?.copyWith(height: 1)),
              Text(caption, textAlign: align, style: captionStyle),
            ],
          )
        : Row(
            mainAxisSize: stacked ? MainAxisSize.min : MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isChange) ...[
                CustomPaint(
                  size: Size.square(scaler.scale(10)),
                  painter: _TrianglePainter(color: color, pointsUp: isIncrease),
                ),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  value,
                  maxLines: stacked ? null : 1,
                  textAlign: align,
                  style: valueStyle,
                ),
              ),
            ],
          );

    return Semantics(
      label: semanticLabel,
      excludeSemantics: true,
      child: stacked
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Expanded(child: label),
                  const SizedBox(width: 12),
                  Flexible(child: valueWidget),
                ],
              ),
            )
          : Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  label,
                  const SizedBox(height: 3),
                  // Same slot height for every state, so a dash with a
                  // caption never makes one panel taller than another.
                  SizedBox(
                    height: scaler.scale(30),
                    child: Center(child: valueWidget),
                  ),
                ],
              ),
            ),
    );
  }
}

/// Filled trend triangle, pointing up for increases and down for decreases.
class _TrianglePainter extends CustomPainter {
  const _TrianglePainter({required this.color, required this.pointsUp});

  final Color color;
  final bool pointsUp;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height * 0.85, top = (size.height - h) / 2;
    final path = pointsUp
        ? (Path()
            ..moveTo(w / 2, top)
            ..lineTo(w, top + h)
            ..lineTo(0, top + h))
        : (Path()
            ..moveTo(0, top)
            ..lineTo(w, top)
            ..lineTo(w / 2, top + h));
    canvas.drawPath(
      path..close(),
      Paint()
        ..color = color
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_TrianglePainter old) =>
      old.color != color || old.pointsUp != pointsUp;
}

enum _SummaryAction { unblockNow, restrict, removeFromToday, exclude }

class _LockBadge extends StatelessWidget {
  const _LockBadge();

  @override
  Widget build(BuildContext context) {
    return Positioned(
      right: -2,
      bottom: -2,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.error,
          shape: BoxShape.circle,
          border: Border.all(color: AppPalette.of(context).sheet, width: 1.5),
        ),
        child: const Padding(
          padding: EdgeInsets.all(3),
          child: Icon(Icons.lock, size: 10, color: Colors.white),
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  const _SheetHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens the usage details screen for [summary], ranked against the day.
Future<void> openUsageDetails(
  BuildContext context,
  WidgetRef ref,
  AppUsageSummary summary,
) {
  final dashboardState = ref.read(dashboardViewModelProvider);
  // Summaries arrive sorted by usage, so the list index is the day's rank.
  final summaries = dashboardState.summaries;
  final index = summaries.indexWhere((item) => item.appKey == summary.appKey);
  final isTopThree = index >= 0 && index < 3;
  final runnerUp = isTopThree && index + 1 < summaries.length
      ? summaries[index + 1]
      : null;
  return Navigator.of(context).push<void>(
    MaterialPageRoute(
      builder: (context) => UsageDetailsScreen(
        request: AppUsageDetailsRequest(
          summary: summary,
          selectedDate: dashboardState.selectedDate,
          platform: dashboardState.platform,
          rank: isTopThree ? index + 1 : null,
          runnerUpName: runnerUp?.appName,
          leadSeconds: runnerUp == null
              ? null
              : summary.totalDurationSeconds - runnerUp.totalDurationSeconds,
        ),
      ),
    ),
  );
}
