import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = createTestDatabase());
  tearDown(() => db.close());

  test('first launch creates the Quick add categories', () async {
    final query = db.select(db.categories)
      ..where((c) => c.kind.equals('expense'))
      ..orderBy([(c) => OrderingTerm.asc(c.position)]);
    final names = (await query.get()).map((c) => c.name).toList();

    expect(names, [
      'Café',
      'Transport',
      'Marché',
      'STEG',
      'Recharge',
      'Pharmacie',
    ]);
  });

  test('has income categories for money on top of the salary', () async {
    final query = db.select(db.categories)
      ..where((c) => c.kind.equals('income'));

    expect(await query.get(), isNotEmpty);
  });

  test('a transaction must point to a real category', () async {
    final insert = db
        .into(db.transactions)
        .insert(
          TransactionsCompanion.insert(
            title: 'Ghost',
            categoryId: 'does_not_exist',
            amount: -1000,
            date: DateTime(2025, 10, 30),
          ),
        );

    await expectLater(insert, throwsA(isA<Exception>()));
  });
}
