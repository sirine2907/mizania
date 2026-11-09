import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/features/home/domain/entities/category.dart';
import 'package:mizania/features/home/domain/entities/home_overview.dart';
import 'package:mizania/features/home/domain/entities/transaction.dart';

void main() {
  const cafe = Category(
    id: 'cafe',
    name: 'Café',
    emoji: '☕',
    tone: CategoryTone.coral,
  );

  HomeOverview buildOverview({
    int income = 1800000,
    int spent = 554500,
    DateTime? nextPayday,
    List<Transaction> transactions = const [],
  }) {
    return HomeOverview(
      userName: 'Yasmine',
      today: DateTime(2025, 10, 30, 18),
      monthlyIncome: income,
      spentThisMonth: spent,
      nextPayday: nextPayday ?? DateTime(2025, 11, 11),
      quickCategories: const [cafe],
      todayTransactions: transactions,
    );
  }

  test('left this month is income minus spent', () {
    expect(buildOverview().leftThisMonth, 1245500);
  });

  test('spent percent is rounded like the design (31%)', () {
    expect(buildOverview().spentPercent, 31);
  });

  test('counts calendar days until payday, ignoring the hour', () {
    expect(buildOverview().daysUntilPayday, 12);
  });

  test('daily budget splits what is left over the days to payday', () {
    // 1 245,500 / 12 = 103,791.6 -> rounded down to 103,790
    expect(buildOverview().dailyBudget, 103790);
  });

  test('daily budget is 0 when the month is already overspent', () {
    expect(buildOverview(spent: 2000000).dailyBudget, 0);
  });

  test('payday today still divides by one day', () {
    final overview = buildOverview(nextPayday: DateTime(2025, 10, 30));
    expect(overview.daysUntilPayday, 0);
    expect(overview.dailyBudget, 1245500);
  });

  test('today total adds every transaction of the day', () {
    final overview = buildOverview(
      transactions: [
        Transaction(
          id: '1',
          title: 'Café Mestiri',
          category: cafe,
          amount: -2500,
          date: DateTime(2025, 10, 30, 9, 24),
        ),
        Transaction(
          id: '2',
          title: 'Café Mestiri',
          category: cafe,
          amount: -30750,
          date: DateTime(2025, 10, 30, 16),
        ),
      ],
    );
    expect(overview.todayTotal, -33250);
  });
}
