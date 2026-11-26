// Draws the app icon with the app's own colors and font, then saves the
// PNGs that flutter_launcher_icons turns into Android and iOS icons.
//
// Run it again after changing the icon:
//   flutter test tool/app_icon/make_app_icon_test.dart
//   dart run flutter_launcher_icons
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mizania/core/theme/app_colors.dart';

const double size = 1024;

/// Violet to coral, like the add button.
const gradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [AppColors.violet, AppColors.coral],
);

/// The lowercase "m" in Outfit ExtraBold with a yellow coin on its
/// shoulder. [scale] shrinks it for the adaptive icon's safe zone.
class Glyph extends StatelessWidget {
  final double scale;

  const Glyph({super.key, required this.scale});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Transform.scale(
        scale: scale,
        child: SizedBox(
          width: 760,
          height: 760,
          child: Stack(
            alignment: Alignment.center,
            children: [
              const Positioned(
                top: 60,
                child: Text(
                  'm',
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontWeight: FontWeight.w800,
                    fontSize: 620,
                    height: 1,
                    color: AppColors.surface,
                  ),
                ),
              ),
              Positioned(
                top: 120,
                right: 70,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: const BoxDecoration(
                    color: AppColors.yellow,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

Future<void> save(WidgetTester tester, Widget icon, String path) async {
  final key = GlobalKey();
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: key,
          child: SizedBox(width: size, height: size, child: icon),
        ),
      ),
    ),
  );

  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    final file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('app icon', (tester) async {
    tester.view.physicalSize = const Size(size, size);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final outfit = FontLoader('Outfit')
      ..addFont(rootBundle.load('assets/fonts/Outfit-ExtraBold.ttf'));
    await outfit.load();

    const background = DecoratedBox(
      decoration: BoxDecoration(gradient: gradient),
    );

    // Full icon: iOS and older Android phones
    await save(
      tester,
      const Stack(
        fit: StackFit.expand,
        children: [background, Glyph(scale: 1)],
      ),
      'assets/icon/icon.png',
    );

    // Adaptive icon (Android 8+): the phone cuts the shape, so the glyph
    // stays inside the middle 60%
    await save(tester, background, 'assets/icon/background.png');
    await save(tester, const Glyph(scale: 0.62), 'assets/icon/foreground.png');
  });
}
