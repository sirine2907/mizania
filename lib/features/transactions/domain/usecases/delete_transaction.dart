import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

class DeleteTransaction {
  final TransactionRepository repository;

  DeleteTransaction(this.repository);

  Future<void> call(int id) => repository.delete(id);
}

class RestoreTransaction {
  final TransactionRepository repository;

  RestoreTransaction(this.repository);

  Future<void> call(Transaction transaction) => repository.restore(transaction);
}
