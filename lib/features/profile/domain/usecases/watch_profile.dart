import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

class WatchProfile {
  final ProfileRepository repository;

  WatchProfile(this.repository);

  Stream<UserProfile?> call() => repository.watchProfile();
}
