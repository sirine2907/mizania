import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/core/theme/app_theme.dart';
import 'package:mizania/features/kredi/data/datasources/kredi_local_data_source.dart';
import 'package:mizania/features/kredi/data/repositories/kredi_repository_impl.dart';
import 'package:mizania/features/kredi/domain/entities/debt.dart';
import 'package:mizania/features/kredi/domain/usecases/kredi_usecases.dart';
import 'package:mizania/features/kredi/presentation/pages/kredi_page.dart';

import '../../helpers/figma_seed.dart';
import '../../helpers/kredi_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  group('use cases', () {
    late AppDatabase db;
    late KrediRepositoryImpl kredi;

    setUp(() async {
      db = createTestDatabase();
      kredi = KrediRepositoryImpl(KrediLocalDataSourceImpl(db));
      await seedFigmaKredi(db);
    });

    tearDown(() => db.close());

    test('sums up who owes me, like the Figma card', () async {
      final summary = await WatchKredi(kredi)(DebtDirection.theyOwe).first;

      expect(summary.debts.map((d) => d.person), ['Amine', 'Nour', 'Skander']);
      expect(summary.total, 145000);
      expect(summary.peopleCount, 3);
      expect(summary.oldestDays(figmaToday), 12);
    });

    test('the other direction is kept apart', () async {
      final summary = await WatchKredi(kredi)(DebtDirection.iOwe).first;
      expect(summary.total, 20000);
    });

    test('marking paid takes it out of the list, undo puts it back', () async {
      final markPaid = MarkDebtPaid(kredi, clock: () => figmaToday);
      var summary = await WatchKredi(kredi)(DebtDirection.theyOwe).first;
      final amine = summary.debts.first;

      await markPaid(amine);
      summary = await WatchKredi(kredi)(DebtDirection.theyOwe).first;
      expect(summary.total, 85000);

      await markPaid.undo(amine);
      summary = await WatchKredi(kredi)(DebtDirection.theyOwe).first;
      expect(summary.total, 145000);
    });

    test('a debt needs a person and an amount', () {
      final saveDebt = SaveDebt(kredi);
      final debt = Debt(
        person: 'Amine',
        amount: 1000,
        direction: DebtDirection.theyOwe,
        date: figmaToday,
      );
      expect(() => saveDebt(debt.copyWith(person: ' ')), throwsArgumentError);
      expect(() => saveDebt(debt.copyWith(amount: 0)), throwsArgumentError);
    });

    test('the same name twice is one person', () {
      final summary = KrediSummary(
        direction: DebtDirection.theyOwe,
        debts: [
          Debt(
            person: 'Amine',
            amount: 1000,
            direction: DebtDirection.theyOwe,
            date: figmaToday,
          ),
          Debt(
            person: 'amine ',
            amount: 2000,
            direction: DebtDirection.theyOwe,
            date: figmaToday,
          ),
        ],
      );
      expect(summary.peopleCount, 1);
    });
  });

  group('screen', () {
    late AppDatabase db;

    Future<void> pumpKredi(WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      db = createTestDatabase();
      await tester.runAsync(() => seedFigmaKredi(db));
      final cubit = buildKrediCubit(db, figmaToday)..start();

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: BlocProvider(create: (_) => cubit, child: const KrediView()),
        ),
      );
      await pumpUntilFound(tester, find.text('Amine'));
    }

    testWidgets('shows who owes me', (tester) async {
      await pumpKredi(tester);

      expect(find.text('145'), findsOneWidget);
      expect(find.text('3 people · oldest 12 days ago'), findsOneWidget);
      expect(find.text('Concert tickets · 18 Oct'), findsOneWidget);
      expect(find.text('+60,000 DT'), findsOneWidget);

      await closeAfterTest(tester, db);
    });

    testWidgets('mark paid, then undo', (tester) async {
      await pumpKredi(tester);

      await tester.tap(find.text('Mark paid').first);
      await pumpUntilGone(tester, find.text('Amine'));
      expect(find.text('2 people · oldest 5 days ago'), findsOneWidget);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Undo'));
      await pumpUntilFound(tester, find.text('Amine'));

      await closeAfterTest(tester, db);
    });

    testWidgets('switching to "I owe" and adding one', (tester) async {
      await pumpKredi(tester);

      await tester.tap(find.text('I owe'));
      await pumpUntilFound(tester, find.text('Ines'));
      expect(find.text('-20,000 DT'), findsOneWidget);

      await tester.tap(find.text('+ New kredi'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'Yassine');
      await tester.enterText(find.byType(TextField).at(1), '12,5');
      await tester.pump();
      await tester.tap(find.text('Save'));
      await pumpUntilFound(tester, find.text('Yassine'));

      expect(find.text('-12,500 DT'), findsOneWidget);
      await closeAfterTest(tester, db);
    });
  });
}
