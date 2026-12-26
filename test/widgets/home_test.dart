import 'package:flutter_test/flutter_test.dart';
import 'package:harf/core/router/app_router.dart';
import 'package:harf/features/home/home_screen.dart';
import 'package:harf/features/lesson/lesson_screen.dart';

import '../helpers.dart';

void main() {
  setUp(resetHomeHint);

  testWidgets('home map shows greeting, units and stages, and speaks the hint', (tester) async {
    final h = await pumpApp(tester, stateWithChild(languages: ['en']));
    expect(find.text('Hi Amna!'), findsOneWidget);
    expect(find.byType(WorldMap), findsOneWidget);
    expect(find.text('Unit 1'), findsOneWidget);
    expect(find.text('Sounds'), findsWidgets);
    expect(h.audio.said, contains('Tap the glowing circle to play!'));
  });

  testWidgets('tapping the current stop opens a lesson; a locked stop does not', (tester) async {
    final h = await pumpApp(tester, stateWithChild(languages: ['en']));
    await tester.tap(find.text('Letters').first);
    await settle(tester, 600);
    expect(find.byType(LessonScreen), findsNothing);
    expect(currentPath(h.router), '/home');

    await tester.tap(find.text('Sounds').first);
    await settle(tester, 800);
    expect(find.byType(LessonScreen), findsOneWidget);
    expect(currentPath(h.router), '/lesson/en/u0-sounds');
  });

  testWidgets('a child with several languages can switch between them', (tester) async {
    final h = await pumpApp(tester, stateWithChild(languages: ['en', 'ar']));
    expect(find.text('العربية'), findsOneWidget);
    await tester.tap(find.text('العربية'));
    await settle(tester, 400);
    expect(h.state.activeChild!.activeLanguage, 'ar');
    // Arabic unit header letters are shown
    expect(find.text('ب'), findsWidgets);
  });

  testWidgets('time limit reached sends the child to the calm time-up screen', (tester) async {
    final s = stateWithChild(languages: ['en'], limit: 10);
    s.usageSeconds['c1'] = {'2026-12-26': 600};
    await pumpApp(tester, s);
    await settle(tester, 400);
    expect(find.text('Time to play outside!'), findsOneWidget);
  });
}
