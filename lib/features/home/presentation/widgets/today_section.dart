import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../transactions/presentation/widgets/transaction_list.dart';

/// "Today" title with the day's total, then the list of today's transactions.
class TodaySection extends StatelessWidget {
  final int total;
  final List<Transaction> transactions;

  /// Called when a row is swiped to the left.
  final ValueChanged<Transaction> onDelete;

  /// Called when a row is tapped.
  final ValueChanged<Transaction> onEdit;

  /// Opens every transaction of this pay month.
  final VoidCallback onSeeAll;

  const TodaySection({
    super.key,
    required this.total,
    required this.transactions,
    required this.onDelete,
    required this.onEdit,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DayTotalHeader(title: 'Today', total: total),
        const SizedBox(height: 18),
        TransactionList(
          transactions: transactions,
          onDelete: onDelete,
          onTap: onEdit,
          emptyText: 'Nothing spent yet today. Nice!',
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton(
            onPressed: onSeeAll,
            child: Text(
              'All of this month  ›',
              style: AppTextStyles.labelSemiBold.copyWith(
                color: AppColors.violet,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
