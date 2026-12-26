import 'package:flutter_test/flutter_test.dart';
import 'package:harf/core/storage/app_state.dart';
import 'package:harf/learning/review.dart';

void main() {
  test('a correct answer moves a letter up one box per day', () {
    final s = LetterStat();
    SpacedReview.record(s, correct: true, today: 10);
    expect(s.box, 1);
    SpacedReview.record(s, correct: true, today: 10); // same day: no jump
    expect(s.box, 1);
    SpacedReview.record(s, correct: true, today: 11);
    expect(s.box, 2);
    expect(SpacedReview.isLearned(s), isTrue);
    expect(s.attempts, 3);
    expect(s.correct, 3);
  });

  test('a mistake sends the letter back to box 0', () {
    final s = LetterStat(box: 4, lastDay: 3, attempts: 5, correct: 5);
    SpacedReview.record(s, correct: false, today: 9);
    expect(s.box, 0);
    expect(SpacedReview.isLearned(s), isFalse);
  });

  test('due follows the box intervals and sorts weakest first', () {
    final stats = {
      'a': LetterStat(box: 0, lastDay: 10, attempts: 1),
      'b': LetterStat(box: 2, lastDay: 9, attempts: 3),
      'c': LetterStat(box: 3, lastDay: 8, attempts: 4),
      'd': LetterStat(box: 1, lastDay: 10, attempts: 2),
      'e': LetterStat(), // never seen: not review material
    };
    final due = SpacedReview.due(stats, ['a', 'b', 'c', 'd', 'e'], 10);
    expect(due, ['a']); // b needs 2 days, c needs 4, d needs 1 (all seen recently)
    final later = SpacedReview.due(stats, ['a', 'b', 'c', 'd', 'e'], 11);
    expect(later, ['a', 'd', 'b']);
    expect(SpacedReview.due(stats, ['c'], 10 + 0), isEmpty);
    expect(SpacedReview.due(stats, ['c'], 11), isEmpty);
    expect(SpacedReview.due(stats, ['c'], 13), ['c']);
  });

  test('needsPractice lists shaky letters, weakest first', () {
    final stats = {
      'x': LetterStat(box: 0, attempts: 4, correct: 1),
      'y': LetterStat(box: 3, attempts: 4, correct: 4),
      'z': LetterStat(box: 1, attempts: 3, correct: 2),
      'w': LetterStat(box: 0, attempts: 1, correct: 0), // too few tries
    };
    expect(SpacedReview.needsPractice(stats), ['x', 'z']);
  });
}
