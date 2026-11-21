import '../entities/category.dart';
import '../entities/transaction.dart';

abstract class TransactionRepository {
  /// Transactions with `from <= date < to`, oldest first. Emits again
  /// every time something is added or deleted.
  Stream<List<Transaction>> watchBetween(DateTime from, DateTime to);

  /// Categories of one kind, in the order they show up in Quick add.
  Future<List<Category>> getCategories(CategoryKind kind);

  /// Saves a new transaction and returns it with its id.
  Future<Transaction> add({
    required String title,
    required Category category,
    required int amount,
    required DateTime date,
    String? emoji,
  });

  /// Saves new values for an existing transaction (same id).
  Future<void> update(Transaction transaction);

  Future<void> delete(int id);

  /// Puts back a deleted transaction with the same id (used by undo).
  Future<void> restore(Transaction transaction);
}
