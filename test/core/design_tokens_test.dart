import 'dart:math';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harf/core/theme/app_theme.dart';
import 'package:harf/features/home/world_map.dart';

double _lum(Color c) {
  double ch(double v) => v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double contrast(Color a, Color b) {
  final x = _lum(a), y = _lum(b);
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  const white = Color(0xFFFFFFFF);
  final grounds = [
    HarfColors.cream, HarfColors.paper, HarfColors.peach, HarfColors.mint, HarfColors.skyLight, //
    HarfColors.lilac, HarfColors.butter, HarfColors.rose, HarfColors.adultBg, white,
  ];

  test('body text colours meet WCAG AA (4.5:1) on every ground', () {
    for (final g in grounds) {
      expect(contrast(HarfColors.ink, g), greaterThanOrEqualTo(4.5), reason: 'ink on $g');
      expect(contrast(HarfColors.inkSoft, g), greaterThanOrEqualTo(4.5), reason: 'inkSoft on $g');
    }
    expect(contrast(HarfColors.coralDark, HarfColors.cream), greaterThanOrEqualTo(4.5));
    expect(contrast(HarfColors.adultAccent, white), greaterThanOrEqualTo(4.5));
  });

  test('accents that carry white icons or large labels reach 3:1 (AA large / non-text)', () {
    for (final c in [
      HarfColors.coral,
      HarfColors.leaf,
      HarfColors.sky,
      HarfColors.plum,
      HarfColors.berry,
      HarfColors.teal,
      ...HarfColors.tiles,
    ]) {
      expect(contrast(white, c), greaterThanOrEqualTo(3.0), reason: '$c');
    }
  });

  test('unit banners hold small white text at 4.5:1', () {
    for (final t in MapTheme.all) {
      expect(contrast(white, t.banner), greaterThanOrEqualTo(4.5), reason: t.id);
    }
  });

  test('region grounds keep ink text readable (night uses light-on-dark pills)', () {
    for (final t in MapTheme.all.where((t) => !t.dark)) {
      expect(contrast(HarfColors.ink, t.top), greaterThanOrEqualTo(4.5), reason: t.id);
      expect(contrast(HarfColors.ink, t.bottom), greaterThanOrEqualTo(4.5), reason: t.id);
    }
  });

  test('type: display face is Fredoka for English and the reading fonts for Urdu/Arabic', () {
    expect(displayFontFor('en'), 'Fredoka');
    expect(displayFontFor('ur'), 'NotoNastaliqUrdu');
    expect(displayFontFor('ar'), 'NotoNaskhArabic');
    expect(kChildTapTarget, greaterThanOrEqualTo(56));
  });
}
