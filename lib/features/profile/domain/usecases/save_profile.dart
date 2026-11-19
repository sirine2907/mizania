import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

class SaveProfile {
  final ProfileRepository repository;

  SaveProfile(this.repository);

  Future<void> call(UserProfile profile) {
    if (profile.paydayDay < 1 || profile.paydayDay > 31) {
      throw ArgumentError.value(
        profile.paydayDay,
        'paydayDay',
        'must be 1 to 31',
      );
    }
    if (profile.monthlyIncome < 0) {
      throw ArgumentError.value(
        profile.monthlyIncome,
        'monthlyIncome',
        'must be positive',
      );
    }
    return repository.saveProfile(profile.copyWith(name: profile.name.trim()));
  }
}
