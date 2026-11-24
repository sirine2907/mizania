import 'package:equatable/equatable.dart';

/// theyOwe: I lent the money. iOwe: I borrowed it.
enum DebtDirection { theyOwe, iOwe }

class Debt extends Equatable {
  /// 0 for a debt that isn't saved yet.
  final int id;
  final String person;

  /// What it was for: "Concert tickets". Can be empty.
  final String note;

  /// Millimes, always positive.
  final int amount;
  final DebtDirection direction;
  final DateTime date;
  final DateTime? paidAt;

  const Debt({
    this.id = 0,
    required this.person,
    this.note = '',
    required this.amount,
    required this.direction,
    required this.date,
    this.paidAt,
  });

  bool get isPaid => paidAt != null;

  Debt copyWith({
    int? id,
    String? person,
    String? note,
    int? amount,
    DebtDirection? direction,
    DateTime? date,
  }) {
    return Debt(
      id: id ?? this.id,
      person: person ?? this.person,
      note: note ?? this.note,
      amount: amount ?? this.amount,
      direction: direction ?? this.direction,
      date: date ?? this.date,
      paidAt: paidAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    person,
    note,
    amount,
    direction,
    date,
    paidAt,
  ];
}

/// The unpaid debts of one direction, for the card at the top of Kredi.
class KrediSummary extends Equatable {
  final DebtDirection direction;

  /// Oldest first.
  final List<Debt> debts;

  const KrediSummary({required this.direction, required this.debts});

  int get total => debts.fold(0, (sum, debt) => sum + debt.amount);

  /// Different names, not counting case or spaces ("Amine" twice is 1).
  int get peopleCount {
    return debts.map((d) => d.person.trim().toLowerCase()).toSet().length;
  }

  /// Days since the oldest unpaid one, null when there's none.
  int? oldestDays(DateTime now) {
    if (debts.isEmpty) return null;
    var oldest = debts.first.date;
    for (final debt in debts) {
      if (debt.date.isBefore(oldest)) oldest = debt.date;
    }
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(oldest.year, oldest.month, oldest.day);
    return (today.difference(day).inHours / 24).round();
  }

  @override
  List<Object?> get props => [direction, debts];
}
