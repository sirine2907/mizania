import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  final String name;

  /// Day of the month the salary lands (1 to 31).
  final int paydayDay;

  /// Net monthly salary in millimes.
  final int monthlyIncome;
  final bool reminderEnabled;

  /// Minutes after midnight, 21:00 = 1260.
  final int reminderMinutes;

  const UserProfile({
    required this.name,
    required this.paydayDay,
    required this.monthlyIncome,
    this.reminderEnabled = false,
    this.reminderMinutes = defaultReminderMinutes,
  });

  static const int defaultPaydayDay = 27;
  static const int defaultReminderMinutes = 21 * 60;

  UserProfile copyWith({
    String? name,
    int? paydayDay,
    int? monthlyIncome,
    bool? reminderEnabled,
    int? reminderMinutes,
  }) {
    return UserProfile(
      name: name ?? this.name,
      paydayDay: paydayDay ?? this.paydayDay,
      monthlyIncome: monthlyIncome ?? this.monthlyIncome,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    );
  }

  @override
  List<Object?> get props => [
        name,
        paydayDay,
        monthlyIncome,
        reminderEnabled,
        reminderMinutes,
      ];
}
