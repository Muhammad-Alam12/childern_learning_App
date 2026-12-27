import 'dart:math';

import '../content/pack.dart';
import '../core/storage/app_state.dart';
import 'curriculum.dart';
import 'review.dart';

/// One step in a lesson. Scored steps count towards the lesson's pass mark.
sealed class LessonItem {
  const LessonItem();
  bool get scored => true;

  /// Letter this item practises, for spaced review (null if none).
  String? get letterId => null;
}

/// Hear a sound (and its example word), tap the matching picture.
class ListenPickPicture extends LessonItem {
  const ListenPickPicture(this.letterId, this.options);
  @override
  final String letterId;
  final List<String> options; // letter ids; pictures come from each letter
}

/// See and hear a new letter. Not scored.
class MeetLetter extends LessonItem {
  const MeetLetter(this.letterId);
  @override
  final String letterId;
  @override
  bool get scored => false;
}

class TraceLetter extends LessonItem {
  const TraceLetter(this.letterId);
  @override
  final String letterId;
}

/// Hear a letter, tap it among others.
class PickLetter extends LessonItem {
  const PickLetter(this.letterId, this.options);
  @override
  final String letterId;
  final List<String> options;
}

/// See the four shapes of a letter. Not scored.
class FormsIntro extends LessonItem {
  const FormsIntro(this.letterId);
  @override
  final String letterId;
  @override
  bool get scored => false;
}

/// See one shape of a letter, tap the letter it belongs to.
class PickForm extends LessonItem {
  const PickForm(this.letterId, this.position, this.options);
  @override
  final String letterId;
  final LetterPosition position;
  final List<String> options;
}

/// Tap each letter, push them together, then find the picture.
class BlendWord extends LessonItem {
  const BlendWord(this.wordId, this.options);
  final String wordId;
  final List<String> options; // word ids
}

class WordToPicture extends LessonItem {
  const WordToPicture(this.wordId, this.options);
  final String wordId;
  final List<String> options;
}

class PictureToWord extends LessonItem {
  const PictureToWord(this.wordId, this.options);
  final String wordId;
  final List<String> options;
}

/// Read-along a sentence, then pick its picture.
class ReadSentence extends LessonItem {
  const ReadSentence(this.sentenceId, this.options);
  final String sentenceId;
  final List<String> options; // sentence ids
}

/// Hear a word, tap it in the sentence.
class FindWordInSentence extends LessonItem {
  const FindWordInSentence(this.sentenceId, this.wordIndex);
  final String sentenceId;
  final int wordIndex;
}

/// Read a story with read-along, then answer its question.
class ReadStory extends LessonItem {
  const ReadStory(this.storyId);
  final String storyId;
}

/// Builds a ~5 minute lesson (about 8-12 steps) for a path node.
///
/// Up to two spaced-review steps for older letters are mixed in, and the
/// number of answer choices follows the child's adaptive [LangProgress.choiceCount].
class LessonPlanner {
  LessonPlanner(this.pack, this.curriculum, {Random? random}) : rnd = random ?? Random();

  final Pack pack;
  final Curriculum curriculum;
  final Random rnd;

  static const maxReviewItems = 2;

  List<LessonItem> plan(PathNode node, LangProgress progress, {required int today}) {
    final choices = progress.choiceCount.clamp(2, 4);
    final items = <LessonItem>[];
    switch (node.type) {
      case NodeType.sounds:
        for (final id in node.letterIds) {
          items.add(ListenPickPicture(id, _letterOptions(id, choices)));
        }
        for (final id in _shuffled(node.letterIds)) {
          items.add(ListenPickPicture(id, _letterOptions(id, choices)));
        }
      case NodeType.letters:
        for (final id in node.letterIds) {
          items
            ..add(MeetLetter(id))
            ..add(TraceLetter(id));
        }
        for (final id in _shuffled(node.letterIds)) {
          items.add(PickLetter(id, _letterOptions(id, choices)));
        }
      case NodeType.forms:
        for (final id in node.letterIds) {
          items.add(FormsIntro(id));
          final joining = pack.letter(id).joins;
          final positions = joining
              ? [LetterPosition.initial, LetterPosition.medial, LetterPosition.finalForm]
              : [LetterPosition.finalForm];
          final pos = positions[rnd.nextInt(positions.length)];
          items.add(PickForm(id, pos, _letterOptions(id, choices)));
        }
      case NodeType.blend:
        for (final w in node.wordIds) {
          items.add(BlendWord(w, _wordOptions(w, choices)));
        }
      case NodeType.words:
        for (final w in node.wordIds) {
          items.add(WordToPicture(w, _wordOptions(w, choices)));
        }
        for (final w in _shuffled(node.wordIds)) {
          items.add(PictureToWord(w, _wordOptions(w, choices)));
        }
      case NodeType.sentences:
        for (final s in node.sentenceIds) {
          items.add(ReadSentence(s, _sentenceOptions(s, choices)));
          final tokens = tokenize(pack.sentence(s).text);
          items.add(FindWordInSentence(s, _interestingWordIndex(tokens)));
        }
      case NodeType.story:
        items.add(ReadStory(node.storyId!));
      case NodeType.review:
        final due = SpacedReview.due(progress.letters, node.letterIds, today);
        final pool = [...due, ..._shuffled(node.letterIds.where((id) => !due.contains(id)).toList())];
        for (final id in pool.take(8)) {
          items.add(
            rnd.nextBool()
                ? PickLetter(id, _letterOptions(id, choices))
                : ListenPickPicture(id, _letterOptions(id, choices)),
          );
        }
    }

    // Spaced review of older letters, woven into practice lessons.
    if (node.type != NodeType.review && node.type != NodeType.story) {
      final older = curriculum.lettersBefore(node.unit);
      final due = SpacedReview.due(progress.letters, older, today).take(maxReviewItems);
      for (final id in due) {
        final item = rnd.nextBool()
            ? PickLetter(id, _letterOptions(id, choices))
            : ListenPickPicture(id, _letterOptions(id, choices));
        items.insert(1 + rnd.nextInt(items.length), item);
      }
    }
    return items;
  }

