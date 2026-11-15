import 'package:flutter/material.dart';

import '../../../../core/widgets/category_chip.dart';
import '../../../transactions/domain/entities/category.dart';
import '../../../transactions/presentation/utils/category_tone_colors.dart';

/// Row of category chips under the balance card, used as shortcuts to add
/// an expense in that category.
class QuickCategories extends StatelessWidget {
  final List<Category> categories;
  final ValueChanged<Category> onSelected;

  const QuickCategories({
    super.key,
    required this.categories,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (var i = 0; i < categories.length; i++) ...[
            if (i > 0) const SizedBox(width: 8),
            CategoryChip(
              emoji: categories[i].emoji,
              label: categories[i].name,
              color: categories[i].tone.tint,
              onTap: () => onSelected(categories[i]),
            ),
          ],
        ],
      ),
    );
  }
}
