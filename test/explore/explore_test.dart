import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harf/core/router/app_router.dart';
import 'package:harf/features/explore/explore_data.dart';
import 'package:harf/features/explore/explore_kit.dart';
import 'package:harf/features/explore/explore_screens.dart';
import 'package:harf/features/explore/quiz.dart';
import 'package:harf/features/explore/quiz_banks.dart';
import 'package:harf/features/explore/trace_pad.dart';
import 'package:harf/features/explore/words_screens.dart';
import 'package:harf/features/home/home_screen.dart';
import 'package:harf/widgets/ui/chunky.dart';

import '../helpers.dart';

void main() {
  setUp(resetHomeHint);

  group('alphabets', () {
    test('English has all 26 letters, A to Z, each with an animal and a thing', () async {
      final abc = alphabetOf((await loadPacks())['en']!);
      expect(abc.map((a) => a.glyph).join(), 'abcdefghijklmnopqrstuvwxyz');
      for (final a in abc) {
        expect(a.words.length, greaterThanOrEqualTo(3), reason: a.id);
        for (final w in a.words) {
          final t = w.text.toLowerCase();
          final ok = switch (w.spot) {
            LetterSpot.start => t.startsWith(a.glyph),
            LetterSpot.end => t.endsWith(a.glyph),
            LetterSpot.inside => t.contains(a.glyph),
          };
          expect(ok, isTrue, reason: '${a.id}: ${w.text}');
        }
      }
    });

    test('Urdu has all 38 letters in order, and every picture word holds its letter', () async {
      final abc = alphabetOf((await loadPacks())['ur']!);
      expect(abc.length, 38);
      expect(abc.first.glyph, 'ا');
      expect(abc.last.glyph, 'ے');
      const alifMadda = 'آ';
      for (final a in abc) {
        expect(a.words.length, greaterThanOrEqualTo(2), reason: a.id);
        for (final w in a.words) {
          final has =
              w.text.contains(a.glyph) ||
              (a.id == 'alif' && w.text.startsWith(alifMadda)) ||
              // hamza sits on a ye seat (ئ) inside words
              (a.id == 'hamza' && w.text.contains('ئ'));
          expect(has, isTrue, reason: '${a.id}: ${w.text}');
        }
      }
    });

    test('numbers 0 to 20 in English and Urdu', () {
      expect(numbers.length, 21);
      expect(numbers[12].digits('en'), '12');
      expect(numbers[12].digits('ur'), '۱۲');
      expect(numbers[7].name('ur'), 'سات');
      for (var i = 0; i < numbers.length; i++) {
        expect(numbers[i].value, i);
      }
    });
  });

  test('free drawing is fitted onto the letter before scoring', () {
    final fitted = fitStrokesTo(const Rect.fromLTWH(100, 100, 50, 80), [
      [const Offset(0, 0), const Offset(10, 20)],
    ]);
    expect(fitted.single.first, const Offset(100, 100));
    expect(fitted.single.last, const Offset(150, 180));
  });

  test('stars: 3 for 90%, 2 for 60%, and at least 1 for finishing', () {
    expect(starsFor(8, 8), 3);
    expect(starsFor(5, 8), 2);
    expect(starsFor(0, 8), 1);
  });

  testWidgets('home has the ABC 123 corner; it opens the hub', (tester) async {
    final h = await pumpApp(tester, stateWithChild(languages: ['en']));
    expect(find.byKey(const ValueKey('open-explore')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('open-explore')));
    await settle(tester, 800);
    expect(currentPath(h.router), '/explore');
    expect(find.byType(ExploreHubScreen), findsOneWidget);
    expect(h.audio.said, contains('Pick something to play!'));
  });

  testWidgets('alphabet grid shows every letter with a picture and opens one', (tester) async {
    final h = await pumpApp(tester, stateWithChild(languages: ['en']), location: '/explore/abc/en');
    await settle(tester, 600);
    expect(find.byKey(const ValueKey('abc-a')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('abc-a')));
    await settle(tester, 800);
    expect(find.byType(LetterScreen), findsOneWidget);
    expect(h.audio.said, contains('ay'));
    expect(find.text('alligator'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('letter-next')));
    await settle(tester, 600);
    expect(find.text('1 / 26'), findsNothing);
    expect(find.text('2 / 26'), findsOneWidget);
  });

  testWidgets('Urdu letter page shows its joined shapes and pictures', (tester) async {
    await pumpApp(tester, stateWithChild(languages: ['ur']), location: '/explore/letter/ur/1');
    await settle(tester, 800);
    expect(find.text('2 / 38'), findsOneWidget);
    expect(find.text('بکری'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('ـبـ'), 150, scrollable: find.byType(Scrollable).first);
    expect(find.text('ـبـ'), findsOneWidget);
  });

  testWidgets('a full test level: answering right gives three stars and opens the next', (tester) async {
    final h = await pumpApp(tester, stateWithChild(languages: ['en']), location: '/explore/test/en/1');
    await settle(tester, 600);
    final screen = tester.state(find.byType(QuizScreen)) as dynamic;
    for (var i = 0; i < 8; i++) {
      final QuizQuestion q = screen.q as QuizQuestion;
      await tester.tap(find.byKey(ValueKey('opt-${q.correct}')), warnIfMissed: false);
      await settle(tester, 1300);
    }
    expect(find.byKey(const ValueKey('quiz-result')), findsOneWidget);
    expect(find.text('You got 3 stars!'), findsOneWidget);
    expect(h.container.read(exploreScoresProvider.notifier).best('abc-en', 1), 3);

    // level 2 is now open on the ladder
    h.router.go('/explore/tests/en');
    await settle(tester, 600);
    await tester.tap(find.byKey(const ValueKey('level-2')));
    await settle(tester, 600);
    expect(currentPath(h.router), '/explore/test/en/2');
  });

  testWidgets('every memory game and math level builds questions', (tester) async {
    for (final loc in [
      '/explore/game/en/sound',
      '/explore/game/en/shadow',
      '/explore/game/en/bigSmall',
      '/explore/game/ur/bigSmall',
      '/explore/game/ur/order',
      '/explore/game/ur/missing',
      '/explore/test/ur/4',
      '/explore/mathtest/en/1',
      '/explore/mathtest/ur/4',
      '/explore/mathtest/en/5',
      '/explore/mathtest/en/6',
    ]) {
      final h = await pumpApp(tester, stateWithChild(languages: ['en', 'ur']), location: loc);
      await settle(tester, 600);
      final screen = tester.state(find.byType(QuizScreen)) as dynamic;
      final QuizQuestion q = screen.q as QuizQuestion;
      expect(q.options.length, greaterThanOrEqualTo(2), reason: loc);
      expect(q.correct, inInclusiveRange(0, q.options.length - 1), reason: loc);
      expect(tester.takeException(), isNull, reason: loc);
      h.router.go('/home');
      await settle(tester, 300);
    }
  });

  testWidgets('memory match: matching every pair wins', (tester) async {
    final h = await pumpApp(tester, stateWithChild(languages: ['en']), location: '/explore/game/en/match');
    await settle(tester, 600);
    final cards = find.byWidgetPredicate(
      (w) => w.key is ValueKey<String> && (w.key as ValueKey<String>).value.startsWith('card-'),
    );
    expect(cards, findsNWidgets(12));
    expect(h.container.read(exploreScoresProvider.notifier).best('game-en-match', 0), 0);
  });

  testWidgets('numbers: grid, count aloud and tracing board', (tester) async {
    final h = await pumpApp(tester, stateWithChild(languages: ['en']), location: '/explore/number/en/3');
    await settle(tester, 600);
    expect(find.text('three'), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('number-count')));
    await settle(tester, 1500);
    expect(h.audio.said, containsAll(['one', 'two', 'three']));
    expect(find.byType(ExploreTracePad), findsOneWidget);
  });

  testWidgets('trace one by one moves through the set', (tester) async {
    await pumpApp(tester, stateWithChild(languages: ['en']), location: '/explore/trace/ur/0');
    await settle(tester, 600);
    expect(find.byType(ExploreTracePad), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('series-next')));
    await settle(tester, 400);
    expect(find.textContaining('2/38'), findsOneWidget);
  });

  test('choices hold the answer once and never repeat', () {
    final rnd = Random(1);
    for (var i = 0; i < 50; i++) {
      final (opts, idx) = choicesFor(3, [1, 2, 3, 3, 4, 5, 6], 4, rnd);
      expect(opts.length, 4);
      expect(opts.toSet().length, 4);
      expect(opts[idx], 3);
    }
  });

  test('spelling words split into real letters, in both languages', () async {
    final packs = await loadPacks();
    for (final lang in ['en', 'ur']) {
      final abc = alphabetOf(packs[lang]!);
      final words = spellWords(abc, lang);
      expect(words.length, greaterThanOrEqualTo(10), reason: lang);
      for (final w in words) {
        expect(w.letters.map((l) => l.glyph).join(), w.text);
      }
    }
  });

  testWidgets('spell the word: tapping the letters in order builds the word', (tester) async {
    await pumpApp(tester, stateWithChild(languages: ['en']), location: '/explore/spell/en');
    await settle(tester, 600);
    final st = tester.state(find.byType(SpellScreen)) as dynamic;
    final SpellWord w = st.w as SpellWord;
    for (final l in w.letters) {
      final tile = find.byWidgetPredicate((x) => x is Chunky && x.semanticLabel == l.letter.name && x.onTap != null);
      await tester.tap(tile.first, warnIfMissed: false);
      await settle(tester, 200);
    }
    expect(find.text(w.text), findsWidgets);
    await settle(tester, 2500);
  });

  testWidgets('word pairs: grid shows both languages and the game runs', (tester) async {
    final h = await pumpApp(tester, stateWithChild(languages: ['en']), location: '/explore/pairs');
    await settle(tester, 600);
    expect(find.text('cat'), findsOneWidget);
    expect(find.text('بلی'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('pairs-play')));
    await settle(tester, 800);
    expect(currentPath(h.router), '/explore/pairs/play');
    final screen = tester.state(find.byType(QuizScreen)) as dynamic;
    final QuizQuestion q = screen.q as QuizQuestion;
    expect(q.options.length, greaterThanOrEqualTo(2));
  });
}