  List<T> _shuffled<T>(List<T> xs) => [...xs]..shuffle(rnd);

  List<String> _pickDistractors(String answer, List<String> pool, int choices) {
    final others = pool.where((x) => x != answer).toList()..shuffle(rnd);
    return ([answer, ...others.take(choices - 1)])..shuffle(rnd);
  }

  List<String> _letterOptions(String id, int choices) {
    final target = pack.letter(id);
    // Distractor pictures must not share the target's picture.
    final pool = pack.letters.where((l) => l.picture != target.picture || l.id == id).map((l) => l.id).toList();
    return _pickDistractors(id, pool, choices);
  }

  List<String> _wordOptions(String id, int choices) {
    final target = pack.word(id);
    final pool = pack.words.where((w) => w.picture != target.picture || w.id == id).map((w) => w.id).toList();
    return _pickDistractors(id, pool, choices);
  }

  List<String> _sentenceOptions(String id, int choices) {
    final target = pack.sentence(id);
    final pool = pack.sentences.where((s) => s.picture != target.picture || s.id == id).map((s) => s.id).toList();
    return _pickDistractors(id, pool, choices.clamp(2, 3));
  }

  int _interestingWordIndex(List<String> tokens) {
    final sight = pack.sightWords.map((w) => w.toLowerCase()).toSet();
    final candidates = [
      for (var i = 0; i < tokens.length; i++)
        if (!sight.contains(bareWord(tokens[i])) && bareWord(tokens[i]).isNotEmpty) i,
    ];
    if (candidates.isEmpty) return 0;
    return candidates[rnd.nextInt(candidates.length)];
  }
}

/// Scores lessons and adapts difficulty.
class Progression {
  static const firstTry = 1.0;
  static const secondTry = 0.5;

  /// Points for one scored step from the number of tries it took.
  static double pointsFor(int tries) => tries <= 1 ? firstTry : (tries == 2 ? secondTry : 0);

  static double lessonScore(List<double> points) => points.isEmpty ? 1 : points.reduce((a, b) => a + b) / points.length;

  static bool passed(double score) => score >= Curriculum.passMark - 1e-9;

  /// Records a finished lesson: keeps the best score per stop and adapts the
  /// number of answer choices from the last few lessons.
  static void recordLesson(LangProgress p, String nodeId, double score) {
    final best = p.nodeScores[nodeId] ?? 0;
    if (score > best) p.nodeScores[nodeId] = score;
    p.lessonsCompleted++;
    p.recent.add(score);
    while (p.recent.length > 6) {
      p.recent.removeAt(0);
    }
    p.choiceCount = adaptChoices(p.choiceCount, p.recent);
  }

  /// Three strong lessons in a row add a choice (max 4); two weak ones in a
  /// row remove one (min 2). Kids stay in the zone between bored and stuck.
  static int adaptChoices(int current, List<double> recent) {
    if (recent.length >= 3 && recent.sublist(recent.length - 3).every((s) => s >= 0.9)) {
      return (current + 1).clamp(2, 4);
    }
    if (recent.length >= 2 && recent.sublist(recent.length - 2).every((s) => s < 0.6)) {
      return (current - 1).clamp(2, 4);
    }
    return current;
  }
}
