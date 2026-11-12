import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/widgets/transaction_row.dart';
import '../../domain/entities/transaction.dart';
import '../utils/category_tone_colors.dart';

/// "Today" title with the day's total, then the list of today's transactions.
class TodaySection extends StatelessWidget {
  final int total;
  final List<Transaction> transactions;

  const TodaySection({
    super.key,
    required this.total,
    required this.transactions,
  });

  @override
  Widget build(BuildContext context) {
    Color totalColor = AppColors.muted;
    if (total < 0) totalColor = AppColors.coral;
    if (total > 0) totalColor = AppColors.mint;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Today', style: AppTextStyles.h2.copyWith(color: AppColors.ink)),
            Text(
              MoneyFormat.full(total),
              style: AppTextStyles.labelSemiBold.copyWith(color: totalColor),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(24),
          ),
          child: transactions.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  child: Text(
                    'Nothing spent yet today. Nice!',
                    style: AppTextStyles.bodyRegular.copyWith(color: AppColors.muted),
                  ),
                )
              : Column(
                  children: [
                    for (final transaction in transactions)
                      TransactionRow(
                        emoji: transaction.displayEmoji,
                        tint: transaction.category.tone.tint,
                        title: transaction.title,
                        subtitle: '${transaction.category.name} · '
                            '${DateFormat('HH:mm').format(transaction.date)}',
                        amount: MoneyFormat.full(transaction.amount),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
