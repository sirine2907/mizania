import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'default_categories.dart';
import 'tables.dart';

part 'app_database.g.dart';

@DriftDatabase(tables: [Profiles, Categories, Transactions, Budgets])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  /// The real database file on the phone.
  factory AppDatabase.open() {
    return AppDatabase(driftDatabase(name: 'mizania'));
  }

  // 1: profile, categories, transactions
  // 2: budgets
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (migrator) async {
        await migrator.createAll();
        await insertDefaultCategories(this);
      },
      // Phones that already have the app get the new tables here, without
      // losing their data
      onUpgrade: (migrator, from, to) async {
        if (from < 2) await migrator.createTable(budgets);
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
      },
    );
  }
}
