import 'dart:math';
import 'dart:ui';

class TraceResult {
  const TraceResult({required this.coverage, required this.precision});

  /// Share of the letter's ink the finger passed over (0..1).
  final double coverage;

  /// Share of the finger's path that stayed on the letter (0..1).
  final double precision;

  double get score => 0.7 * coverage + 0.3 * precision;

  /// 1-3 stars for a passed trace, 0 otherwise.
  int stars(TracingScorer s) => !s.passes(this) ? 0 : (score >= 0.85 ? 3 : (score >= 0.72 ? 2 : 1));
}

/// Tolerance-based scoring of finger tracing over a glyph.
///
/// The target is a set of points sampled from the rendered glyph's ink. The
/// child's strokes are densified, then each target point counts as covered if
/// the finger came within [tolerance]. Thresholds are deliberately forgiving.
class TracingScorer {
  const TracingScorer({required this.tolerance, this.minCoverage = 0.65, this.minPrecision = 0.55});

  /// For the youngest children (3-4) the coverage bar is lower.
  factory TracingScorer.forAge(int age, double tolerance) =>
      TracingScorer(tolerance: tolerance, minCoverage: age <= 4 ? 0.5 : 0.65, minPrecision: age <= 4 ? 0.45 : 0.55);

  final double tolerance;
  final double minCoverage;
  final double minPrecision;

  bool passes(TraceResult r) => r.coverage >= minCoverage && r.precision >= minPrecision;

  TraceResult score(List<Offset> target, List<List<Offset>> strokes) {
    final finger = densify(strokes, tolerance / 2);
    if (target.isEmpty || finger.isEmpty) return const TraceResult(coverage: 0, precision: 0);
    final t2 = tolerance * tolerance;
    final grid = _Grid(finger, tolerance);
    var covered = 0;
    for (final p in target) {
      if (grid.anyWithin(p, t2)) covered++;
    }
    final targetGrid = _Grid(target, tolerance);
    var onInk = 0;
    for (final p in finger) {
      if (targetGrid.anyWithin(p, t2)) onInk++;
    }
    return TraceResult(coverage: covered / target.length, precision: onInk / finger.length);
  }

  /// Adds points along each stroke so fast swipes still count.
  static List<Offset> densify(List<List<Offset>> strokes, double step) {
    final out = <Offset>[];
    for (final s in strokes) {
      if (s.isEmpty) continue;
      out.add(s.first);
      for (var i = 1; i < s.length; i++) {
        final a = s[i - 1], b = s[i];
        final d = (b - a).distance;
        final n = max(1, (d / step).ceil());
        for (var k = 1; k <= n; k++) {
          out.add(Offset.lerp(a, b, k / n)!);
        }
      }
    }
    return out;
  }
}

/// Spatial hash so scoring stays fast on low-end phones.
class _Grid {
  _Grid(List<Offset> pts, this.cell) {
    for (final p in pts) {
      cells.putIfAbsent(_key(p.dx, p.dy), () => []).add(p);
    }
  }
  final double cell;
  final Map<int, List<Offset>> cells = {};

  int _key(double x, double y) => (x / cell).floor() * 73856093 ^ (y / cell).floor() * 19349663;

  bool anyWithin(Offset p, double r2) {
    final cx = (p.dx / cell).floor(), cy = (p.dy / cell).floor();
    for (var dx = -1; dx <= 1; dx++) {
      for (var dy = -1; dy <= 1; dy++) {
        final list = cells[(cx + dx) * 73856093 ^ (cy + dy) * 19349663];
        if (list == null) continue;
        for (final q in list) {
          if ((q - p).distanceSquared <= r2) return true;
        }
      }
    }
    return false;
  }
}
