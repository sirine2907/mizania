import '../../domain/entities/debt.dart';
import '../../domain/repositories/kredi_repository.dart';
import '../datasources/kredi_local_data_source.dart';

class KrediRepositoryImpl implements KrediRepository {
  final KrediLocalDataSource localDataSource;

  KrediRepositoryImpl(this.localDataSource);

  @override
  Stream<List<Debt>> watchUnpaid(DebtDirection direction) {
    return localDataSource.watchUnpaid(direction);
  }

  @override
  Future<int> add(Debt debt) => localDataSource.add(debt);

  @override
  Future<void> update(Debt debt) => localDataSource.update(debt);

  @override
  Future<void> setPaidAt(int id, DateTime? paidAt) {
    return localDataSource.setPaidAt(id, paidAt);
  }

  @override
  Future<void> delete(int id) => localDataSource.delete(id);
}
