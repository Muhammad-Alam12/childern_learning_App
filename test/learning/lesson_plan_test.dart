import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:harf/content/pack.dart';
import 'package:harf/core/storage/app_state.dart';
import 'package:harf/learning/curriculum.dart';
import 'package:harf/learning/lesson_plan.dart';

import '../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Map<String, Pack> packs;
  setUpAll(() async => packs = await loadPacks());

  List<String> optionsOf(LessonItem i) => switch (i) {
    ListenPickPicture(:final options) => options,
    PickLetter(:final options) => options,
    PickForm(:final options) => options,
    BlendWord(:final options) => options,
    WordToPicture(:final options) => options,
    PictureToWord(:final options) => options,
    ReadSentence(:final options) => options,
    _ => const [],
  };

  String? answerOf(LessonItem i) => switch (i) {
    ListenPickPicture(:final letterId) => letterId,
    PickLetter(:final letterId) => letterId,
    PickForm(:final letterId) => letterId,
    BlendWord(:final wordId) => wordId,
    WordToPicture(:final wordId) => wordId,
    PictureToWord(:final wordId) => wordId,
    ReadSentence(:final sentenceId) => sentenceId,
    _ => null,
  };

  test('every stop in every language plans a ~5 minute lesson whose options include the answer', () {
    for (final code in ['en', 'ur', 'ar']) {
      final c = Curriculum.build(packs[code]!);
      final planner = LessonPlanner(packs[code]!, c, random: Random(1));
      for (final node in c.nodes) {
        final items = planner.plan(node, LangProgress(), today: 100);
        expect(items, isNotEmpty, reason: '$code ${node.id}');
        expect(items.length, lessThanOrEqualTo(14), reason: '$code ${node.id}');
        for (final it in items) {
          final opts = optionsOf(it);
          if (opts.isEmpty) continue;
          expect(opts, contains(answerOf(it)), reason: '$code ${node.id}');
          expect(opts.toSet(), hasLength(opts.length), reason: 'distinct options');
        }
      }
    }
  });

  test('number of choices follows the adaptive setting', () {
    final p = packs['en']!;
    final c = Curriculum.build(p);
    final node = c.nodes.first;
    for (final n in [2, 3, 4]) {
      final items = LessonPlanner(p, c, random: Random(2)).plan(node, LangProgress(choiceCount: n), today: 1);
      for (final it in items.whereType<ListenPickPicture>()) {
        expect(it.options, hasLength(n));
      }
    }
  });

  test('Letters lessons meet, trace, then quiz each letter', () {
    final p = packs['ur']!;
    final c = Curriculum.build(p);
    final node = c.nodes.firstWhere((n) => n.type == NodeType.letters);
    final items = LessonPlanner(p, c, random: Random(3)).plan(node, LangProgress(), today: 1);
    expect(items.whereType<MeetLetter>(), hasLength(node.letterIds.length));
    expect(items.whereType<TraceLetter>(), hasLength(node.letterIds.length));
    expect(items.whereType<PickLetter>(), hasLength(node.letterIds.length));
    expect(items.where((i) => !i.scored), hasLength(node.letterIds.length));
  });

  test('due letters from earlier units are woven in as review', () {
    final p = packs['en']!;
    final c = Curriculum.build(p);
    final node = c.nodes.firstWhere((n) => n.unit == 2 && n.type == NodeType.sounds);
    final progress = LangProgress();
    progress.letters['s'] = LetterStat(box: 0, lastDay: 50, attempts: 3, correct: 1);
    progress.letters['a'] = LetterStat(box: 5, lastDay: 50, attempts: 9, correct: 9); // not due
    final items = LessonPlanner(p, c, random: Random(4)).plan(node, progress, today: 51);
    final reviewed = items.where((i) => i.letterId == 's');
    expect(reviewed, hasLength(1));
    expect(items.where((i) => i.letterId == 'a'), isEmpty);
  });

  test('scoring: first try 1, second 0.5, later 0; pass at 80%', () {
    expect(Progression.pointsFor(1), 1);
    expect(Progression.pointsFor(2), 0.5);
    expect(Progression.pointsFor(3), 0);
    expect(Progression.lessonScore([1, 1, 1, 1, 0]), 0.8);
    expect(Progression.passed(0.8), isTrue);
    expect(Progression.passed(0.79), isFalse);
    expect(Progression.lessonScore([]), 1);
  });

  test('best score is kept and choices adapt up and down', () {
    final p = LangProgress(choiceCount: 3);
    Progression.recordLesson(p, 'n', 0.9);
    Progression.recordLesson(p, 'n', 0.5);
    expect(p.nodeScores['n'], 0.9);
    expect(p.lessonsCompleted, 2);
    expect(Progression.adaptChoices(3, [0.95, 0.9, 1.0]), 4);
    expect(Progression.adaptChoices(4, [1, 1, 1]), 4);
    expect(Progression.adaptChoices(3, [0.9, 0.5, 0.4]), 2);
    expect(Progression.adaptChoices(2, [0.1, 0.1]), 2);
    expect(Progression.adaptChoices(3, [0.7, 0.8]), 3);
  });
}
