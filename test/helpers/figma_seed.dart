import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/budgets/data/datasources/budget_local_data_source.dart';
import 'package:mizania/features/budgets/data/repositories/budget_repository_impl.dart';
import 'package:mizania/features/kredi/data/datasources/kredi_local_data_source.dart';
import 'package:mizania/features/kredi/data/repositories/kredi_repository_impl.dart';
import 'package:mizania/features/kredi/domain/entities/debt.dart';
import 'package:mizania/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:mizania/features/savings/data/datasources/savings_local_data_source.dart';
import 'package:mizania/features/savings/data/repositories/savings_repository_impl.dart';
import 'package:mizania/features/savings/domain/entities/savings_pot.dart';
import 'package:mizania/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mizania/features/profile/domain/entities/user_profile.dart';
import 'package:mizania/features/transactions/data/datasources/transaction_local_data_source.dart';
import 'package:mizania/features/transactions/data/repositories/transaction_repository_impl.dart';
import 'package:mizania/features/transactions/domain/entities/category.dart';

/// "Now" in the Figma Home frame: Thursday 30 October 2025, evening.
final figmaToday = DateTime(2025, 10, 30, 18);

/// Fills [db] with the data behind the Figma Home frame: Yasmine is paid
/// 1 800,000 DT on the 11th, has spent 554,500 DT this pay month, 33,250 DT
/// of it today.
Future<void> seedFigmaHome(AppDatabase db) async {
  final profiles = ProfileRepositoryImpl(ProfileLocalDataSourceImpl(db));
  await profiles.saveProfile(
    const UserProfile(name: 'Yasmine', paydayDay: 11, monthlyIncome: 1800000),
  );

  final transactions = TransactionRepositoryImpl(
    TransactionLocalDataSourceImpl(db),
  );
  final categories = {
    for (final c in await transactions.getCategories(CategoryKind.expense))
      c.id: c,
  };

  Future<void> spend(
    String categoryId,
    String title,
    int millimes,
    DateTime date, {
    String? emoji,
  }) {
    return transactions.add(
      title: title,
      category: categories[categoryId]!,
      amount: -millimes,
      date: date,
      emoji: emoji,
    );
  }

  // Earlier this pay month: 521,250 DT
  await spend('marche', 'Monoprix', 120000, DateTime(2025, 10, 12, 18));
  await spend('cafe', 'Café Mestiri', 2500, DateTime(2025, 10, 13, 9));
  await spend('transport', 'Taxi', 8000, DateTime(2025, 10, 14, 8));
  await spend('steg', 'Facture STEG', 45000, DateTime(2025, 10, 16, 11));
  await spend('recharge', 'Ooredoo', 20000, DateTime(2025, 10, 17, 13));
  await spend('marche', 'Marché Central', 71250, DateTime(2025, 10, 19, 10));
  await spend(
    'transport',
    'Louage',
    24000,
    DateTime(2025, 10, 20, 7),
    emoji: '🚐',
  );
  await spend('pharmacie', 'Pharmacie', 8000, DateTime(2025, 10, 21, 19));
  await spend('cafe', 'Café Mestiri', 2500, DateTime(2025, 10, 22, 9));
  await spend('marche', 'Carrefour', 160000, DateTime(2025, 10, 25, 17));
  await spend('transport', 'Essence', 60000, DateTime(2025, 10, 26, 12));

  // Today: 33,250 DT
  await spend('cafe', 'Café Mestiri', 2500, DateTime(2025, 10, 30, 9, 24));
  await spend(
    'transport',
    'Louage Tunis → Sousse',
    12000,
    DateTime(2025, 10, 30, 12, 10),
    emoji: '🚐',
  );
  await spend(
    'marche',
    'Marché Central',
    18750,
    DateTime(2025, 10, 30, 17, 45),
  );
}

/// Pumps until [finder] shows up. Database streams resolve on real async
/// work, so the fake test clock alone never gets there.
Future<void> pumpUntilFound(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
    if (finder.evaluate().isNotEmpty) return;
  }
  throw TestFailure('Never found $finder');
}

