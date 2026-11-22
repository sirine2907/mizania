import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:mizania/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mizania/features/stats/domain/entities/spending_period.dart';
import 'package:mizania/features/stats/domain/usecases/watch_stats.dart';
import 'package:mizania/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:mizania/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:mizania/features/transactions/domain/entities/category.dart';

import '../../helpers/figma_seed.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late WatchStats watchStats;

  setUp(() async {
    db = createTestDatabase();
    await seedFigmaStats(db);
    watchStats = WatchStats(
      profiles: ProfileRepositoryImpl(ProfileLocalDataSourceImpl(db)),
      transactions: TransactionRepositoryImpl(
        TransactionLocalDataSourceImpl(db),
      ),
    );
  });

  tearDown(() => db.close());

  test('months: 7 pay months, October last, like the Figma chart', () async {
    final overview = await watchStats(StatsRange.month, figmaToday).first;
    final periods = overview.periods;

    expect(periods, hasLength(7));
    expect(periods.first.start, DateTime(2025, 4));
    expect(periods.last.start, DateTime(2025, 10));
    expect(periods.last.end, DateTime(2025, 11));
    expect(periods.last.total, 554500);
    expect(
      StatsOverview.changePercent(periods.last, periods[periods.length - 2]),
      -8,
    );
  });

  test('categories come biggest first', () async {
    final overview = await watchStats(StatsRange.month, figmaToday).first;
    final october = overview.periods.last.byCategory;

    expect(october.map((s) => s.category.id), [
      'marche',
      'cafe',
      'transport',
      'recharge',
      'steg',
    ]);
    expect(october.first.amount, 210700);
  });

  test('income is not spending', () async {
    final transactions = TransactionRepositoryImpl(
      TransactionLocalDataSourceImpl(db),
    );
    final bonus = (await transactions.getCategories(CategoryKind.income)).first;
    await transactions.add(
      title: 'Bonus',
      category: bonus,
      amount: 300000,
      date: DateTime(2025, 10, 25),
    );

    final overview = await watchStats(StatsRange.month, figmaToday).first;
    expect(overview.periods.last.total, 554500);
  });

  test('weeks start on Monday and years on January 1st', () {
    // Thursday 30 October 2025
    final weeks = WatchStats.periodsFor(StatsRange.week, figmaToday, 1);
    expect(weeks.last.$1, DateTime(2025, 10, 27));
    expect(weeks.last.$2, DateTime(2025, 11, 3));
    expect(weeks.first.$1, DateTime(2025, 9, 15));

    final years = WatchStats.periodsFor(StatsRange.year, figmaToday, 1);
    expect(years.last.$1, DateTime(2025));
    expect(years.last.$2, DateTime(2026));
    expect(years.first.$1, DateTime(2019));
  });

  test('pay months follow the payday', () {
    final months = WatchStats.periodsFor(StatsRange.month, figmaToday, 27);
    expect(months.last.$1, DateTime(2025, 10, 27));
    expect(months.last.$2, DateTime(2025, 11, 27));
    expect(months[months.length - 2].$1, DateTime(2025, 9, 27));
  });

  test('no change percent without a previous period to compare', () {
    final empty = SpendingPeriod(
      start: DateTime(2025),
      end: DateTime(2026),
      total: 0,
      byCategory: const [],
    );
    final some = SpendingPeriod(
      start: DateTime(2025),
      end: DateTime(2026),
      total: 1000,
      byCategory: const [],
    );
    expect(StatsOverview.changePercent(some, null), isNull);
    expect(StatsOverview.changePercent(some, empty), isNull);
  });
}
