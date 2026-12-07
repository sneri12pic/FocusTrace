import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/app_usage_summary.dart';
import '../../domain/models/daily_app_usage.dart';
import '../../domain/models/restriction_rule.dart';
import '../../domain/models/usage_item.dart';
import '../app_theme.dart';
import '../localization/app_localizations_x.dart';
import '../providers.dart';
import '../view_models/usage_bubble_view_model.dart';
import '../widgets/bubble_chart.dart';
import '../widgets/app_category_widgets.dart';
import '../widgets/category_usage_section.dart';
import '../widgets/summary_tile.dart';
import 'restriction_editor_sheet.dart';

class UsageBubbleScreen extends ConsumerWidget {
  const UsageBubbleScreen({
    required this.summaries,
    required this.trendsByAppKey,
    required this.isToday,
    required this.selectedDate,
    required this.categoriesExpanded,
    required this.onCategoriesToggled,
    super.key,
  });

  final List<AppUsageSummary> summaries;
  final Map<String, UsageTrend> trendsByAppKey;
  final bool isToday;
  final DateTime selectedDate;

  /// Owned by the dashboard: this screen leaves the tree while a day loads.
  final bool categoriesExpanded;
  final VoidCallback onCategoriesToggled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(usageBubbleViewModelProvider);
    final viewModel = ref.read(usageBubbleViewModelProvider.notifier);
    final overrides =
        ref.watch(appCategoriesViewModelProvider).asData?.value ??
        const <String, UsageCategory>{};
    final items = viewModel.itemsFor(summaries, categoryOverrides: overrides);
    final categoryUsage = viewModel.categoryUsageFor(
      summaries,
      categoryOverrides: overrides,
    );
    final categorySeconds = <UsageCategory, int>{};
    for (final summary in summaries) {
      final category = resolveUsageCategory(summary, overrides);
      categorySeconds[category] =
          (categorySeconds[category] ?? 0) + summary.totalDurationSeconds;
    }
    final categories = categorySeconds.keys.toSet();
    // Most time-consuming category first.
    final rankedCategories = categorySeconds.keys.toList()
      ..sort((a, b) => categorySeconds[b]!.compareTo(categorySeconds[a]!));
    final selectedCategory = categories.contains(state.selectedCategory)
        ? state.selectedCategory
        : null;
    final selectedItem = viewModel.selectedItemFor(items, state.selectedItemId);
    final restrictionState = ref.watch(restrictionsViewModelProvider);
    final now = DateTime.now();
    final blockedItemIds = {
      for (final summary in summaries)
        if (isToday &&
            isAppBlocked(
              appKey: summary.appKey,
              rules: restrictionState.rules,
              now: now,
              usageSecondsToday: summary.totalDurationSeconds,
            ))
          summary.appKey,
    };
    final nearLimitItemIds = isToday
        ? viewModel.nearLimitItemIds(
            summaries: summaries,
            rules: restrictionState.rules,
            now: now,
          )
        : const <String>{};

