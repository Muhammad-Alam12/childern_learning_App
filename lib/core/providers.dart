import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../content/pack.dart';
import '../learning/curriculum.dart';
import '../learning/lesson_plan.dart';
import '../learning/review.dart';
import 'audio/audio_service.dart';
import 'storage/app_state.dart';
import 'storage/progress_store.dart';
import 'time/time_limit.dart';

/// Overridden in main() and in tests.
final progressStoreProvider = Provider<ProgressStore>((ref) => throw UnimplementedError('progressStoreProvider'));
final initialStateProvider = Provider<AppState>((ref) => AppState());
final packsProvider = Provider<Map<String, Pack>>((ref) => const {});
final audioProvider = Provider<AudioService>((ref) => SilentAudioService());
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final curriculumProvider = Provider.family<Curriculum?, String>((ref, lang) {
  final pack = ref.watch(packsProvider)[lang];
  return pack == null ? null : Curriculum.build(pack);
});

final appProvider = NotifierProvider<AppController, AppState>(AppController.new);

final voiceAvailableProvider = FutureProvider.family<bool, String>((ref, locale) {
  return ref.watch(audioProvider).hasVoice(locale);
});

/// Time limit status for the active child, today.
final timeLimitProvider = Provider<TimeLimit>((ref) {
  final s = ref.watch(appProvider);
  final now = ref.watch(clockProvider)();
  final child = s.activeChild;
  if (child == null) return const TimeLimit(limitMinutes: 0, usedSeconds: 0);
  return TimeLimit(
    limitMinutes: s.settings.dailyLimitMinutes,
    usedSeconds: s.secondsUsed(child.id, now),
    bonusMinutes: s.bonusFor(child.id, now),
  );
});

/// The stickers a child can earn. Decorations only, the same in every language.
const stickerSet = [
  '🦁', '🐼', '🦄', '🐬', '🦋', '🐢', '🦉', '🐙', '🐯', '🐝', '🐤', '🐳', '🐹', '🐞', '🐣', '🐨', //
  '🚀', '🌈', '⭐', '🌻', '🍉', '🎈', '🎠', '🎨', '🎁', '🏰', '⛵', '🌙', '🍓', '🎺', '🐲', '🐠', //
  '🌵', '🍄', '🐧', '🦊', '🐸', '🐿️', '🐻', '🌸',
];

class AppController extends Notifier<AppState> {
  @override
  AppState build() => ref.read(initialStateProvider);

  ProgressStore get _store => ref.read(progressStoreProvider);
  DateTime get _now => ref.read(clockProvider)();

  void _commit() {
    state = state.bumped();
    _store.save(state, now: _now);
  }

  // ---------------------------------------------------------------- settings
  void setUiLocale(String? code) {
    state.settings.uiLocale = code;
    _commit();
  }

  void setDailyLimit(int minutes) {
    state.settings.dailyLimitMinutes = minutes;
    _commit();
  }

  void setSound(bool on) {
    state.settings.soundOn = on;
    ref.read(audioProvider).sfxEnabled = on;
    _commit();
  }

  void setHaptics(bool on) {
    state.settings.hapticsOn = on;
    _commit();
  }

  void setCalmMotion(bool on) {
    state.settings.calmMotion = on;
    _commit();
  }

  void setOnboardingDone(bool done) {
    state.settings.onboardingDone = done;
    _commit();
  }

  // ---------------------------------------------------------------- children
  bool get canAddChild => state.children.length < AppState.maxChildren;

  ChildProfile? addChild({
    required String name,
    required int age,
    required List<String> languages,
    String avatar = '🦊',
  }) {
    if (!canAddChild || languages.isEmpty) return null;
    final child = ChildProfile(
      id: 'c${_now.microsecondsSinceEpoch}${Random().nextInt(999)}',
      name: name.trim(),
      age: age,
      languages: [...languages],
      activeLanguage: languages.first,
      avatar: avatar,
    );
    state.children.add(child);
    state.activeChildId = child.id;
    _commit();
    return child;
  }

