import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:mizania/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mizania/features/profile/domain/entities/user_profile.dart';

void main() {
  test('a phone on version 1 gets the new tables and keeps its data', () async {
    final folder = await Directory.systemTemp.createTemp('mizania_db');
    addTearDown(() => folder.delete(recursive: true));
    final file = File('${folder.path}/mizania.sqlite');

    // Make a database, then turn it back into what version 1 looked like
    var db = AppDatabase(NativeDatabase(file));
    await ProfileRepositoryImpl(ProfileLocalDataSourceImpl(db)).saveProfile(
      const UserProfile(name: 'Yasmine', paydayDay: 27, monthlyIncome: 1800000),
    );
    await db.customStatement('DROP TABLE budgets');
    await db.customStatement('DROP TABLE savings_pots');
    await db.customStatement('DROP TABLE debts');
    await db.customStatement('PRAGMA user_version = 1');
    await db.close();

    db = AppDatabase(NativeDatabase(file));

    expect(await db.select(db.budgets).get(), isEmpty);
    expect(await db.select(db.savingsPots).get(), isEmpty);
    expect(await db.select(db.debts).get(), isEmpty);
    final profile = await ProfileRepositoryImpl(
      ProfileLocalDataSourceImpl(db),
    ).watchProfile().first;
    expect(profile!.name, 'Yasmine');
    await db.close();
  });
}
