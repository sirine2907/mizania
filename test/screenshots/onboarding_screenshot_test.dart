// Renders the 3 onboarding steps at the Figma frame size. Step 2 is the
// Figma frame, steps 1 and 3 follow its layout.
//
// Update the images with:
//   flutter test test/screenshots --update-goldens
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:mizania/features/onboarding/presentation/pages/onboarding_page.dart';

import '../helpers/fake_reminder_scheduler.dart';
import '../helpers/figma_seed.dart';
import '../helpers/onboarding_harness.dart';
import '../helpers/test_database.dart';
import 'screenshot_helpers.dart';

void main() {
  setUpAll(loadScreenshotFonts);

  Future<void> shoot(
    WidgetTester tester,
    String file,
    void Function(OnboardingCubit cubit) setUp,
  ) async {
    useFigmaPhoneSize(tester);
    final db = createTestDatabase();
    final cubit = buildOnboardingCubit(db, FakeReminderScheduler());
    setUp(cubit);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: screenshotTheme(),
        home: BlocProvider.value(value: cubit, child: const OnboardingView()),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(OnboardingView),
      matchesGoldenFile('goldens/$file'),
    );
    await closeAfterTest(tester, db);
  }

  testWidgets('step 1, name', (tester) async {
    await shoot(
      tester,
      'onboarding_1_name.png',
      (cubit) => cubit.nameChanged('Yasmine'),
    );
  });

  testWidgets('step 2, payday (Figma frame)', (tester) async {
    await shoot(tester, 'onboarding_2_payday.png', (cubit) {
      cubit
        ..nameChanged('Yasmine')
        ..next()
        ..incomeChanged(1800);
    });
  });

  testWidgets('step 3, reminder', (tester) async {
    await shoot(tester, 'onboarding_3_reminder.png', (cubit) {
      cubit
        ..nameChanged('Yasmine')
        ..next()
        ..incomeChanged(1800)
        ..next();
    });
  });
}
