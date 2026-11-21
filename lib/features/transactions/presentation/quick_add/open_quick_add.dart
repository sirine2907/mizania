import 'package:flutter/material.dart';

import '../../../../core/utils/money_format.dart';
import '../../../../injection_container.dart';
import '../../domain/usecases/delete_transaction.dart';
import 'pages/quick_add_page.dart';

/// Opens Quick add (with a category already picked when it comes from a
/// chip) and offers an undo once something is saved. Every screen watches
/// the database, so they all update by themselves.
Future<void> openQuickAdd(BuildContext context, {String? categoryId}) async {
  final messenger = ScaffoldMessenger.of(context);

  final saved = await Navigator.of(
    context,
  ).push(QuickAddPage.route(categoryId: categoryId));
  if (saved == null) return;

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
