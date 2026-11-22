import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/money_format.dart';
import '../../../../core/utils/thousands_input_formatter.dart';
import '../../../../core/widgets/mizania_button.dart';
import '../../../../core/widgets/mizania_sheet.dart';
import '../../../transactions/presentation/utils/category_tone_colors.dart';
import '../../domain/entities/savings_pot.dart';
import '../pot_presets.dart';

/// What the money sheet closed with.
sealed class PotAction {
  const PotAction();
}

/// Put money in, or take some out when negative.
class PotMoneyMoved extends PotAction {
  final int millimes;

  const PotMoneyMoved(this.millimes);
}

class PotEditPressed extends PotAction {
  const PotEditPressed();
}

class PotDeletePressed extends PotAction {
  const PotDeletePressed();
}

/// Opens when a pot is tapped: type an amount, then put it in or take it
/// out. Edit and Delete are under the buttons.
class PotMoneySheet extends StatefulWidget {
  final SavingsPot pot;

  const PotMoneySheet({super.key, required this.pot});

  @override
  State<PotMoneySheet> createState() => _PotMoneySheetState();
}

class _PotMoneySheetState extends State<PotMoneySheet> {
  final _amount = TextEditingController();

  int get _millimes => ThousandsInputFormatter.parse(_amount.text) * 1000;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pot = widget.pot;
    final hasAmount = _millimes > 0;
    final missing = pot.missing;

    return SheetLayout(
      title: '${pot.emoji} ${pot.name}',
      buttonLabel: 'Put it in',
      onDone: hasAmount
          ? () => Navigator.of(context).pop(PotMoneyMoved(_millimes))
          : null,
      footer: Column(
        children: [
          MizaniaButton(
            label: 'Take it out',
            variant: ButtonVariant.secondary,
            onPressed: hasAmount && pot.saved > 0
                ? () => Navigator.of(context).pop(PotMoneyMoved(-_millimes))
                : null,
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pop(const PotEditPressed()),
                child: Text(
                  'Edit',
                  style: AppTextStyles.labelSemiBold.copyWith(
                    color: AppColors.violet,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pop(const PotDeletePressed()),
                child: Text(
                  'Delete',
                  style: AppTextStyles.labelSemiBold.copyWith(
                    color: AppColors.coral,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      children: [
        Text(
          'Saved ${MoneyFormat.full(pot.saved)} of '
          '${MoneyFormat.full(pot.target)}',
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.ink),
        ),
        if (missing > 0) ...[
          const SizedBox(height: 2),
          Text(
            '${MoneyFormat.full(missing)} to go',
            style: AppTextStyles.captionMedium.copyWith(color: AppColors.muted),
          ),
        ],
        const SizedBox(height: 16),
        TextField(
          controller: _amount,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [ThousandsInputFormatter()],
          style: AppTextStyles.h2.copyWith(color: AppColors.ink),
          decoration: sheetInputDecoration(hint: '0', suffix: ',000 DT'),
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }
}

/// New pot or changes to one: icon, name, target, date (and how many days
/// for a seasonal budget). Pops with the pot to save.
class PotFormSheet extends StatefulWidget {
  /// The pot being edited, or a template / empty pot (id 0) to create.
  final SavingsPot pot;

  /// First day the date picker allows. Tests pass a fixed one.
  final DateTime today;

  const PotFormSheet({super.key, required this.pot, required this.today});

  @override
  State<PotFormSheet> createState() => _PotFormSheetState();
}

class _PotFormSheetState extends State<PotFormSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.pot.name,
  );
  late final TextEditingController _target = TextEditingController(
    text: widget.pot.target == 0 ? '' : MoneyFormat.dinars(widget.pot.target),
  );
  late final TextEditingController _days = TextEditingController(
    text: widget.pot.days?.toString() ?? '',
  );
  late PotIcon _icon = _icons.firstWhere(
    (icon) => icon.emoji == widget.pot.emoji,
    orElse: () => _icons.first,
  );
  late DateTime? _date = widget.pot.date;

  bool get _isSeasonal => widget.pot.kind == PotKind.seasonal;

  List<PotIcon> get _icons => _isSeasonal ? seasonalIcons : goalIcons;

  int get _targetMillimes => ThousandsInputFormatter.parse(_target.text) * 1000;

  bool get _canSave => _name.text.trim().isNotEmpty && _targetMillimes > 0;

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _days.dispose();
    super.dispose();
  }

  void _save() {
    final days = int.tryParse(_days.text);
    final pot = widget.pot.copyWith(
      name: _name.text,
      emoji: _icon.emoji,
      tone: _icon.tone,
      target: _targetMillimes,
      date: _date,
      clearDate: _date == null,
      days: days,
      clearDays: days == null || days <= 0,
    );
    Navigator.of(context).pop(pot);
  }

  Future<void> _pickDate() async {
    final today = widget.today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 10),
    );
    if (picked != null) setState(() => _date = picked);
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.pot.id == 0;
    final kindName = _isSeasonal ? 'seasonal budget' : 'goal';
    final date = _date;

    return SheetLayout(
      title: isNew ? 'New $kindName' : 'Edit $kindName',
      onDone: _canSave ? _save : null,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final icon in _icons)
              Semantics(
                button: true,
                selected: icon == _icon,
                label: icon.emoji,
                child: GestureDetector(
                  onTap: () => setState(() => _icon = icon),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: icon.tone.tint,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: icon == _icon
                            ? AppColors.ink
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Text(icon.emoji, style: AppTextStyles.h2),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _name,
          maxLength: 28,
          textCapitalization: TextCapitalization.sentences,
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.ink),
          decoration: sheetInputDecoration(
            hint: _isSeasonal ? 'Ramadan 2027' : 'Vacances Djerba',
          ),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _target,
          keyboardType: TextInputType.number,
          inputFormatters: [ThousandsInputFormatter()],
          style: AppTextStyles.h2.copyWith(color: AppColors.ink),
          decoration: sheetInputDecoration(hint: 'Target', suffix: ',000 DT'),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _pickDate,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  side: const BorderSide(color: AppColors.surface2, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: Text(
                  date == null
                      ? (_isSeasonal ? 'When does it start?' : 'Deadline')
                      : '${_isSeasonal ? 'Starts' : 'By'} '
                            '${DateFormat('d MMM yyyy').format(date)}',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: date == null ? AppColors.muted : AppColors.ink,
                  ),
                ),
              ),
            ),
            if (date != null) ...[
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'No date',
                onPressed: () => setState(() => _date = null),
                icon: const Icon(Icons.close, color: AppColors.muted),
              ),
            ],
          ],
        ),
        if (_isSeasonal) ...[
          const SizedBox(height: 12),
          TextField(
            controller: _days,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            maxLength: 3,
            style: AppTextStyles.bodyMedium.copyWith(color: AppColors.ink),
            decoration: sheetInputDecoration(
              hint: 'How many days it lasts (optional)',
              suffix: 'days',
            ),
          ),
        ],
      ],
    );
  }
}
