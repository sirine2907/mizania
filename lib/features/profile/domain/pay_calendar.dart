import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// One pay month: from a payday (included) to the next one (excluded).
class PayPeriod extends Equatable {
  final DateTime start;
  final DateTime nextPayday;

  const PayPeriod({required this.start, required this.nextPayday});

  @override
  List<Object?> get props => [start, nextPayday];
}

class PayCalendar {
  PayCalendar._();

  /// The payday inside a given month. A payday on the 31st falls on the
  /// last day of shorter months (30 April, 28 February...).
  static DateTime paydayIn(int year, int month, int paydayDay) {
    final lastDayOfMonth = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, math.min(paydayDay, lastDayOfMonth));
  }

  /// The pay month that contains [now].
  static PayPeriod periodFor(DateTime now, int paydayDay) {
    final today = DateTime(now.year, now.month, now.day);
    final paydayThisMonth = paydayIn(now.year, now.month, paydayDay);

    if (today.isBefore(paydayThisMonth)) {
      return PayPeriod(
        start: paydayIn(now.year, now.month - 1, paydayDay),
        nextPayday: paydayThisMonth,
      );
    }

    return PayPeriod(
      start: paydayThisMonth,
      nextPayday: paydayIn(now.year, now.month + 1, paydayDay),
    );
  }

  /// The pay month just before [period].
  static PayPeriod previous(PayPeriod period, int paydayDay) {
    final start = period.start;
    final dayBefore = DateTime(start.year, start.month, start.day - 1);
    return periodFor(dayBefore, paydayDay);
  }
}
