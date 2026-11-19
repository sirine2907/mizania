import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../domain/entities/home_overview.dart';

/// The big violet to coral card: what's left until payday.
class BalanceCard extends StatelessWidget {
  final HomeOverview overview;

  const BalanceCard({super.key, required this.overview});

  static const _white = AppColors.surface;

  @override
  Widget build(BuildContext context) {
    final left = overview.leftThisMonth;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        // Same as the 136deg CSS gradient in Figma on a 342x244 card
        gradient: const LinearGradient(
          begin: Alignment(-0.83, -1.22),
          end: Alignment(0.83, 1.22),
          colors: [AppColors.violet, AppColors.coral],
          stops: [0, 0.714],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.violet.withValues(alpha: 0.3),
            offset: const Offset(0, 12),
            blurRadius: 28,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Left this month',
            style: AppTextStyles.labelSemiBold.copyWith(color: _white),
          ),
          const SizedBox(height: 6),
          // Shrinks the amount instead of overflowing for very big numbers
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  MoneyFormat.dinars(left),
                  style: AppTextStyles.amountXl.copyWith(color: _white),
                ),
                const SizedBox(width: 2),
                Text(
                  MoneyFormat.millimesPart(left),
                  style: AppTextStyles.h2.copyWith(color: _white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'of ${MoneyFormat.full(overview.monthlyIncome)} · '
            '${overview.spentPercent}% spent',
            style: AppTextStyles.captionMedium.copyWith(color: _white),
          ),
          const SizedBox(height: 16),
          ProgressBar(
            value: overview.spentRatio,
            trackColor: _white.withValues(alpha: 0.3),
            fillColor: _white,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  label: '⏳ Payday in',
                  value: _daysLabel(overview.daysUntilPayday),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatTile(
                  label: '☀️ Daily budget',
                  value: MoneyFormat.full(overview.dailyBudget),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _daysLabel(int days) {
    if (days <= 0) return 'Today 🎉';
    if (days == 1) return '1 day';
    return '$days days';
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;

  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.captionMedium.copyWith(
              color: AppColors.surface,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            // Label/SemiBold at 16px, like the numbers in the Figma tiles
            style: AppTextStyles.labelSemiBold.copyWith(
              fontSize: 16,
              color: AppColors.surface,
            ),
          ),
        ],
      ),
    );
  }
}
