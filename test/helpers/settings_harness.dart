import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:mizania/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mizania/features/profile/domain/usecases/save_profile.dart';
import 'package:mizania/features/profile/domain/usecases/sync_reminder.dart';
import 'package:mizania/features/profile/domain/usecases/watch_profile.dart';
import 'package:mizania/features/settings/domain/usecases/get_saving_streak.dart';
import 'package:mizania/features/settings/presentation/cubit/settings_cubit.dart';
import 'package:mizania/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:mizania/features/transactions/data/repositories/transaction_repository_impl.dart';

import 'fake_reminder_scheduler.dart';

/// A real SettingsCubit on top of [db], with fake notifications and a
/// fixed "now".
SettingsCubit buildSettingsCubit(
  AppDatabase db,
  FakeReminderScheduler reminders,
  DateTime now,
) {
  final profiles = ProfileRepositoryImpl(ProfileLocalDataSourceImpl(db));
  final transactions = TransactionRepositoryImpl(
    TransactionLocalDataSourceImpl(db),
  );
  return SettingsCubit(
    watchProfile: WatchProfile(profiles),
    saveProfile: SaveProfile(profiles),
    syncReminder: SyncReminder(reminders),
    reminders: reminders,
    getSavingStreak: GetSavingStreak(transactions),
    clock: () => now,
  );
}
