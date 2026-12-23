import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

/// White paper outlined in ink, like the personas' speech bubbles, with a
/// hairline between its [children]. For lists on a persona's ground.
class InkSheet extends StatelessWidget {
  const InkSheet({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.card,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.textPrimary, width: 2.6),
      ),
      child: Column(
        children: [
          for (final (i, child) in children.indexed) ...[
            if (i > 0) const Divider(),
            child,
          ],
        ],
      ),
    );
  }
}
