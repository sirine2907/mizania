import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/core/theme/app_theme.dart';
import 'package:mizania/features/home/presentation/bloc/home_bloc.dart';
import 'package:mizania/features/home/presentation/pages/home_page.dart';

import '../../../helpers/figma_seed.dart';
import '../../../helpers/home_harness.dart';
import '../../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  Future<void> pumpHome(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    db = createTestDatabase();
    await tester.runAsync(() => seedFigmaHome(db));

    final bloc = buildHomeBloc(db, figmaToday)..add(const HomeStarted());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: BlocProvider(create: (_) => bloc, child: const HomeView()),
      ),
    );
    await pumpUntilFound(tester, find.text('Café Mestiri'));
  }

  testWidgets('shows the month balance from the database', (tester) async {
    await pumpHome(tester);

    expect(find.text('Asslema, Yasmine 👋'), findsOneWidget);
    expect(find.text('Thursday, 30 October'), findsOneWidget);
    expect(find.text('1 245'), findsOneWidget);
    expect(find.text(',500 DT'), findsOneWidget);
    expect(find.text('of 1 800,000 DT · 31% spent'), findsOneWidget);
    expect(find.text('12 days'), findsOneWidget);
    expect(find.text('103,790 DT'), findsOneWidget);

    await closeAfterTest(tester, db);
  });

  testWidgets('lists today transactions with their total', (tester) async {
    await pumpHome(tester);

    expect(find.text('-33,250 DT'), findsOneWidget);
    expect(find.text('Transport · 12:10'), findsOneWidget);
    expect(find.text('-18,750 DT'), findsOneWidget);

    await closeAfterTest(tester, db);
  });

  testWidgets('swiping a row deletes it and undo brings it back', (
    tester,
  ) async {
    await pumpHome(tester);

    await tester.drag(find.text('Marché Central'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Marché Central'), findsNothing);
    expect(find.text('-14,500 DT'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await pumpUntilFound(tester, find.text('Marché Central'));
    expect(find.text('-33,250 DT'), findsOneWidget);

    await closeAfterTest(tester, db);
  });
}
