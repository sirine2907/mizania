import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/home/domain/usecases/watch_home_overview.dart';
import 'package:mizania/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:mizania/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mizania/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:mizania/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:mizania/features/transactions/domain/entities/category.dart';
import 'package:mizania/features/transactions/domain/usecases/add_transaction.dart';

import '../../../helpers/figma_seed.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late TransactionRepositoryImpl transactions;
  late WatchHomeOverview watchHomeOverview;

  setUp(() {
    db = createTestDatabase();
    transactions = TransactionRepositoryImpl(
      TransactionLocalDataSourceImpl(db),
    );
    watchHomeOverview = WatchHomeOverview(
      profiles: ProfileRepositoryImpl(ProfileLocalDataSourceImpl(db)),
      transactions: transactions,
    );
  });

  tearDown(() => db.close());

  test('rebuilds the numbers of the Figma home screen', () async {
    await seedFigmaHome(db);

    final overview = await watchHomeOverview(figmaToday).first;

    expect(overview.userName, 'Yasmine');
    expect(overview.spentThisMonth, 554500);
    expect(overview.leftThisMonth, 1245500);
    expect(overview.spentPercent, 31);
    expect(overview.daysUntilPayday, 12);
    expect(overview.dailyBudget, 103790);
    expect(overview.todayTotal, -33250);
    expect(overview.todayTransactions.map((t) => t.title), [
      'Café Mestiri',
      'Louage Tunis → Sousse',
      'Marché Central',
    ]);
  });

  test(
    'quick chips are the 3 most used categories, in their usual order',
    () async {
      await seedFigmaHome(db);

      final overview = await watchHomeOverview(figmaToday).first;

      expect(overview.quickCategories.map((c) => c.name), [
        'Café',
        'Transport',
        'Marché',
      ]);
    },
  );

  test('a fresh app without a profile still gives an overview', () async {
    final overview = await watchHomeOverview(figmaToday).first;

    expect(overview.userName, '');
    expect(overview.monthlyIncome, 0);
    expect(overview.todayTransactions, isEmpty);
    expect(overview.quickCategories, hasLength(3));
  });

  test('income logged this month adds to what is left', () async {
    await seedFigmaHome(db);
    final bonus = (await transactions.getCategories(CategoryKind.income)).first;
    await AddTransaction(transactions)(
      category: bonus,
      amount: 100000,
      date: DateTime(2025, 10, 29),
    );

    final overview = await watchHomeOverview(figmaToday).first;

    expect(overview.extraIncome, 100000);
    expect(overview.leftThisMonth, 1345500);
  });

  test('emits again when an expense is added', () async {
    await seedFigmaHome(db);
    final cafe = (await transactions.getCategories(CategoryKind.expense)).first;

    final totals = watchHomeOverview(figmaToday).map((o) => o.todayTotal);
    final expectation = expectLater(totals, emitsInOrder([-33250, -35750]));

    await Future<void>.delayed(const Duration(milliseconds: 50));
    await AddTransaction(transactions)(
      category: cafe,
      amount: 2500,
      date: DateTime(2025, 10, 30, 18, 30),
    );

    await expectation;
  });
}
