import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

/// Full width switch with equal segments, like Week / Month / Year on the
/// Stats frame. The picked one is a white pill with violet text.
class SegmentedToggle<T> extends StatelessWidget {
  /// Value -> label, in the order they show.
  final Map<T, String> options;
  final T value;
  final ValueChanged<T> onChanged;

  const SegmentedToggle({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final entries = options.entries.toList();

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surface2,
        borderRadius: BorderRadius.circular(21),
      ),
      child: Row(
        children: [
          for (var i = 0; i < entries.length; i++) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(child: _segment(entries[i].key, entries[i].value)),
          ],
        ],
      ),
    );
  }

  Widget _segment(T option, String label) {
    final selected = option == value;

    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(option),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.surface : Colors.transparent,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Text(
            label,
            style: AppTextStyles.labelSemiBold.copyWith(
              color: selected ? AppColors.violet : AppColors.muted,
            ),
          ),
        ),
      ),
    );
  }
}
