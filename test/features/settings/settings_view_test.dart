import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/core/theme/app_theme.dart';
import 'package:mizania/features/profile/data/datasources/profile_local_data_source.dart';
import 'package:mizania/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:mizania/features/settings/presentation/pages/settings_page.dart';

import '../../helpers/fake_reminder_scheduler.dart';
import '../../helpers/figma_seed.dart';
import '../../helpers/settings_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  Future<void> pumpSettings(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    db = createTestDatabase();
    await tester.runAsync(() => seedFigmaSettings(db));
    final cubit = buildSettingsCubit(db, FakeReminderScheduler(), figmaToday)
      ..start();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: BlocProvider(create: (_) => cubit, child: const SettingsView()),
      ),
    );
    await pumpUntilFound(tester, find.text('Yasmine B.'));
  }

  testWidgets('shows the profile, streak and preferences', (tester) async {
    await pumpSettings(tester);

    expect(find.text('Saving streak: 4 months 🔥'), findsOneWidget);
    expect(find.text('27th  ›'), findsOneWidget);
    expect(find.text('1 800,000 DT  ›'), findsOneWidget);
    expect(find.text('21:00  ›'), findsOneWidget);

    await closeAfterTest(tester, db);
  });

  testWidgets('changing the payday saves it', (tester) async {
    await pumpSettings(tester);

    await tester.tap(find.text('Payday'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Paid on the 25'));
    await tester.pump();
    await tester.tap(find.text('Save'));
    await pumpUntilFound(tester, find.text('25th  ›'));

    final profile = await tester.runAsync(
      () => ProfileRepositoryImpl(
        ProfileLocalDataSourceImpl(db),
      ).watchProfile().first,
    );
    expect(profile!.paydayDay, 25);

    await closeAfterTest(tester, db);
  });

  test('ordinal days', () {
    expect(ordinalDay(1), '1st');
    expect(ordinalDay(2), '2nd');
    expect(ordinalDay(3), '3rd');
    expect(ordinalDay(11), '11th');
    expect(ordinalDay(12), '12th');
    expect(ordinalDay(22), '22nd');
    expect(ordinalDay(27), '27th');
    expect(ordinalDay(31), '31st');
  });
}
