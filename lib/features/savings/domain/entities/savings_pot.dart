import 'package:equatable/equatable.dart';

import '../../../transactions/domain/entities/category.dart';

/// A goal has a deadline, a seasonal budget has a start date and a length.
enum PotKind { goal, seasonal }

/// Money put aside little by little until it reaches [target].
class SavingsPot extends Equatable {
  /// 0 for a pot that isn't saved yet.
  final int id;
  final PotKind kind;
  final String name;
  final String emoji;
  final CategoryTone tone;

  /// Millimes.
  final int target;

  /// Millimes.
  final int saved;

  /// Goal: the deadline. Seasonal: the day it starts. Can be empty.
  final DateTime? date;

  /// Seasonal only: how many days it lasts.
  final int? days;

  /// When [saved] first reached [target].
  final DateTime? reachedAt;

  const SavingsPot({
    this.id = 0,
    required this.kind,
    required this.name,
    required this.emoji,
    required this.tone,
    required this.target,
    this.saved = 0,
    this.date,
    this.days,
    this.reachedAt,
  });

  bool get isReached => saved >= target;

  double get ratio => target <= 0 ? 0 : (saved / target).clamp(0.0, 1.0);

  /// Rounded like Figma (320 of 900 is 36%), but never 100% before it's
  /// really there.
  int get percent {
    if (target <= 0) return 0;
    final rounded = (saved * 100 / target).round();
    if (!isReached && rounded >= 100) return 99;
    return rounded;
  }

  int get missing => saved >= target ? 0 : target - saved;

  /// Whole months between [reachedAt] and the deadline, for "3 months
  /// early". 0 when it wasn't early or there's no deadline.
  int get monthsEarly {
    final reached = reachedAt;
    final deadline = date;
    if (reached == null || deadline == null) return 0;
    var months =
        (deadline.year - reached.year) * 12 + deadline.month - reached.month;
    if (deadline.day < reached.day) months--;
    return months < 0 ? 0 : months;
  }

  SavingsPot copyWith({
    int? id,
    String? name,
    String? emoji,
    CategoryTone? tone,
    int? target,
    int? saved,
    DateTime? date,
    int? days,
    DateTime? reachedAt,
    bool clearDate = false,
    bool clearDays = false,
    bool clearReachedAt = false,
  }) {
    return SavingsPot(
      id: id ?? this.id,
      kind: kind,
      name: name ?? this.name,
      emoji: emoji ?? this.emoji,
      tone: tone ?? this.tone,
      target: target ?? this.target,
      saved: saved ?? this.saved,
      date: clearDate ? null : (date ?? this.date),
      days: clearDays ? null : (days ?? this.days),
      reachedAt: clearReachedAt ? null : (reachedAt ?? this.reachedAt),
    );
  }

  @override
  List<Object?> get props => [
    id,
    kind,
    name,
    emoji,
    tone,
    target,
    saved,
    date,
    days,
    reachedAt,
  ];
}
