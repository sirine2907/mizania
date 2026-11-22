import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/widgets/progress_bar.dart';
import '../../../../core/widgets/progress_ring.dart';
import '../../../transactions/presentation/utils/category_tone_colors.dart';
import '../../domain/entities/savings_pot.dart';
import '../pot_presets.dart';

/// "132,000 / 150,000 DT": the first amount without its DT.
String savedOfTarget(SavingsPot pot) {
  final saved = MoneyFormat.full(pot.saved);
  final savedNumber = saved.substring(
    0,
    saved.length - MoneyFormat.currency.length - 1,
  );
  return '$savedNumber / ${MoneyFormat.full(pot.target)}';
}

class _WhiteCard extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  final EdgeInsets padding;

  const _WhiteCard({
    required this.child,
    required this.onTap,
    required this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    return Material(
      color: AppColors.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// One card of the Seasonal frame: Ramadan, Aïd...
class SeasonalCard extends StatelessWidget {
  final SavingsPot pot;
  final DateTime now;
  final VoidCallback onTap;

  const SeasonalCard({
    super.key,
    required this.pot,
    required this.now,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      onTap: onTap,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: pot.tone.tint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(pot.emoji, style: AppTextStyles.h2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pot.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.h2.copyWith(color: AppColors.ink),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      PotLabels.seasonal(pot, now),
                      style: AppTextStyles.captionMedium.copyWith(
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${pot.percent}%',
                style: AppTextStyles.h2.copyWith(color: AppColors.ink),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ProgressBar(
            value: pot.ratio,
            trackColor: AppColors.surface2,
            fillColor: pot.tone.brand,
          ),
          const SizedBox(height: 10),
          Text(
            'Saved ${savedOfTarget(pot)}',
            style: AppTextStyles.captionMedium.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

/// One tile of the Savings goals grid: the ring with the emoji, the name,
/// the amounts, the deadline and the %.
class GoalCard extends StatelessWidget {
  final SavingsPot pot;
  final VoidCallback onTap;

  const GoalCard({super.key, required this.pot, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return _WhiteCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ProgressRing(
            value: pot.ratio,
            trackColor: AppColors.surface2,
            fillColor: pot.isReached ? AppColors.mint : pot.tone.brand,
            child: Text(
              pot.emoji,
              style: AppTextStyles.h1.copyWith(fontSize: 26),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            pot.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.ink),
          ),
          const SizedBox(height: 6),
          // Shrinks a bit on a half-width tile instead of being cut
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              savedOfTarget(pot),
              style: AppTextStyles.captionMedium.copyWith(
                color: AppColors.muted,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  PotLabels.goal(pot),
                  style: AppTextStyles.captionMedium.copyWith(
                    color: AppColors.muted,
                  ),
                ),
              ),
              Text(
                '${pot.percent}%',
                style: AppTextStyles.labelSemiBold.copyWith(
                  color: AppColors.ink,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// "🎉 Emergency fund reached!" at the top of Savings goals.
class ReachedBanner extends StatelessWidget {
  final SavingsPot pot;

  const ReachedBanner({super.key, required this.pot});

  @override
  Widget build(BuildContext context) {
    final early = pot.monthsEarly;
    final earlyText = switch (early) {
      0 => '',
      1 => ' · 1 month early',
      _ => ' · $early months early',
    };

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.tintMint,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Text('🎉', style: AppTextStyles.h1.copyWith(fontSize: 28)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${pot.name} reached!',
                  style: AppTextStyles.h2.copyWith(color: AppColors.ink),
                ),
                const SizedBox(height: 2),
                Text(
                  '${MoneyFormat.full(pot.saved)} saved$earlyText',
                  style: AppTextStyles.captionMedium.copyWith(
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
