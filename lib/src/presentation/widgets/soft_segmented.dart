import 'package:flutter/material.dart';

import '../app_theme.dart';

/// Tinted track with a filled pill that slides to the selected option.
class SoftSegmented extends StatelessWidget {
  const SoftSegmented({
    super.key,
    this.keyPrefix = 'stp-period',
    required this.selected,
    required this.labels,
    required this.onSelected,
  });

  final int selected;
  final List<String> labels;
  final ValueChanged<int>? onSelected;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final theme = Theme.of(context);
    final count = labels.length;
    return Container(
      key: ValueKey(keyPrefix),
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
                      key: ValueKey('$keyPrefix-$i'),
                      borderRadius: BorderRadius.circular(14),
                      onTap: onSelected == null ? null : () => onSelected!(i),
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
