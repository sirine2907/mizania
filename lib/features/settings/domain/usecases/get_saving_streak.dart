import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/domain/pay_calendar.dart';
import '../../../transactions/domain/repositories/transaction_repository.dart';

/// How many pay months in a row ended with money left, counting back from
/// the last finished one. The current month isn't over yet, so it doesn't
/// count. A month with nothing logged stops the streak (the app wasn't
/// used, so we can't know).
class GetSavingStreak {
  final TransactionRepository transactions;

  GetSavingStreak(this.transactions);

  /// Two years back is plenty for a streak.
  static const int maxMonths = 24;

  Future<int> call(UserProfile profile, DateTime now) async {
    var periodStart = PayCalendar.periodFor(now, profile.paydayDay).start;
    var streak = 0;

    for (var i = 0; i < maxMonths; i++) {
      final dayBefore = DateTime(
        periodStart.year,
        periodStart.month,
        periodStart.day - 1,
      );
      final period = PayCalendar.periodFor(dayBefore, profile.paydayDay);
      final list = await transactions
          .watchBetween(period.start, period.nextPayday)
          .first;
      if (list.isEmpty) break;

      var spent = 0;
      var extraIncome = 0;
      for (final transaction in list) {
        if (transaction.isExpense) {
          spent += -transaction.amount;
        } else {
          extraIncome += transaction.amount;
        }
      }
      if (spent >= profile.monthlyIncome + extraIncome) break;

      streak++;
      periodStart = period.start;
    }

    return streak;
  }
}