    return Builder(
      builder: (context) {
        final theme = Theme.of(context);
        return Column(
          children: [
            _SectionCard(
              children: [
                Text(
                  context.l10n.usageBubblesTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: AppPalette.of(context).ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  context.l10n.usageBubblesDescription,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppPalette.of(context).ink.withValues(alpha: 0.68),
                  ),
                ),
                const SizedBox(height: 14),
                BubbleChart(
                  items: items,
                  selectedItem: selectedItem,
                  blockedItemIds: blockedItemIds,
                  nearLimitItemIds: nearLimitItemIds,
                  onItemSelected: viewModel.selectItem,
                  onItemLongPressed: isToday
                      ? (item) => _showBubbleActions(
                          context,
                          ref,
                          item,
                          isBlocked: blockedItemIds.contains(item.id),
                        )
                      : null,
                  onItemDetailsRequested: (item) {
                    viewModel.clearSelection();
                    openUsageDetails(
                      context,
                      ref,
                      summaries.firstWhere((s) => s.appKey == item.id),
                    );
                  },
                  onSelectionDismissed: viewModel.clearSelection,
                ),
              ],
            ),
            if (categoryUsage.isEmpty)
              const SizedBox(height: 12)
            else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: CategoryUsageSection(
                  rows: categoryUsage,
                  expanded: categoriesExpanded,
                  onToggle: onCategoriesToggled,
                ),
              ),
            _SectionCard(
              children: [
                Text(
                  context.l10n.usageBubblesCurrentList,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppPalette.of(context).ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                _EdgeToEdgeChipRow(
                  children: [
                    for (final category in [null, ...rankedCategories])
                      _CategoryFilterChip(
                        category: category,
                        seconds: category == null
                            ? null
                            : categorySeconds[category],
                        selected: selectedCategory == category,
                        onSelected: () => viewModel.selectCategory(category),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                _CurrentAppList(
                  // A new day starts again from its first ten apps.
                  key: ValueKey(selectedDate),
                  summaries: [
                    for (final summary in summaries)
                      if (selectedCategory == null ||
                          resolveUsageCategory(summary, overrides) ==
                              selectedCategory)
                        summary,
                  ],
                  trendsByAppKey: trendsByAppKey,
                  isToday: isToday,
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> _restrictItem(
    BuildContext context,
    WidgetRef ref,
    UsageItem item,
  ) {
    return createRestrictionForApp(
      context,
      ref,
      appKey: item.id,
      appName: item.name,
    );
  }

  Future<void> _showBubbleActions(
    BuildContext context,
    WidgetRef ref,
    UsageItem item, {
    required bool isBlocked,
  }) async {
    if (!isBlocked) {
      await _restrictItem(context, ref, item);
      return;
    }

    final action = await showModalBottomSheet<_BubbleAction>(
      context: context,
      backgroundColor: AppPalette.of(context).sheet,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 8),
              child: Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.lock_open_outlined),
              title: Text(context.l10n.actionUnblockNow),
              subtitle: Text(context.l10n.actionUnblockNowDescription),
              onTap: () => Navigator.of(context).pop(_BubbleAction.unblockNow),
            ),
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: Text(context.l10n.actionRestrictApp),
              subtitle: Text(context.l10n.actionRestrictAppDescription),
              onTap: () => Navigator.of(context).pop(_BubbleAction.restrict),
            ),
          ],
        ),
      ),
    );
    if (action == null || !context.mounted) {
      return;
    }

    switch (action) {
      case _BubbleAction.unblockNow:
        if (!await confirmRestrictionChange(context)) return;
        final summary = summaries.where((summary) => summary.appKey == item.id);
        await ref
            .read(restrictionsViewModelProvider.notifier)
            .unblockAppNow(
              appKey: item.id,
              usageSecondsToday: summary.isEmpty
                  ? item.totalDurationSeconds
                  : summary.first.totalDurationSeconds,
            );
        if (context.mounted) await showRestrictionResult(context, ref);
      case _BubbleAction.restrict:
        await _restrictItem(context, ref, item);
    }
  }
}

enum _BubbleAction { unblockNow, restrict }

class _CurrentAppList extends StatefulWidget {
  const _CurrentAppList({
    required this.summaries,
    required this.trendsByAppKey,
    required this.isToday,
    super.key,
  });

  static const _collapsedCount = 10;

  final List<AppUsageSummary> summaries;
  final Map<String, UsageTrend> trendsByAppKey;
  final bool isToday;

  @override
  State<_CurrentAppList> createState() => _CurrentAppListState();
}

class _CurrentAppListState extends State<_CurrentAppList> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    // The app key breaks ties, so equal rows keep their place across refreshes.
    final sorted = [...widget.summaries]
      ..sort((first, second) {
        final bySeconds = second.totalDurationSeconds.compareTo(
          first.totalDurationSeconds,
        );
        return bySeconds != 0
            ? bySeconds
            : first.appKey.compareTo(second.appKey);
      });
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final summary
            in _showAll ? sorted : sorted.take(_CurrentAppList._collapsedCount))
          SummaryTile(
            summary,
            isToday: widget.isToday,
            trend: widget.trendsByAppKey[summary.appKey],
          ),
        if (sorted.length > _CurrentAppList._collapsedCount)
          TextButton(
            key: const ValueKey('current-list-toggle'),
            onPressed: () => setState(() => _showAll = !_showAll),
            child: Text(
              _showAll
                  ? context.l10n.usageListShowLess
                  : context.l10n.usageListShowMore,
            ),
          ),
      ],
    );
  }
}

/// Scrolls through the card's side padding to its border and fades out there,
/// so chips slide away softly instead of being cut at the content edge.
class _EdgeToEdgeChipRow extends StatelessWidget {
  const _EdgeToEdgeChipRow({required this.children});

  // Matches _SectionCard's horizontal padding.
  static const _bleed = 16.0;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth + _bleed * 2;
      return SizedBox(
        // Fixed so OverflowBox has a bounded height; grows with text size.
        height: MediaQuery.textScalerOf(context).scale(48),
        child: OverflowBox(
          maxWidth: width,
          minWidth: width,
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) => LinearGradient(
              colors: const [
                Colors.transparent,
                Colors.black,
                Colors.black,
                Colors.transparent,
              ],
              stops: [0, _bleed / width, 1 - _bleed / width, 1],
            ).createShader(bounds),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: _bleed),
              child: Row(
                children: [
                  for (final child in children)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: child,
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _CategoryFilterChip extends StatelessWidget {
  const _CategoryFilterChip({
    required this.category,
    required this.seconds,
    required this.selected,
    required this.onSelected,
  });

  final UsageCategory? category;
  final int? seconds;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    final category = this.category;
    final accent =
        category?.colorIn(context) ?? AppPalette.of(context).selectedChip;
    return ChoiceChip(
      key: ValueKey('category-filter-${category?.name ?? 'all'}'),
      selected: selected,
      showCheckmark: false,
      shape: const StadiumBorder(),
      side: BorderSide(
        color: selected
            ? accent.withValues(alpha: 0.55)
            : AppPalette.of(context).ink.withValues(alpha: 0.06),
      ),
      backgroundColor: AppPalette.of(context).ink.withValues(alpha: 0.05),
      selectedColor: accent.withValues(alpha: 0.18),
      labelStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
        color: selected
            ? accent
            : AppPalette.of(context).ink.withValues(alpha: 0.72),
        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
      ),
      avatar: category == null ? null : CategoryIcon(category),
      label: Text.rich(
        TextSpan(
          text: category == null
              ? context.l10n.appCategoryAll
              : context.l10n.usageCategoryLabel(category),
          children: [
            if (seconds case final seconds?)
              TextSpan(
                text:
                    '  ${context.l10n.compactDuration(Duration(seconds: seconds))}',
                style: TextStyle(
                  color: (selected ? accent : AppPalette.of(context).ink)
                      .withValues(alpha: 0.6),
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
      onSelected: (_) => onSelected(),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppPalette.of(context).sheet,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppPalette.of(context).ink.withValues(alpha: 0.08),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
