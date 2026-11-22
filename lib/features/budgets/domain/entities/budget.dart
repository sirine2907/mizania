import 'package:equatable/equatable.dart';

import '../../../transactions/domain/entities/category.dart';

enum BudgetStatus { onTrack, almostThere, over }

/// A monthly limit on one category and what was spent on it since payday.
class Budget extends Equatable {
  final Category category;

  /// Millimes.
  final int limit;

  /// Millimes, positive.
  final int spent;

  const Budget({
    required this.category,
    required this.limit,
    required this.spent,
  });

  /// From 80% the card turns yellow, like Café in Figma.
  static const double warningRatio = 0.8;

  double get ratio => limit <= 0 ? 0 : spent / limit;

  int get percent => (ratio * 100).round();

  BudgetStatus get status {
    if (spent > limit) return BudgetStatus.over;
    if (ratio >= warningRatio) return BudgetStatus.almostThere;
    return BudgetStatus.onTrack;
  }

  /// How much above the limit, 0 when under it.
  int get overBy => spent > limit ? spent - limit : 0;

  @override
  List<Object?> get props => [category, limit, spent];
}

/// Everything the Budgets tab shows.
class BudgetsOverview extends Equatable {
  final DateTime periodStart;
  final DateTime nextPayday;

  /// In the category order of Quick add.
  final List<Budget> budgets;

  /// Expense categories that don't have a budget yet.
  final List<Category> categoriesWithoutBudget;

  const BudgetsOverview({
    required this.periodStart,
    required this.nextPayday,
    required this.budgets,
    required this.categoriesWithoutBudget,
  });

  int get totalLimit => budgets.fold(0, (sum, b) => sum + b.limit);

  /// Only in the categories that have a budget.
  int get totalSpent => budgets.fold(0, (sum, b) => sum + b.spent);

  double get totalRatio => totalLimit <= 0 ? 0 : totalSpent / totalLimit;

  @override
  List<Object?> get props => [
    periodStart,
    nextPayday,
    budgets,
    categoriesWithoutBudget,
  ];
}
