import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../../domain/models/usage_item.dart';
import '../localization/app_localizations_x.dart';

class BubbleTooltip extends StatelessWidget {
  const BubbleTooltip({required this.item, this.onOpenDetails, super.key});

  final UsageItem item;

  /// Opens the app's usage details; the button is hidden when null.
  final VoidCallback? onOpenDetails;

  @override
  Widget build(BuildContext context) {
    final percentage = (item.percentageOfTotal * 100).clamp(0, 100);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppPalette.of(context).sheet.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppPalette.of(context).ink.withValues(alpha: 0.12),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: DefaultTextStyle(
          style: TextStyle(color: AppPalette.of(context).ink),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.compactDuration(item.totalDuration),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                context.l10n.bubblePercentageOfToday(
                  percentage.toStringAsFixed(0),
                ),
                style: TextStyle(
                  color: AppPalette.of(context).ink.withValues(alpha: 0.76),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                context.l10n.usageCategoryLabel(item.category),
                style: TextStyle(
                  color: AppPalette.of(context).ink.withValues(alpha: 0.76),
                ),
              ),
              if (onOpenDetails != null) ...[
                const SizedBox(height: 4),
                TextButton.icon(
                  key: const ValueKey('bubble-tooltip-details'),
                  onPressed: onOpenDetails,
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.chevron_right_rounded, size: 18),
                  label: Text(context.l10n.bubbleOpenDetails),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    alignment: Alignment.centerLeft,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
