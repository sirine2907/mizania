import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'mizania_button.dart';

/// Opens a white bottom sheet with the rounded top used everywhere in the
/// app (same as the Quick add sheet).
Future<T?> showMizaniaSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
    ),
    builder: builder,
  );
}

/// Inside of a sheet: a small grey title, the fields, and one big button.
/// Moves up with the keyboard.
class SheetLayout extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final String buttonLabel;
  final VoidCallback? onDone;

  /// Optional second action under the button, like "Delete".
  final Widget? footer;

  const SheetLayout({
    super.key,
    required this.title,
    required this.children,
    required this.onDone,
    this.buttonLabel = 'Save',
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(24, 22, 24, 24 + keyboard + bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: AppTextStyles.labelSemiBold.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 16),
          ...children,
          const SizedBox(height: 20),
          MizaniaButton(label: buttonLabel, onPressed: onDone),
          if (footer != null) ...[const SizedBox(height: 8), footer!],
        ],
      ),
    );
  }
}

/// Grey rounded text field used in sheets.
InputDecoration sheetInputDecoration({String? hint, String? suffix}) {
  return InputDecoration(
    hintText: hint,
    suffixText: suffix,
    counterText: '',
    filled: true,
    fillColor: AppColors.background,
    hintStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.muted),
    suffixStyle: AppTextStyles.bodyMedium.copyWith(color: AppColors.muted),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
  );
}
