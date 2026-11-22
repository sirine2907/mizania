import 'package:rxdart/rxdart.dart';

import '../../../profile/domain/pay_calendar.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../../transactions/domain/entities/transaction.dart';
import '../../../transactions/domain/repositories/transaction_repository.dart';
import '../entities/spending_period.dart';

/// Spending per week, pay month or year for the chart, rebuilt when a
/// transaction or the payday changes.
class WatchStats {
  final ProfileRepository profiles;
  final TransactionRepository transactions;

  WatchStats({required this.profiles, required this.transactions});

  /// One more period than the bars, so the first bar can be compared too.
  static const int periodCount = StatsOverview.barCount + 1;

  Stream<StatsOverview> call(StatsRange range, DateTime now) {
    return profiles.watchProfile().switchMap((profile) {
      final ranges = periodsFor(range, now, profile?.paydayDay ?? 1);

      return transactions
          .watchBetween(ranges.first.$1, ranges.last.$2)
          .map((list) => _build(range, ranges, list));
    });
  }

  /// Start and end of each period, oldest first, the current one last.
  static List<(DateTime, DateTime)> periodsFor(
    StatsRange range,
    DateTime now,
    int paydayDay,
  ) {
    final periods = <(DateTime, DateTime)>[];

    switch (range) {
      case StatsRange.week:
        // Weeks start on Monday
        final monday = DateTime(now.year, now.month, now.day - now.weekday + 1);
        for (var i = periodCount - 1; i >= 0; i--) {
          final start = DateTime(monday.year, monday.month, monday.day - 7 * i);
          final end = DateTime(start.year, start.month, start.day + 7);
          periods.add((start, end));
        }
      case StatsRange.month:
        var period = PayCalendar.periodFor(now, paydayDay);
        final payMonths = [period];
        for (var i = 1; i < periodCount; i++) {
          period = PayCalendar.previous(period, paydayDay);
          payMonths.insert(0, period);
        }
        for (final payMonth in payMonths) {
          periods.add((payMonth.start, payMonth.nextPayday));
        }
      case StatsRange.year:
        for (var i = periodCount - 1; i >= 0; i--) {
          periods.add((DateTime(now.year - i), DateTime(now.year - i + 1)));
        }
    }

    return periods;
  }

  StatsOverview _build(
    StatsRange range,
    List<(DateTime, DateTime)> ranges,
    List<Transaction> list,
  ) {
    final periods = <SpendingPeriod>[];

    for (final (start, end) in ranges) {
      var total = 0;
      final byCategoryId = <String, CategoryShare>{};

      for (final transaction in list) {
        if (!transaction.isExpense) continue;
        if (transaction.date.isBefore(start)) continue;
        if (!transaction.date.isBefore(end)) continue;

        final spent = -transaction.amount;
        total += spent;
        final id = transaction.category.id;
        byCategoryId[id] = CategoryShare(
          category: transaction.category,
          amount: (byCategoryId[id]?.amount ?? 0) + spent,
        );
      }

      final byCategory = byCategoryId.values.toList()
        ..sort((a, b) => b.amount.compareTo(a.amount));
      periods.add(
        SpendingPeriod(
          start: start,
          end: end,
          total: total,
          byCategory: byCategory,
        ),
      );
    }

    return StatsOverview(range: range, periods: periods);
  }
}
