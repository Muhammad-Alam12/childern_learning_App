import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harf/core/theme/app_theme.dart';
import 'package:harf/features/lesson/guide.dart';
import 'package:harf/features/lesson/sticker_reveal.dart';
import 'package:harf/widgets/art/art_pictures.dart';
import 'package:harf/widgets/bouncy.dart';
import 'package:harf/widgets/common.dart';
import 'package:harf/widgets/critters/critter.dart';
import 'package:harf/widgets/ui/components.dart';

import '../helpers.dart';

/// Pumps [child] inside the app's providers and theme.
Future<void> pumpBare(
  WidgetTester tester,
  Widget child, {
  bool reduceMotion = false,
  TextDirection dir = TextDirection.ltr,
}) async {
  late Harness h;
  await tester.runAsync(() async => h = await makeHarness(stateWithChild()));
  addTearDown(h.container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: h.container,
      child: MaterialApp(
        theme: buildTheme('en'),
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
            child: Directionality(
              textDirection: dir,
              child: Scaffold(body: Center(child: child)),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('Chunky and buttons', () {
    testWidgets('taps, presses down into its lip, and never shrinks below 56dp', (tester) async {
      var taps = 0;
      await pumpBare(tester, Chunky(onTap: () => taps++, semanticLabel: 'go', child: const Text('x')));
      final face = find.descendant(of: find.byType(Chunky), matching: find.byType(AnimatedContainer));
      expect(tester.getSize(face).width, greaterThanOrEqualTo(56));
      expect(tester.getSize(face).height, greaterThanOrEqualTo(56));

      final top = find.descendant(of: face, matching: find.byType(DecoratedBox)).first;
      final before = tester.getTopLeft(top).dy;
      final g = await tester.startGesture(tester.getCenter(face));
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.getTopLeft(top).dy, greaterThan(before), reason: 'pressed depth');
      await g.up();
      await tester.pump(const Duration(milliseconds: 200));
      expect(taps, 1);
    });

    testWidgets('a disabled control does not fire', (tester) async {
      await pumpBare(tester, const Chunky(onTap: null, child: Text('off')));
      await tester.tap(find.text('off'));
      await tester.pump();
      expect(
        tester.getSemantics(find.byType(Chunky)),
        matchesSemantics(isButton: true, hasEnabledState: true, isEnabled: false),
      );
    });

    testWidgets('HarfButton shows its label and fires', (tester) async {
      var n = 0;
      await pumpBare(tester, HarfButton(label: 'Next', icon: Icons.arrow_forward_rounded, onTap: () => n++));
      await tester.tap(find.text('Next'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(n, 1);
      expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
    });

    testWidgets('RoundButton is at least 56dp even when asked for less', (tester) async {
      await pumpBare(tester, RoundButton(icon: Icons.close_rounded, onTap: () {}, size: 40, label: 'Close'));
      final face = find.descendant(of: find.byType(RoundButton), matching: find.byType(AnimatedContainer));
      expect(tester.getSize(face), const Size(56, 56));
    });

    testWidgets('HarfChip reports selection', (tester) async {
      await pumpBare(
        tester,
        HarfChip(selected: true, onTap: () {}, semanticLabel: 'English', child: const Text('English')),
      );
      expect(find.bySemanticsLabel('English'), findsOneWidget);
      final s = tester.getSemantics(find.byType(HarfChip));
      expect(s.flagsCollection.isSelected, Tristate.isTrue);
    });
  });

  group('cards, progress, bubbles, dialogs', () {
    testWidgets('HarfProgressBar exposes its value', (tester) async {
      await pumpBare(tester, const SizedBox(width: 200, child: HarfProgressBar(value: 0.5)));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(HarfProgressBar), findsOneWidget);
      expect(tester.getSemantics(find.byType(HarfProgressBar)).value, '50%');
    });

    testWidgets('SpeechBubble shows its text in both directions', (tester) async {
      await pumpBare(tester, const SizedBox(width: 260, child: SpeechBubble(text: 'Trace the letter!')));
      expect(find.text('Trace the letter!'), findsOneWidget);
      await pumpBare(
        tester,
        const SizedBox(width: 260, child: SpeechBubble(text: 'حرف')),
        dir: TextDirection.rtl,
      );
      expect(find.text('حرف'), findsOneWidget);
    });

    testWidgets('showHarfDialog opens a HarfDialog and closes from an action', (tester) async {
      await pumpBare(
        tester,
        Builder(
          builder: (context) => HarfButton(
            label: 'Open',
            onTap: () => showHarfDialog<void>(
              context,
              (ctx) => HarfDialog(
                title: 'Hello',
                body: 'A calm dialog',
                actions: [HarfButton(label: 'OK', onTap: () => Navigator.pop(ctx))],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Hello'), findsOneWidget);
      expect(find.text('A calm dialog'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Hello'), findsNothing);
    });

    testWidgets('HarfCard renders its child', (tester) async {
      await pumpBare(tester, const HarfCard(child: Text('card')));
      expect(find.text('card'), findsOneWidget);
    });
  });

  group('characters and drawings', () {
    testWidgets('every critter draws in every pose', (tester) async {
      await pumpBare(
        tester,
        Wrap(
          children: [
            for (final k in CritterKind.values)
              for (final p in CritterPose.values) Critter(kind: k, pose: p, size: 40),
          ],
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(Critter), findsNWidgets(CritterKind.values.length * CritterPose.values.length));
      expect(tester.takeException(), isNull);
    });

    testWidgets('with reduced motion a critter stands still (no frames scheduled)', (tester) async {
      await pumpBare(tester, const Critter(kind: CritterKind.fox), reduceMotion: true);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('every drawn picture id has a painter and renders through Pic', (tester) async {
      expect(allArtPainted, isTrue);
      await pumpBare(
        tester,
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [Pic('art:red-cap', size: 40), Pic('art:log', size: 40), Pic('🐶', size: 40)],
        ),
      );
      expect(find.byType(ArtPicture), findsNWidgets(2));
      expect(find.text('🐶'), findsOneWidget);
    });
  });

  group('lesson guide and rewards', () {
    testWidgets('the guide bubble shows what is said and the fox reacts', (tester) async {
      final g = GuideController();
      addTearDown(g.dispose);
      await pumpBare(tester, SizedBox(width: 360, child: GuideBar(controller: g)));
      g.say('Tap the letter you hear.');
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Tap the letter you hear.'), findsOneWidget);
      expect(g.value.pose, CritterPose.talk);
      g.react(true);
      await tester.pump();
      expect(g.value.pose, CritterPose.cheer);
      await tester.pump(const Duration(milliseconds: 1600));
      expect(g.value.pose, CritterPose.idle);
      g.react(false);
      expect(g.value.pose, CritterPose.thinking);
      await tester.pump(const Duration(milliseconds: 1600));
    });

    testWidgets('a sticker flips over to show itself', (tester) async {
      await pumpBare(tester, const StickerReveal(sticker: '🦊'));
      expect(find.byKey(const ValueKey('sticker-front')), findsNothing);
      await tester.pump(const Duration(milliseconds: 1600));
      expect(find.byKey(const ValueKey('sticker-front')), findsOneWidget);
      expect(find.text('🦊'), findsOneWidget);
    });

    testWidgets('with reduced motion the sticker shows at once', (tester) async {
      await pumpBare(tester, const StickerReveal(sticker: '🦊'), reduceMotion: true);
      await tester.pump();
      expect(find.byKey(const ValueKey('sticker-front')), findsOneWidget);
    });
  });
}
