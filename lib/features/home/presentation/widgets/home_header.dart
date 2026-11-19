import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class HomeHeader extends StatelessWidget {
  final String userName;
  final DateTime today;

  const HomeHeader({super.key, required this.userName, required this.today});

  @override
  Widget build(BuildContext context) {
    // The name step of onboarding can be skipped
    final hasName = userName.trim().isNotEmpty;
    final initial = hasName ? userName.trim()[0].toUpperCase() : '🙂';
    final greeting = hasName ? 'Asslema, ${userName.trim()} 👋' : 'Asslema 👋';

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // "Asslema" is how we say hello in Tunisia
              Text(
                greeting,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.h2.copyWith(color: AppColors.ink),
              ),
              const SizedBox(height: 2),
              Text(
                DateFormat('EEEE, d MMMM').format(today),
                style: AppTextStyles.captionMedium.copyWith(
                  color: AppColors.muted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: AppColors.yellow,
            shape: BoxShape.circle,
          ),
          child: Text(
            initial,
            style: AppTextStyles.h2.copyWith(color: AppColors.ink),
          ),
        ),
      ],
    );
  }
}
