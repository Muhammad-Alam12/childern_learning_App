import 'package:flutter/material.dart';

/// Warm, high-contrast palette with rounded shapes.
class HarfColors {
  static const cream = Color(0xFFFFF4E0);
  static const paper = Color(0xFFFFFBF3);
  static const coral = Color(0xFFFF6B4A);
  static const coralDark = Color(0xFFD94A2B);
  static const sun = Color(0xFFFFC93C);
  static const leaf = Color(0xFF2FAE60);
  static const leafLight = Color(0xFFBFEBC9);
  static const sky = Color(0xFF3FA9F5);
  static const skyLight = Color(0xFFD6EEFF);
  static const plum = Color(0xFF7C4DFF);
  static const ink = Color(0xFF2B2340);
  static const inkSoft = Color(0xFF5C5470);
  static const locked = Color(0xFFD9D2C5);

  /// Tile colours for letter buddies, picked by index.
  static const tiles = [
    Color(0xFFFF6B4A), Color(0xFF3FA9F5), Color(0xFF2FAE60), Color(0xFF7C4DFF), //
    Color(0xFFFF9F1C), Color(0xFFE84393), Color(0xFF00A8A8), Color(0xFF8D6E63),
  ];
}

/// Font families. Emoji falls back to the system font on phones and to the
/// bundled test font in screenshot tests.
const emojiFallback = ['NotoColorEmoji', 'Noto Color Emoji'];

String uiFontFor(String localeCode) => switch (localeCode) {
  'ur' => 'NotoNastaliqUrdu',
  'ar' => 'NotoNaskhArabic',
  _ => 'Andika',
};

/// Nastaliq needs a lot more line height than other scripts.
double lineHeightFor(String fontFamily) => switch (fontFamily) {
  'NotoNastaliqUrdu' => 1.9,
  'NotoNaskhArabic' => 1.45,
  _ => 1.25,
};

ThemeData buildTheme(String localeCode) {
  final family = uiFontFor(localeCode);
  final h = lineHeightFor(family);
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: HarfColors.coral,
      primary: HarfColors.coral,
      secondary: HarfColors.sky,
      surface: HarfColors.paper,
      onSurface: HarfColors.ink,
    ),
    scaffoldBackgroundColor: HarfColors.cream,
    fontFamily: family,
    fontFamilyFallback: const ['Andika', ...emojiFallback],
  );
  TextStyle? s(TextStyle? t, {FontWeight? w}) => t?.copyWith(height: h, color: HarfColors.ink, fontWeight: w);
  final t = base.textTheme;
  return base.copyWith(
    textTheme: t.copyWith(
      displaySmall: s(t.displaySmall, w: FontWeight.w700),
      headlineMedium: s(t.headlineMedium, w: FontWeight.w700),
      headlineSmall: s(t.headlineSmall, w: FontWeight.w700),
      titleLarge: s(t.titleLarge, w: FontWeight.w700),
      titleMedium: s(t.titleMedium, w: FontWeight.w700),
      bodyLarge: s(t.bodyLarge),
      bodyMedium: s(t.bodyMedium),
      labelLarge: s(t.labelLarge, w: FontWeight.w700),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 56),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        textStyle: TextStyle(fontFamily: family, fontSize: 18, fontWeight: FontWeight.w700, height: h),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        side: const BorderSide(color: HarfColors.coral, width: 2),
      ),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {TargetPlatform.android: FadeForwardsPageTransitionsBuilder()},
    ),
  );
}

/// Text style for content in a pack's own script.
TextStyle contentStyle(String fontFamily, double size, {Color color = HarfColors.ink, FontWeight? weight}) => TextStyle(
  fontFamily: fontFamily,
  fontSize: size,
  height: lineHeightFor(fontFamily),
  color: color,
  fontWeight: weight,
  fontFamilyFallback: const ['Andika', ...emojiFallback],
);

const emojiStyle = TextStyle(fontFamilyFallback: emojiFallback, height: 1.15);
