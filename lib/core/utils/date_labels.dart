import 'package:intl/intl.dart';

/// Short date texts shared by several screens.
class DateLabels {
  DateLabels._();

  /// A pay month as "Oct 27 → Nov 26". [nextPayday] is not part of it, so
  /// the range ends the day before.
  static String payMonth(DateTime start, DateTime nextPayday) {
    final lastDay = DateTime(
      nextPayday.year,
      nextPayday.month,
      nextPayday.day - 1,
    );
    final format = DateFormat('MMM d');
    return '${format.format(start)} → ${format.format(lastDay)}';
  }

  /// "Today", "Yesterday" or "Tue 28 Oct".
  static String day(DateTime date, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    final daysAgo = (today.difference(day).inHours / 24).round();
    if (daysAgo == 0) return 'Today';
    if (daysAgo == 1) return 'Yesterday';
    return DateFormat('EEE d MMM').format(date);
  }
}
