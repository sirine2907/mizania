import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';

/// 3 x 4 number pad from the Quick add frame.
class Keypad extends StatelessWidget {
  final ValueChanged<int> onDigit;
  final VoidCallback onComma;
  final VoidCallback onBackspace;

  /// Long press on ⌫ clears everything.
  final VoidCallback onClear;

  const Keypad({
    super.key,
    required this.onDigit,
    required this.onComma,
    required this.onBackspace,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    Widget digit(int value) =>
        _Key(label: '$value', onTap: () => onDigit(value));

    return Column(
      children: [
        _row([digit(1), digit(2), digit(3)]),
        const SizedBox(height: 10),
        _row([digit(4), digit(5), digit(6)]),
        const SizedBox(height: 10),
        _row([digit(7), digit(8), digit(9)]),
        const SizedBox(height: 10),
        _row([
          _Key(label: ',', semanticLabel: 'Comma', onTap: onComma),
          digit(0),
          _Key(
            label: '⌫',
            // The ⌫ character is missing from Outfit and many phones
            icon: Icons.backspace_outlined,
            semanticLabel: 'Delete',
            onTap: onBackspace,
            onLongPress: onClear,
          ),
        ]),
      ],
    );
  }

  Widget _row(List<Widget> keys) {
    return Row(
      children: [
        Expanded(child: keys[0]),
        const SizedBox(width: 10),
        Expanded(child: keys[1]),
        const SizedBox(width: 10),
        Expanded(child: keys[2]),
      ],
    );
  }
}

class _Key extends StatelessWidget {
  final String label;
  final IconData? icon;
  final String? semanticLabel;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _Key({
    required this.label,
    required this.onTap,
    this.icon,
    this.semanticLabel,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);

    return Semantics(
      button: true,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      child: Material(
        color: AppColors.background,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: radius,
          child: SizedBox(
            height: 50,
            child: Center(
              child: icon != null
                  ? Icon(icon, size: 22, color: AppColors.ink)
                  : Text(
                      label,
                      style: AppTextStyles.h2.copyWith(color: AppColors.ink),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
