import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_local_data_source.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileLocalDataSource localDataSource;

  ProfileRepositoryImpl(this.localDataSource);

  @override
  Stream<UserProfile?> watchProfile() => localDataSource.watchProfile();

  @override
  Future<void> saveProfile(UserProfile profile) {
    return localDataSource.saveProfile(profile);
  }
}
