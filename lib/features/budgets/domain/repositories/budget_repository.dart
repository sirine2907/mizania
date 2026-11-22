abstract class BudgetRepository {
  /// Category id -> monthly limit in millimes. Emits again on every change.
  Stream<Map<String, int>> watchLimits();

  /// Adds or replaces the limit of a category.
  Future<void> setLimit(String categoryId, int limit);

  Future<void> remove(String categoryId);
}
