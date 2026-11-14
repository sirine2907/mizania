import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:mizania/core/database/app_database.dart';

/// Fresh in-memory database, with the default categories already in it.
AppDatabase createTestDatabase() {
  return AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
}
