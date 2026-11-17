// Renders Quick add like the Figma frame: 18,750 DT at Marché Central.
//
// Update the image with:
//   flutter test test/screenshots --update-goldens
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/features/transactions/presentation/quick_add/pages/quick_add_page.dart';

import '../helpers/figma_seed.dart';
import '../helpers/quick_add_harness.dart';
import '../helpers/test_database.dart';
import 'screenshot_helpers.dart';

void main() {
  setUpAll(loadScreenshotFonts);

  testWidgets('quick add screen', (tester) async {
    useFigmaPhoneSize(tester);

    final db = createTestDatabase();
    final cubit = buildQuickAddCubit(db, figmaToday, categoryId: 'marche');
    await tester.runAsync(cubit.load);
    cubit
      ..digitPressed(1)
      ..digitPressed(8)
      ..commaPressed()
      ..digitPressed(7)
      ..digitPressed(5)
      ..digitPressed(0)
      ..noteChanged('Marché Central');

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: screenshotTheme(),
        home: BlocProvider.value(value: cubit, child: const QuickAddView()),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(QuickAddView),
      matchesGoldenFile('goldens/quick_add.png'),
    );

    await closeAfterTest(tester, db);
  });
}
