// Renders the Stats tab at the Figma frame size, filled with the same
// data as the Figma frame.
//
// Update the image with:
//   flutter test test/screenshots --update-goldens
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/widgets/mizania_bottom_nav.dart';
import 'package:mizania/features/stats/presentation/bloc/stats_bloc.dart';
import 'package:mizania/features/stats/presentation/pages/stats_page.dart';

import '../helpers/figma_seed.dart';
import '../helpers/stats_harness.dart';
import '../helpers/test_database.dart';
import 'screenshot_helpers.dart';

void main() {
  setUpAll(loadScreenshotFonts);

  testWidgets('stats screen', (tester) async {
    useFigmaPhoneSize(tester);

    final db = createTestDatabase();
    await tester.runAsync(() => seedFigmaStats(db));
    final bloc = buildStatsBloc(db)..add(const StatsStarted());

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: screenshotTheme(),
        home: withBottomNav(
          BlocProvider(create: (_) => bloc, child: const StatsView()),
          NavTab.stats,
        ),
      ),
    );
    await pumpUntilFound(tester, find.text('Spent in October'));
    await tester.pumpAndSettle();
    await waitForSvgs(tester);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/stats.png'),
    );

    await closeAfterTest(tester, db);
  });
}
