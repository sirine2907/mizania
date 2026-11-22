import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../../transactions/presentation/utils/category_tone_colors.dart';
import '../../domain/entities/budget.dart';

/// Second color of the dark summary card gradient. Only used in this card,
/// it's not one of the Figma variables.
const _summaryGradientEnd = Color(0xFF3A2A7A);

/// Dark card at the top: total budgeted, total spent and a yellow bar.
class BudgetSummaryCard extends StatelessWidget {
  final BudgetsOverview overview;

  const BudgetSummaryCard({super.key, required this.overview});

  @override
  Widget build(BuildContext context) {
    const white = AppColors.surface;
    final caption = AppTextStyles.captionMedium.copyWith(color: white);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        // Same as the 157deg CSS gradient in Figma on a 342x108 card
        gradient: const LinearGradient(
          begin: Alignment(-0.27, -1.99),
          end: Alignment(0.27, 1.99),
          colors: [AppColors.ink, _summaryGradientEnd],
          stops: [0, 0.714],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Budgeted', style: caption),
              Text('Spent', style: caption),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    MoneyFormat.full(overview.totalLimit),
                    style: AppTextStyles.h2.copyWith(color: white),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    MoneyFormat.full(overview.totalSpent),
                    style: AppTextStyles.h2.copyWith(color: AppColors.yellow),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ProgressBar(
            value: overview.totalRatio,
            trackColor: white.withValues(alpha: 0.2),
            fillColor: AppColors.yellow,
          ),
        ],
      ),
    );
  }
}

/// White card for one category: emoji, name, "spent / limit", the % badge,
/// the bar and a warning line when it gets close or goes over.
class BudgetCard extends StatelessWidget {
  final Budget budget;
  final VoidCallback onTap;

  const BudgetCard({super.key, required this.budget, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final category = budget.category;
    final status = budget.status;

    final fillColor = switch (status) {
      BudgetStatus.over => AppColors.coral,
      BudgetStatus.almostThere => AppColors.yellow,
      BudgetStatus.onTrack => category.tone.brand,
    };
    final badgeColor = switch (status) {
      BudgetStatus.over => AppColors.tintCoral,
      BudgetStatus.almostThere => AppColors.tintYellow,
      BudgetStatus.onTrack => AppColors.surface2,
    };
    final radius = BorderRadius.circular(24);

    return Material(
      color: AppColors.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: category.tone.tint,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(category.emoji, style: AppTextStyles.h2),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          category.name,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${_amount(budget.spent)} / '
                          '${MoneyFormat.full(budget.limit)}',
                          style: AppTextStyles.captionMedium.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${budget.percent}%',
                      style: AppTextStyles.captionMedium.copyWith(
                        color: status == BudgetStatus.over
                            ? AppColors.coral
                            : AppColors.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ProgressBar(
                value: budget.ratio,
                trackColor: AppColors.surface2,
                fillColor: fillColor,
              ),
              if (status == BudgetStatus.almostThere) ...[
                const SizedBox(height: 10),
                Text(
                  '🔥 Almost there',
                  style: AppTextStyles.captionMedium.copyWith(
                    color: AppColors.muted,
                  ),
                ),
              ],
              if (status == BudgetStatus.over) ...[
                const SizedBox(height: 10),
                Text(
                  '⚠️ Over by ${MoneyFormat.full(budget.overBy)}',
                  style: AppTextStyles.captionMedium.copyWith(
                    color: AppColors.coral,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// "132,000" without the DT, the limit after it carries it.
  String _amount(int millimes) {
    final full = MoneyFormat.full(millimes);
    return full.substring(0, full.length - MoneyFormat.currency.length - 1);
  }
}
