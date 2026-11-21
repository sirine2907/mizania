// Renders the Me tab at the Figma frame size, filled with the same data
// as the Figma frame.
//
// Update the image with:
//   flutter test test/screenshots --update-goldens
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/widgets/mizania_bottom_nav.dart';
import 'package:mizania/features/settings/presentation/pages/settings_page.dart';

import '../helpers/fake_reminder_scheduler.dart';
import '../helpers/figma_seed.dart';
import '../helpers/settings_harness.dart';
import '../helpers/test_database.dart';
import 'screenshot_helpers.dart';

void main() {
  setUpAll(loadScreenshotFonts);

  testWidgets('me screen', (tester) async {
    useFigmaPhoneSize(tester);

    final db = createTestDatabase();
    await tester.runAsync(() => seedFigmaSettings(db));
    final cubit = buildSettingsCubit(db, FakeReminderScheduler(), figmaToday)
      ..start();

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: screenshotTheme(),
        home: withBottomNav(
          BlocProvider(create: (_) => cubit, child: const SettingsView()),
          NavTab.me,
        ),
      ),
    );
    await pumpUntilFound(tester, find.text('Yasmine B.'));
    await waitForSvgs(tester);

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/me.png'),
    );

    await closeAfterTest(tester, db);
  });
}
