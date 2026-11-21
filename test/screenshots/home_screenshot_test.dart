// Renders the Home screen at the Figma frame size, filled with the same
// data as the Figma frame.
//
// Update the image with:
//   flutter test test/screenshots --update-goldens
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/widgets/mizania_bottom_nav.dart';
import 'package:mizania/features/home/presentation/bloc/home_bloc.dart';
import 'package:mizania/features/home/presentation/pages/home_page.dart';

import '../helpers/figma_seed.dart';
import '../helpers/home_harness.dart';
import '../helpers/test_database.dart';
import 'screenshot_helpers.dart';

void main() {
  setUpAll(loadScreenshotFonts);

  testWidgets('home screen', (tester) async {
    useFigmaPhoneSize(tester);

    final db = createTestDatabase();
    await tester.runAsync(() => seedFigmaHome(db));
    final bloc = buildHomeBloc(db, figmaToday)..add(const HomeStarted());

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: screenshotTheme(),
        home: withBottomNav(
          BlocProvider(create: (_) => bloc, child: const HomeView()),
          NavTab.home,
        ),
      ),
    );
    await pumpUntilFound(tester, find.text('Café Mestiri'));
    await waitForSvgs(tester);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/home.png'),
    );

    await closeAfterTest(tester, db);
  });
}
