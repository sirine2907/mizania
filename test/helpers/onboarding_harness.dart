import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:mizania/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:mizania/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mizania/features/profile/domain/usecases/save_profile.dart';
import 'package:mizania/features/profile/domain/usecases/sync_reminder.dart';

import 'fake_reminder_scheduler.dart';

/// A real OnboardingCubit saving into [db], with fake notifications.
OnboardingCubit buildOnboardingCubit(
  AppDatabase db,
  FakeReminderScheduler reminders,
) {
  return OnboardingCubit(
    saveProfile: SaveProfile(
      ProfileRepositoryImpl(ProfileLocalDataSourceImpl(db)),
    ),
    syncReminder: SyncReminder(reminders),
    reminders: reminders,
  );
}
