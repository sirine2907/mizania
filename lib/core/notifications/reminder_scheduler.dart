import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Schedules the once-a-day "anything spent today?" notification.
abstract class ReminderScheduler {
  Future<void> init();

  /// Asks the system for permission (Android 13+ and iOS).
  /// Returns false if the user said no.
  Future<bool> requestPermission();

  /// Every day at [minutesAfterMidnight] (21:00 = 1260), local time.
  Future<void> scheduleDaily({required int minutesAfterMidnight});

  Future<void> cancel();
}

class LocalReminderScheduler implements ReminderScheduler {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int _notificationId = 1;
  bool _ready = false;

  @override
  Future<void> init() async {
    if (_ready) return;

    tz_data.initializeTimeZones();
    final local = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(local.identifier));

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Ask during onboarding instead, when it makes sense to the user
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    await init();

    if (defaultTargetPlatform == TargetPlatform.android) {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? false;
    }
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      return await ios?.requestPermissions(alert: true, sound: true) ?? false;
    }
    return false;
  }

  @override
  Future<void> scheduleDaily({required int minutesAfterMidnight}) async {
    await init();

    await _plugin.zonedSchedule(
      id: _notificationId,
      scheduledDate: nextReminder(
        tz.TZDateTime.now(tz.local),
        minutesAfterMidnight,
      ),
      title: 'Anything spent today?',
      body: 'Log it in Mizania, it takes 5 seconds.',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Daily reminder',
          channelDescription: 'One reminder a day to log your expenses',
        ),
        iOS: DarwinNotificationDetails(),
      ),
      // Inexact is fine for a reminder and needs no special permission
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancel() async {
    await init();
    await _plugin.cancel(id: _notificationId);
  }

  /// The next time the clock shows [minutesAfterMidnight]: later today, or
  /// tomorrow if that time has already passed.
  @visibleForTesting
  static tz.TZDateTime nextReminder(
    tz.TZDateTime now,
    int minutesAfterMidnight,
  ) {
    var next = tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day,
      minutesAfterMidnight ~/ 60,
      minutesAfterMidnight % 60,
    );
    if (!next.isAfter(now)) {
      next = next.add(const Duration(days: 1));
    }
    return next;
  }
}
