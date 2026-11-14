import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/features/profile/domain/pay_calendar.dart';

void main() {
  group('PayCalendar.periodFor', () {
    test('before payday, the month started on last month payday', () {
      final period = PayCalendar.periodFor(DateTime(2025, 10, 20, 9), 27);

      expect(period.start, DateTime(2025, 9, 27));
      expect(period.nextPayday, DateTime(2025, 10, 27));
    });

    test('on payday, a new month starts that same day', () {
      final period = PayCalendar.periodFor(DateTime(2025, 10, 27, 8), 27);

      expect(period.start, DateTime(2025, 10, 27));
      expect(period.nextPayday, DateTime(2025, 11, 27));
    });

    test('after payday, the next one is next month', () {
      final period = PayCalendar.periodFor(DateTime(2025, 10, 30), 27);

      expect(period.start, DateTime(2025, 10, 27));
      expect(period.nextPayday, DateTime(2025, 11, 27));
    });

    test('crosses the new year', () {
      final period = PayCalendar.periodFor(DateTime(2025, 12, 30), 27);

      expect(period.start, DateTime(2025, 12, 27));
      expect(period.nextPayday, DateTime(2026, 1, 27));

      final january = PayCalendar.periodFor(DateTime(2026, 1, 3), 27);
      expect(january.start, DateTime(2025, 12, 27));
    });

    test('payday on the 31st falls on the last day of short months', () {
      expect(PayCalendar.paydayIn(2026, 2, 31), DateTime(2026, 2, 28));
      expect(PayCalendar.paydayIn(2028, 2, 31), DateTime(2028, 2, 29));
      expect(PayCalendar.paydayIn(2026, 4, 31), DateTime(2026, 4, 30));

      final period = PayCalendar.periodFor(DateTime(2026, 3, 15), 31);
      expect(period.start, DateTime(2026, 2, 28));
      expect(period.nextPayday, DateTime(2026, 3, 31));
    });

    test('payday on the 1st works like a calendar month', () {
      final period = PayCalendar.periodFor(DateTime(2026, 3, 15), 1);

      expect(period.start, DateTime(2026, 3, 1));
      expect(period.nextPayday, DateTime(2026, 4, 1));
    });
  });
}
