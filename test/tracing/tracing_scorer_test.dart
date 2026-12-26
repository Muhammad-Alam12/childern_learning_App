import 'package:flutter_test/flutter_test.dart';
import 'package:harf/tracing/tracing_scorer.dart';

/// A vertical bar "letter" sampled every 5 px, like the letter l.
List<Offset> bar() => [
  for (double y = 20; y <= 280; y += 5)
    for (double x = 140; x <= 160; x += 5) Offset(x, y),
];

void main() {
  const scorer = TracingScorer(tolerance: 25);

  test('tracing straight down the letter passes with full coverage', () {
    final r = scorer.score(bar(), [
      [const Offset(150, 20), const Offset(150, 280)],
    ]);
    expect(r.coverage, 1);
    expect(r.precision, 1);
    expect(scorer.passes(r), isTrue);
    expect(r.stars(scorer), 3);
  });

  test('a wobbly but on-letter trace still passes (child-friendly tolerance)', () {
    final r = scorer.score(bar(), [
      [for (var i = 0; i <= 26; i++) Offset(150 + (i.isEven ? 12 : -12), 20 + i * 10.0)],
    ]);
    expect(scorer.passes(r), isTrue);
  });

  test('half a letter is not enough', () {
    final r = scorer.score(bar(), [
      [const Offset(150, 20), const Offset(150, 140)],
    ]);
    expect(r.coverage, lessThan(0.65));
    expect(scorer.passes(r), isFalse);
  });

  test('scribbling all over the screen fails on precision', () {
    final r = scorer.score(bar(), [
      [
        for (double y = 0; y <= 300; y += 20) ...[Offset(0, y), Offset(300, y)],
      ],
    ]);
    expect(r.coverage, greaterThan(0.9));
    expect(r.precision, lessThan(0.55));
    expect(scorer.passes(r), isFalse);
  });

  test('nothing traced scores zero', () {
    final r = scorer.score(bar(), []);
    expect(r.coverage, 0);
    expect(scorer.passes(r), isFalse);
    expect(r.stars(scorer), 0);
  });

  test('youngest children get a lower coverage bar', () {
    final young = TracingScorer.forAge(3, 25);
    final older = TracingScorer.forAge(6, 25);
    const r = TraceResult(coverage: 0.55, precision: 0.8);
    expect(young.passes(r), isTrue);
    expect(older.passes(r), isFalse);
  });

  test('densify fills the gaps of fast swipes', () {
    final pts = TracingScorer.densify([
      [const Offset(0, 0), const Offset(100, 0)],
    ], 10);
    expect(pts.length, 11);
    expect(pts.last, const Offset(100, 0));
  });
}
