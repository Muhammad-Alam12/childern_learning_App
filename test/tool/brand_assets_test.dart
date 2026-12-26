// Renders the launcher icon and splash images from the code-drawn logo.
// Runs only with: flutter test --update-goldens test/tool
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harf/widgets/harf_logo.dart';

Future<void> _font(String family, String path) async {
  final l = FontLoader(family)..addFont(Future.value(ByteData.sublistView(File(path).readAsBytesSync())));
  await l.load();
}

Future<void> render(WidgetTester tester, String path, double canvas, Widget child) async {
  tester.view.physicalSize = Size.square(canvas);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: const ValueKey('brand'),
          child: SizedBox.square(
            dimension: canvas,
            child: Center(child: child),
          ),
        ),
      ),
    ),
  );
  await expectLater(find.byKey(const ValueKey('brand')), matchesGoldenFile('../../$path'));
}

void main() {
  final enabled = autoUpdateGoldenFiles;
  setUp(() async {
    await _font('NotoNaskhArabic', 'assets/fonts/NotoNaskhArabic.ttf');
    await _font('Andika', 'assets/fonts/Andika-Bold.ttf');
  });

  testWidgets(
    'launcher icon',
    (t) => render(t, 'assets/icon/app_icon.png', 1024, const HarfLogo(size: 1024)),
    skip: !enabled,
  );
  testWidgets(
    'adaptive foreground',
    (t) => render(t, 'assets/icon/app_icon_foreground.png', 1024, const HarfLogo(size: 1024, foregroundOnly: true)),
    skip: !enabled,
  );
  testWidgets(
    'splash',
    (t) => render(t, 'assets/splash/splash_logo.png', 720, const HarfLogo(size: 720)),
    skip: !enabled,
  );
  testWidgets(
    'splash android 12',
    (t) => render(t, 'assets/splash/splash_logo_android12.png', 960, const HarfLogo(size: 560)),
    skip: !enabled,
  );
}
