import 'package:rxdart/rxdart.dart';

import '../../../profile/domain/pay_calendar.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../../transactions/domain/entities/category.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../transactions/domain/repositories/transaction_repository.dart';
import '../entities/budget.dart';
import '../repositories/budget_repository.dart';

/// Budgets of the current pay month with what was spent in each, rebuilt
/// when a limit, a transaction or the payday changes.
class WatchBudgets {
  final ProfileRepository profiles;
  final TransactionRepository transactions;
  final BudgetRepository budgets;

  WatchBudgets({
    required this.profiles,
    required this.transactions,
    required this.budgets,
  });

  Stream<BudgetsOverview> call(DateTime now) {
    final categoriesFuture = transactions.getCategories(CategoryKind.expense);

    return profiles.watchProfile().switchMap((profile) {
      final period = PayCalendar.periodFor(now, profile?.paydayDay ?? 1);

      return Rx.combineLatest2(
        budgets.watchLimits(),
        transactions.watchBetween(period.start, period.nextPayday),
        (Map<String, int> limits, List<Transaction> list) => (limits, list),
      ).asyncMap((pair) async {
        final categories = await categoriesFuture;
        return _build(period, categories, pair.$1, pair.$2);
      });
    });
  }

  BudgetsOverview _build(
    PayPeriod period,
    List<Category> categories,
    Map<String, int> limits,
    List<Transaction> list,
  ) {
    final spentByCategory = <String, int>{};
    for (final transaction in list) {
      if (!transaction.isExpense) continue;
      final id = transaction.category.id;
      spentByCategory[id] = (spentByCategory[id] ?? 0) - transaction.amount;
    }

    final withBudget = <Budget>[];
    final withoutBudget = <Category>[];
    for (final category in categories) {
      final limit = limits[category.id];
      if (limit == null) {
        withoutBudget.add(category);
      } else {
        withBudget.add(
          Budget(
            category: category,
            limit: limit,
            spent: spentByCategory[category.id] ?? 0,
          ),
        );
      }
    }

    return BudgetsOverview(
      periodStart: period.start,
      nextPayday: period.nextPayday,
      budgets: withBudget,
      categoriesWithoutBudget: withoutBudget,
    );
  }
}
