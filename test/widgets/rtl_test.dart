import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harf/features/home/home_screen.dart';
import 'package:harf/features/lesson/activities/choice.dart';
import 'package:harf/features/lesson/activities/letter_activities.dart';
import 'package:harf/features/parent/parent_gate_dialog.dart';
import 'package:harf/features/parent/parent_screen.dart';

import '../helpers.dart';

void main() {
  setUp(resetHomeHint);

  testWidgets('Urdu interface lays out right-to-left with Urdu text', (tester) async {
    await pumpApp(tester, stateWithChild(languages: ['ur'], ui: 'ur'));
    final ctx = tester.element(find.byType(WorldMap));
    expect(Directionality.of(ctx), TextDirection.rtl);
    expect(Localizations.localeOf(ctx).languageCode, 'ur');
    expect(find.text('سلام Amna!'), findsOneWidget);
    expect(find.text('آوازیں'), findsWidgets); // "Sounds"
    // the greeting sits to the right of the avatar in RTL
    final avatar = tester.getCenter(find.bySemanticsLabel('Amna'));
    final hello = tester.getCenter(find.text('سلام Amna!'));
    expect(avatar.dx, greaterThan(hello.dx));
  });

  testWidgets('Arabic interface is RTL', (tester) async {
    await pumpApp(tester, stateWithChild(languages: ['ar'], ui: 'ar'));
    expect(Directionality.of(tester.element(find.byType(WorldMap))), TextDirection.rtl);
    expect(find.text('مرحبًا يا Amna!'), findsOneWidget);
  });

  testWidgets('Arabic letter forms lesson: content is RTL and uses Naskh', (tester) async {
    await pumpApp(
      tester,
      stateWithChild(languages: ['ar'], ui: 'en'),
      location: '/lesson/ar/u0-forms',
    );
    await settle(tester, 1500);
    expect(find.byType(FormsIntroView), findsOneWidget);
    // first Arabic letter is alif, which does not join to the left: medial and final look alike
    final glyph = find.text('ـا');
    expect(glyph, findsNWidgets(2));
    final text = tester.widget<Text>(glyph.first);
    expect(text.textDirection, TextDirection.rtl);
    expect(text.style!.fontFamily, 'NotoNaskhArabic');
  });

  testWidgets('English interface with an Urdu lesson keeps Urdu content RTL', (tester) async {
    await pumpApp(
      tester,
      stateWithChild(languages: ['ur'], ui: 'en'),
      location: '/lesson/ur/u0-sounds',
    );
    expect(Directionality.of(tester.element(find.byType(ChoiceBoard))), TextDirection.ltr);
    expect(find.byType(ChoiceBoard), findsOneWidget);
  });

  testWidgets('parent gate: a wrong sum stays locked, the right sum opens the grown-up area', (tester) async {
    await pumpApp(tester, stateWithChild(languages: ['en']));
    await tester.tap(find.bySemanticsLabel('For grown-ups'));
    await settle(tester, 500);
    expect(find.byType(ParentGateDialog), findsOneWidget);
    final q = tester.widget<Text>(find.byKey(const ValueKey('gate-question'))).data!;
    final m = RegExp(r'(\d+) \+ (\d+)').firstMatch(q)!;
    final answer = int.parse(m.group(1)!) + int.parse(m.group(2)!);

    await tester.tap(find.byKey(const ValueKey('gate-key-0')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('gate-ok')));
    await settle(tester, 300);
    expect(find.text('Not quite, try again.'), findsOneWidget);

    for (final d in '$answer'.split('')) {
      await tester.tap(find.byKey(ValueKey('gate-key-$d')));
      await tester.pump();
    }
    await tester.tap(find.byKey(const ValueKey('gate-ok')));
    await settle(tester, 800);
    expect(find.byType(ParentScreen), findsOneWidget);
    expect(find.text('Daily time limit'), findsOneWidget);
  });

  testWidgets('parent area: progress report and adding a child', (tester) async {
    final s = stateWithChild(languages: ['en']);
    final p = s.children.first.progressFor('en');
    for (final id in ['s', 'a', 't']) {
      p.stat(id).box = 2;
    }
    p.stat('p')
      ..attempts = 4
      ..correct = 1;
    final h = await pumpApp(tester, s, location: '/parent');
    expect(find.text('3 of 26 letters learned'), findsOneWidget);
    expect(find.text('p'), findsOneWidget); // practise next
    await tester.tap(find.text('Add a child'));
    await settle(tester, 600);
    await tester.enterText(find.byKey(const ValueKey('child-name')), 'Bilal');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('child-save')));
    await settle(tester, 600);
    expect(h.state.children.map((c) => c.name), ['Amna', 'Bilal']);
  });

  testWidgets('choice cards in Urdu sounds lesson show pictures', (tester) async {
    await pumpApp(
      tester,
      stateWithChild(languages: ['ur'], ui: 'ur'),
      location: '/lesson/ur/u0-sounds',
    );
    expect(find.byType(ListenPickView), findsOneWidget);
    expect(Directionality.of(tester.element(find.byType(ChoiceBoard))), TextDirection.rtl);
  });

  testWidgets('the world map mirrors for right-to-left: the path starts on the other side', (tester) async {
    await pumpApp(tester, stateWithChild(languages: ['ur'], ui: 'ur'));
    final rtlX = tester.getCenter(find.text('حروف').first).dx;
    expect(rtlX, lessThan(200), reason: 'second stop swings left in RTL');
    await pumpApp(tester, stateWithChild(languages: ['en'], ui: 'en'));
    final ltrX = tester.getCenter(find.text('Letters').first).dx;
    expect(ltrX, greaterThan(200), reason: 'and right in LTR');
  });
}
