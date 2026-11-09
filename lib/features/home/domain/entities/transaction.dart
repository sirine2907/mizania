import 'package:equatable/equatable.dart';

import 'category.dart';

class Transaction extends Equatable {
  final String id;
  final String title;
  final Category category;

  /// In millimes. Negative for an expense, positive for income.
  final int amount;
  final DateTime date;

  /// Some transactions use their own emoji (a louage is 🚐, not the 🚕 of
  /// Transport). When it's null we show the category emoji.
  final String? emoji;

  const Transaction({
    required this.id,
    required this.title,
    required this.category,
    required this.amount,
    required this.date,
    this.emoji,
  });

  String get displayEmoji => emoji ?? category.emoji;

  bool get isExpense => amount < 0;

  @override
  List<Object?> get props => [id, title, category, amount, date, emoji];
}
