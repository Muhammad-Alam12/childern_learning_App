import 'dart:math';

/// A grown-up check: add two two-digit numbers. Easy for adults, out of reach
/// for 3-7 year olds, and nothing to buy behind it anyway.
class GateQuestion {
  const GateQuestion(this.a, this.b);
  final int a;
  final int b;
  int get answer => a + b;
}

class ParentGate {
  ParentGate({Random? random}) : _rnd = random ?? Random() {
    question = _make();
  }

  final Random _rnd;
  late GateQuestion question;
  int wrongInARow = 0;

  static const maxWrong = 3;

  GateQuestion _make() {
    // Both numbers 13..49 and not ending in 0, so the sum needs real carrying.
    int pick() {
      while (true) {
        final n = 13 + _rnd.nextInt(37);
        if (n % 10 != 0) return n;
      }
    }

    return GateQuestion(pick(), pick());
  }

  /// Checks an answer. After [maxWrong] misses a new question is shown, so
  /// guessing does not work.
  bool submit(String input) {
    final value = int.tryParse(input.trim());
    if (value != null && value == question.answer) {
      wrongInARow = 0;
      return true;
    }
    wrongInARow++;
    if (wrongInARow >= maxWrong) {
      wrongInARow = 0;
      question = _make();
    }
    return false;
  }

  void refresh() {
    wrongInARow = 0;
    question = _make();
  }
}
