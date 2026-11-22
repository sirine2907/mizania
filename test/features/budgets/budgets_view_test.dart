import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/core/theme/app_theme.dart';
import 'package:mizania/features/budgets/presentation/bloc/budgets_bloc.dart';
import 'package:mizania/features/budgets/presentation/pages/budgets_page.dart';

import '../../helpers/budgets_harness.dart';
import '../../helpers/figma_seed.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  Future<void> pumpBudgets(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    db = createTestDatabase();
    await tester.runAsync(() => seedFigmaBudgets(db));
    final bloc = buildBudgetsBloc(db, figmaToday)..add(const BudgetsStarted());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: BlocProvider(create: (_) => bloc, child: const BudgetsView()),
      ),
    );
    await pumpUntilFound(tester, find.text('Café'));
  }

  testWidgets('shows the pay month and each budget', (tester) async {
    await pumpBudgets(tester);

    expect(find.text('Oct 27 → Nov 26 · resets on payday'), findsOneWidget);
    expect(find.text('880,000 DT'), findsOneWidget);
    expect(find.text('132,000 / 150,000 DT'), findsOneWidget);
    expect(find.text('88%'), findsOneWidget);
    expect(find.text('🔥 Almost there'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('142%'), 200);
    expect(find.text('⚠️ Over by 12,500 DT'), findsOneWidget);

    await closeAfterTest(tester, db);
  });

  testWidgets('adds a budget for a category without one', (tester) async {
    await pumpBudgets(tester);

    await tester.scrollUntilVisible(find.text('+ Add a budget'), 200);
    await tester.tap(find.text('+ Add a budget'));
    await tester.pumpAndSettle();

    // Pharmacie is the only category left, already picked
    expect(find.text('Pharmacie'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '60');
    await tester.pump();
    await tester.tap(find.text('Save'));
    await pumpUntilFound(tester, find.text('0,000 / 60,000 DT'));

    expect(find.text('+ Add a budget'), findsNothing);
    await closeAfterTest(tester, db);
  });

  testWidgets('removing a budget takes its card away', (tester) async {
    await pumpBudgets(tester);

    await tester.tap(find.text('Transport'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove this budget'));
    await tester.pumpAndSettle();
    await pumpUntilGone(tester, find.text('Transport'));

    expect(find.text('Transport'), findsNothing);
    await closeAfterTest(tester, db);
  });
}
