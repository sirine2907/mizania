// Renders the Budgets tab at the Figma frame size, filled with the same
// data as the Figma frame.
//
// Update the image with:
//   flutter test test/screenshots --update-goldens
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/widgets/mizania_bottom_nav.dart';
import 'package:mizania/features/budgets/presentation/bloc/budgets_bloc.dart';
import 'package:mizania/features/budgets/presentation/pages/budgets_page.dart';

import '../helpers/budgets_harness.dart';
import '../helpers/figma_seed.dart';
import '../helpers/test_database.dart';
import 'screenshot_helpers.dart';

void main() {
  setUpAll(loadScreenshotFonts);

  testWidgets('budgets screen', (tester) async {
    useFigmaPhoneSize(tester);

    final db = createTestDatabase();
    await tester.runAsync(() => seedFigmaBudgets(db));
    final bloc = buildBudgetsBloc(db, figmaToday)..add(const BudgetsStarted());

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: screenshotTheme(),
        home: withBottomNav(
          BlocProvider(create: (_) => bloc, child: const BudgetsView()),
          NavTab.budgets,
        ),
      ),
    );
    await pumpUntilFound(tester, find.text('Café'));
    await waitForSvgs(tester);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/budgets.png'),
    );

    await closeAfterTest(tester, db);
  });
}