/// Same as [pumpUntilFound], until [finder] is gone.
Future<void> pumpUntilGone(WidgetTester tester, Finder finder) async {
  for (var i = 0; i < 100; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 10)),
    );
    await tester.pump();
    if (finder.evaluate().isEmpty) return;
  }
  throw TestFailure('Still found $finder');
}

/// Removes the app before the database closes, so no stream is left open.
Future<void> closeAfterTest(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(const SizedBox());
  await tester.runAsync(db.close);
}

/// The data behind the Figma Me frame: Yasmine B., paid on the 27th with
/// the daily reminder on, and 4 finished pay months with money left.
Future<void> seedFigmaSettings(AppDatabase db) async {
  final profiles = ProfileRepositoryImpl(ProfileLocalDataSourceImpl(db));
  await profiles.saveProfile(
    const UserProfile(
      name: 'Yasmine B.',
      paydayDay: 27,
      monthlyIncome: 1800000,
      reminderEnabled: true,
    ),
  );

  final transactions = TransactionRepositoryImpl(
    TransactionLocalDataSourceImpl(db),
  );
  final marche = (await transactions.getCategories(
    CategoryKind.expense,
  )).firstWhere((c) => c.id == 'marche');

  // One month per pay month, from Jun 27 → Jul 27 to Sep 27 → Oct 27
  for (final month in [7, 8, 9, 10]) {
    await transactions.add(
      title: 'Marché Central',
      category: marche,
      amount: -1200000,
      date: DateTime(2025, month, 10),
    );
  }
}

/// The data behind the Figma Budgets frame: paid on the 27th, five
/// budgets, and what was spent in each since Oct 27.
Future<void> seedFigmaBudgets(AppDatabase db) async {
  final profiles = ProfileRepositoryImpl(ProfileLocalDataSourceImpl(db));
  await profiles.saveProfile(
    const UserProfile(name: 'Yasmine', paydayDay: 27, monthlyIncome: 1800000),
  );

  final transactions = TransactionRepositoryImpl(
    TransactionLocalDataSourceImpl(db),
  );
  final categories = {
    for (final c in await transactions.getCategories(CategoryKind.expense))
      c.id: c,
  };
  final budgets = BudgetRepositoryImpl(BudgetLocalDataSourceImpl(db));

  Future<void> budget(String categoryId, int limit, int spent) async {
    await budgets.setLimit(categoryId, limit);
    await transactions.add(
      title: categories[categoryId]!.name,
      category: categories[categoryId]!,
      amount: -spent,
      date: DateTime(2025, 10, 28, 12),
    );
  }

  await budget('cafe', 150000, 132000);
  await budget('transport', 200000, 90000);
  await budget('marche', 350000, 210000);
  await budget('steg', 150000, 45000);
  await budget('recharge', 30000, 42500);

  // Before payday, so not in this pay month
  await transactions.add(
    title: 'Café',
    category: categories['cafe']!,
    amount: -50000,
    date: DateTime(2025, 10, 20),
  );
}

/// The data behind the Figma Stats frame: paid on the 1st so pay months are
/// calendar months, 554,500 DT spent in October (8% less than September)
/// split like the donut.
Future<void> seedFigmaStats(AppDatabase db) async {
  final profiles = ProfileRepositoryImpl(ProfileLocalDataSourceImpl(db));
  await profiles.saveProfile(
    const UserProfile(name: 'Yasmine', paydayDay: 1, monthlyIncome: 1800000),
  );

  final transactions = TransactionRepositoryImpl(
    TransactionLocalDataSourceImpl(db),
  );
  final categories = {
    for (final c in await transactions.getCategories(CategoryKind.expense))
      c.id: c,
  };

  Future<void> spend(String categoryId, int millimes, DateTime date) {
    return transactions.add(
      title: categories[categoryId]!.name,
      category: categories[categoryId]!,
      amount: -millimes,
      date: date,
    );
  }

  // April is only there to compare May with
  final monthly = {4: 500000, 5: 571000, 6: 723000, 7: 924000, 8: 832000};
  for (final entry in monthly.entries) {
    await spend('marche', entry.value, DateTime(2025, entry.key, 10));
  }
  await spend('marche', 603000, DateTime(2025, 9, 10));

  await spend('marche', 210700, DateTime(2025, 10, 4));
  await spend('cafe', 133100, DateTime(2025, 10, 8));
  await spend('transport', 88700, DateTime(2025, 10, 12));
  await spend('recharge', 77600, DateTime(2025, 10, 15));
  await spend('steg', 44400, DateTime(2025, 10, 20));
}

