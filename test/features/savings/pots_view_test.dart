import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/core/theme/app_theme.dart';
import 'package:mizania/features/savings/data/datasources/savings_local_data_source.dart';
import 'package:mizania/features/savings/data/repositories/savings_repository_impl.dart';
import 'package:mizania/features/savings/domain/entities/savings_pot.dart';
import 'package:mizania/features/savings/presentation/cubit/pots_cubit.dart';
import 'package:mizania/features/savings/presentation/pages/goals_page.dart';
import 'package:mizania/features/savings/presentation/pages/seasonal_page.dart';

import '../../helpers/figma_seed.dart';
import '../../helpers/savings_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  Future<void> pumpPots(
    WidgetTester tester,
    PotKind kind,
    Widget view, {
    Future<void> Function(AppDatabase db)? seed,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    db = createTestDatabase();
    if (seed != null) await tester.runAsync(() => seed(db));
    final cubit = buildPotsCubit(db, kind, figmaToday)..start();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: BlocProvider<PotsCubit>(create: (_) => cubit, child: view),
      ),
    );
    await pumpUntilFound(tester, find.byType(ListView));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }

  Future<List<SavingsPot>> savedPots(PotKind kind) async {
    final pots = await SavingsRepositoryImpl(
      SavingsLocalDataSourceImpl(db),
    ).watchPots(kind).first;
    return pots;
  }

  testWidgets('seasonal cards show the timing and what is saved', (
    tester,
  ) async {
    await pumpPots(
      tester,
      PotKind.seasonal,
      const SeasonalView(),
      seed: seedFigmaSeasonal,
    );

    expect(find.text('Ramadan 2026'), findsOneWidget);
    expect(find.text('Starts in 3 months · 30 days'), findsOneWidget);
    expect(find.text('36%'), findsOneWidget);
    expect(find.text('Saved 320,000 / 900,000 DT'), findsOneWidget);

    await closeAfterTest(tester, db);
  });

  testWidgets('an empty seasonal screen starts from a template', (
    tester,
  ) async {
    await pumpPots(tester, PotKind.seasonal, const SeasonalView());

    await tester.tap(find.text('Ramadan'));
    await tester.pumpAndSettle();
    expect(find.text('New seasonal budget'), findsOneWidget);
    // Template already filled the name, target and 30 days
    expect(find.text('900'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await pumpUntilFound(tester, find.text('Saved 0,000 / 900,000 DT'));

    final pots = await tester.runAsync(() => savedPots(PotKind.seasonal));
    expect(pots!.single.days, 30);
    await closeAfterTest(tester, db);
  });

  testWidgets('goals: banner for the reached one, grid for the rest', (
    tester,
  ) async {
    await pumpPots(
      tester,
      PotKind.goal,
      const GoalsView(),
      seed: seedFigmaGoals,
    );

    expect(find.text('Emergency fund reached!'), findsOneWidget);
    expect(find.text('500,000 DT saved · 3 months early'), findsOneWidget);
    expect(find.text('Vacances Djerba'), findsOneWidget);
    expect(find.text('744,000 / 1 200,000 DT'), findsOneWidget);
    expect(find.text('by Jun 2027'), findsOneWidget);
    expect(find.text('62%'), findsOneWidget);

    await closeAfterTest(tester, db);
  });

  testWidgets('putting money in a goal saves it', (tester) async {
    await pumpPots(
      tester,
      PotKind.goal,
      const GoalsView(),
      seed: seedFigmaGoals,
    );

    await tester.tap(find.text('New phone'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '30');
    await tester.pump();
    await tester.tap(find.text('Put it in'));
    await pumpUntilFound(tester, find.text('600,000 / 1 500,000 DT'));

    expect(find.text('Put 30,000 DT in New phone'), findsOneWidget);
    await closeAfterTest(tester, db);
  });
}
