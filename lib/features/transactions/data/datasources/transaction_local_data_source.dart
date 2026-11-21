import 'package:drift/drift.dart';

import '../../../../core/database/app_database.dart';
import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart' as domain;

abstract class TransactionLocalDataSource {
  Stream<List<domain.Transaction>> watchBetween(DateTime from, DateTime to);

  Future<List<Category>> getCategories(CategoryKind kind);

  Future<int> insert({
    int? id,
    required String title,
    required String categoryId,
    required int amount,
    required DateTime date,
    String? emoji,
  });

  Future<void> update(domain.Transaction transaction);

  Future<void> delete(int id);
}

class TransactionLocalDataSourceImpl implements TransactionLocalDataSource {
  final AppDatabase db;

  TransactionLocalDataSourceImpl(this.db);

  @override
  Stream<List<domain.Transaction>> watchBetween(DateTime from, DateTime to) {
    final query =
        db.select(db.transactions).join([
            innerJoin(
              db.categories,
              db.categories.id.equalsExp(db.transactions.categoryId),
            ),
          ])
          ..where(
            db.transactions.date.isBiggerOrEqualValue(from) &
                db.transactions.date.isSmallerThanValue(to),
          )
          ..orderBy([
            OrderingTerm.asc(db.transactions.date),
            OrderingTerm.asc(db.transactions.id),
          ]);

    return query.watch().map((rows) {
      return rows.map((row) {
        return _toTransaction(
          row.readTable(db.transactions),
          row.readTable(db.categories),
        );
      }).toList();
    });
  }

  @override
  Future<List<Category>> getCategories(CategoryKind kind) async {
    final query = db.select(db.categories)
      ..where((c) => c.kind.equals(kind.name))
      ..orderBy([(c) => OrderingTerm.asc(c.position)]);
    final records = await query.get();
    return records.map(_toCategory).toList();
  }

  @override
  Future<int> insert({
    int? id,
    required String title,
    required String categoryId,
    required int amount,
    required DateTime date,
    String? emoji,
  }) {
    return db
        .into(db.transactions)
        .insert(
          TransactionsCompanion.insert(
            id: id == null ? const Value.absent() : Value(id),
            title: title,
            categoryId: categoryId,
            amount: amount,
            date: date,
            emoji: Value(emoji),
          ),
        );
  }

  @override
  Future<void> update(domain.Transaction transaction) async {
    await (db.update(
      db.transactions,
    )..where((t) => t.id.equals(transaction.id))).write(
      TransactionsCompanion(
        title: Value(transaction.title),
        categoryId: Value(transaction.category.id),
        amount: Value(transaction.amount),
        date: Value(transaction.date),
        emoji: Value(transaction.emoji),
      ),
    );
  }

  @override
  Future<void> delete(int id) async {
    await (db.delete(db.transactions)..where((t) => t.id.equals(id))).go();
  }

  Category _toCategory(CategoryRecord record) {
    return Category(
      id: record.id,
      name: record.name,
      emoji: record.emoji,
      tone: CategoryTone.values.byName(record.tone),
      kind: CategoryKind.values.byName(record.kind),
    );
  }

  domain.Transaction _toTransaction(
    TransactionRecord record,
    CategoryRecord category,
  ) {
    return domain.Transaction(
      id: record.id,
      title: record.title,
      category: _toCategory(category),
      amount: record.amount,
      date: record.date,
      emoji: record.emoji,
    );
  }
}
