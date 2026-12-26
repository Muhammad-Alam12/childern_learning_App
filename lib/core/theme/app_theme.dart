import 'package:flutter/material.dart';

/// Harf design tokens. See docs/DESIGN.md for the art direction behind them.
///
/// Warm "phool patti" palette (v1.3): ivory grounds carry the calm; jewel
/// tones inspired by hand-painted truck art carry meaning. Pastel grounds carry the calm; saturated accents carry meaning (go, right,
/// listen). Every accent that holds white text or icons is at least 3:1
/// against white, and body text colours are at least 4.5:1 on every ground
/// (checked by test/core/design_tokens_test.dart).
class HarfColors {
  // Grounds (pastels)
  static const cream = Color(0xFFFFF3DD);
  static const paper = Color(0xFFFFFCF5);
  static const peach = Color(0xFFFFE4CC);
  static const mint = Color(0xFFD8F5DF);
  static const skyLight = Color(0xFFD6ECFF);
  static const lilac = Color(0xFFF1E0FA);
  static const butter = Color(0xFFFFF0B8);
  static const rose = Color(0xFFFFDDE8);

  // Accents (saturated). The *Deep shade is the pressed "lip" under a button.
  static const coral = Color(0xFFD9480F); // marigold-orange: primary action
  static const coralDark = Color(0xFFA3360B);
  static const sun = Color(0xFFFCC419); // highlight, stars, current stop
  static const sunDeep = Color(0xFFE09F00);
  static const leaf = Color(0xFF2B8A3E); // right / go on / done
  static const leafDeep = Color(0xFF1E6B2F);
  static const leafLight = Color(0xFFCFF0DA);
  static const sky = Color(0xFF1864AB); // listen / speak
  static const skyDeep = Color(0xFF114A80);
  static const plum = Color(0xFF862E9C); // words, shapes
  static const plumDeep = Color(0xFF65217A);
  static const berry = Color(0xFFC2255C);
  static const teal = Color(0xFF0B7285);

  // Ink
  static const ink = Color(0xFF2B1A3D);
  static const inkSoft = Color(0xFF574869);
  static const locked = Color(0xFFD8D2C8);
  static const lockedDeep = Color(0xFFB9B1A4);
  static const line = Color(0xFFEEDCC0);

  // Grown-up area: calmer, neutral.
  static const adultBg = Color(0xFFF5F3EF);
  static const adultCard = Colors.white;
  static const adultLine = Color(0xFFE6E1D8);
  static const adultAccent = Color(0xFF3B5B7A);

  /// Tile colours for letter buddies, picked by index. All hold white glyphs at 3:1+.
  static const tiles = [
    Color(0xFFD9480F), Color(0xFF1864AB), Color(0xFF2B8A3E), Color(0xFF862E9C), //
    Color(0xFFC2255C), Color(0xFF0B7285), Color(0xFFA61E4D), Color(0xFF5F3DC4),
  ];

  /// Darker shade of [c] for chunky depth lips and pressed states.
  static Color deep(Color c, [double amount = 0.22]) {
    final h = HSLColor.fromColor(c);
    return h.withLightness((h.lightness - amount).clamp(0.0, 1.0)).toColor();
  }
}

/// 4-point spacing scale.
class HarfSpace {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const xl = 24.0;
  static const xxl = 32.0;
}

/// Corner radii: everything a child touches is soft and chunky.
class HarfRadii {
  static const chip = 20.0;
  static const button = 28.0;
  static const card = 28.0;
  static const bigCard = 36.0;
  static const sheet = 32.0;
}

/// Minimum touch size for anything a child taps (dp).
const kChildTapTarget = 56.0;

/// Shadows: a solid "lip" under pressable things plus one soft ambient shadow.
class HarfShadows {
  static List<BoxShadow> lip(Color deep, double depth) => [
    BoxShadow(color: deep, offset: Offset(0, depth), blurRadius: 0),
  ];
  static List<BoxShadow> soft([double alpha = 0.08]) => [
    BoxShadow(
      color: const Color(0xFF2A2140).withValues(alpha: alpha),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
  ];
  static List<BoxShadow> card = [
    const BoxShadow(color: Color(0xFFE8D2B0), offset: Offset(0, 6), blurRadius: 0),
    BoxShadow(color: const Color(0xFF2A2140).withValues(alpha: 0.05), blurRadius: 16, offset: const Offset(0, 8)),
  ];
}

/// Motion rules: short, springy, and off when the phone or the grown-up asks
/// for less motion (MediaQuery.disableAnimations, set by both).
class HarfMotion {
  static const fast = Duration(milliseconds: 160);
  static const base = Duration(milliseconds: 280);
  static const slow = Duration(milliseconds: 420);
  static const page = Duration(milliseconds: 380);

  static const press = Curves.easeOut;
  static const spring = Curves.elasticOut;
  static const enter = Curves.easeOutCubic;

