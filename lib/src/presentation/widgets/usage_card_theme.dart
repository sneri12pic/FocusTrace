import 'package:flutter/material.dart';

/// Flat, aligned cards shared by usage details and reports.
class UsageCardTheme extends StatelessWidget {
  const UsageCardTheme({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Keep a theme's card outline (Paper's hairline) while rounding corners.
    final side = switch (theme.cardTheme.shape) {
      final RoundedRectangleBorder shape => shape.side,
      _ => BorderSide.none,
    };
    return Theme(
      data: theme.copyWith(
        cardTheme: theme.cardTheme.copyWith(
          elevation: 0,
          margin: EdgeInsets.zero,
          color: theme.colorScheme.surfaceContainerLow,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: side,
          ),
        ),
      ),
      child: child,
    );
  }
}
