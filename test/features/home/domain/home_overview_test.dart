import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/features/home/domain/entities/home_overview.dart';
import 'package:mizania/features/transactions/domain/entities/category.dart';
import 'package:mizania/features/transactions/domain/entities/transaction.dart';

void main() {
  const cafe = Category(
    id: 'cafe',
    name: 'Café',
    emoji: '☕',
    tone: CategoryTone.coral,
  );

  final morningCoffee = Transaction(
    id: 1,
    title: 'Café Mestiri',
    category: cafe,
    amount: -2500,
    date: DateTime(2025, 10, 30, 9, 24),
  );
  final lateCoffee = Transaction(
    id: 2,
    title: 'Café Mestiri',
    category: cafe,
    amount: -30750,
    date: DateTime(2025, 10, 30, 16),
  );

  HomeOverview buildOverview({
    int income = 1800000,
    int extraIncome = 0,
    int spent = 554500,
    DateTime? nextPayday,
    List<Transaction> transactions = const [],
  }) {
    return HomeOverview(
      userName: 'Yasmine',
      today: DateTime(2025, 10, 30, 18),
      monthlyIncome: income,
      extraIncome: extraIncome,
      spentThisMonth: spent,
      nextPayday: nextPayday ?? DateTime(2025, 11, 11),
      quickCategories: const [cafe],
      todayTransactions: transactions,
    );
  }

  test('left this month is income minus spent', () {
    expect(buildOverview().leftThisMonth, 1245500);
  });

  test('extra income counts on top of the salary', () {
    final overview = buildOverview(extraIncome: 200000);

    expect(overview.availableThisMonth, 2000000);
    expect(overview.leftThisMonth, 1445500);
  });

  test('spent percent is rounded like the design (31%)', () {
    expect(buildOverview().spentPercent, 31);
  });

  test('no income yet: full bar as soon as something is spent', () {
    expect(buildOverview(income: 0, spent: 0).spentPercent, 0);
    expect(buildOverview(income: 0, spent: 5000).spentRatio, 1);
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
    final overview = buildOverview(transactions: [morningCoffee, lateCoffee]);
    expect(overview.todayTotal, -33250);
  });

  test('withoutTransaction hides a row and gives the money back', () {
    final overview = buildOverview(transactions: [morningCoffee, lateCoffee]);

    final after = overview.withoutTransaction(lateCoffee);

    expect(after.todayTransactions, [morningCoffee]);
    expect(after.spentThisMonth, 554500 - 30750);
    expect(after.leftThisMonth, 1245500 + 30750);
  });
}
