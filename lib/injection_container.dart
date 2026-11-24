import 'package:get_it/get_it.dart';

import 'core/database/app_database.dart';
import 'core/files/file_share.dart';
import 'core/notifications/reminder_scheduler.dart';
import 'features/backup/data/datasources/backup_local_data_source.dart';
import 'features/backup/data/repositories/backup_repository_impl.dart';
import 'features/backup/domain/repositories/backup_repository.dart';
import 'features/backup/domain/usecases/backup_usecases.dart';
import 'features/backup/presentation/backup_cubit.dart';
import 'features/budgets/data/datasources/budget_local_data_source.dart';
import 'features/budgets/data/repositories/budget_repository_impl.dart';
import 'features/budgets/domain/repositories/budget_repository.dart';
import 'features/budgets/domain/usecases/set_budget.dart';
import 'features/budgets/domain/usecases/watch_budgets.dart';
import 'features/budgets/presentation/bloc/budgets_bloc.dart';
import 'features/home/domain/usecases/watch_home_overview.dart';
import 'features/home/presentation/bloc/home_bloc.dart';
import 'features/kredi/data/datasources/kredi_local_data_source.dart';
import 'features/kredi/data/repositories/kredi_repository_impl.dart';
import 'features/kredi/domain/repositories/kredi_repository.dart';
import 'features/kredi/domain/usecases/kredi_usecases.dart';
import 'features/kredi/presentation/cubit/kredi_cubit.dart';
import 'features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'features/profile/data/datasources/profile_local_data_source.dart';
import 'features/profile/data/repositories/profile_repository_impl.dart';
import 'features/profile/domain/repositories/profile_repository.dart';
import 'features/profile/domain/usecases/save_profile.dart';
import 'features/profile/domain/usecases/sync_reminder.dart';
import 'features/profile/domain/usecases/watch_profile.dart';
import 'features/profile/presentation/cubit/session_cubit.dart';
import 'features/savings/data/datasources/savings_local_data_source.dart';
import 'features/savings/data/repositories/savings_repository_impl.dart';
import 'features/savings/domain/entities/savings_pot.dart';
import 'features/savings/domain/repositories/savings_repository.dart';
import 'features/savings/domain/usecases/savings_usecases.dart';
import 'features/savings/presentation/cubit/pots_cubit.dart';
import 'features/settings/domain/usecases/get_saving_streak.dart';
import 'features/settings/presentation/cubit/settings_cubit.dart';
import 'features/stats/domain/usecases/watch_stats.dart';
import 'features/stats/presentation/bloc/stats_bloc.dart';
import 'features/transactions/data/datasources/transaction_local_data_source.dart';
import 'features/transactions/data/repositories/transaction_repository_impl.dart';
import 'features/transactions/domain/repositories/transaction_repository.dart';
import 'features/transactions/domain/usecases/add_transaction.dart';
import 'features/transactions/domain/usecases/delete_transaction.dart';
import 'features/transactions/domain/entities/transaction.dart';
import 'features/transactions/domain/usecases/get_categories.dart';
import 'features/transactions/domain/usecases/update_transaction.dart';
import 'features/transactions/domain/usecases/watch_transactions.dart';
import 'features/transactions/presentation/history/history_cubit.dart';
import 'features/transactions/presentation/quick_add/cubit/quick_add_cubit.dart';

final sl = GetIt.instance;

