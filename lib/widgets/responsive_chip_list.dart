import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Shows [children] as a horizontal scrollable row on mobile phones so chips
/// never crowd vertically, and as a clean wrapping grid on desktop/tablet.
class ResponsiveChipList extends StatelessWidget {
  final List<Widget> children;
  final double spacing;
  final double runSpacing;

  const ResponsiveChipList({
    super.key,
    required this.children,
    this.spacing = 8,
    this.runSpacing = 8,
  });

  @override
  Widget build(BuildContext context) {
    if (AppTheme.isMobile(context)) {
      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        child: Row(
          children: [
            for (int i = 0; i < children.length; i++) ...[
              children[i],
              if (i < children.length - 1) SizedBox(width: spacing),
            ],
          ],
        ),
      );
    }

    return Wrap(
      spacing: spacing,
      runSpacing: runSpacing,
      children: children,
    );
  }
}
