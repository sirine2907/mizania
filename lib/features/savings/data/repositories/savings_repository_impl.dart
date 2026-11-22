import '../../domain/entities/savings_pot.dart';
import '../../domain/repositories/savings_repository.dart';
import '../datasources/savings_local_data_source.dart';

class SavingsRepositoryImpl implements SavingsRepository {
  final SavingsLocalDataSource localDataSource;

  SavingsRepositoryImpl(this.localDataSource);

  @override
  Stream<List<SavingsPot>> watchPots(PotKind kind) {
    return localDataSource.watchPots(kind);
  }

  @override
  Future<int> add(SavingsPot pot) => localDataSource.add(pot);

  @override
  Future<void> update(SavingsPot pot) => localDataSource.update(pot);

  @override
  Future<void> delete(int id) => localDataSource.delete(id);
}
