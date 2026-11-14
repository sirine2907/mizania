import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'default_categories.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Profiles, Categories, Transactions])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The real database file on the phone.
  factory AppDatabase.open() {
    return AppDatabase(driftDatabase(name: 'mizania'));
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (migrator) async {
        await migrator.createAll();
        await insertDefaultCategories(this);
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}