  static bool reduced(BuildContext context) => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [d], or zero when motion is reduced.
  static Duration of(BuildContext context, Duration d) => reduced(context) ? Duration.zero : d;
}

/// Font families. Emoji falls back to the system font on phones and to the
/// bundled test font in screenshot tests.
const emojiFallback = ['NotoColorEmoji', 'Noto Color Emoji'];

String uiFontFor(String localeCode) => switch (localeCode) {
  'ur' => 'NotoNastaliqUrdu',
  'ar' => 'NotoNaskhArabic',
  _ => 'Andika',
};

/// Rounded display face for titles and buttons. Fredoka covers Latin only, so
/// Urdu and Arabic titles keep their reading fonts.
String displayFontFor(String localeCode) => switch (localeCode) {
  'ur' || 'ar' => uiFontFor(localeCode),
  _ => 'Fredoka',
};

/// Nastaliq needs a lot more line height than other scripts.
double lineHeightFor(String fontFamily) => switch (fontFamily) {
  'NotoNastaliqUrdu' => 1.9,
  'NotoNaskhArabic' => 1.45,
  'Fredoka' => 1.2,
  _ => 1.25,
};

ThemeData buildTheme(String localeCode) {
  final family = uiFontFor(localeCode);
  final display = displayFontFor(localeCode);
  final h = lineHeightFor(family);
  final dh = lineHeightFor(display);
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
  TextStyle? d(TextStyle? t, double size, {FontWeight w = FontWeight.w600}) =>
      t?.copyWith(fontFamily: display, fontSize: size, height: dh, color: HarfColors.ink, fontWeight: w);
  TextStyle? s(TextStyle? t, {FontWeight? w}) => t?.copyWith(height: h, color: HarfColors.ink, fontWeight: w);
  final t = base.textTheme;
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(HarfRadii.button));
  return base.copyWith(
    textTheme: t.copyWith(
      displaySmall: d(t.displaySmall, 40, w: FontWeight.w700),
      headlineMedium: d(t.headlineMedium, 30, w: FontWeight.w700),
      headlineSmall: d(t.headlineSmall, 25),
      titleLarge: d(t.titleLarge, 22),
      titleMedium: s(t.titleMedium, w: FontWeight.w700),
      bodyLarge: s(t.bodyLarge),
      bodyMedium: s(t.bodyMedium),
      labelLarge: s(t.labelLarge, w: FontWeight.w700),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, kChildTapTarget),
        shape: shape,
        textStyle: TextStyle(fontFamily: display, fontSize: 20, fontWeight: FontWeight.w600, height: dh),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(64, kChildTapTarget),
        shape: shape,
        side: const BorderSide(color: HarfColors.coral, width: 2),
        foregroundColor: HarfColors.coralDark,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(64, kChildTapTarget), foregroundColor: HarfColors.coralDark),
    ),
    chipTheme: ChipThemeData(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(HarfRadii.chip)),
      side: const BorderSide(color: HarfColors.line),
      backgroundColor: Colors.white,
      selectedColor: HarfColors.peach,
      labelStyle: TextStyle(fontFamily: family, color: HarfColors.ink, height: h),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: HarfColors.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(HarfRadii.bigCard)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: HarfColors.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(HarfRadii.sheet))),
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

/// Calm theme for the grown-up area: neutral ground, plain cards, no bounce.
ThemeData buildAdultTheme(ThemeData kid) => kid.copyWith(
  scaffoldBackgroundColor: HarfColors.adultBg,
  colorScheme: kid.colorScheme.copyWith(primary: HarfColors.adultAccent, secondary: HarfColors.adultAccent),
  appBarTheme: AppBarTheme(
    backgroundColor: HarfColors.adultBg,
    surfaceTintColor: Colors.transparent,
    foregroundColor: HarfColors.ink,
    elevation: 0,
    titleTextStyle: kid.textTheme.titleLarge,
  ),
  cardTheme: CardThemeData(
    color: HarfColors.adultCard,
    elevation: 0,
    margin: EdgeInsets.zero,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: HarfColors.adultLine),
    ),
  ),
  chipTheme: kid.chipTheme.copyWith(
    selectedColor: const Color(0xFFDCE6F0),
    side: const BorderSide(color: HarfColors.adultLine),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    checkmarkColor: HarfColors.adultAccent,
  ),
  switchTheme: SwitchThemeData(
    thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? Colors.white : null),
    trackColor: WidgetStateProperty.resolveWith(
      (s) => s.contains(WidgetState.selected) ? HarfColors.adultAccent : null,
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(64, kChildTapTarget),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      side: const BorderSide(color: HarfColors.adultAccent, width: 1.5),
      foregroundColor: HarfColors.adultAccent,
    ),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(64, kChildTapTarget),
      backgroundColor: HarfColors.adultAccent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  ),
);

/// Text style for content in a pack's own script.
TextStyle contentStyle(String fontFamily, double size, {Color color = HarfColors.ink, FontWeight? weight}) => TextStyle(
  fontFamily: fontFamily,
  fontSize: size,
  height: lineHeightFor(fontFamily),
  color: color,
  fontWeight: weight,
  fontFamilyFallback: const ['Andika', ...emojiFallback],
);

/// Display (title) style for the interface language.
TextStyle displayStyle(
  BuildContext context,
  double size, {
  Color color = HarfColors.ink,
  FontWeight weight = FontWeight.w600,
}) {
  final code = Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
  final f = displayFontFor(code);
  return TextStyle(
    fontFamily: f,
    fontSize: size,
    height: lineHeightFor(f),
    color: color,
    fontWeight: weight,
    fontFamilyFallback: const ['Andika', ...emojiFallback],
  );
}

const emojiStyle = TextStyle(fontFamilyFallback: emojiFallback, height: 1.15);
