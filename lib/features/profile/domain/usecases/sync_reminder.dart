import '../../../../core/notifications/reminder_scheduler.dart';
import '../entities/user_profile.dart';

/// Makes the scheduled notification match the profile: scheduled at the
/// chosen time when the reminder is on, removed when it's off.
class SyncReminder {
  final ReminderScheduler scheduler;

  SyncReminder(this.scheduler);

  Future<void> call(UserProfile profile) {
    if (profile.reminderEnabled) {
      return scheduler.scheduleDaily(
        minutesAfterMidnight: profile.reminderMinutes,
      );
    }
    return scheduler.cancel();
  }
}
