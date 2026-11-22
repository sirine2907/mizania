import '../../../../core/database/app_database.dart';

abstract class BudgetLocalDataSource {
  Stream<Map<String, int>> watchLimits();

  Future<void> setLimit(String categoryId, int limit);

  Future<void> remove(String categoryId);
}

class BudgetLocalDataSourceImpl implements BudgetLocalDataSource {
  final AppDatabase db;

  BudgetLocalDataSourceImpl(this.db);

  @override
  Stream<Map<String, int>> watchLimits() {
    return db.select(db.budgets).watch().map((records) {
      return {
        for (final record in records) record.categoryId: record.limitAmount,
      };
    });
  }

  @override
  Future<void> setLimit(String categoryId, int limit) async {
    await db
        .into(db.budgets)
        .insertOnConflictUpdate(
          BudgetsCompanion.insert(categoryId: categoryId, limitAmount: limit),
        );
  }

  @override
  Future<void> remove(String categoryId) async {
    await (db.delete(
      db.budgets,
    )..where((b) => b.categoryId.equals(categoryId))).go();
  }
}
