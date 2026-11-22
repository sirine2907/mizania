import '../../domain/repositories/budget_repository.dart';
import '../datasources/budget_local_data_source.dart';

class BudgetRepositoryImpl implements BudgetRepository {
  final BudgetLocalDataSource localDataSource;

  BudgetRepositoryImpl(this.localDataSource);

  @override
  Stream<Map<String, int>> watchLimits() => localDataSource.watchLimits();

  @override
  Future<void> setLimit(String categoryId, int limit) {
    return localDataSource.setLimit(categoryId, limit);
  }

  @override
  Future<void> remove(String categoryId) => localDataSource.remove(categoryId);
}
