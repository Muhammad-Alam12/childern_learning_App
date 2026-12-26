import 'package:flutter_test/flutter_test.dart';
import 'package:harf/core/time/time_limit.dart';

void main() {
  test('no limit is never over', () {
    const t = TimeLimit(limitMinutes: 0, usedSeconds: 99999);
    expect(t.unlimited, isTrue);
    expect(t.isOver, isFalse);
    expect(t.remainingSeconds, isNull);
  });

  test('over once used time reaches the limit', () {
    expect(const TimeLimit(limitMinutes: 20, usedSeconds: 20 * 60 - 1).isOver, isFalse);
    expect(const TimeLimit(limitMinutes: 20, usedSeconds: 20 * 60).isOver, isTrue);
    expect(const TimeLimit(limitMinutes: 20, usedSeconds: 600).remainingSeconds, 600);
  });

  test('a grown-up bonus extends today', () {
    const t = TimeLimit(limitMinutes: 10, usedSeconds: 700, bonusMinutes: 10);
    expect(t.isOver, isFalse);
    expect(t.remainingSeconds, 500);
  });

  test('gentle heads-up in the last two minutes', () {
    expect(const TimeLimit(limitMinutes: 10, usedSeconds: 500).isNearlyOver, isTrue);
    expect(const TimeLimit(limitMinutes: 10, usedSeconds: 400).isNearlyOver, isFalse);
    expect(const TimeLimit(limitMinutes: 10, usedSeconds: 600).isNearlyOver, isFalse);
  });
}
