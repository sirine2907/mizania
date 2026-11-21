import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Violet to coral card at the top of Me: avatar, name and saving streak.
/// Tapping it edits the name.
class ProfileCard extends StatelessWidget {
  final String name;
  final int savingStreak;
  final VoidCallback onTap;

  const ProfileCard({
    super.key,
    required this.name,
    required this.savingStreak,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final hasName = name.trim().isNotEmpty;
    final radius = BorderRadius.circular(24);

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        // Same as the 159deg CSS gradient in Figma on a 342x96 card
        gradient: const LinearGradient(
          begin: Alignment(-0.22, -2.06),
          end: Alignment(0.22, 2.06),
          colors: [AppColors.violet, AppColors.coral],
          stops: [0, 0.714],
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.yellow,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    hasName ? name.trim()[0].toUpperCase() : '🙂',
                    style: AppTextStyles.h1.copyWith(color: AppColors.ink),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hasName ? name.trim() : 'Add your name',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.h2.copyWith(
                          color: AppColors.surface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _streakLabel(savingStreak),
                        style: AppTextStyles.captionMedium.copyWith(
                          color: AppColors.surface,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _streakLabel(int months) {
    if (months == 0) return 'Finish a month with money left to start a streak';
    if (months == 1) return 'Saving streak: 1 month 🔥';
    return 'Saving streak: $months months 🔥';
  }
}
