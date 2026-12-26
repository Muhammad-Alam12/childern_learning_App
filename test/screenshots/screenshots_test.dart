// Renders key screens to docs/screenshots/ with the real bundled fonts.
//
// Runs only when goldens are being updated, so CI skips it:
//   flutter test --update-goldens test/screenshots
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harf/app.dart';
import 'package:harf/core/providers.dart';
import 'package:harf/core/storage/app_state.dart';
import 'package:harf/features/home/home_screen.dart';
import 'package:harf/features/lesson/activities/choice.dart';
import 'package:harf/features/rewards/garden_screen.dart';
import 'package:harf/features/onboarding/onboarding_screen.dart';
import 'package:harf/features/splash/splash_screen.dart';
import 'package:harf/learning/curriculum.dart';

import '../helpers.dart';

String? _flutterRoot() {
  final env = Platform.environment['FLUTTER_ROOT'];
  if (env != null && env.isNotEmpty) return env;
  final exe = Platform.resolvedExecutable;
  final i = exe.indexOf('/bin/cache/');
  return i > 0 ? exe.substring(0, i) : null;
}

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  var any = false;
  for (final p in paths) {
    final f = File(p);
    if (!f.existsSync()) continue;
    any = true;
    loader.addFont(Future.value(ByteData.sublistView(f.readAsBytesSync())));
  }
  if (any) await loader.load();
}

