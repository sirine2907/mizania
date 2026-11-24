import '../../domain/repositories/backup_repository.dart';
import '../datasources/backup_local_data_source.dart';

class BackupRepositoryImpl implements BackupRepository {
  final BackupLocalDataSource localDataSource;

  BackupRepositoryImpl(this.localDataSource);

  @override
  Future<Map<String, dynamic>> readAll() => localDataSource.readAll();

  @override
  Future<void> replaceAll(Map<String, dynamic> data) {
    return localDataSource.replaceAll(data);
  }
}
