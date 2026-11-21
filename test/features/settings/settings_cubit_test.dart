import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:mizania/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mizania/features/profile/domain/entities/user_profile.dart';
import 'package:mizania/features/settings/presentation/cubit/settings_cubit.dart';

import '../../helpers/fake_reminder_scheduler.dart';
import '../../helpers/settings_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late FakeReminderScheduler reminders;
  late ProfileRepositoryImpl profiles;

  final now = DateTime(2025, 10, 30);

  setUp(() async {
    db = createTestDatabase();
    reminders = FakeReminderScheduler();
    profiles = ProfileRepositoryImpl(ProfileLocalDataSourceImpl(db));
    await profiles.saveProfile(
      const UserProfile(name: 'Yasmine', paydayDay: 27, monthlyIncome: 1800000),
    );
  });

  tearDown(() => db.close());

  /// Waits until the cubit shows a profile matching [test]. Checks the
  /// current state first, it may already be there.
  Future<void> waitFor(
    SettingsCubit cubit,
    bool Function(SettingsReady state) test,
  ) async {
    bool matches(SettingsState s) => s is SettingsReady && test(s);
    if (matches(cubit.state)) return;
    await cubit.stream.firstWhere(matches);
  }

  Future<SettingsCubit> startedCubit() async {
    final cubit = buildSettingsCubit(db, reminders, now)..start();
    await waitFor(cubit, (_) => true);
    return cubit;
  }

  Future<UserProfile> saved() async => (await profiles.watchProfile().first)!;

  test('shows the saved profile', () async {
    final cubit = await startedCubit();

    final state = cubit.state as SettingsReady;
    expect(state.profile.name, 'Yasmine');
    expect(state.savingStreak, 0);
    await cubit.close();
  });

  test('saves a new payday, salary and name', () async {
    final cubit = await startedCubit();

    await cubit.paydayChanged(25);
    await waitFor(cubit, (s) => s.profile.paydayDay == 25);
    await cubit.incomeChanged(2100000);
    await waitFor(cubit, (s) => s.profile.monthlyIncome == 2100000);
    await cubit.nameChanged('  Yasmine B. ');

    final profile = await saved();
    expect(profile.paydayDay, 25);
    expect(profile.monthlyIncome, 2100000);
    expect(profile.name, 'Yasmine B.');
    await cubit.close();
  });

  test('turning the reminder on schedules it', () async {
    final cubit = await startedCubit();

    expect(await cubit.reminderToggled(true), isTrue);

    expect((await saved()).reminderEnabled, isTrue);
    expect(reminders.scheduledMinutes, 21 * 60);
    await cubit.close();
  });

  test('stays off when notifications are refused', () async {
    reminders.permissionGranted = false;
    final cubit = await startedCubit();

    expect(await cubit.reminderToggled(true), isFalse);

    expect((await saved()).reminderEnabled, isFalse);
    expect(reminders.scheduledMinutes, isNull);
    await cubit.close();
  });

  test('a new reminder time is scheduled right away', () async {
    final cubit = await startedCubit();
    await cubit.reminderToggled(true);
    await waitFor(cubit, (s) => s.profile.reminderEnabled);

    await cubit.reminderTimeChanged(20 * 60 + 30);

    expect(reminders.scheduledMinutes, 20 * 60 + 30);
    expect((await saved()).reminderMinutes, 20 * 60 + 30);
    await cubit.close();
  });
}
