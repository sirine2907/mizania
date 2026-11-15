import '../entities/category.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

class AddTransaction {
  final TransactionRepository repository;

  AddTransaction(this.repository);

  /// [amount] is what the user typed, always positive. The sign comes from
  /// the category: expenses are saved negative, income positive.
  Future<Transaction> call({
    required Category category,
    required int amount,
    required DateTime date,
    String title = '',
  }) {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'must be more than 0');
    }

    final cleanTitle = title.trim();
    final signed = category.kind == CategoryKind.expense ? -amount : amount;

    return repository.add(
      title: cleanTitle.isEmpty ? category.name : cleanTitle,
      category: category,
      amount: signed,
      date: date,
    );
  }
}
