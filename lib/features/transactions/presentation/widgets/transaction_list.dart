import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/widgets/transaction_row.dart';
import '../../domain/entities/transaction.dart';
import '../utils/category_tone_colors.dart';

/// White card of transaction rows. Swipe a row left to delete it, tap it
/// to edit it.
class TransactionList extends StatelessWidget {
  final List<Transaction> transactions;
  final ValueChanged<Transaction> onDelete;
  final ValueChanged<Transaction> onTap;

  /// Shown inside the card when [transactions] is empty.
  final String emptyText;

  const TransactionList({
    super.key,
    required this.transactions,
    required this.onDelete,
    required this.onTap,
    this.emptyText = 'Nothing here yet.',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: transactions.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Text(
                emptyText,
                style: AppTextStyles.bodyRegular.copyWith(
                  color: AppColors.muted,
                ),
              ),
            )
          : Column(
              children: [
                for (final transaction in transactions)
                  Dismissible(
                    key: ValueKey(transaction.id),
                    direction: DismissDirection.endToStart,
                    background: const _DeleteBackground(),
                    onDismissed: (_) => onDelete(transaction),
                    child: TransactionRow(
                      emoji: transaction.displayEmoji,
                      tint: transaction.category.tone.tint,
                      title: transaction.title,
                      subtitle:
                          '${transaction.category.name} · '
                          '${DateFormat('HH:mm').format(transaction.date)}',
                      amount: MoneyFormat.full(transaction.amount),
                      onTap: () => onTap(transaction),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _DeleteBackground extends StatelessWidget {
  const _DeleteBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: AppColors.tintCoral,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        'Delete',
        style: AppTextStyles.labelSemiBold.copyWith(color: AppColors.coral),
      ),
    );
  }
}

/// Title row above a list: "Today" on the left, the day's total on the
/// right in coral (spent) or mint (earned).
class DayTotalHeader extends StatelessWidget {
  final String title;
  final int total;

  const DayTotalHeader({super.key, required this.title, required this.total});

  @override
  Widget build(BuildContext context) {
    Color totalColor = AppColors.muted;
    if (total < 0) totalColor = AppColors.coral;
    if (total > 0) totalColor = AppColors.mint;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: AppTextStyles.h2.copyWith(color: AppColors.ink)),
        Text(
          MoneyFormat.full(total),
          style: AppTextStyles.labelSemiBold.copyWith(color: totalColor),
        ),
      ],
    );
  }
}
