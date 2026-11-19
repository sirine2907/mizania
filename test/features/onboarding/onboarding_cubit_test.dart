import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:mizania/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:mizania/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mizania/features/profile/domain/entities/user_profile.dart';

import '../../helpers/fake_reminder_scheduler.dart';
import '../../helpers/onboarding_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late FakeReminderScheduler reminders;

  setUp(() {
    db = createTestDatabase();
    reminders = FakeReminderScheduler();
  });

  tearDown(() => db.close());

  Future<UserProfile?> savedProfile() {
    return ProfileRepositoryImpl(
      ProfileLocalDataSourceImpl(db),
    ).watchProfile().first;
  }

  test('starts on the name step with payday 27 and the reminder on', () {
    final cubit = buildOnboardingCubit(db, reminders);

    expect(cubit.state.step, 0);
    expect(cubit.state.paydayDay, 27);
    expect(cubit.state.reminderEnabled, isTrue);
    expect(cubit.state.canContinue, isFalse, reason: 'no name yet');
    cubit.close();
  });

  test('cannot leave the payday step without an income', () async {
    final cubit = buildOnboardingCubit(db, reminders)..nameChanged('Yasmine');
    await cubit.next();
    expect(cubit.state.step, 1);

    await cubit.next();
    expect(cubit.state.step, 1);

    cubit.incomeChanged(1800);
    await cubit.next();
    expect(cubit.state.step, 2);
    await cubit.close();
  });

  test('finishing saves the profile and schedules the reminder', () async {
    final cubit = buildOnboardingCubit(db, reminders)
      ..nameChanged('Yasmine')
      ..paydaySelected(25)
      ..incomeChanged(1800)
      ..reminderTimeSelected(20 * 60);
    await cubit.next();
    await cubit.next();
    await cubit.next();

    expect(cubit.state.status, OnboardingStatus.done);
    expect(
      await savedProfile(),
      const UserProfile(
        name: 'Yasmine',
        paydayDay: 25,
        monthlyIncome: 1800000,
        reminderEnabled: true,
        reminderMinutes: 20 * 60,
      ),
    );
    expect(reminders.scheduledMinutes, 20 * 60);
    await cubit.close();
  });

  test(
    'refused notifications save the profile with the reminder off',
    () async {
      reminders.permissionGranted = false;
      final cubit = buildOnboardingCubit(db, reminders)
        ..nameChanged('Yasmine')
        ..incomeChanged(1800);

      await cubit.finish();

      expect(cubit.state.notificationsRefused, isTrue);
      expect((await savedProfile())!.reminderEnabled, isFalse);
      expect(reminders.scheduledMinutes, isNull);
      await cubit.close();
    },
  );

  test('skip goes through every step and saves without a reminder', () async {
    final cubit = buildOnboardingCubit(db, reminders);

    await cubit.skip();
    expect(cubit.state.step, 1);
    await cubit.skip();
    expect(cubit.state.step, 2);
    await cubit.skip();

    final profile = (await savedProfile())!;
    expect(profile.name, '');
    expect(profile.paydayDay, 27);
    expect(profile.reminderEnabled, isFalse);
    await cubit.close();
  });

  test('back returns to the previous step and keeps what was typed', () async {
    final cubit = buildOnboardingCubit(db, reminders)..nameChanged('Yasmine');
    await cubit.next();

    cubit.back();

    expect(cubit.state.step, 0);
    expect(cubit.state.name, 'Yasmine');
    await cubit.close();
  });
}
