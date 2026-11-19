part of 'onboarding_cubit.dart';

enum OnboardingStatus { editing, saving, done, failure }

class OnboardingState extends Equatable {
  static const int stepCount = 3;

  /// 0 = name, 1 = payday and income, 2 = reminder.
  final int step;
  final String name;
  final int paydayDay;

  /// Whole dinars as typed, 0 while empty.
  final int incomeDinars;
  final bool reminderEnabled;
  final int reminderMinutes;
  final OnboardingStatus status;

  /// The reminder was on but the phone refused notifications.
  final bool notificationsRefused;

  const OnboardingState({
    this.step = 0,
    this.name = '',
    this.paydayDay = UserProfile.defaultPaydayDay,
    this.incomeDinars = 0,
    this.reminderEnabled = true,
    this.reminderMinutes = UserProfile.defaultReminderMinutes,
    this.status = OnboardingStatus.editing,
    this.notificationsRefused = false,
  });

  bool get isLastStep => step == stepCount - 1;

  bool get canContinue {
    if (status == OnboardingStatus.saving) return false;
    switch (step) {
      case 0:
        return name.trim().isNotEmpty;
      case 1:
        return incomeDinars > 0;
      default:
        return true;
    }
  }

  OnboardingState copyWith({
    int? step,
    String? name,
    int? paydayDay,
    int? incomeDinars,
    bool? reminderEnabled,
    int? reminderMinutes,
    OnboardingStatus? status,
    bool? notificationsRefused,
  }) {
    return OnboardingState(
      step: step ?? this.step,
      name: name ?? this.name,
      paydayDay: paydayDay ?? this.paydayDay,
      incomeDinars: incomeDinars ?? this.incomeDinars,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
      status: status ?? this.status,
      notificationsRefused: notificationsRefused ?? this.notificationsRefused,
    );
  }

  @override
  List<Object?> get props => [
    step,
    name,
    paydayDay,
    incomeDinars,
    reminderEnabled,
    reminderMinutes,
    status,
    notificationsRefused,
  ];
}
