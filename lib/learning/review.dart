import '../core/storage/app_state.dart';

/// Spaced review with Leitner boxes.
///
/// A correct answer moves a letter up a box (seen less often); a mistake sends
/// it back to box 0 so it comes round again soon. A letter counts as learned
/// from box [learnedBox] up.
class SpacedReview {
  static const intervals = [0, 1, 2, 4, 7, 14];
  static const maxBox = 5;
  static const learnedBox = 2;

  static void record(LetterStat s, {required bool correct, required int today}) {
    s.attempts++;
    if (correct) {
      s.correct++;
      // Only move up once per day, so a burst of practice is not "mastery".
      if (s.lastDay != today || s.box == 0) s.box = (s.box + 1).clamp(0, maxBox);
    } else {
      s.box = 0;
    }
    s.lastDay = today;
  }

  static bool isDue(LetterStat s, int today) => today - s.lastDay >= intervals[s.box.clamp(0, maxBox)];

  static bool isLearned(LetterStat? s) => s != null && s.box >= learnedBox;

  /// Letters from [candidates] that are due, most urgent first: lowest box,
  /// then longest overdue. Letters never seen are not review material.
  static List<String> due(Map<String, LetterStat> stats, Iterable<String> candidates, int today) {
    final list = candidates.where((id) => stats[id] != null && stats[id]!.attempts > 0).where((id) {
      return isDue(stats[id]!, today);
    }).toList();
    list.sort((a, b) {
      final sa = stats[a]!, sb = stats[b]!;
      final box = sa.box.compareTo(sb.box);
      if (box != 0) return box;
      final overA = today - sa.lastDay - intervals[sa.box];
      final overB = today - sb.lastDay - intervals[sb.box];
      return overB.compareTo(overA);
    });
    return list;
  }

  /// Letters to practise next, for the parent report: tried at least twice
  /// and still shaky, weakest first.
  static List<String> needsPractice(Map<String, LetterStat> stats, {int max = 5}) {
    final list =
        stats.entries
            .where((e) => e.value.attempts >= 2 && (e.value.box < learnedBox || e.value.accuracy < 0.7))
            .toList()
          ..sort((a, b) => a.value.accuracy.compareTo(b.value.accuracy));
    return list.take(max).map((e) => e.key).toList();
  }
}
