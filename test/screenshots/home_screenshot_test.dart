// Renders the Home screen at the Figma frame size (390 x 844) and saves it
// as a PNG for the README.
//
// Update the image with:
//   flutter test test/screenshots --update-goldens
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/theme/app_theme.dart';
import 'package:mizania/features/home/data/datasources/home_local_data_source.dart';
import 'package:mizania/features/home/data/repositories/home_repository_impl.dart';
import 'package:mizania/features/home/domain/usecases/get_home_overview.dart';
import 'package:mizania/features/home/presentation/bloc/home_bloc.dart';
import 'package:mizania/features/home/presentation/pages/home_page.dart';

const _emojiFamily = 'ScreenshotEmoji';

Future<void> _loadFonts() async {
  final outfit = FontLoader('Outfit');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    outfit.addFont(rootBundle.load('assets/fonts/Outfit-$weight.ttf'));
  }
  await outfit.load();

  // Tests have no system fonts, so emoji need a font file. On Windows we
  // borrow Segoe UI Emoji, elsewhere the emoji just won't show.
  final emojiFile = File('C:/Windows/Fonts/seguiemj.ttf');
  if (emojiFile.existsSync()) {
    final bytes = emojiFile.readAsBytesSync();
    final emoji = FontLoader(_emojiFamily)
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await emoji.load();
  }
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('home screen', (tester) async {
    // iPhone 13 size like the Figma frame, with its 48px status bar
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 48 * 3);
    addTearDown(tester.view.reset);

    final bloc = HomeBloc(
      getHomeOverview: GetHomeOverview(
        HomeRepositoryImpl(HomeLocalDataSourceImpl()),
      ),
      clock: () => DateTime(2025, 10, 30, 18),
    )..add(const HomeStarted());
    addTearDown(bloc.close);

    final theme = AppTheme.light();

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme.copyWith(
          textTheme: theme.textTheme.apply(fontFamilyFallback: [_emojiFamily]),
        ),
        home: BlocProvider.value(value: bloc, child: const HomeView()),
      ),
    );

    // SVG icons are decoded off the test clock
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();

    await expectLater(find.byType(HomeView), matchesGoldenFile('goldens/home.png'));
  });
}