  void updateChild(String id, {String? name, int? age, List<String>? languages, String? avatar}) {
    final c = state.children.firstWhere((c) => c.id == id);
    if (name != null) c.name = name.trim();
    if (age != null) c.age = age;
    if (avatar != null) c.avatar = avatar;
    if (languages != null && languages.isNotEmpty) {
      c.languages = [...languages];
      if (!c.languages.contains(c.activeLanguage)) c.activeLanguage = c.languages.first;
    }
    _commit();
  }

  /// A game or test in a corner was finished: grow a flower, and every third
  /// one wins a sticker the child does not have yet. Returns that sticker.
  String? rewardExplore() {
    final c = state.activeChild;
    if (c == null) return null;
    c.exploreWins++;
    String? won;
    if (c.exploreWins % 3 == 0) {
      final owned = {for (final p in c.progress.values) ...p.stickers, ...c.bonusStickers};
      for (final st in stickerSet) {
        if (!owned.contains(st)) {
          won = st;
          c.bonusStickers.add(st);
          break;
        }
      }
    }
    _commit();
    return won;
  }

  void removeChild(String id) {
    state.children.removeWhere((c) => c.id == id);
    state.usageSeconds.remove(id);
    if (state.activeChildId == id) state.activeChildId = state.children.isEmpty ? null : state.children.first.id;
    _commit();
  }

  void setActiveChild(String id) {
    state.activeChildId = id;
    _commit();
  }

  void setActiveLanguage(String lang) {
    final c = state.activeChild;
    if (c == null || !c.languages.contains(lang)) return;
    c.activeLanguage = lang;
    _commit();
  }

  /// Placement: marks the first [units] units as done for a child who already
  /// knows some letters, so they start where they are, not at their age.
  void skipUnits(String childId, String lang, int units) {
    final c = state.children.firstWhere((c) => c.id == childId);
    final cur = ref.read(curriculumProvider(lang));
    if (cur == null) return;
    final p = c.progressFor(lang);
    final today = dayNumber(_now);
    for (final n in cur.nodes.where((n) => n.unit < units)) {
      p.nodeScores[n.id] = 1.0;
    }
    for (final id in cur.lettersBefore(units)) {
      final s = p.stat(id);
      s.box = s.box < SpacedReview.learnedBox ? SpacedReview.learnedBox : s.box;
      s.attempts = s.attempts < 2 ? 2 : s.attempts;
      s.correct = s.correct < 2 ? 2 : s.correct;
      s.lastDay = today;
    }
    _commit();
  }

  // ---------------------------------------------------------------- learning
  void recordAnswer(String lang, String letterId, {required bool correct}) {
    final c = state.activeChild;
    if (c == null) return;
    SpacedReview.record(c.progressFor(lang).stat(letterId), correct: correct, today: dayNumber(_now));
    _commit();
  }

  /// Saves a finished lesson. Returns the new sticker when the lesson was
  /// passed for the first time.
  String? finishLesson(String lang, String nodeId, double score) {
    final c = state.activeChild;
    if (c == null) return null;
    final p = c.progressFor(lang);
    final wasComplete = (p.nodeScores[nodeId] ?? 0) >= Curriculum.passMark;
    Progression.recordLesson(p, nodeId, score);
    String? sticker;
    if (!wasComplete && Progression.passed(score)) {
      final owned = {for (final pr in c.progress.values) ...pr.stickers};
      final available = stickerSet.where((s) => !owned.contains(s)).toList();
      sticker = available.isEmpty ? stickerSet[p.stickers.length % stickerSet.length] : available.first;
      p.stickers.add(sticker);
    }
    _commit();
    return sticker;
  }

  // ---------------------------------------------------------------- time
  void addUsage(int seconds) {
    final c = state.activeChild;
    if (c == null) return;
    final days = state.usageSeconds.putIfAbsent(c.id, () => {});
    final k = dayKey(_now);
    days[k] = (days[k] ?? 0) + seconds;
    _commit();
  }

  void grantBonusMinutes(int minutes) {
    final c = state.activeChild;
    if (c == null) return;
    final k = '${c.id}|${dayKey(_now)}';
    state.bonusMinutes[k] = (state.bonusMinutes[k] ?? 0) + minutes;
    _commit();
  }
}

/// Builds the right voice for the interface language.
String ttsLocaleForUi(String code) => switch (code) {
  'ur' => 'ur-PK',
  'ar' => 'ar-SA',
  _ => 'en-US',
};
