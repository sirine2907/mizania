import 'package:flutter/material.dart';

import '../../../../core/utils/money_format.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/usecases/delete_transaction.dart';
import 'pages/quick_add_page.dart';

/// Opens Quick add (with a category already picked when it comes from a
/// chip) and offers an undo once something is saved. Every screen watches
/// the database, so they all update by themselves.
Future<void> openQuickAdd(BuildContext context, {String? categoryId}) async {
  final messenger = ScaffoldMessenger.of(context);

  final result = await Navigator.of(
    context,
  ).push(QuickAddPage.route(categoryId: categoryId));
  if (result == null) return;

  final saved = result.transaction;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(
          'Saved ${saved.title} · ${MoneyFormat.full(saved.amount)}',
        ),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => sl<DeleteTransaction>()(saved.id),
        ),
      ),
    );
}

/// Opens Quick add filled with [transaction] to change or delete it.
Future<void> openEditTransaction(
  BuildContext context,
  Transaction transaction,
) async {
  final messenger = ScaffoldMessenger.of(context);

  final result = await Navigator.of(
    context,
  ).push(QuickAddPage.route(editing: transaction));
  if (result == null) return;

  messenger.hideCurrentSnackBar();
  if (result.deleted) {
    messenger.showSnackBar(
      SnackBar(
        content: Text('Deleted ${transaction.title}'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => sl<RestoreTransaction>()(transaction),
        ),
      ),
    );
  } else {
    messenger.showSnackBar(
      SnackBar(content: Text('Saved ${result.transaction.title}')),
    );
  }
}
