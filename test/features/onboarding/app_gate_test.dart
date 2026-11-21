import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/app.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:mizania/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mizania/injection_container.dart';

import '../../helpers/fake_reminder_scheduler.dart';
import '../../helpers/figma_seed.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;
  late FakeReminderScheduler reminders;

  setUp(() async {
    db = createTestDatabase();
    reminders = FakeReminderScheduler();
    await sl.reset();
    await initDependencies(database: db, reminders: reminders);
  });

  tearDown(() => sl.reset());

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MizaniaApp());
  }

  testWidgets('first launch goes through onboarding to Home', (tester) async {
    await pumpApp(tester);
    await pumpUntilFound(
      tester,
      find.text('Asslema! What should we call you?'),
    );

    await tester.enterText(find.byType(TextField), 'Yasmine');
    await tester.pump();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Your month starts on payday'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Paid on the 25'));
    await tester.enterText(find.byType(TextField), '1800');
    await tester.pump();
    expect(find.text('1 800'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('A tiny nudge every evening'), findsOneWidget);
    await tester.tap(find.text('20:00'));
    await tester.tap(find.text('Start using Mizania'));
    await pumpUntilFound(tester, find.text('Asslema, Yasmine 👋'));

    final profile = await tester.runAsync(
      () => ProfileRepositoryImpl(
        ProfileLocalDataSourceImpl(db),
      ).watchProfile().first,
    );
    expect(profile!.paydayDay, 25);
    expect(profile.monthlyIncome, 1800000);
    expect(reminders.scheduledMinutes, 20 * 60);

    await closeAfterTest(tester, db);
  });

  testWidgets('with a profile it opens straight on Home', (tester) async {
    await tester.runAsync(() => seedFigmaHome(db));

    await pumpApp(tester);
    await pumpUntilFound(tester, find.text('Asslema, Yasmine 👋'));

    expect(find.text('Skip'), findsNothing);
    await closeAfterTest(tester, db);
  });

  testWidgets('the bottom nav switches tabs and back goes Home', (
    tester,
  ) async {
    await tester.runAsync(() => seedFigmaHome(db));
    await pumpApp(tester);
    await pumpUntilFound(tester, find.text('Asslema, Yasmine 👋'));

    await tester.tap(find.text('Me'));
    await pumpUntilFound(tester, find.text('PREFERENCES'));
    expect(find.text('Asslema, Yasmine 👋'), findsNothing);

    // Android back button
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Asslema, Yasmine 👋'), findsOneWidget);

    await closeAfterTest(tester, db);
  });
}
