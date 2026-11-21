import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/profile/domain/entities/user_profile.dart';
import 'package:mizania/features/settings/domain/usecases/get_saving_streak.dart';
import 'package:mizania/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:mizania/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:mizania/features/transactions/domain/entities/category.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late TransactionRepositoryImpl transactions;
  late Category marche;

  // Paid 1 800,000 DT on the 11th
  const profile = UserProfile(
    name: 'Yasmine',
    paydayDay: 11,
    monthlyIncome: 1800000,
  );
  final now = DateTime(2025, 10, 30);

  setUp(() async {
    db = createTestDatabase();
    transactions = TransactionRepositoryImpl(
      TransactionLocalDataSourceImpl(db),
    );
    marche = (await transactions.getCategories(
      CategoryKind.expense,
    )).firstWhere((c) => c.id == 'marche');
  });

  tearDown(() => db.close());

  Future<void> spend(int millimes, DateTime date) {
    return transactions.add(
      title: 'Marché',
      category: marche,
      amount: -millimes,
      date: date,
    );
  }

  test('is 0 when nothing was logged before this month', () async {
    await spend(500000, DateTime(2025, 10, 20));

    expect(await GetSavingStreak(transactions)(profile, now), 0);
  });

  test('counts finished months with money left, until one goes over', () async {
    // Oct 11 → Nov 11 is the current month, it doesn't count
    await spend(2500000, DateTime(2025, 10, 20));
    // Sep 11 → Oct 11 and Aug 11 → Sep 11: under the salary
    await spend(900000, DateTime(2025, 9, 15));
    await spend(1700000, DateTime(2025, 8, 20));
    // Jul 11 → Aug 11: over the salary, the streak stops here
    await spend(1900000, DateTime(2025, 7, 20));
    // Older good months don't count anymore
    await spend(100000, DateTime(2025, 6, 20));

    expect(await GetSavingStreak(transactions)(profile, now), 2);
  });

  test('a month with nothing logged stops the streak', () async {
    await spend(900000, DateTime(2025, 9, 15));
    // Nothing between Aug 11 and Sep 11
    await spend(900000, DateTime(2025, 7, 15));

    expect(await GetSavingStreak(transactions)(profile, now), 1);
  });
}
