part of 'settings_cubit.dart';

sealed class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

class SettingsLoading extends SettingsState {
  const SettingsLoading();
}

class SettingsReady extends SettingsState {
  final UserProfile profile;

  /// Pay months in a row that ended with money left.
  final int savingStreak;

  const SettingsReady({required this.profile, required this.savingStreak});

  @override
  List<Object?> get props => [profile, savingStreak];
}
