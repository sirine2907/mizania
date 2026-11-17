import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../domain/entities/category.dart';

/// Expense / Income switch at the top of Quick add.
class KindToggle extends StatelessWidget {
  final CategoryKind value;
  final ValueChanged<CategoryKind> onChanged;

  const KindToggle({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _segment('Expense', CategoryKind.expense),
          const SizedBox(width: 4),
          _segment('Income', CategoryKind.income),
        ],
      ),
    );
  }

  Widget _segment(String label, CategoryKind kind) {
    final selected = kind == value;

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        onTap: () => onChanged(kind),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            label,
            style: AppTextStyles.labelSemiBold.copyWith(
              color: selected ? AppColors.violet : AppColors.surface,
            ),
          ),
        ),
      ),
    );
  }
}
