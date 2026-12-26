import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harf/features/explore/deen_data.dart';
import 'package:harf/features/explore/deen_screens.dart';
import 'package:harf/features/explore/quiz.dart';
import 'package:harf/features/home/home_screen.dart';

import '../helpers.dart';

void main() {
  setUp(resetHomeHint);

  group('content', () {
    test('every topic has cards for both Sunni and Shia', () {
      for (final sect in [sunni, shia]) {
        for (final t in deenTopics) {
          final cards = deenTopic(t, sect).expand((s) => s.cards).toList();
          expect(cards, isNotEmpty, reason: '$t $sect');
          for (final c in cards) {
            expect(c.en.trim(), isNotEmpty, reason: '$t $sect');
            expect(c.ur.trim(), isNotEmpty, reason: '$t $sect');
          }
        }
      }
    });

    test('Kalima, pillars and wudu follow the family setting', () {
      final kalimaSunni = deenTopic('kalima', sunni).single.cards.single.arabic;
      final kalimaShia = deenTopic('kalima', shia).single.cards.single.arabic;
      expect(kalimaShia.startsWith(kalimaSunni), isTrue);
      expect(kalimaShia, contains('عَلِيٌّ'));
      expect(kalimaSunni, isNot(contains('عَلِيٌّ')));

      expect(deenTopic('pillars', sunni).single.cards.length, 5);
      final shiaPillars = deenTopic('pillars', shia);
      expect(shiaPillars.length, 2);
      expect(shiaPillars[0].cards.length, 5); // Usul-e-Deen
      expect(shiaPillars[1].cards.length, 10); // Furu-e-Deen

      expect(wuduSteps(sunni).length, 8);
      expect(wuduSteps(shia).length, 7);
      expect(wuduSteps(sunni).last.en, contains('Wash'));
      expect(wuduSteps(shia).last.en, contains('Wipe'));
    });

    test('five prayers with 17 fard rakats in total', () {
      expect(dailyPrayers.length, 5);
      expect(dailyPrayers.fold<int>(0, (a, p) => a + p.$4), 17);
    });

    test('12 Islamic months and 28 Qaida letters with three harakat each', () {
      expect(islamicMonths(sunni).length, 12);
      expect(islamicMonths(shia).length, 12);
      expect(qaidaLetters.length, 28);
      final ba = harakatOf(1);
      expect(ba.map((f) => f.$2), ['ba', 'bi', 'bu']);
      expect(ba.first.$1, 'ب$fatha');
    });

    test('quiz answers are always among the options', () {
      for (final sect in [sunni, shia]) {
        for (final q in deenQuestions(sect)) {
          expect(q.correct, inInclusiveRange(0, q.options.length - 1));
        }
      }
    });
  });

  group('screens', () {
    testWidgets('first visit asks for the family setting, then shows the topics', (tester) async {
      await pumpApp(tester, stateWithChild(languages: ['en']), location: '/explore/deen');
      await settle(tester, 600);
      expect(find.byKey(const ValueKey('choose-sunni')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('choose-shia')));
      await settle(tester, 600);
      expect(find.byKey(const ValueKey('deen-kalima')), findsOneWidget);
      expect(find.byKey(const ValueKey('sect-shia')), findsOneWidget);
    });

    testWidgets('kalima page changes with the switch', (tester) async {
      await pumpApp(tester, stateWithChild(languages: ['en']), location: '/explore/deen/t/kalima');
      await settle(tester, 600);
      await tester.tap(find.byKey(const ValueKey('sect-sunni')));
      await settle(tester, 400);
      expect(find.textContaining('عَلِيٌّ'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('sect-shia')));
      await settle(tester, 400);
      expect(find.textContaining('عَلِيٌّ'), findsOneWidget);
    });

    testWidgets('wudu game: tapping the steps in order finishes it', (tester) async {
      await pumpApp(tester, stateWithChild(languages: ['en']), location: '/explore/deen/wudu-game');
      await settle(tester, 600);
      final n = wuduSteps(sunni).length;
      for (var i = 0; i < n; i++) {
        final f = find.byKey(ValueKey('wudu-step-$i'));
        await tester.ensureVisible(f);
        await tester.tap(f);
        await settle(tester, 300);
      }
      expect(find.byKey(const ValueKey('wudu-again')), findsOneWidget);
      await settle(tester, 2000);
    });

    testWidgets('qaida and quiz open', (tester) async {
      final h = await pumpApp(tester, stateWithChild(languages: ['en']), location: '/explore/deen/qaida');
      await settle(tester, 600);
      expect(find.byKey(const ValueKey('qaida-form-0')), findsOneWidget);
      h.router.go('/explore/deen/quiz');
      await settle(tester, 800);
      final screen = tester.state(find.byType(QuizScreen)) as dynamic;
      final QuizQuestion q = screen.q as QuizQuestion;
      expect(q.options.length, greaterThanOrEqualTo(2));
      await settle(tester, 2000);
    });

    testWidgets('every topic page draws without overflow', (tester) async {
      final h = await pumpApp(tester, stateWithChild(languages: ['en']), location: '/explore/deen/t/duas');
      await settle(tester, 500);
      for (final t in deenTopics) {
        h.router.go('/explore/deen/t/$t');
        await settle(tester, 500);
        expect(find.byType(DeenCardView), findsWidgets, reason: t);
      }
    });
  });
}
