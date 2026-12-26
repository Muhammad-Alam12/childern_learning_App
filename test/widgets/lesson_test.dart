import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harf/features/lesson/activities/choice.dart';
import 'package:harf/features/lesson/lesson_screen.dart';

import '../helpers.dart';

void main() {
  testWidgets('a Sounds lesson can be completed: right answers, celebration, sticker saved', (tester) async {
    final h = await pumpApp(tester, stateWithChild(languages: ['en']), location: '/lesson/en/u0-sounds');
    expect(find.byType(LessonScreen), findsOneWidget);

    var steps = 0;
    while (find.byType(ChoiceBoard).evaluate().isNotEmpty && steps < 20) {
      final board = tester.widget<ChoiceBoard>(find.byType(ChoiceBoard));
      await tester.tap(find.byKey(ValueKey('option-${board.answerId}')));
      await settle(tester, 1600);
      steps++;
    }
    expect(steps, 8); // 4 letters, twice each
    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(find.text('A new sticker for your book!'), findsWidgets);

    final p = h.state.activeChild!.progressFor('en');
    expect(p.nodeScores['u0-sounds'], 1.0);
    expect(p.stickers, hasLength(1));
    expect(p.letters['s']!.attempts, 2); // heard twice in the lesson
    expect(h.audio.said.any((s) => s.contains('sss')), isTrue);
    await settle(tester, 1200);
  });

  testWidgets('wrong answers are gentle: the card fades, the child retries, the item comes back once', (tester) async {
    final h = await pumpApp(tester, stateWithChild(languages: ['en']), location: '/lesson/en/u0-sounds');
    final board = tester.widget<ChoiceBoard>(find.byType(ChoiceBoard));
    final wrong = board.options.firstWhere((o) => o.id != board.answerId).id;
    await tester.tap(find.byKey(ValueKey('option-$wrong')));
    await settle(tester, 600);
    expect(find.byType(ChoiceBoard), findsOneWidget, reason: 'still on the same question');
    await tester.tap(find.byKey(ValueKey('option-${board.answerId}')));
    await settle(tester, 1600);
    expect(h.state.activeChild!.progressFor('en').letters[board.answerId]!.box, 0);

    var steps = 1;
    while (find.byType(ChoiceBoard).evaluate().isNotEmpty && steps < 20) {
      final b = tester.widget<ChoiceBoard>(find.byType(ChoiceBoard));
      await tester.tap(find.byKey(ValueKey('option-${b.answerId}')));
      await settle(tester, 1600);
      steps++;
    }
    expect(steps, 9, reason: 'the missed item is practised again at the end');
    // 7 perfect + 1 half point out of 8 = 0.9375, still a pass
    expect(h.state.activeChild!.progressFor('en').nodeScores['u0-sounds'], closeTo(0.9375, 1e-9));
    await settle(tester, 1200);
  });

  testWidgets('a Letters lesson shows the new letter and the tracing canvas', (tester) async {
    await pumpApp(tester, stateWithChild(languages: ['en']), location: '/lesson/en/u0-letters');
    await settle(tester, 600);
    expect(find.text('ess'), findsOneWidget); // letter name of "s"
    await tester.tap(find.bySemanticsLabel('Next'));
    await settle(tester, 800);
    expect(find.byKey(const ValueKey('trace-canvas')), findsOneWidget);
    // let the glyph sampler render the letter off-screen (real async)
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pump();
    }
    // trace something and press check: not enough, gentle note appears
    await tester.drag(find.byKey(const ValueKey('trace-canvas')), const Offset(20, 0));
    await settle(tester, 300);
    await tester.tap(find.byKey(const ValueKey('trace-check')));
    await settle(tester, 600);
    expect(find.text('Keep going, cover the whole letter!'), findsOneWidget);
  });
}
