import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/notifications/reminder_scheduler.dart';
import '../../../profile/domain/entities/user_profile.dart';
import '../../../profile/domain/usecases/save_profile.dart';
import '../../../profile/domain/usecases/sync_reminder.dart';

part 'onboarding_state.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  final SaveProfile saveProfile;
  final SyncReminder syncReminder;
  final ReminderScheduler reminders;

  OnboardingCubit({
    required this.saveProfile,
    required this.syncReminder,
    required this.reminders,
  }) : super(const OnboardingState());

  void nameChanged(String name) => emit(state.copyWith(name: name));

  void paydaySelected(int day) => emit(state.copyWith(paydayDay: day));

  void incomeChanged(int dinars) => emit(state.copyWith(incomeDinars: dinars));

  void reminderToggled(bool enabled) =>
      emit(state.copyWith(reminderEnabled: enabled));

  void reminderTimeSelected(int minutes) {
    emit(state.copyWith(reminderMinutes: minutes, reminderEnabled: true));
  }

  Future<void> next() async {
    if (!state.canContinue) return;
    if (state.isLastStep) return finish();
    emit(state.copyWith(step: state.step + 1));
  }

  void back() {
    if (state.step > 0) emit(state.copyWith(step: state.step - 1));
  }

  /// Skip keeps the defaults for this step: no name, the payday shown, no
  /// reminder.
  Future<void> skip() async {
    switch (state.step) {
      case 0:
        emit(state.copyWith(name: '', step: 1));
      case 1:
        emit(state.copyWith(step: 2));
      default:
        emit(state.copyWith(reminderEnabled: false));
        await finish();
    }
  }

  /// Saving the profile is the very last thing: as soon as it's saved the
  /// app switches to Home and this cubit gets closed.
  Future<void> finish() async {
    emit(state.copyWith(status: OnboardingStatus.saving));

    if (state.reminderEnabled) {
      var granted = false;
      try {
        granted = await reminders.requestPermission();
      } catch (_) {
        granted = false;
      }
      if (!granted) {
        _emitIfOpen(
          state.copyWith(reminderEnabled: false, notificationsRefused: true),
        );
      }
    }

    final profile = UserProfile(
      name: state.name,
      paydayDay: state.paydayDay,
      monthlyIncome: state.incomeDinars * 1000,
      reminderEnabled: state.reminderEnabled,
      reminderMinutes: state.reminderMinutes,
    );

    try {
      await syncReminder(profile);
    } catch (_) {
      // The app works without the reminder, don't block onboarding on it
    }

    try {
      await saveProfile(profile);
    } catch (_) {
      _emitIfOpen(state.copyWith(status: OnboardingStatus.failure));
      return;
    }

    _emitIfOpen(state.copyWith(status: OnboardingStatus.done));
  }

  void _emitIfOpen(OnboardingState next) {
    if (!isClosed) emit(next);
  }
}