/// Tests pass their own in-memory [database], a fake [reminders] and
/// fake [files].
Future<void> initDependencies({
  AppDatabase? database,
  ReminderScheduler? reminders,
  FileShare? files,
}) async {
  // Core
  sl.registerLazySingleton<AppDatabase>(() => database ?? AppDatabase.open());
  sl.registerLazySingleton<ReminderScheduler>(
    () => reminders ?? LocalReminderScheduler(),
  );
  sl.registerLazySingleton<FileShare>(() => files ?? PlatformFileShare());

  // Profile
  sl.registerLazySingleton<ProfileLocalDataSource>(
    () => ProfileLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => WatchProfile(sl()));
  sl.registerLazySingleton(() => SaveProfile(sl()));
  sl.registerLazySingleton(() => SyncReminder(sl()));
  sl.registerFactory(() => SessionCubit(watchProfile: sl()));
  sl.registerFactory(
    () =>
        OnboardingCubit(saveProfile: sl(), syncReminder: sl(), reminders: sl()),
  );

  // Transactions
  sl.registerLazySingleton<TransactionLocalDataSource>(
    () => TransactionLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<TransactionRepository>(
    () => TransactionRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => AddTransaction(sl()));
  sl.registerLazySingleton(() => DeleteTransaction(sl()));
  sl.registerLazySingleton(() => RestoreTransaction(sl()));
  sl.registerLazySingleton(() => UpdateTransaction(sl()));
  sl.registerLazySingleton(() => WatchTransactions(sl()));
  sl.registerFactory(
    () => HistoryCubit(
      watchProfile: sl(),
      watchTransactions: sl(),
      deleteTransaction: sl(),
      restoreTransaction: sl(),
    ),
  );
  sl.registerLazySingleton(() => GetCategories(sl()));
  // param1 = category picked from a Home chip, param2 = transaction to edit
  sl.registerFactoryParam<QuickAddCubit, String?, Transaction?>(
    (categoryId, editing) => QuickAddCubit(
      getCategories: sl(),
      addTransaction: sl(),
      updateTransaction: sl(),
      deleteTransaction: sl(),
      initialCategoryId: categoryId,
      editing: editing,
    ),
  );

  // Home
  sl.registerLazySingleton(
    () => WatchHomeOverview(profiles: sl(), transactions: sl()),
  );
  sl.registerFactory(
    () => HomeBloc(
      watchHomeOverview: sl(),
      deleteTransaction: sl(),
      restoreTransaction: sl(),
    ),
  );
  // Budgets
  sl.registerLazySingleton<BudgetLocalDataSource>(
    () => BudgetLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<BudgetRepository>(() => BudgetRepositoryImpl(sl()));
  sl.registerLazySingleton(
    () => WatchBudgets(profiles: sl(), transactions: sl(), budgets: sl()),
  );
  sl.registerLazySingleton(() => SetBudget(sl()));
  sl.registerLazySingleton(() => RemoveBudget(sl()));
  sl.registerFactory(
    () => BudgetsBloc(watchBudgets: sl(), setBudget: sl(), removeBudget: sl()),
  );

  // Savings goals and seasonal budgets
  sl.registerLazySingleton<SavingsLocalDataSource>(
    () => SavingsLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<SavingsRepository>(
    () => SavingsRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => WatchPots(sl()));
  sl.registerLazySingleton(() => SavePot(sl()));
  sl.registerLazySingleton(() => MoveMoney(sl()));
  sl.registerLazySingleton(() => DeletePot(sl()));
  // param1 = goals or seasonal budgets
  sl.registerFactoryParam<PotsCubit, PotKind, void>(
    (kind, _) => PotsCubit(
      kind: kind,
      watchPots: sl(),
      savePot: sl(),
      moveMoney: sl(),
      deletePot: sl(),
    ),
  );

  // Kredi
  sl.registerLazySingleton<KrediLocalDataSource>(
    () => KrediLocalDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<KrediRepository>(() => KrediRepositoryImpl(sl()));
  sl.registerLazySingleton(() => WatchKredi(sl()));
  sl.registerLazySingleton(() => SaveDebt(sl()));
  sl.registerLazySingleton(() => MarkDebtPaid(sl()));
  sl.registerLazySingleton(() => DeleteDebt(sl()));
  sl.registerFactory(
    () => KrediCubit(
      watchKredi: sl(),
      saveDebt: sl(),
      markDebtPaid: sl(),
      deleteDebt: sl(),
    ),
  );

  // Stats
  sl.registerLazySingleton(
    () => WatchStats(profiles: sl(), transactions: sl()),
  );
  sl.registerFactory(() => StatsBloc(watchStats: sl()));

  // Backup & export
  sl.registerLazySingleton(() => BackupLocalDataSource(sl()));
  sl.registerLazySingleton<BackupRepository>(() => BackupRepositoryImpl(sl()));
  sl.registerLazySingleton(() => CreateBackup(sl()));
  sl.registerLazySingleton(() => RestoreBackup(sl()));
  sl.registerLazySingleton(() => ExportTransactionsCsv(sl()));
  sl.registerFactory(
    () => BackupCubit(
      createBackup: sl(),
      restoreBackup: sl(),
      exportCsv: sl(),
      files: sl(),
      watchProfile: sl(),
      syncReminder: sl(),
    ),
  );

  // Settings (the Me tab)
  sl.registerLazySingleton(() => GetSavingStreak(sl()));
  sl.registerFactory(
    () => SettingsCubit(
      watchProfile: sl(),
      saveProfile: sl(),
      syncReminder: sl(),
      reminders: sl(),
      getSavingStreak: sl(),
    ),
  );
}