Future<void> loadRealFonts() async {
  await _loadFont('Andika', ['assets/fonts/Andika-Regular.ttf', 'assets/fonts/Andika-Bold.ttf']);
  await _loadFont('Fredoka', [
    'assets/fonts/Fredoka-Medium.ttf',
    'assets/fonts/Fredoka-SemiBold.ttf',
    'assets/fonts/Fredoka-Bold.ttf',
  ]);
  await _loadFont('NotoNastaliqUrdu', ['assets/fonts/NotoNastaliqUrdu.ttf']);
  await _loadFont('NotoNaskhArabic', ['assets/fonts/NotoNaskhArabic.ttf']);
  final root = _flutterRoot();
  if (root != null) {
    await _loadFont('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
    await _loadFont('NotoColorEmoji', ['$root/engine/src/flutter/txt/third_party/fonts/NotoColorEmoji.ttf']);
    await _loadFont('Roboto', ['$root/bin/cache/artifacts/material_fonts/Roboto-Regular.ttf']);
  }
}

const shotSize = Size(412, 892);

Future<void> shot(WidgetTester tester, String name) async {
  await expectLater(find.byType(HarfApp), matchesGoldenFile('../../docs/screenshots/$name.png'));
}

AppState progressed({String ui = 'en', List<String> langs = const ['en', 'ur', 'ar'], String active = 'en'}) {
  final s = stateWithChild(languages: langs, active: active, ui: ui);
  return s;
}

Future<void> markDone(Harness h, String lang, int count) async {
  final cur = h.container.read(curriculumProvider(lang))!;
  final p = h.state.activeChild!.progressFor(lang);
  for (final n in cur.nodes.take(count)) {
    p.nodeScores[n.id] = 1.0;
  }
  for (final id in cur.lettersBefore(2)) {
    p.stat(id)
      ..box = 2
      ..attempts = 3
      ..correct = 3;
  }
  p.stat(cur.units[2][1])
    ..attempts = 4
    ..correct = 1;
  p.stickers.addAll(stickerSet.take(count));
  p.lessonsCompleted = count;
  h.state.usageSeconds['c1'] = {
    for (var i = 0; i < 7; i++) dayKey(fixedNow.subtract(Duration(days: i))): [540, 720, 300, 900, 600, 0, 780][i],
  };
  h.container.read(appProvider.notifier).setDailyLimit(20);
}

void main() {
  final enabled = autoUpdateGoldenFiles;

  setUp(() async {
    resetHomeHint();
    resetGardenMemory();
    await loadRealFonts();
  });

  testWidgets('01 splash', (tester) async {
    await pumpApp(
      tester,
      AppState(settings: AppSettings(uiLocale: 'en')),
      location: '/splash',
      size: shotSize,
    );
    await tester.pump(const Duration(milliseconds: 1200));
    expect(find.byType(SplashScreen), findsOneWidget);
    await shot(tester, '01_splash');
    await settle(tester, 2000);
  }, skip: !enabled);

  testWidgets('02 onboarding languages', (tester) async {
    await pumpApp(
      tester,
      AppState(settings: AppSettings(uiLocale: 'en')),
      location: '/onboarding',
      size: shotSize,
    );
    await tester.tap(find.text('Next'));
    await settle(tester, 800);
    await tester.tap(find.text('اردو'));
    await settle(tester, 400);
    expect(find.byType(OnboardingScreen), findsOneWidget);
    await shot(tester, '02_onboarding_languages');
  }, skip: !enabled);

  testWidgets('03 onboarding welcome in Urdu', (tester) async {
    await pumpApp(
      tester,
      AppState(settings: AppSettings(uiLocale: 'ur')),
      location: '/onboarding',
      size: shotSize,
    );
    await settle(tester, 600);
    await shot(tester, '03_onboarding_welcome_ur');
  }, skip: !enabled);

  testWidgets('04 home map English', (tester) async {
    final h = await pumpApp(tester, progressed(), size: shotSize);
    await markDone(h, 'en', 5);
    h.container.read(appProvider.notifier).setActiveLanguage('en');
    await settle(tester, 1200);
    await shot(tester, '04_home_en');
  }, skip: !enabled);

  testWidgets('05 home map Urdu', (tester) async {
    final h = await pumpApp(
      tester,
      progressed(ui: 'ur', active: 'ur'),
      size: shotSize,
    );
    await markDone(h, 'ur', 3);
    h.container.read(appProvider.notifier).setActiveLanguage('ur');
    await settle(tester, 1200);
    await shot(tester, '05_home_ur');
  }, skip: !enabled);

  testWidgets('06 letter tracing', (tester) async {
    await pumpApp(
      tester,
      progressed(langs: ['en']),
      location: '/lesson/en/u0-letters',
      size: shotSize,
    );
    await settle(tester, 600);
    await tester.tap(find.bySemanticsLabel('Next'));
    await settle(tester, 800);
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pump();
    }
    final canvas = find.byKey(const ValueKey('trace-canvas'));
    final box = tester.getRect(canvas);
    // trace the top curve of the "s"
    final g = await tester.startGesture(box.topLeft + Offset(box.width * 0.74, box.height * 0.24));
    for (final p in [
      const Offset(0.62, 0.17),
      const Offset(0.48, 0.15),
      const Offset(0.36, 0.2),
      const Offset(0.3, 0.3),
      const Offset(0.36, 0.4),
      const Offset(0.5, 0.47),
      const Offset(0.6, 0.52),
    ]) {
      await g.moveTo(box.topLeft + Offset(box.width * p.dx, box.height * p.dy));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await g.up();
    await settle(tester, 300);
    await shot(tester, '06_letter_tracing');
    await settle(tester, 2000);
  }, skip: !enabled);

  testWidgets('07 story reader', (tester) async {
    final h = await pumpApp(tester, progressed(langs: ['en']), size: shotSize);
    final cur = h.container.read(curriculumProvider('en'))!;
    final story = cur.nodes.firstWhere((n) => n.type == NodeType.story);
    h.router.go('/lesson/en/${story.id}');
    await settle(tester, 800);
    await tester.tap(find.byKey(const ValueKey('story-next')));
    await settle(tester, 600);
    await tester.tap(find.byKey(const ValueKey('story-next')));
    await settle(tester, 1200);
    await shot(tester, '07_story_reader');
  }, skip: !enabled);

  testWidgets('08 parent dashboard', (tester) async {
    final h = await pumpApp(tester, progressed(), size: shotSize);
    await markDone(h, 'en', 6);
    h.router.go('/parent');
    await settle(tester, 800);
    await tester.drag(find.byType(ListView).first, const Offset(0, -330));
    await settle(tester, 600);
    await shot(tester, '08_parent_dashboard');
  }, skip: !enabled);

  testWidgets('09 Arabic letter shapes', (tester) async {
    await pumpApp(
      tester,
      progressed(langs: ['ar'], active: 'ar', ui: 'ar'),
      location: '/lesson/ar/u0-forms',
      size: shotSize,
    );
    await settle(tester, 1500);
    // past alif (which does not join) to ب, a joining letter
    await tester.tap(find.bySemanticsLabel('التالي'));
    await settle(tester, 1600);
    final board = tester.widget<ChoiceBoard>(find.byType(ChoiceBoard));
    await tester.tap(find.byKey(ValueKey('option-${board.answerId}')));
    await settle(tester, 4000);
    await shot(tester, '09_arabic_letter_forms');
  }, skip: !enabled);

  testWidgets('10 blending in Urdu', (tester) async {
    final h = await pumpApp(
      tester,
      progressed(langs: ['ur'], active: 'ur', ui: 'ur'),
      size: shotSize,
    );
    h.router.go('/lesson/ur/u1-blend');
    await settle(tester, 800);
    await tester.tap(find.byKey(const ValueKey('blend-letter-0')));
    await settle(tester, 400);
    await tester.tap(find.byKey(const ValueKey('blend-letter-1')));
    await settle(tester, 700);
    await shot(tester, '10_blending_ur');
  }, skip: !enabled);

  testWidgets('11 rewards: lesson complete with a new sticker', (tester) async {
    await pumpApp(
      tester,
      progressed(langs: ['en']),
      location: '/lesson/en/u0-sounds',
      size: shotSize,
    );
    var steps = 0;
    while (find.byType(ChoiceBoard).evaluate().isNotEmpty && steps < 20) {
      final board = tester.widget<ChoiceBoard>(find.byType(ChoiceBoard));
      await tester.tap(find.byKey(ValueKey('option-${board.answerId}')));
      await settle(tester, 1600);
      steps++;
    }
    await settle(tester, 1500);
    await shot(tester, '11_rewards_sticker');
  }, skip: !enabled);

  testWidgets('12 garden', (tester) async {
    final h = await pumpApp(tester, progressed(), size: shotSize);
    await markDone(h, 'en', 14);
    await markDone(h, 'ur', 9);
    h.router.push('/garden');
    await settle(tester, 1000);
    await shot(tester, '12_garden');
    await settle(tester, 2500);
  }, skip: !enabled);

  testWidgets('13 sticker book', (tester) async {
    final h = await pumpApp(tester, progressed(), size: shotSize);
    await markDone(h, 'en', 13);
    h.router.push('/stickers');
    await settle(tester, 1500);
    await shot(tester, '13_sticker_book');
  }, skip: !enabled);

  testWidgets('14 world map further along (forest, mountains)', (tester) async {
    final h = await pumpApp(tester, progressed(langs: ['en']), size: shotSize);
    final cur = h.container.read(curriculumProvider('en'))!;
    final idx = cur.nodes.indexWhere((n) => n.unit == 3);
    await markDone(h, 'en', idx + 1);
    h.container.read(appProvider.notifier).setActiveLanguage('en');
    await settle(tester, 1600);
    await shot(tester, '14_home_world_map');
  }, skip: !enabled);

  testWidgets('15 meet a letter (Urdu)', (tester) async {
    await pumpApp(
      tester,
      progressed(langs: ['ur'], active: 'ur', ui: 'ur'),
      location: '/lesson/ur/u0-letters',
      size: shotSize,
    );
    await settle(tester, 1500);
    await shot(tester, '15_meet_letter_ur');
  }, skip: !enabled);

  // ---------------------------------------------------------- ABC and 123 corner
  Future<void> explore(WidgetTester tester, String location, String name, {String ui = 'en'}) async {
    await pumpApp(
      tester,
      progressed(ui: ui, langs: ['en', 'ur']),
      location: location,
      size: shotSize,
    );
    await settle(tester, 1200);
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pump();
    }
    await shot(tester, name);
    await settle(tester, 1500);
  }

  testWidgets('16 explore hub', (tester) => explore(tester, '/explore', '16_explore_hub'), skip: !enabled);
  testWidgets('17 English alphabet', (tester) => explore(tester, '/explore/abc/en', '17_alphabet_en'), skip: !enabled);
  testWidgets(
    '18 Urdu alphabet',
    (tester) => explore(tester, '/explore/abc/ur', '18_alphabet_ur', ui: 'ur'),
    skip: !enabled,
  );
  testWidgets('19 letter page', (tester) => explore(tester, '/explore/letter/en/1', '19_letter_page'), skip: !enabled);
  testWidgets('20 test levels', (tester) => explore(tester, '/explore/test/ur/2', '20_test_ur'), skip: !enabled);
  testWidgets('21 numbers', (tester) => explore(tester, '/explore/number/en/5', '21_number'), skip: !enabled);
  testWidgets('22 math game', (tester) => explore(tester, '/explore/mathtest/en/4', '22_math_add'), skip: !enabled);
  testWidgets(
    '23 memory match',
    (tester) => explore(tester, '/explore/game/ur/match', '23_memory_match'),
    skip: !enabled,
  );
  testWidgets(
    '24 trace one by one',
    (tester) => explore(tester, '/explore/trace/ur/3', '24_trace_series_ur'),
    skip: !enabled,
  );
  testWidgets('25 my deen', (tester) => explore(tester, '/explore/deen', '25_deen_choose'), skip: !enabled);
  testWidgets('26 kalima', (tester) => explore(tester, '/explore/deen/t/kalima', '26_deen_kalima'), skip: !enabled);
  testWidgets(
    '27 duas',
    (tester) => explore(tester, '/explore/deen/t/duas', '27_deen_duas_ur', ui: 'ur'),
    skip: !enabled,
  );
  testWidgets('28 qaida', (tester) => explore(tester, '/explore/deen/qaida', '28_deen_qaida'), skip: !enabled);
  testWidgets(
    '29 wudu game',
    (tester) => explore(tester, '/explore/deen/wudu-game', '29_deen_wudu_game'),
    skip: !enabled,
  );
  testWidgets(
    '30 qaida lesson',
    (tester) => explore(tester, '/explore/deen/qaida/tanween', '30_qaida_tanween'),
    skip: !enabled,
  );
  testWidgets(
    '31 surah word by word',
    (tester) => explore(tester, '/explore/deen/surah/1', '31_surah_fatiha'),
    skip: !enabled,
  );
  testWidgets(
    '32 important people',
    (tester) => explore(tester, '/explore/deen/t/people', '32_deen_people_ur', ui: 'ur'),
    skip: !enabled,
  );
}
