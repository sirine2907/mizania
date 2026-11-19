import 'package:equatable/equatable.dart';

import '../../../transactions/domain/entities/category.dart';
import '../../../transactions/domain/entities/transaction.dart';

/// Everything the Home screen shows. In Mizania the month runs from one
/// payday to the next, not from the 1st to the 31st.
class HomeOverview extends Equatable {
  final String userName;
  final DateTime today;

  /// Net salary for this pay month, in millimes.
  final int monthlyIncome;

  /// Income logged on top of the salary this pay month (bonus, gift...).
  final int extraIncome;

  /// Spent since the last payday, in millimes (positive number).
  final int spentThisMonth;
  final DateTime nextPayday;
  final List<Category> quickCategories;
  final List<Transaction> todayTransactions;

  const HomeOverview({
    required this.userName,
    required this.today,
    required this.monthlyIncome,
    this.extraIncome = 0,
    required this.spentThisMonth,
    required this.nextPayday,
    required this.quickCategories,
    required this.todayTransactions,
  });

  /// Salary plus extras: what there is to spend this pay month.
  int get availableThisMonth => monthlyIncome + extraIncome;

  int get leftThisMonth => availableThisMonth - spentThisMonth;

  /// Between 0 and 1, used for the progress bar.
  double get spentRatio {
    if (availableThisMonth <= 0) return spentThisMonth > 0 ? 1 : 0;
    return (spentThisMonth / availableThisMonth).clamp(0.0, 1.0);
  }

  int get spentPercent {
    if (availableThisMonth <= 0) return spentThisMonth > 0 ? 100 : 0;
    return (spentThisMonth * 100 / availableThisMonth).round();
  }

  int get daysUntilPayday {
    final from = DateTime(today.year, today.month, today.day);
    final to = DateTime(nextPayday.year, nextPayday.month, nextPayday.day);
    final days = to.difference(from).inHours / 24;
    return days.round();
  }

  /// What's left split over the days until payday, rounded down to
  /// 10 millimes so the number stays realistic.
  int get dailyBudget {
    if (leftThisMonth <= 0) return 0;
    final days = daysUntilPayday < 1 ? 1 : daysUntilPayday;
    final perDay = leftThisMonth ~/ days;
    return perDay - (perDay % 10);
  }

  /// Sum of today's transactions (negative when it's mostly expenses).
  int get todayTotal {
    var total = 0;
    for (final transaction in todayTransactions) {
      total += transaction.amount;
    }
    return total;
  }

  /// Same overview without one of today's transactions. Used to hide a
  /// swiped row right away, before the database confirms the delete.
  HomeOverview withoutTransaction(Transaction removed) {
    final wasThere = todayTransactions.any((t) => t.id == removed.id);
    if (!wasThere) return this;

    return HomeOverview(
      userName: userName,
      today: today,
      monthlyIncome: monthlyIncome,
      extraIncome: removed.isExpense
          ? extraIncome
          : extraIncome - removed.amount,
      spentThisMonth: removed.isExpense
          ? spentThisMonth + removed.amount
          : spentThisMonth,
      nextPayday: nextPayday,
      quickCategories: quickCategories,
      todayTransactions: todayTransactions
          .where((t) => t.id != removed.id)
          .toList(),
    );
  }

  @override
  List<Object?> get props => [
    userName,
    today,
    monthlyIncome,
    extraIncome,
    spentThisMonth,
    nextPayday,
    quickCategories,
    todayTransactions,
  ];
}
