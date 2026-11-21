import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Big title at the top of a tab ("Budgets", "Me") with an optional grey
/// line under it, and an optional [action] on the right.
class PageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? action;

  /// Shows a back arrow before the title, for screens opened from Me.
  final bool showBack;

  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) {
    final subtitleText = subtitle;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showBack) ...[
          Semantics(
            button: true,
            label: 'Back',
            excludeSemantics: true,
            child: InkResponse(
              onTap: () => Navigator.of(context).maybePop(),
              radius: 24,
              child: Text(
                '←',
                style: AppTextStyles.h1.copyWith(color: AppColors.ink),
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.h1.copyWith(color: AppColors.ink),
              ),
              if (subtitleText != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitleText,
                  style: AppTextStyles.bodyRegular.copyWith(
                    color: AppColors.muted,
                  ),
                ),
              ],
            ],
          ),
        ),
        ?action,
      ],
    );
  }
}
