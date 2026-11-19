import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/core/theme/app_theme.dart';
import 'package:mizania/features/transactions/domain/entities/transaction.dart';
import 'package:mizania/features/transactions/presentation/quick_add/pages/quick_add_page.dart';

import '../../helpers/figma_seed.dart';
import '../../helpers/quick_add_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  Transaction? popped;

  Future<void> pumpQuickAdd(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    db = createTestDatabase();
    final cubit = buildQuickAddCubit(db, figmaToday);
    await tester.runAsync(cubit.load);

    // Quick add is pushed over a page, like from Home
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              popped = await Navigator.of(context).push<Transaction>(
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: cubit,
                    child: const QuickAddView(),
                  ),
                ),
              );
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('typing on the keypad updates the amount', (tester) async {
    await pumpQuickAdd(tester);

    for (final key in ['1', '8', ',', '7', '5']) {
      await tester.tap(find.bySemanticsLabel(key == ',' ? 'Comma' : key));
      await tester.pump();
    }

    expect(find.text('18'), findsOneWidget);
    expect(find.bySemanticsLabel('Amount 18,750 dinars'), findsOneWidget);

    await closeAfterTest(tester, db);
  });

  testWidgets('save is disabled until an amount is typed', (tester) async {
    await pumpQuickAdd(tester);

    await tester.tap(find.text('Save expense'));
    await tester.pump();
    expect(popped, isNull);

    await closeAfterTest(tester, db);
  });

  testWidgets('saving closes the screen with the new expense', (tester) async {
    await pumpQuickAdd(tester);

    await tester.tap(find.text('Marché'));
    await tester.tap(find.bySemanticsLabel('4'));
    await tester.tap(find.bySemanticsLabel('2'));
    await tester.pump();
    await tester.tap(find.text('Save expense'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.text('open'), findsOneWidget, reason: 'back on the first page');
    expect(popped!.amount, -42000);
    expect(popped!.category.name, 'Marché');

    await closeAfterTest(tester, db);
  });

  testWidgets('income mode changes the title and button', (tester) async {
    await pumpQuickAdd(tester);

    await tester.tap(find.text('Income'));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pumpAndSettle();

    expect(find.text('New income'), findsOneWidget);
    expect(find.text('Save income'), findsOneWidget);
    expect(find.text('Bonus'), findsOneWidget);

    await closeAfterTest(tester, db);
  });
}
