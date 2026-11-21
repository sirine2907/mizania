import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:mizania/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:mizania/features/transactions/domain/entities/category.dart';
import 'package:mizania/features/transactions/domain/entities/transaction.dart';
import 'package:mizania/features/transactions/presentation/quick_add/cubit/quick_add_cubit.dart';

import '../../helpers/quick_add_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  final now = DateTime(2025, 10, 30, 17, 45);
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  test('opens on the expense categories with the first one picked', () async {
    final cubit = buildQuickAddCubit(db, now);
    await cubit.load();

    expect(cubit.state.status, QuickAddStatus.editing);
    expect(cubit.state.kind, CategoryKind.expense);
    expect(cubit.state.categories, hasLength(6));
    expect(cubit.state.category!.name, 'Café');
    expect(cubit.state.canSave, isFalse, reason: 'nothing typed yet');
    await cubit.close();
  });

  test('a Home chip opens with its category picked', () async {
    final cubit = buildQuickAddCubit(db, now, categoryId: 'marche');
    await cubit.load();

    expect(cubit.state.category!.name, 'Marché');
    await cubit.close();
  });

  test('saves the typed expense as a negative amount', () async {
    final cubit = buildQuickAddCubit(db, now, categoryId: 'marche');
    await cubit.load();

    cubit
      ..digitPressed(1)
      ..digitPressed(8)
      ..commaPressed()
      ..digitPressed(7)
      ..digitPressed(5)
      ..noteChanged('Marché Central');
    await cubit.save();

    expect(cubit.state.status, QuickAddStatus.saved);
    expect(cubit.state.saved!.amount, -18750);
    expect(cubit.state.saved!.title, 'Marché Central');
    expect(cubit.state.saved!.date, now);

    final rows = await db.select(db.transactions).get();
    expect(rows.single.amount, -18750);
    await cubit.close();
  });

  test(
    'switching to income shows income categories and saves positive',
    () async {
      final cubit = buildQuickAddCubit(db, now);
      await cubit.load();

      await cubit.kindChanged(CategoryKind.income);
      expect(
        cubit.state.categories.every((c) => c.kind == CategoryKind.income),
        isTrue,
      );

      cubit
        ..digitPressed(5)
        ..digitPressed(0);
      await cubit.save();

      expect(cubit.state.saved!.amount, 50000);
      await cubit.close();
    },
  );

  test('a past date keeps the current time of day', () async {
    final cubit = buildQuickAddCubit(db, now);
    await cubit.load();

    cubit.dateChanged(DateTime(2025, 10, 29));

    expect(cubit.state.date, DateTime(2025, 10, 29, 17, 45));
    await cubit.close();
  });

  group('editing', () {
    Future<Transaction> savedLouage() async {
      final repository = TransactionRepositoryImpl(
        TransactionLocalDataSourceImpl(db),
      );
      final transport = (await repository.getCategories(
        CategoryKind.expense,
      )).firstWhere((c) => c.id == 'transport');
      return repository.add(
        title: 'Louage Tunis → Sousse',
        category: transport,
        amount: -12000,
        date: DateTime(2025, 10, 30, 12, 10),
      );
    }

    test('opens filled with the transaction', () async {
      final louage = await savedLouage();
      final cubit = buildQuickAddCubit(db, now, editing: louage);
      await cubit.load();

      expect(cubit.isEditing, isTrue);
      expect(cubit.state.category!.id, 'transport');
      expect(cubit.state.amount.value, 12000);
      expect(cubit.state.note, 'Louage Tunis → Sousse');
      expect(cubit.state.date, DateTime(2025, 10, 30, 12, 10));
      expect(cubit.state.canSave, isTrue);
      await cubit.close();
    });

    test('saving updates it instead of adding a new one', () async {
      final louage = await savedLouage();
      final cubit = buildQuickAddCubit(db, now, editing: louage);
      await cubit.load();

      // "12" -> "" -> "15"
      cubit
        ..backspacePressed()
        ..backspacePressed()
        ..digitPressed(1)
        ..digitPressed(5);
      await cubit.save();

      expect(cubit.state.status, QuickAddStatus.saved);
      final all = await TransactionRepositoryImpl(
        TransactionLocalDataSourceImpl(db),
      ).watchBetween(DateTime(2025, 10, 1), DateTime(2025, 11, 1)).first;
      expect(all, hasLength(1));
      expect(all.single.id, louage.id);
      expect(all.single.amount, -15000);
      await cubit.close();
    });

    test('delete removes it', () async {
      final louage = await savedLouage();
      final cubit = buildQuickAddCubit(db, now, editing: louage);
      await cubit.load();

      await cubit.delete();

      expect(cubit.state.status, QuickAddStatus.deleted);
      final all = await TransactionRepositoryImpl(
        TransactionLocalDataSourceImpl(db),
      ).watchBetween(DateTime(2025, 10, 1), DateTime(2025, 11, 1)).first;
      expect(all, isEmpty);
      await cubit.close();
    });
  });
}
