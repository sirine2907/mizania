import '../repositories/budget_repository.dart';

class SetBudget {
  final BudgetRepository repository;

  SetBudget(this.repository);

  /// [limit] in millimes, more than 0.
  Future<void> call(String categoryId, int limit) {
    if (limit <= 0) {
      throw ArgumentError.value(limit, 'limit', 'must be more than 0');
    }
    return repository.setLimit(categoryId, limit);
  }
}

class RemoveBudget {
  final BudgetRepository repository;

  RemoveBudget(this.repository);

  Future<void> call(String categoryId) => repository.remove(categoryId);
}
