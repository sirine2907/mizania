import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/database/app_database.dart';
import 'package:mizania/core/theme/app_theme.dart';
import 'package:mizania/features/stats/presentation/bloc/stats_bloc.dart';
import 'package:mizania/features/stats/presentation/pages/stats_page.dart';

import '../../helpers/figma_seed.dart';
import '../../helpers/stats_harness.dart';
import '../../helpers/test_database.dart';

void main() {
  late AppDatabase db;

  Future<void> pumpStats(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    db = createTestDatabase();
    await tester.runAsync(() => seedFigmaStats(db));
    final bloc = buildStatsBloc(db)..add(const StatsStarted());

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: BlocProvider(create: (_) => bloc, child: const StatsView()),
      ),
    );
    await pumpUntilFound(tester, find.text('Spent in October'));
  }

  testWidgets('shows October like the Figma frame', (tester) async {
    await pumpStats(tester);

    expect(find.text('554,500 DT'), findsOneWidget);
    expect(find.text('↓ 8% vs Sep'), findsOneWidget);
    for (final month in ['May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct']) {
      expect(find.text(month), findsOneWidget);
    }
    expect(find.text('Marché'), findsOneWidget);
    expect(find.text('38%'), findsOneWidget);
    expect(find.text('8%'), findsOneWidget);

    await closeAfterTest(tester, db);
  });

  testWidgets('tapping a bar shows that month', (tester) async {
    await pumpStats(tester);

    await tester.tap(find.text('Jul'));
    await tester.pump();

    expect(find.text('Spent in July'), findsOneWidget);
    expect(find.text('924,000 DT'), findsOneWidget);
    expect(find.text('↑ 28% vs Jun'), findsOneWidget);

    await closeAfterTest(tester, db);
  });

  testWidgets('the year view has one bar per year', (tester) async {
    await pumpStats(tester);

    await tester.tap(find.text('Year'));
    await pumpUntilFound(tester, find.text('Spent in 2025'));

    expect(find.text('2020'), findsOneWidget);
    expect(find.text('2025'), findsOneWidget);
    expect(find.text('4 707,500 DT'), findsOneWidget);

    await closeAfterTest(tester, db);
  });
}
