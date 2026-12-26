import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:harf/app.dart';
import 'package:harf/content/pack.dart';
import 'package:harf/content/pack_repository.dart';
import 'package:harf/core/audio/audio_service.dart';
import 'package:harf/core/providers.dart';
import 'package:harf/core/router/app_router.dart';
import 'package:harf/core/storage/app_state.dart';
import 'package:harf/core/storage/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

final fixedNow = DateTime(2026, 12, 26, 10);

Map<String, Pack>? _packs;

Future<Map<String, Pack>> loadPacks() async => _packs ??= await PackRepository(rootBundle).loadAll();

AppState stateWithChild({
  String name = 'Amna',
  int age = 5,
  List<String> languages = const ['en', 'ur', 'ar'],
  String? active,
  String? ui = 'en',
  int limit = 20,
}) {
  final child = ChildProfile(
    id: 'c1',
    name: name,
    age: age,
    languages: [...languages],
    activeLanguage: active ?? languages.first,
    avatar: '🦊',
  );
  return AppState(
    settings: AppSettings(uiLocale: ui, onboardingDone: true, dailyLimitMinutes: limit),
    children: [child],
    activeChildId: 'c1',
  );
}

class Harness {
  Harness(this.container, this.audio, this.store);
  final ProviderContainer container;
  final SilentAudioService audio;
  final ProgressStore store;

  AppState get state => container.read(appProvider);
  GoRouter get router => container.read(routerProvider);
}

Future<Harness> makeHarness(AppState state, {Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  final store = ProgressStore(sp);
  final audio = SilentAudioService();
  final packs = await loadPacks();
  final container = ProviderContainer(
    overrides: [
      progressStoreProvider.overrideWithValue(store),
      initialStateProvider.overrideWithValue(state),
      packsProvider.overrideWithValue(packs),
      audioProvider.overrideWithValue(audio),
      clockProvider.overrideWithValue(() => fixedNow),
    ],
  );
  return Harness(container, audio, store);
}

/// Pumps the whole app at [location] with a phone-sized screen.
Future<Harness> pumpApp(
  WidgetTester tester,
  AppState state, {
  String location = '/home',
  Size size = const Size(400, 860),
}) async {
  tester.view.physicalSize = size * 2.5;
  tester.view.devicePixelRatio = 2.5;
  addTearDown(tester.view.reset);
  late Harness h;
  await tester.runAsync(() async {
    h = await makeHarness(state);
  });
  addTearDown(h.container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: h.container, child: const HarfApp()));
  h.router.go(location);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  return h;
}

/// Lets animations and short delays run without waiting for endless loops.
Future<void> settle(WidgetTester tester, [int ms = 1500]) async {
  for (var i = 0; i < ms ~/ 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

BuildContext ctxOf(WidgetTester tester, Finder f) => tester.element(f);
