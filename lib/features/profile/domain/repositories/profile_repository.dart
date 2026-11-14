import '../entities/user_profile.dart';

abstract class ProfileRepository {
  /// Emits null until onboarding is done.
  Stream<UserProfile?> watchProfile();

  Future<void> saveProfile(UserProfile profile);
}
