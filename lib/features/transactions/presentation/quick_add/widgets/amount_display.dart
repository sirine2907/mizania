import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../amount_input.dart';

/// The big "18,750 DT" in Quick add. Millimes not typed yet are lighter.
class AmountDisplay extends StatelessWidget {
  final AmountInput amount;

  const AmountDisplay({super.key, required this.amount});

  @override
  Widget build(BuildContext context) {
    const white = AppColors.surface;
    final light = white.withValues(alpha: 0.5);
    final dinarsColor = amount.isEmpty ? light : white;

    return Semantics(
      label:
          'Amount ${amount.dinarsLabel},${amount.typedMillimes}${amount.missingMillimes} dinars',
      excludeSemantics: true,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              amount.dinarsLabel,
              // Amount/XL at 64px, like the Figma frame
              style: AppTextStyles.amountXl.copyWith(
                fontSize: 64,
                color: dinarsColor,
              ),
            ),
            const SizedBox(width: 2),
            Text.rich(
              TextSpan(
                style: AppTextStyles.amountL.copyWith(color: white),
                children: [
                  TextSpan(
                    text: ',',
                    style: TextStyle(
                      color: amount.millimes == null ? light : white,
                    ),
                  ),
                  TextSpan(text: amount.typedMillimes),
                  TextSpan(
                    text: amount.missingMillimes,
                    style: TextStyle(color: light),
                  ),
                ],
              ),
            ),
            Text(' DT', style: AppTextStyles.h2.copyWith(color: white)),
          ],
        ),
      ),
    );
  }
}
