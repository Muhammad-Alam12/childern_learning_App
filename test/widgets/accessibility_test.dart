import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harf/core/storage/app_state.dart';
import 'package:harf/features/home/home_screen.dart';
import 'package:harf/widgets/critters/critter.dart';

import '../helpers.dart';

const childTapTarget = MinimumTapTargetGuideline(size: Size(56, 56), link: 'docs/DESIGN.md#accessibility');

void main() {
  setUp(resetHomeHint);

  testWidgets('home: every tap target is at least 56dp and text meets contrast', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, stateWithChild(languages: ['en', 'ur']));
    await settle(tester, 600);
    await expectLater(tester, meetsGuideline(childTapTarget));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('a lesson: tap targets at least 56dp', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, stateWithChild(languages: ['en']), location: '/lesson/en/u0-sounds');
    await settle(tester, 800);
    await expectLater(tester, meetsGuideline(childTapTarget));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('onboarding: tap targets at least 56dp', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(
      tester,
      AppState(settings: AppSettings(uiLocale: 'en')),
      location: '/onboarding',
    );
    await settle(tester, 600);
    await expectLater(tester, meetsGuideline(childTapTarget));
    handle.dispose();
  });

  testWidgets('grown-up area meets the Android tap-target and text-contrast guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, stateWithChild(languages: ['en']), location: '/parent');
    await settle(tester, 600);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('"calmer motion" in the grown-up area turns animations off app-wide', (tester) async {
    final s = stateWithChild(languages: ['en']);
    s.settings.calmMotion = true;
    await pumpApp(tester, s);
    await settle(tester, 400);
    final ctx = tester.element(find.byType(WorldMap));
    expect(MediaQuery.disableAnimationsOf(ctx), isTrue);
    expect(find.byType(Critter), findsWidgets);
  });

  testWidgets('calmer motion switch is in the grown-up area and saves', (tester) async {
    final h = await pumpApp(tester, stateWithChild(languages: ['en']), location: '/parent');
    final sw = find.byKey(const ValueKey('calm-motion'));
    await tester.scrollUntilVisible(sw, 300, scrollable: find.byType(Scrollable).first);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -200));
    await settle(tester, 300);
    await tester.ensureVisible(sw);
    await settle(tester, 400);
    await tester.tap(find.descendant(of: sw, matching: find.byType(Switch)));
    await settle(tester, 300);
    expect(h.state.settings.calmMotion, isTrue);
    expect(h.store.load().settings.calmMotion, isTrue);
  });
}
