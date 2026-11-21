import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

class WatchTransactions {
  final TransactionRepository repository;

  WatchTransactions(this.repository);

  /// Transactions with `from <= date < to`, oldest first.
  Stream<List<Transaction>> call(DateTime from, DateTime to) {
    return repository.watchBetween(from, to);
  }
}
