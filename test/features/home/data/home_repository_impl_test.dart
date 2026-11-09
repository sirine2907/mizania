import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/features/home/data/datasources/home_local_data_source.dart';
import 'package:mizania/features/home/data/models/transaction_model.dart';
import 'package:mizania/features/home/data/repositories/home_repository_impl.dart';
import 'package:mizania/features/home/domain/entities/category.dart';

void main() {
  final today = DateTime(2025, 10, 30, 18);
  final repository = HomeRepositoryImpl(HomeLocalDataSourceImpl());

  test('sample data gives the numbers from the Figma home screen', () async {
    final overview = await repository.getOverview(today);

    expect(overview.userName, 'Yasmine');
    expect(overview.leftThisMonth, 1245500);
    expect(overview.spentPercent, 31);
    expect(overview.daysUntilPayday, 12);
    expect(overview.dailyBudget, 103790);
    expect(overview.todayTotal, -33250);
  });

  test('transactions are linked to their category', () async {
    final overview = await repository.getOverview(today);
    final louage = overview.todayTransactions[1];

    expect(louage.title, 'Louage Tunis → Sousse');
    expect(louage.category.name, 'Transport');
    expect(louage.category.tone, CategoryTone.sky);
    expect(louage.displayEmoji, '🚐');
    expect(overview.todayTransactions.first.displayEmoji, '☕');
  });

  test('quick categories keep their order', () async {
    final overview = await repository.getOverview(today);
    final names = overview.quickCategories.map((c) => c.name).toList();

    expect(names, ['Café', 'Transport', 'Marché']);
  });

  test('a transaction with an unknown category fails loudly', () {
    final model = TransactionModel(
      id: 'x',
      title: 'Mystery',
      categoryId: 'nope',
      amount: -1000,
      date: today,
    );

    expect(() => model.toEntity({}), throwsFormatException);
  });

  test('transaction model survives a json round trip', () {
    final model = TransactionModel(
      id: 't1',
      title: 'Café Mestiri',
      categoryId: 'cafe',
      amount: -2500,
      date: DateTime(2025, 10, 30, 9, 24),
    );
    final copy = TransactionModel.fromJson(model.toJson());

    expect(copy.toJson(), model.toJson());
  });
}
