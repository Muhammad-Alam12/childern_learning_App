import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:harf/core/providers.dart';
import 'package:harf/core/storage/app_state.dart';
import 'package:harf/core/storage/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('state survives a save and reload (app restart)', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ProgressStore(await SharedPreferences.getInstance());
    final s = stateWithChild();
    final p = s.children.first.progressFor('ur');
    p.nodeScores['u0-sounds'] = 0.9;
    p.stat('be').box = 3;
    p.stickers.add('🦁');
    s.usageSeconds['c1'] = {dayKey(fixedNow): 300};
    await store.save(s, now: fixedNow);

    final again = ProgressStore(await SharedPreferences.getInstance()).load();
    final p2 = again.children.single.progressFor('ur');
    expect(again.children.single.name, 'Amna');
    expect(p2.nodeScores['u0-sounds'], 0.9);
    expect(p2.letters['be']!.box, 3);
    expect(p2.stickers, ['🦁']);
    expect(again.secondsUsed('c1', fixedNow), 300);
    expect(again.settings.onboardingDone, isTrue);
  });

  test('a corrupted main copy falls back to the backup', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final store = ProgressStore(prefs);
    final s = stateWithChild(name: 'Zara');
    await store.save(s, now: fixedNow);
    s.children.first.name = 'Zara2';
    await store.save(s, now: fixedNow); // previous copy becomes the backup
    await prefs.setString(ProgressStore.key, '{not json');
    expect(store.load().children.single.name, 'Zara');
  });

  test('empty storage gives a fresh state; old usage is trimmed', () async {
    SharedPreferences.setMockInitialValues({});
    final store = ProgressStore(await SharedPreferences.getInstance());
    expect(store.load().children, isEmpty);
    final s = stateWithChild();
    s.usageSeconds['c1'] = {'2026-01-01': 100, dayKey(fixedNow): 50};
    await store.save(s, now: fixedNow);
    final raw = jsonDecode((await SharedPreferences.getInstance()).getString(ProgressStore.key)!) as Map;
    expect((raw['usage'] as Map)['c1'], {dayKey(fixedNow): 50});
  });

  test('controller: sticker on first pass only, usage, placement, max 4 children', () async {
    final h = await makeHarness(stateWithChild());
    final ctl = h.container.read(appProvider.notifier);
    expect(ctl.finishLesson('en', 'u0-sounds', 0.5), isNull);
    final sticker = ctl.finishLesson('en', 'u0-sounds', 0.9);
    expect(sticker, isNotNull);
    expect(ctl.finishLesson('en', 'u0-sounds', 1.0), isNull);
    expect(h.state.activeChild!.progressFor('en').stickers, [sticker]);

    ctl.addUsage(15);
    ctl.addUsage(15);
    expect(h.state.secondsUsed('c1', fixedNow), 30);

    ctl.skipUnits('c1', 'ar', 2);
    final ar = h.state.activeChild!.progressFor('ar');
    expect(ar.nodeScores['u1-words'], 1.0);
    expect(ar.letters.length, 8);

    for (var i = 0; i < 5; i++) {
      ctl.addChild(name: 'K$i', age: 4, languages: ['en']);
    }
    expect(h.state.children, hasLength(4));
    expect(ctl.canAddChild, isFalse);

    // everything was persisted
    await Future<void>.delayed(Duration.zero);
    expect(h.store.load().children, hasLength(4));
    h.container.dispose();
  });

  test('time limit provider reflects usage and bonus', () async {
    final h = await makeHarness(stateWithChild(limit: 10));
    final ctl = h.container.read(appProvider.notifier);
    ctl.addUsage(600);
    expect(h.container.read(timeLimitProvider).isOver, isTrue);
    ctl.grantBonusMinutes(10);
    expect(h.container.read(timeLimitProvider).isOver, isFalse);
    h.container.dispose();
  });
}
