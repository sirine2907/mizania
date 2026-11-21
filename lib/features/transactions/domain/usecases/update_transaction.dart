import '../entities/category.dart';
import '../entities/transaction.dart';
import '../repositories/transaction_repository.dart';

class UpdateTransaction {
  final TransactionRepository repository;

  UpdateTransaction(this.repository);

  /// Same rules as AddTransaction: [amount] is positive and the sign comes
  /// from the category. Returns the saved transaction.
  Future<Transaction> call({
    required Transaction original,
    required Category category,
    required int amount,
    required DateTime date,
    String title = '',
  }) async {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'must be more than 0');
    }

    final cleanTitle = title.trim();
    final signed = category.kind == CategoryKind.expense ? -amount : amount;
    // A louage keeps its 🚐, but not if it's moved to another category
    final emoji = category.id == original.category.id ? original.emoji : null;

    final updated = Transaction(
      id: original.id,
      title: cleanTitle.isEmpty ? category.name : cleanTitle,
      category: category,
      amount: signed,
      date: date,
      emoji: emoji,
    );
    await repository.update(updated);
    return updated;
  }
}
