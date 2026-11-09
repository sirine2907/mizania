import '../../domain/entities/category.dart';
import '../../domain/entities/transaction.dart';

class TransactionModel {
  final String id;
  final String title;
  final String categoryId;
  final int amount;
  final DateTime date;
  final String? emoji;

  const TransactionModel({
    required this.id,
    required this.title,
    required this.categoryId,
    required this.amount,
    required this.date,
    this.emoji,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String,
      title: json['title'] as String,
      categoryId: json['categoryId'] as String,
      amount: json['amount'] as int,
      date: DateTime.parse(json['date'] as String),
      emoji: json['emoji'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'categoryId': categoryId,
      'amount': amount,
      'date': date.toIso8601String(),
      if (emoji != null) 'emoji': emoji,
    };
  }

  Transaction toEntity(Map<String, Category> categoriesById) {
    final category = categoriesById[categoryId];
    if (category == null) {
      throw FormatException('Unknown category "$categoryId" in $id');
    }
    return Transaction(
      id: id,
      title: title,
      category: category,
      amount: amount,
      date: date,
      emoji: emoji,
    );
  }
}
