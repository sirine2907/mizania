import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/savings/data/datasources/savings_local_data_source.dart';
import 'package:mizania/features/savings/data/repositories/savings_repository_impl.dart';
import 'package:mizania/features/savings/domain/entities/savings_pot.dart';
import 'package:mizania/features/savings/domain/usecases/savings_usecases.dart';
import 'package:mizania/features/savings/presentation/pot_presets.dart';
import 'package:mizania/features/transactions/domain/entities/category.dart';

import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late SavingsRepositoryImpl savings;
  final now = DateTime(2025, 10, 30);

  setUp(() {
    db = createTestDatabase();
    savings = SavingsRepositoryImpl(SavingsLocalDataSourceImpl(db));
  });

  tearDown(() => db.close());

  const phone = SavingsPot(
    kind: PotKind.goal,
    name: '  New phone ',
    emoji: '📱',
    tone: CategoryTone.violet,
    target: 1500000,
  );

  Future<SavingsPot> savedPhone() async {
    await SavePot(savings, clock: () => now)(phone);
    return (await savings.watchPots(PotKind.goal).first).single;
  }

  test('saving a new pot trims the name', () async {
    final pot = await savedPhone();

    expect(pot.id, isNot(0));
    expect(pot.name, 'New phone');
    expect(pot.saved, 0);
    expect(await savings.watchPots(PotKind.seasonal).first, isEmpty);
  });

  test('a pot needs a name and a target', () {
    final savePot = SavePot(savings);
    expect(() => savePot(phone.copyWith(name: ' ')), throwsArgumentError);
    expect(() => savePot(phone.copyWith(target: 0)), throwsArgumentError);
  });

  test('putting money in until the target marks it reached', () async {
    final moveMoney = MoveMoney(savings, clock: () => now);
    var pot = await savedPhone();

    pot = await moveMoney(pot, 1000000);
    expect(pot.isReached, isFalse);
    expect(pot.reachedAt, isNull);

    pot = await moveMoney(pot, 500000);
    expect(pot.isReached, isTrue);
    expect(pot.reachedAt, now);
    expect((await savings.watchPots(PotKind.goal).first).single.saved, 1500000);
  });

  test('taking money out never goes under 0 and un-reaches it', () async {
    final moveMoney = MoveMoney(savings, clock: () => now);
    var pot = await savedPhone();
    pot = await moveMoney(pot, 1500000);

    pot = await moveMoney(pot, -2000000);

    expect(pot.saved, 0);
    expect(pot.reachedAt, isNull);
  });

  test('percent rounds like Figma but waits for the real 100%', () {
    expect(phone.copyWith(target: 900000, saved: 320000).percent, 36);
    expect(phone.copyWith(target: 1000000, saved: 999000).percent, 99);
    expect(phone.copyWith(target: 1000000, saved: 1000000).percent, 100);
  });

  test('months early counts whole months before the deadline', () {
    final fund = phone.copyWith(
      date: DateTime(2026, 1, 30),
      reachedAt: DateTime(2025, 10, 28),
    );
    expect(fund.monthsEarly, 3);
    expect(phone.copyWith(reachedAt: now).monthsEarly, 0);
  });

  group('seasonal labels', () {
    SavingsPot startingOn(DateTime date, {int? days}) {
      return SavingsPot(
        kind: PotKind.seasonal,
        name: 'Ramadan',
        emoji: '🌙',
        tone: CategoryTone.violet,
        target: 900000,
        date: date,
        days: days,
      );
    }

    test('counts months, then days, until it starts', () {
      expect(
        PotLabels.seasonal(startingOn(DateTime(2026, 2, 18), days: 30), now),
        'Starts in 3 months · 30 days',
      );
      expect(
        PotLabels.seasonal(startingOn(DateTime(2025, 11, 10)), now),
        'Starts in 11 days',
      );
      expect(
        PotLabels.seasonal(startingOn(DateTime(2025, 10, 31)), now),
        'Starts tomorrow',
      );
    });

    test('says when it is happening and when it is over', () {
      expect(
        PotLabels.seasonal(startingOn(DateTime(2025, 10, 20), days: 30), now),
        'Happening now',
      );
      expect(
        PotLabels.seasonal(startingOn(DateTime(2025, 7, 1), days: 30), now),
        'July 2025',
      );
    });
  });
}
