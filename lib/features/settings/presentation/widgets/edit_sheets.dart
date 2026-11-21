import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/utils/thousands_input_formatter.dart';
import '../../../../core/widgets/mizania_sheet.dart';
import '../../../../core/widgets/payday_picker.dart';

/// Pops with the new name.
class NameSheet extends StatefulWidget {
  final String initial;

  const NameSheet({super.key, required this.initial});

  @override
  State<NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<NameSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SheetLayout(
      title: 'Your name',
      onDone: () => Navigator.of(context).pop(_controller.text.trim()),
      children: [
        TextField(
          controller: _controller,
          autofocus: true,
          maxLength: 24,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.ink),
          decoration: sheetInputDecoration(hint: 'Yasmine'),
          onSubmitted: (value) => Navigator.of(context).pop(value.trim()),
        ),
      ],
    );
  }
}

/// Pops with the new payday (1 to 31).
class PaydaySheet extends StatefulWidget {
  final int initial;

  const PaydaySheet({super.key, required this.initial});

  @override
  State<PaydaySheet> createState() => _PaydaySheetState();
}

class _PaydaySheetState extends State<PaydaySheet> {
  late int _day = widget.initial;

  @override
  Widget build(BuildContext context) {
    return SheetLayout(
      title: 'When do you get paid?',
      onDone: () => Navigator.of(context).pop(_day),
      children: [
        PaydayPicker(
          selected: _day,
          onSelected: (day) => setState(() => _day = day),
        ),
        const SizedBox(height: 12),
        Text(
          'Your month and your budgets restart on this day.',
          style: AppTextStyles.captionMedium.copyWith(color: AppColors.muted),
        ),
      ],
    );
  }
}

/// Pops with the new net salary, in millimes.
class IncomeSheet extends StatefulWidget {
  /// Millimes.
  final int initial;

  const IncomeSheet({super.key, required this.initial});

  @override
  State<IncomeSheet> createState() => _IncomeSheetState();
}

class _IncomeSheetState extends State<IncomeSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial == 0 ? '' : MoneyFormat.dinars(widget.initial),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _done() {
    final dinars = ThousandsInputFormatter.parse(_controller.text);
    Navigator.of(context).pop(dinars * 1000);
  }

  @override
  Widget build(BuildContext context) {
    return SheetLayout(
      title: 'Monthly income',
      onDone: _done,
      children: [
        TextField(
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [ThousandsInputFormatter()],
          style: AppTextStyles.h2.copyWith(color: AppColors.ink),
          decoration: sheetInputDecoration(hint: '0', suffix: ',000 DT'),
          onSubmitted: (_) => _done(),
        ),
        const SizedBox(height: 12),
        Text(
          'Net salary, after CNSS',
          style: AppTextStyles.captionMedium.copyWith(color: AppColors.muted),
        ),
      ],
    );
  }
}
