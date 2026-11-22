// Renders the Seasonal and Savings goals screens at the Figma frame size,
// filled with the same data as the Figma frames.
//
// Update the images with:
//   flutter test test/screenshots --update-goldens
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/savings/domain/entities/savings_pot.dart';
import 'package:mizania/features/savings/presentation/cubit/pots_cubit.dart';
import 'package:mizania/features/savings/presentation/pages/goals_page.dart';
import 'package:mizania/features/savings/presentation/pages/seasonal_page.dart';

import '../helpers/figma_seed.dart';
import '../helpers/savings_harness.dart';
import '../helpers/test_database.dart';
import 'screenshot_helpers.dart';

void main() {
  setUpAll(loadScreenshotFonts);

  Future<void> screenshot(
    WidgetTester tester, {
    required PotKind kind,
    required Future<void> Function(AppDatabase db) seed,
    required Widget view,
    required String waitFor,
    required String file,
  }) async {
    useFigmaPhoneSize(tester);

    final db = createTestDatabase();
    await tester.runAsync(() => seed(db));
    final cubit = buildPotsCubit(db, kind, figmaToday)..start();

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: screenshotTheme(),
        home: BlocProvider<PotsCubit>(create: (_) => cubit, child: view),
      ),
    );
    await pumpUntilFound(tester, find.text(waitFor));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$file'),
    );

    await closeAfterTest(tester, db);
  }

  testWidgets('seasonal screen', (tester) async {
    await screenshot(
      tester,
      kind: PotKind.seasonal,
      seed: seedFigmaSeasonal,
      view: const SeasonalView(),
      waitFor: 'Ramadan 2026',
      file: 'seasonal.png',
    );
  });

  testWidgets('savings goals screen', (tester) async {
    await screenshot(
      tester,
      kind: PotKind.goal,
      seed: seedFigmaGoals,
      view: const GoalsView(),
      waitFor: 'Vacances Djerba',
      file: 'goals.png',
    );
  });
}
