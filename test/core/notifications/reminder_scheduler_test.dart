import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/notifications/reminder_scheduler.dart';
import 'package:mizania/features/profile/domain/entities/user_profile.dart';
import 'package:mizania/features/profile/domain/usecases/sync_reminder.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../helpers/fake_reminder_scheduler.dart';

void main() {
  tz_data.initializeTimeZones();

  group('nextReminder', () {
    final tunis = tz.getLocation('Africa/Tunis');

    test('later today when the time has not passed yet', () {
      final now = tz.TZDateTime(tunis, 2025, 10, 30, 18);

      final next = LocalReminderScheduler.nextReminder(now, 21 * 60);

      expect(next, tz.TZDateTime(tunis, 2025, 10, 30, 21));
    });

    test('tomorrow when the time has passed', () {
      final now = tz.TZDateTime(tunis, 2025, 10, 30, 21, 30);

      final next = LocalReminderScheduler.nextReminder(now, 21 * 60);

      expect(next, tz.TZDateTime(tunis, 2025, 10, 31, 21));
    });

    test('keeps the minutes', () {
      final now = tz.TZDateTime(tunis, 2025, 12, 31, 22);

      final next = LocalReminderScheduler.nextReminder(now, 20 * 60 + 30);

      expect(next, tz.TZDateTime(tunis, 2026, 1, 1, 20, 30));
    });
  });

  group('SyncReminder', () {
    const profile = UserProfile(
      name: 'Yasmine',
      paydayDay: 27,
      monthlyIncome: 1800000,
    );

    test('schedules at the chosen time when the reminder is on', () async {
      final scheduler = FakeReminderScheduler();

      await SyncReminder(scheduler)(
        profile.copyWith(reminderEnabled: true, reminderMinutes: 20 * 60),
      );

      expect(scheduler.scheduledMinutes, 20 * 60);
    });

    test('cancels when the reminder is off', () async {
      final scheduler = FakeReminderScheduler()..scheduledMinutes = 21 * 60;

      await SyncReminder(scheduler)(profile);

      expect(scheduler.scheduledMinutes, isNull);
      expect(scheduler.cancelCalls, 1);
    });
  });
}
