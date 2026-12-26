import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:harf/core/gate/parent_gate.dart';

void main() {
  test('questions use two-digit numbers that need carrying skill', () {
    final gate = ParentGate(random: Random(5));
    for (var i = 0; i < 200; i++) {
      gate.refresh();
      final q = gate.question;
      expect(q.a, inInclusiveRange(13, 49));
      expect(q.b, inInclusiveRange(13, 49));
      expect(q.a % 10, isNot(0));
      expect(q.answer, q.a + q.b);
    }
  });

  test('right answer opens, wrong answers do not', () {
    final gate = ParentGate(random: Random(1));
    final q = gate.question;
    expect(gate.submit('${q.answer + 1}'), isFalse);
    expect(gate.submit('abc'), isFalse);
    expect(gate.submit(' ${q.answer} '), isTrue);
  });

  test('three misses in a row bring a new question', () {
    final gate = ParentGate(random: Random(2));
    final first = gate.question;
    gate.submit('0');
    gate.submit('0');
    expect(identical(gate.question, first), isTrue);
    gate.submit('0');
    expect(identical(gate.question, first), isFalse);
    expect(gate.wrongInARow, 0);
  });
}
