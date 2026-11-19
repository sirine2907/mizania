import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Variants of the Figma "Button" component.
/// Primary = violet CTA, Secondary = soft, Coral = destructive/expense.
enum ButtonVariant { primary, secondary, coral }

/// "Button" component from Figma: a 56px pill, full width.
class MizaniaButton extends StatelessWidget {
  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final bool isLoading;

  const MizaniaButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final background = switch (variant) {
      ButtonVariant.primary => AppColors.violet,
      ButtonVariant.secondary => AppColors.surface2,
      ButtonVariant.coral => AppColors.coral,
    };
    final foreground = variant == ButtonVariant.secondary
        ? AppColors.violet
        : AppColors.surface;
    final enabled = onPressed != null && !isLoading;

    return Semantics(
      button: true,
      enabled: enabled,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 150),
        opacity: onPressed == null ? 0.4 : 1,
        child: Material(
          color: background,
          borderRadius: BorderRadius.circular(28),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: BorderRadius.circular(28),
            child: SizedBox(
              height: 56,
              width: double.infinity,
              child: Center(
                child: isLoading
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: foreground,
                        ),
                      )
                    : Text(
                        label,
                        // Label/SemiBold at 16px, like the Figma button
                        style: AppTextStyles.labelSemiBold.copyWith(
                          fontSize: 16,
                          color: foreground,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
