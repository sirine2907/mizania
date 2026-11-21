import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/theme/app_theme.dart';
import 'package:mizania/core/widgets/mizania_bottom_nav.dart';

const _emojiFamily = 'ScreenshotEmoji';

/// Tests have no fonts at all, so load Outfit from the assets. Emoji need a
/// font file too: on Windows we borrow Segoe UI Emoji, elsewhere they just
/// won't show.
Future<void> loadScreenshotFonts() async {
  final outfit = FontLoader('Outfit');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    outfit.addFont(rootBundle.load('assets/fonts/Outfit-$weight.ttf'));
  }
  await outfit.load();

  // Material icons ship with the app (uses-material-design: true)
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();

  final emojiFile = File('C:/Windows/Fonts/seguiemj.ttf');
  if (emojiFile.existsSync()) {
    final bytes = emojiFile.readAsBytesSync();
    final emoji = FontLoader(_emojiFamily)
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await emoji.load();
  }
}

/// The app theme, with the emoji font as fallback.
ThemeData screenshotTheme() {
  final theme = AppTheme.light();
  return theme.copyWith(
    textTheme: theme.textTheme.apply(fontFamilyFallback: [_emojiFamily]),
  );
}

/// Same size as the Figma frames (390 x 844) with their 48px status bar.
void useFigmaPhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  tester.view.padding = const FakeViewPadding(top: 48 * 3);
  addTearDown(tester.view.reset);
}

/// SVG icons are decoded off the fake test clock, give them a moment.
Future<void> waitForSvgs(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  await tester.pump();
}

/// Puts a tab inside a Scaffold with the bottom nav, like the Figma frames.
/// The real app does the same in ShellPage.
Widget withBottomNav(Widget tab, NavTab current) {
  return Scaffold(
    extendBody: true,
    bottomNavigationBar: MizaniaBottomNav(
      currentTab: current,
      onTabSelected: (_) {},
      onAddPressed: () {},
    ),
    body: tab,
  );
}
