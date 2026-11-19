import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/user_profile.dart';

abstract class ProfileLocalDataSource {
  Stream<UserProfile?> watchProfile();

  Future<void> saveProfile(UserProfile profile);
}

class ProfileLocalDataSourceImpl implements ProfileLocalDataSource {
  final AppDatabase db;

  ProfileLocalDataSourceImpl(this.db);

  @override
  Stream<UserProfile?> watchProfile() {
    final query = db.select(db.profiles)..where((p) => p.id.equals(1));
    return query.watchSingleOrNull().map((record) {
      if (record == null) return null;
      return _toEntity(record);
    });
  }

  @override
  Future<void> saveProfile(UserProfile profile) async {
    await db
        .into(db.profiles)
        .insertOnConflictUpdate(
          ProfilesCompanion.insert(
            id: const Value(1),
            name: profile.name,
            paydayDay: profile.paydayDay,
            monthlyIncome: profile.monthlyIncome,
            reminderEnabled: Value(profile.reminderEnabled),
            reminderMinutes: Value(profile.reminderMinutes),
          ),
        );
  }

  UserProfile _toEntity(ProfileRecord record) {
    return UserProfile(
      name: record.name,
      paydayDay: record.paydayDay,
      monthlyIncome: record.monthlyIncome,
      reminderEnabled: record.reminderEnabled,
      reminderMinutes: record.reminderMinutes,
    );
  }
}
