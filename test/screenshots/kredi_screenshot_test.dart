// Renders Kredi at the Figma frame size, filled with the same data as the
// Figma frame.
//
// Update the image with:
//   flutter test test/screenshots --update-goldens
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/features/kredi/presentation/pages/kredi_page.dart';

import '../helpers/figma_seed.dart';
import '../helpers/kredi_harness.dart';
import '../helpers/test_database.dart';
import 'screenshot_helpers.dart';

void main() {
  setUpAll(loadScreenshotFonts);

  testWidgets('kredi screen', (tester) async {
    useFigmaPhoneSize(tester);

    final db = createTestDatabase();
    await tester.runAsync(() => seedFigmaKredi(db));
    final cubit = buildKrediCubit(db, figmaToday)..start();

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: screenshotTheme(),
        home: BlocProvider(create: (_) => cubit, child: const KrediView()),
      ),
    );
    await pumpUntilFound(tester, find.text('Amine'));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/kredi.png'),
    );

    await closeAfterTest(tester, db);
  });
}
