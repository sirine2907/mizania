import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_local_data_source.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionLocalDataSource localDataSource;

  TransactionRepositoryImpl(this.localDataSource);

  @override
  Stream<List<Transaction>> watchBetween(DateTime from, DateTime to) {
    return localDataSource.watchBetween(from, to);
  }

  @override
  Future<List<Category>> getCategories(CategoryKind kind) {
    return localDataSource.getCategories(kind);
  }

  @override
  Future<Transaction> add({
    required String title,
    required Category category,
    required int amount,
    required DateTime date,
    String? emoji,
  }) async {
    final id = await localDataSource.insert(
      title: title,
      categoryId: category.id,
      amount: amount,
      date: date,
      emoji: emoji,
    );
    return Transaction(
      id: id,
      title: title,
      category: category,
      amount: amount,
      date: date,
      emoji: emoji,
    );
  }

  @override
  Future<void> update(Transaction transaction) {
    return localDataSource.update(transaction);
  }

  @override
  Future<void> delete(int id) => localDataSource.delete(id);

  @override
  Future<void> restore(Transaction transaction) async {
    await localDataSource.insert(
      id: transaction.id,
      title: transaction.title,
      categoryId: transaction.category.id,
      amount: transaction.amount,
      date: transaction.date,
      emoji: transaction.emoji,
    );
  }
}
