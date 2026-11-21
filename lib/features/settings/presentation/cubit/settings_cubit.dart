import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/notifications/reminder_scheduler.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/domain/usecases/save_profile.dart';
import '../../../profile/domain/usecases/sync_reminder.dart';
import '../../../profile/domain/usecases/watch_profile.dart';
import '../../domain/usecases/get_saving_streak.dart';

part 'settings_state.dart';

/// The "Me" tab: shows the profile and saves every change right away.
class SettingsCubit extends Cubit<SettingsState> {
  final WatchProfile watchProfile;
  final SaveProfile saveProfile;
  final SyncReminder syncReminder;
  final ReminderScheduler reminders;
  final GetSavingStreak getSavingStreak;
  final DateTime Function() clock;

  StreamSubscription<SettingsState>? _subscription;

  SettingsCubit({
    required this.watchProfile,
    required this.saveProfile,
    required this.syncReminder,
    required this.reminders,
    required this.getSavingStreak,
    DateTime Function()? clock,
  }) : clock = clock ?? DateTime.now,
       super(const SettingsLoading());

  void start() {
    _subscription?.cancel();
    _subscription = watchProfile()
        .where((profile) => profile != null)
        .asyncMap((profile) async {
          var streak = 0;
          try {
            streak = await getSavingStreak(profile!, clock());
          } catch (_) {
            // The streak is a bonus, the screen works without it
          }
          return SettingsReady(profile: profile!, savingStreak: streak);
        })
        .listen(emit);
  }

  UserProfile? get _profile {
    final current = state;
    return current is SettingsReady ? current.profile : null;
  }

  Future<void> nameChanged(String name) async {
    final profile = _profile;
    if (profile == null) return;
    await saveProfile(profile.copyWith(name: name));
  }

  Future<void> paydayChanged(int day) async {
    final profile = _profile;
    if (profile == null) return;
    await saveProfile(profile.copyWith(paydayDay: day));
  }

  /// [millimes] is the new net salary.
  Future<void> incomeChanged(int millimes) async {
    final profile = _profile;
    if (profile == null) return;
    await saveProfile(profile.copyWith(monthlyIncome: millimes));
  }

  /// Returns false when the phone refused notifications, so the screen can
  /// say why the switch didn't turn on.
  Future<bool> reminderToggled(bool enabled) async {
    final profile = _profile;
    if (profile == null) return false;

    if (enabled) {
      var granted = false;
      try {
        granted = await reminders.requestPermission();
      } catch (_) {
        granted = false;
      }
      if (!granted) return false;
    }

    await _saveReminder(profile.copyWith(reminderEnabled: enabled));
    return true;
  }

  Future<void> reminderTimeChanged(int minutes) async {
    final profile = _profile;
    if (profile == null) return;
    await _saveReminder(profile.copyWith(reminderMinutes: minutes));
  }

  Future<void> _saveReminder(UserProfile updated) async {
    try {
      await syncReminder(updated);
    } catch (_) {
      // Saved anyway, it's scheduled again on the next launch
    }
    await saveProfile(updated);
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
