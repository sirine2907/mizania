import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// "Category Chip" component from Figma. The fill is the category tint.
/// When [selected], Quick add fills it with the brand color and draws a
/// 2px ink border.
class CategoryChip extends StatelessWidget {
  final String emoji;
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback? onTap;

  const CategoryChip({
    super.key,
    required this.emoji,
    required this.label,
    required this.color,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);

    return Semantics(
      button: onTap != null,
      selected: selected,
      child: Container(
        // Drawn on top so selecting a chip doesn't move the others
        foregroundDecoration: selected
            ? BoxDecoration(
                borderRadius: radius,
                border: Border.all(color: AppColors.ink, width: 2),
              )
            : null,
        child: _chip(radius),
      ),
    );
  }

  Widget _chip(BorderRadius radius) {
    return Material(
      color: color,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 16px emoji, a bit bigger than the label
              Text(
                emoji,
                style: AppTextStyles.bodyMedium.copyWith(fontSize: 16),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.labelSemiBold.copyWith(
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
