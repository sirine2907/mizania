import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'features/profile/domain/usecases/sync_reminder.dart';
import 'features/profile/domain/usecases/watch_profile.dart';
import 'injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();

  // Dark status bar icons on the light lavender background
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  runApp(const MizaniaApp());

  // Not awaited: the app should never wait on notifications to start
  unawaited(_refreshReminder());
}

/// Schedules the reminder again on every launch, so it follows the phone
/// if the timezone changed. A failure here must not break the app.
Future<void> _refreshReminder() async {
  try {
    final profile = await sl<WatchProfile>()().first;
    if (profile != null) await sl<SyncReminder>()(profile);
  } catch (error) {
    debugPrint('Could not refresh the daily reminder: $error');
  }
}
