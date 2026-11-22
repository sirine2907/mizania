import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/utils/thousands_input_formatter.dart';
import '../../../../core/widgets/category_chip.dart';
import '../../../../core/widgets/mizania_sheet.dart';
import '../../../transactions/domain/entities/category.dart';
import '../../../transactions/presentation/utils/category_tone_colors.dart';

/// What the budget sheet closed with. [limit] is null when the budget was
/// removed.
class BudgetSheetResult {
  final String categoryId;
  final int? limit;

  const BudgetSheetResult(this.categoryId, this.limit);
}

/// Adds a budget (pick a category from [categories]) or changes the limit
/// of an existing one ([categories] has just that category).
class BudgetSheet extends StatefulWidget {
  final List<Category> categories;

  /// Millimes, null when adding.
  final int? initialLimit;

  const BudgetSheet({super.key, required this.categories, this.initialLimit});

  @override
  State<BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends State<BudgetSheet> {
  late Category _category = widget.categories.first;
  late final TextEditingController _limit = TextEditingController(
    text: widget.initialLimit == null
        ? ''
        : MoneyFormat.dinars(widget.initialLimit!),
  );

  bool get _isEditing => widget.initialLimit != null;

  int get _limitMillimes => ThousandsInputFormatter.parse(_limit.text) * 1000;

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SheetLayout(
      title: _isEditing
          ? '${_category.emoji} ${_category.name} · monthly limit'
          : 'New budget',
      onDone: _limitMillimes > 0
          ? () => Navigator.of(
              context,
            ).pop(BudgetSheetResult(_category.id, _limitMillimes))
          : null,
      footer: _isEditing
          ? Center(
              child: TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).pop(BudgetSheetResult(_category.id, null)),
                child: Text(
                  'Remove this budget',
                  style: AppTextStyles.labelSemiBold.copyWith(
                    color: AppColors.coral,
                  ),
                ),
              ),
            )
          : null,
      children: [
        if (!_isEditing) ...[
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in widget.categories)
                CategoryChip(
                  emoji: category.emoji,
                  label: category.name,
                  selected: category == _category,
                  color: category == _category
                      ? category.tone.brand
                      : category.tone.tint,
                  onTap: () => setState(() => _category = category),
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        TextField(
          controller: _limit,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [ThousandsInputFormatter()],
          style: AppTextStyles.h2.copyWith(color: AppColors.ink),
          decoration: sheetInputDecoration(hint: '0', suffix: ',000 DT'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Text(
          'Starts again from 0 every payday.',
          style: AppTextStyles.captionMedium.copyWith(color: AppColors.muted),
        ),
      ],
    );
  }
}
