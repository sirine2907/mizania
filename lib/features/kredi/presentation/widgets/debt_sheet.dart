import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/widgets/mizania_sheet.dart';
import '../../../../core/widgets/segmented_toggle.dart';
import '../../../transactions/presentation/quick_add/amount_input.dart';
import '../../domain/entities/debt.dart';

/// What the debt sheet closed with: the debt to save, or a delete.
class DebtSheetResult {
  final Debt debt;
  final bool deleted;

  const DebtSheetResult.saved(this.debt) : deleted = false;

  const DebtSheetResult.deleted(this.debt) : deleted = true;
}

/// New kredi or changes to one: who, how much, what for and when.
class DebtSheet extends StatefulWidget {
  /// Id 0 when it's a new one.
  final Debt debt;
  final DateTime today;

  const DebtSheet({super.key, required this.debt, required this.today});

  @override
  State<DebtSheet> createState() => _DebtSheetState();
}

class _DebtSheetState extends State<DebtSheet> {
  late final TextEditingController _person = TextEditingController(
    text: widget.debt.person,
  );
  late final TextEditingController _note = TextEditingController(
    text: widget.debt.note,
  );
  late final TextEditingController _amount = TextEditingController(
    text: widget.debt.amount == 0 ? '' : _amountText(widget.debt.amount),
  );
  late DebtDirection _direction = widget.debt.direction;
  late DateTime _date = widget.debt.date;

  bool get _isNew => widget.debt.id == 0;

  /// "60" or "12,5": what can be typed back into the field.
  static String _amountText(int millimes) {
    final full = MoneyFormat.full(millimes);
    final number = full.substring(
      0,
      full.length - MoneyFormat.currency.length - 1,
    );
    return number.replaceAll(' ', '').replaceFirst(RegExp(r',?0+$'), '');
  }

  /// Dinars with up to 3 decimals after a comma or a dot.
  int get _millimes {
    final text = _amount.text.trim().replaceAll(' ', '').replaceAll('.', ',');
    final parts = text.split(',');
    if (parts.length > 2) return 0;
    var input = const AmountInput();
    for (final char in parts.first.split('')) {
      final digit = int.tryParse(char);
      if (digit == null) return 0;
      input = input.digit(digit);
    }
    if (parts.length == 2) {
      input = input.comma();
      for (final char in parts[1].split('')) {
        final digit = int.tryParse(char);
        if (digit == null) return 0;
        input = input.digit(digit);
      }
    }
    return input.value;
  }

  bool get _canSave => _person.text.trim().isNotEmpty && _millimes > 0;

  @override
  void dispose() {
    _person.dispose();
    _note.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final today = widget.today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(today.year - 3),
      lastDate: today,
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _save() {
    final debt = widget.debt.copyWith(
      person: _person.text,
      note: _note.text,
      amount: _millimes,
      direction: _direction,
      date: _date,
    );
    Navigator.of(context).pop(DebtSheetResult.saved(debt));
  }

  @override
  Widget build(BuildContext context) {
    return SheetLayout(
      title: _isNew ? 'New kredi' : 'Edit kredi',
      onDone: _canSave ? _save : null,
      footer: _isNew
          ? null
          : Center(
              child: TextButton(
                onPressed: () => Navigator.of(
                  context,
                ).pop(DebtSheetResult.deleted(widget.debt)),
                child: Text(
                  'Delete',
                  style: AppTextStyles.labelSemiBold.copyWith(
                    color: AppColors.coral,
                  ),
                ),
              ),
            ),
      children: [
        SegmentedToggle<DebtDirection>(
          options: const {
            DebtDirection.theyOwe: 'They owe me',
            DebtDirection.iOwe: 'I owe',
          },
          value: _direction,
          onChanged: (direction) => setState(() => _direction = direction),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _person,
          autofocus: _isNew,
          maxLength: 24,
          textCapitalization: TextCapitalization.words,
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.ink),
          decoration: sheetInputDecoration(hint: 'Who? Amine, Nour...'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _amount,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: AppTextStyles.h2.copyWith(color: AppColors.ink),
          decoration: sheetInputDecoration(hint: '0', suffix: 'DT'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _note,
          maxLength: 40,
          textCapitalization: TextCapitalization.sentences,
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.ink),
          decoration: sheetInputDecoration(
            hint: 'What for? Concert tickets...',
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _pickDate,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            side: const BorderSide(color: AppColors.surface2, width: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text(
            DateFormat('d MMM yyyy').format(_date),
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.ink),
          ),
        ),
      ],
    );
  }
}