/// The four cards of the Figma Seasonal frame.
Future<void> seedFigmaSeasonal(AppDatabase db) async {
  final savings = SavingsRepositoryImpl(SavingsLocalDataSourceImpl(db));
  await savings.add(
    SavingsPot(
      kind: PotKind.seasonal,
      name: 'Ramadan 2026',
      emoji: '🌙',
      tone: CategoryTone.violet,
      target: 900000,
      saved: 320000,
      date: DateTime(2026, 2, 18),
      days: 30,
    ),
  );
  await savings.add(
    SavingsPot(
      kind: PotKind.seasonal,
      name: 'Aïd el-Kebir',
      emoji: '🐑',
      tone: CategoryTone.mint,
      target: 1200000,
      saved: 150000,
      date: DateTime(2026, 5, 27),
    ),
  );
  await savings.add(
    SavingsPot(
      kind: PotKind.seasonal,
      name: 'Rentrée scolaire',
      emoji: '🎒',
      tone: CategoryTone.sky,
      target: 450000,
      saved: 40000,
      date: DateTime(2026, 9, 15),
    ),
  );
  await savings.add(
    SavingsPot(
      kind: PotKind.seasonal,
      name: 'Summer & weddings',
      emoji: '☀️',
      tone: CategoryTone.yellow,
      target: 800000,
      saved: 610000,
      date: DateTime(2026, 7, 1),
      days: 62,
    ),
  );
}

/// The Figma Savings goals frame: the emergency fund reached 3 months
/// early, then three goals on the way.
Future<void> seedFigmaGoals(AppDatabase db) async {
  final savings = SavingsRepositoryImpl(SavingsLocalDataSourceImpl(db));
  await savings.add(
    SavingsPot(
      kind: PotKind.goal,
      name: 'Emergency fund',
      emoji: '🛡️',
      tone: CategoryTone.mint,
      target: 500000,
      saved: 500000,
      date: DateTime(2026, 1, 30),
      reachedAt: DateTime(2025, 10, 28),
    ),
  );
  await savings.add(
    SavingsPot(
      kind: PotKind.goal,
      name: 'Vacances Djerba',
      emoji: '🏖️',
      tone: CategoryTone.yellow,
      target: 1200000,
      saved: 744000,
      date: DateTime(2027, 6, 30),
    ),
  );
  await savings.add(
    SavingsPot(
      kind: PotKind.goal,
      name: 'New phone',
      emoji: '📱',
      tone: CategoryTone.violet,
      target: 1500000,
      saved: 570000,
      date: DateTime(2026, 12, 31),
    ),
  );
  await savings.add(
    SavingsPot(
      kind: PotKind.goal,
      name: 'Laptop',
      emoji: '💻',
      tone: CategoryTone.sky,
      target: 2200000,
      saved: 330000,
      date: DateTime(2027, 9, 30),
    ),
  );
}

/// The Figma Kredi frame: Amine, Nour and Skander owe 145,000 DT in all,
/// the oldest since Oct 18. Plus one the other way.
Future<void> seedFigmaKredi(AppDatabase db) async {
  final kredi = KrediRepositoryImpl(KrediLocalDataSourceImpl(db));

  Future<void> lent(String person, String note, int amount, DateTime date) {
    return kredi.add(
      Debt(
        person: person,
        note: note,
        amount: amount,
        direction: DebtDirection.theyOwe,
        date: date,
      ),
    );
  }

  await lent('Amine', 'Concert tickets', 60000, DateTime(2025, 10, 18));
  await lent('Nour', 'Lunch at Lac 2', 35000, DateTime(2025, 10, 25));
  await lent('Skander', 'Rent share', 50000, DateTime(2025, 10, 27));
  await kredi.add(
    Debt(
      person: 'Ines',
      note: 'Taxi to the airport',
      amount: 20000,
      direction: DebtDirection.iOwe,
      date: DateTime(2025, 10, 29),
    ),
  );
}
