import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:mizania/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mizania/features/profile/domain/entities/user_profile.dart';
import 'package:mizania/features/profile/domain/usecases/save_profile.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late ProfileRepositoryImpl repository;

  setUp(() {
    db = createTestDatabase();
    repository = ProfileRepositoryImpl(ProfileLocalDataSourceImpl(db));
  });

  tearDown(() => db.close());

  const yasmine = UserProfile(
    name: 'Yasmine',
    paydayDay: 27,
    monthlyIncome: 1800000,
    reminderEnabled: true,
    reminderMinutes: 21 * 60,
  );

  test('no profile before onboarding', () async {
    expect(await repository.watchProfile().first, isNull);
  });

  test('saves and reads back the profile', () async {
    await repository.saveProfile(yasmine);

    expect(await repository.watchProfile().first, yasmine);
  });

  test('saving again updates the same single row', () async {
    await repository.saveProfile(yasmine);
    await repository.saveProfile(yasmine.copyWith(paydayDay: 25));

    final rows = await db.select(db.profiles).get();
    expect(rows, hasLength(1));
    expect(rows.single.paydayDay, 25);
  });

  test('SaveProfile trims the name and refuses impossible paydays', () async {
    final save = SaveProfile(repository);

    await save(yasmine.copyWith(name: '  Yasmine  '));
    expect((await repository.watchProfile().first)!.name, 'Yasmine');

    expect(() => save(yasmine.copyWith(paydayDay: 32)), throwsArgumentError);
    expect(
      () => save(yasmine.copyWith(monthlyIncome: -1)),
      throwsArgumentError,
    );
  });
}
