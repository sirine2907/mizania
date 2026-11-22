import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/budgets/data/datasources/budget_local_data_source.dart';
import 'package:mizania/features/budgets/data/repositories/budget_repository_impl.dart';
import 'package:mizania/features/budgets/domain/entities/budget.dart';
import 'package:mizania/features/budgets/domain/usecases/set_budget.dart';
import 'package:mizania/features/transactions/domain/entities/category.dart';

import '../../helpers/budgets_harness.dart';
import '../../helpers/figma_seed.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() async {
    db = createTestDatabase();
    await seedFigmaBudgets(db);
  });

  tearDown(() => db.close());

  Budget byId(BudgetsOverview overview, String id) {
    return overview.budgets.firstWhere((b) => b.category.id == id);
  }

  test('adds up what was spent since payday in each category', () async {
    final overview = await buildWatchBudgets(db)(figmaToday).first;

    expect(overview.periodStart, DateTime(2025, 10, 27));
    expect(overview.budgets, hasLength(5));
    // The 50 DT café of Oct 20 was last pay month
    expect(byId(overview, 'cafe').spent, 132000);
    expect(overview.totalLimit, 880000);
    expect(overview.totalSpent, 519500);
    expect(overview.categoriesWithoutBudget.map((c) => c.id), ['pharmacie']);
  });

  test('statuses match the Figma cards', () async {
    final overview = await buildWatchBudgets(db)(figmaToday).first;

    expect(byId(overview, 'cafe').percent, 88);
    expect(byId(overview, 'cafe').status, BudgetStatus.almostThere);
    expect(byId(overview, 'transport').status, BudgetStatus.onTrack);
    expect(byId(overview, 'recharge').percent, 142);
    expect(byId(overview, 'recharge').status, BudgetStatus.over);
    expect(byId(overview, 'recharge').overBy, 12500);
  });

  test('a limit of 0 is refused', () {
    final setBudget = SetBudget(
      BudgetRepositoryImpl(BudgetLocalDataSourceImpl(db)),
    );
    expect(() => setBudget('cafe', 0), throwsArgumentError);
  });

  test('exactly at the limit is not over yet', () {
    const cafe = Category(
      id: 'cafe',
      name: 'Café',
      emoji: '☕',
      tone: CategoryTone.coral,
    );
    const budget = Budget(category: cafe, limit: 100000, spent: 100000);
    expect(budget.status, BudgetStatus.almostThere);
    expect(budget.overBy, 0);
  });
}
