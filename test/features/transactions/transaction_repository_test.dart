import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:mizania/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:mizania/features/transactions/domain/entities/category.dart';
import 'package:mizania/features/transactions/domain/usecases/add_transaction.dart';
import 'package:mizania/features/transactions/domain/usecases/update_transaction.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late TransactionRepositoryImpl repository;
  late AddTransaction addTransaction;

  setUp(() {
    db = createTestDatabase();
    repository = TransactionRepositoryImpl(TransactionLocalDataSourceImpl(db));
    addTransaction = AddTransaction(repository);
  });

  tearDown(() => db.close());

  Future<Category> expenseCategory(String id) async {
    final all = await repository.getCategories(CategoryKind.expense);
    return all.firstWhere((c) => c.id == id);
  }

  test('expense categories come in the Quick add order', () async {
    final categories = await repository.getCategories(CategoryKind.expense);

    expect(categories.first.name, 'Café');
    expect(categories.first.tone, CategoryTone.coral);
    expect(categories.every((c) => c.kind == CategoryKind.expense), isTrue);
  });

  test('expenses are saved negative, income positive', () async {
    final marche = await expenseCategory('marche');
    final bonus = (await repository.getCategories(CategoryKind.income)).first;

    final expense = await addTransaction(
      category: marche,
      amount: 18750,
      date: DateTime(2025, 10, 30, 17, 45),
      title: 'Marché Central',
    );
    final income = await addTransaction(
      category: bonus,
      amount: 200000,
      date: DateTime(2025, 10, 30, 18),
    );

    expect(expense.amount, -18750);
    expect(income.amount, 200000);
    expect(income.title, bonus.name, reason: 'empty title uses the category');
  });

  test('refuses an empty amount', () async {
    final cafe = await expenseCategory('cafe');

    expect(
      () => addTransaction(category: cafe, amount: 0, date: DateTime(2025)),
      throwsArgumentError,
    );
  });

  test('watchBetween only returns the period, oldest first', () async {
    final cafe = await expenseCategory('cafe');
    Future<void> add(DateTime date) {
      return addTransaction(category: cafe, amount: 2500, date: date);
    }

    await add(DateTime(2025, 10, 30, 17));
    await add(DateTime(2025, 10, 30, 9));
    await add(DateTime(2025, 10, 26, 12)); // before the period
    await add(DateTime(2025, 10, 31)); // the end is excluded

    final list = await repository
        .watchBetween(DateTime(2025, 10, 27), DateTime(2025, 10, 31))
        .first;

    expect(list.map((t) => t.date.hour), [9, 17]);
    expect(list.first.category, cafe);
  });

  test('delete then restore brings back the same transaction', () async {
    final cafe = await expenseCategory('cafe');
    final saved = await addTransaction(
      category: cafe,
      amount: 2500,
      date: DateTime(2025, 10, 30, 9, 24),
      title: 'Café Mestiri',
    );
    final from = DateTime(2025, 10, 1);
    final to = DateTime(2025, 11, 1);

    await repository.delete(saved.id);
    expect(await repository.watchBetween(from, to).first, isEmpty);

    await repository.restore(saved);
    expect(await repository.watchBetween(from, to).first, [saved]);
  });

  test('the stream updates when a transaction is added', () async {
    final cafe = await expenseCategory('cafe');
    final stream = repository.watchBetween(
      DateTime(2025, 10, 1),
      DateTime(2025, 11, 1),
    );

    final counts = stream.map((list) => list.length);
    final expectation = expectLater(counts, emitsInOrder([0, 1]));

    await Future<void>.delayed(Duration.zero);
    await addTransaction(
      category: cafe,
      amount: 2500,
      date: DateTime(2025, 10, 30),
    );

    await expectation;
  });

  test('updating keeps the id and saves the new values', () async {
    final marche = await expenseCategory('marche');
    final cafe = await expenseCategory('cafe');
    final original = await repository.add(
      title: 'Louage',
      category: marche,
      amount: -12000,
      date: DateTime(2025, 10, 30, 12),
      emoji: '🚐',
    );

    final updated = await UpdateTransaction(repository)(
      original: original,
      category: cafe,
      amount: 3500,
      date: DateTime(2025, 10, 29, 12),
    );

    final saved = await repository
        .watchBetween(DateTime(2025, 10, 1), DateTime(2025, 11, 1))
        .first;
    expect(saved, hasLength(1));
    expect(saved.single.id, original.id);
    expect(saved.single.amount, -3500);
    expect(saved.single.category.id, 'cafe');
    // No own title anymore, and the 🚐 belonged to the old category
    expect(saved.single.title, 'Café');
    expect(saved.single.emoji, isNull);
    expect(updated, saved.single);
  });
}
