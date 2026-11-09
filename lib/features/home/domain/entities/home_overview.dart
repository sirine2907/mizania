import 'package:equatable/equatable.dart';

import 'category.dart';
import 'transaction.dart';

/// Everything the Home screen shows. In Mizania the month runs from one
/// payday to the next, not from the 1st to the 31st.
class HomeOverview extends Equatable {
  final String userName;
  final DateTime today;

  /// Net salary for this pay month, in millimes.
  final int monthlyIncome;

  /// Spent since the last payday, in millimes (positive number).
  final int spentThisMonth;
  final DateTime nextPayday;
  final List<Category> quickCategories;
  final List<Transaction> todayTransactions;

  const HomeOverview({
    required this.userName,
    required this.today,
    required this.monthlyIncome,
    required this.spentThisMonth,
    required this.nextPayday,
    required this.quickCategories,
    required this.todayTransactions,
  });

  int get leftThisMonth => monthlyIncome - spentThisMonth;

  /// Between 0 and 1, used for the progress bar.
  double get spentRatio {
    if (monthlyIncome <= 0) return 0;
    return (spentThisMonth / monthlyIncome).clamp(0.0, 1.0);
  }

  int get spentPercent => (spentRatio * 100).round();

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

  @override
  List<Object?> get props => [
        userName,
        today,
        monthlyIncome,
        spentThisMonth,
        nextPayday,
        quickCategories,
        todayTransactions,
      ];
}
