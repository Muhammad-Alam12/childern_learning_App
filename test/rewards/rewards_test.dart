import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harf/core/providers.dart';
import 'package:harf/core/storage/app_state.dart';
import 'package:harf/features/explore/explore_kit.dart';
import 'package:harf/features/parent/parent_gate_dialog.dart';

import '../helpers.dart';

void main() {
  test('corner games grow flowers and win a sticker every third time', () async {
    final h = await makeHarness(stateWithChild());
    final ctl = h.container.read(appProvider.notifier);
    expect(ctl.rewardExplore(), isNull);
    expect(ctl.rewardExplore(), isNull);
    expect(ctl.rewardExplore(), stickerSet.first);
    final c = h.state.activeChild!;
    expect(c.exploreWins, 3);
    expect(c.bonusStickers, [stickerSet.first]);
    final back = ChildProfile.fromJson(c.toJson());
    expect(back.exploreWins, 3);
    expect(back.bonusStickers, [stickerSet.first]);
  });

  test('finishing a corner test with stars rewards the child', () async {
    final h = await makeHarness(stateWithChild());
    h.container.read(exploreScoresProvider.notifier).record('t', 1, 2);
    h.container.read(exploreScoresProvider.notifier).record('t', 1, 0);
    expect(h.state.activeChild!.exploreWins, 1);
  });

  testWidgets('garden shows corner flowers; empty garden has a play button', (tester) async {
    final h = await pumpApp(tester, stateWithChild(), location: '/garden');
    await settle(tester, 1000);
    expect(find.byKey(const ValueKey('garden-play')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('garden-turtle')));
    await settle(tester, 500);
    final ctl = h.container.read(appProvider.notifier);
    for (var i = 0; i < 4; i++) {
      ctl.rewardExplore();
    }
    await settle(tester, 500);
    expect(find.textContaining('🌸 4'), findsOneWidget);
    expect(find.byKey(const ValueKey('garden-play')), findsNothing);
    await settle(tester, 3000);
  });

  testWidgets('sticker book shows won stickers and locked ones explain themselves', (tester) async {
    final h = await pumpApp(tester, stateWithChild(), location: '/stickers');
    await settle(tester, 800);
    await tester.tap(find.byKey(const ValueKey('sticker-locked-0')));
    await settle(tester, 400);
    expect(find.byType(SnackBar), findsOneWidget);
    final ctl = h.container.read(appProvider.notifier);
    for (var i = 0; i < 3; i++) {
      ctl.rewardExplore();
    }
    await settle(tester, 2500);
    expect(find.byKey(const ValueKey('sticker-locked-0')), findsNothing);
    await settle(tester, 2500);
  });

  testWidgets('one child: tapping the avatar offers to change name and age behind the gate', (tester) async {
    await pumpApp(tester, stateWithChild());
    await settle(tester, 800);
    await tester.tap(find.byKey(const ValueKey('home-hello')));
    await settle(tester, 600);
    expect(find.byKey(const ValueKey('edit-active-child')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('edit-active-child')));
    await settle(tester, 600);
    expect(find.byType(ParentGateDialog), findsOneWidget);
    await settle(tester, 2000);
  });
}
