import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Small grey title above a group of rows ("PREFERENCES", "DATA").
class SectionLabel extends StatelessWidget {
  final String text;

  const SectionLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: AppTextStyles.captionMedium.copyWith(color: AppColors.muted),
    );
  }
}

/// White rounded card holding a few [SettingsRow]s.
class SettingsGroup extends StatelessWidget {
  final List<Widget> children;

  const SettingsGroup({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(children: children),
    );
  }
}

/// One row of the Settings frame: tinted emoji square, label, and either a
/// grey value with a "›" or any [trailing] widget (like the switch).
class SettingsRow extends StatelessWidget {
  final String emoji;
  final Color tint;
  final String label;
  final String? value;
  final Widget? trailing;
  final VoidCallback? onTap;

  const SettingsRow({
    super.key,
    required this.emoji,
    required this.tint,
    required this.label,
    this.value,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final valueText = value;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: ExcludeSemantics(
                child: Text(emoji, style: AppTextStyles.bodyMedium),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AppTextStyles.bodyMedium.copyWith(color: AppColors.ink),
              ),
            ),
            if (valueText != null) ...[
              const SizedBox(width: 12),
              // Capped so a long value never squeezes the label
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 180),
                child: Text(
                  // Only rows that open something get the arrow
                  onTap == null ? valueText : '$valueText  ›',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: AppTextStyles.bodyRegular.copyWith(
                    color: AppColors.muted,
                  ),
                ),
              ),
            ],
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
            // Rows that open a screen but show no value still get the arrow
            if (valueText == null && trailing == null && onTap != null)
              Text(
                '›',
                style: AppTextStyles.bodyRegular.copyWith(
                  color: AppColors.muted,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
