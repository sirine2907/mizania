import 'package:mizania/core/notifications/reminder_scheduler.dart';

/// Remembers what would have been scheduled, no real notification.
class FakeReminderScheduler implements ReminderScheduler {
  bool permissionGranted;
  int? scheduledMinutes;
  int cancelCalls = 0;

  FakeReminderScheduler({this.permissionGranted = true});

  @override
  Future<void> init() async {}

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<void> scheduleDaily({required int minutesAfterMidnight}) async {
    scheduledMinutes = minutesAfterMidnight;
  }

  @override
  Future<void> cancel() async {
    scheduledMinutes = null;
    cancelCalls++;
  }
}
