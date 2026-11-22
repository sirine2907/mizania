import 'package:flutter/material.dart';

import '../../../core/utils/money_format.dart';
import '../../../core/widgets/mizania_sheet.dart';
import '../domain/entities/savings_pot.dart';
import 'cubit/pots_cubit.dart';
import 'widgets/pot_sheets.dart';

/// Tapping a pot: the money sheet, then whatever was picked in it.
Future<void> openPot(
  BuildContext context,
  PotsCubit cubit,
  SavingsPot pot,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final action = await showMizaniaSheet<PotAction>(
    context,
    builder: (_) => PotMoneySheet(pot: pot),
  );
  if (action == null || !context.mounted) return;

  switch (action) {
    case PotMoneyMoved(:final millimes):
      final reached = await cubit.moveMoneyIn(pot, millimes);
      final text = reached
          ? '🎉 ${pot.name} reached!'
          : millimes > 0
          ? 'Put ${MoneyFormat.full(millimes)} in ${pot.name}'
          : 'Took ${MoneyFormat.full(-millimes)} out of ${pot.name}';
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(text)));
    case PotEditPressed():
      await editPot(context, cubit, pot);
    case PotDeletePressed():
      await cubit.delete(pot);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Deleted ${pot.name}'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => cubit.restore(pot),
            ),
          ),
        );
  }
}

/// Opens the form for a new pot (id 0, maybe from a template) or an
/// existing one, and saves it.
Future<void> editPot(
  BuildContext context,
  PotsCubit cubit,
  SavingsPot pot,
) async {
  final saved = await showMizaniaSheet<SavingsPot>(
    context,
    builder: (_) => PotFormSheet(pot: pot, today: cubit.clock()),
  );
  if (saved != null) await cubit.save(saved);
}
