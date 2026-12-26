import 'dart:math';

import 'package:flutter/material.dart';

import '../../content/pack.dart';
import '../../core/theme/app_theme.dart';
import '../../tracing/glyph_sampler.dart';
import '../../tracing/tracing_scorer.dart';
import '../../widgets/bouncy.dart';
import '../lesson/activities/trace_activity.dart' show TracePainter;

/// Moves and stretches a child's free drawing so its bounding box lands on
/// the letter's ink box. Drawing "on my own" is then judged on shape, not on
/// where on the board the child happened to draw or how big.
List<List<Offset>> fitStrokesTo(Rect target, List<List<Offset>> strokes) {
  final pts = [for (final s in strokes) ...s];
  if (pts.isEmpty) return strokes;
  var minX = pts.first.dx, maxX = pts.first.dx, minY = pts.first.dy, maxY = pts.first.dy;
  for (final p in pts) {
    minX = min(minX, p.dx);
    maxX = max(maxX, p.dx);
    minY = min(minY, p.dy);
    maxY = max(maxY, p.dy);
  }
  final w = maxX - minX, h = maxY - minY;
  final sx = w < 1 ? 1.0 : target.width / w;
  final sy = h < 1 ? 1.0 : target.height / h;
  Offset map(Offset p) => Offset(
    w < 1 ? target.center.dx : target.left + (p.dx - minX) * sx,
    h < 1 ? target.center.dy : target.top + (p.dy - minY) * sy,
  );
  return [
    for (final s in strokes) [for (final p in s) map(p)],
  ];
}

/// A finger-drawing board for one letter or number.
///
/// With [guide] on, the letter glows underneath (like the lessons). With it
/// off, the board is blank and the child draws from memory; the letter is
/// revealed once it is good enough.
class ExploreTracePad extends StatefulWidget {
  const ExploreTracePad({
    super.key,
    required this.letter,
    required this.font,
    required this.dir,
    required this.age,
    required this.onDone,
    required this.clearLabel,
    required this.checkLabel,
    this.guide = true,
    this.size = 280,
    this.onWrong,
  });

  final Letter letter;
  final String font;
  final TextDirection dir;
  final int age;
  final bool guide;
  final double size;
  final String clearLabel;
  final String checkLabel;

  /// Called once with 1-3 stars when the drawing passes.
  final ValueChanged<int> onDone;
  final VoidCallback? onWrong;

  @override
  State<ExploreTracePad> createState() => _ExploreTracePadState();
}

class _ExploreTracePadState extends State<ExploreTracePad> with TickerProviderStateMixin {
  late final AnimationController _hint = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))
    ..repeat();
  late final AnimationController _celebrate = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  GlyphSample? _sample;
  final List<List<Offset>> _strokes = [];
  int _checks = 0;
  int _shake = 0;
  bool _done = false;
  int _stars = 0;

  double get size => widget.size;
  double get tolerance => size * (widget.guide ? 0.065 : 0.085);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(ExploreTracePad old) {
    super.didUpdateWidget(old);
    if (old.letter.glyph != widget.letter.glyph || old.guide != widget.guide) {
      _strokes.clear();
      _checks = 0;
      _done = false;
      _stars = 0;
      if (old.letter.glyph != widget.letter.glyph) {
        _sample = null;
        _load();
      }
    }
  }

  void _load() {
    final glyph = widget.letter.glyph;
    sampleGlyph(glyph, widget.font, size, widget.dir).then((s) {
      if (mounted && widget.letter.glyph == glyph) setState(() => _sample = s);
    });
  }

  @override
  void dispose() {
    _hint.dispose();
    _celebrate.dispose();
    super.dispose();
  }

  TracingScorer get _scorer => TracingScorer.forAge(widget.age, tolerance);

  void _evaluate({required bool explicit}) {
    final s = _sample;
    if (s == null || _done || _strokes.isEmpty) return;
    final drawn = widget.guide ? _strokes : fitStrokesTo(s.inkBox, _strokes);
    final r = _scorer.score(s.points, drawn);
    if (_scorer.passes(r)) {
      _succeed(r.stars(_scorer));
      return;
    }
    if (!explicit) return;
    _checks++;
    if (_checks >= 3) {
      _succeed(1); // effort counts: never leave a child stuck
      return;
    }
    widget.onWrong?.call();
    setState(() => _shake++);
  }

  void _succeed(int stars) {
    setState(() {
      _done = true;
      _stars = stars;
    });
    _celebrate.forward(from: 0);
    widget.onDone(stars);
  }

  void _clear() => setState(_strokes.clear);

  @override
  Widget build(BuildContext context) {
    final showGuide = widget.guide || _done;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 36,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                AnimatedScale(
                  scale: _done && i < _stars ? 1 : 0.0,
                  duration: Duration(milliseconds: 400 + i * 150),
                  curve: Curves.elasticOut,
                  child: const Icon(Icons.star_rounded, color: HarfColors.sun, size: 34),
                ),
            ],
          ),
        ),
        Shake(
          trigger: _shake,
          child: Container(
            width: size + 20,
            height: size + 20,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(36),
              border: Border.all(color: widget.guide ? HarfColors.skyLight : HarfColors.lilac, width: 4),
              boxShadow: HarfShadows.card,
            ),
            child: GestureDetector(
              key: const ValueKey('explore-trace-canvas'),
              onPanStart: _done ? null : (d) => setState(() => _strokes.add([d.localPosition])),
              onPanUpdate: _done
                  ? null
                  : (d) => setState(() {
                      if (_strokes.isEmpty) _strokes.add([]);
                      _strokes.last.add(d.localPosition);
                    }),
              onPanEnd: _done || !widget.guide ? null : (_) => _evaluate(explicit: false),
              child: AnimatedBuilder(
                animation: Listenable.merge([_hint, _celebrate]),
                builder: (_, _) => CustomPaint(
                  size: Size.square(size),
                  painter: showGuide
                      ? TracePainter(
                          letter: widget.letter,
                          font: widget.font,
                          dir: widget.dir,
                          sample: _sample,
                          strokes: _strokes,
                          hintT: _hint.value,
                          done: _done,
                          celebrateT: _celebrate.value,
                          brush: tolerance * 0.85,
                        )
                      : _FreeInkPainter(_strokes, tolerance * 0.75),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            RoundButton(
              key: const ValueKey('explore-trace-clear'),
              icon: Icons.refresh_rounded,
              onTap: _done ? null : _clear,
              size: 60,
              label: widget.clearLabel,
            ),
            const SizedBox(width: 24),
            RoundButton(
              key: const ValueKey('explore-trace-check'),
              icon: Icons.check_rounded,
              onTap: _done || _strokes.isEmpty ? null : () => _evaluate(explicit: true),
              size: 70,
              color: HarfColors.leaf,
              iconColor: Colors.white,
              label: widget.checkLabel,
            ),
          ],
        ),
      ],
    );
  }
}

/// Crayon lines on a blank board (drawing from memory).
class _FreeInkPainter extends CustomPainter {
  _FreeInkPainter(this.strokes, this.brush);
  final List<List<Offset>> strokes;
  final double brush;

  @override
  void paint(Canvas canvas, Size size) {
    // a faint dotted writing line to aim at
    final guide = Paint()
      ..color = HarfColors.line
      ..strokeWidth = 3;
    for (var x = 12.0; x < size.width - 12; x += 18) {
      canvas.drawLine(Offset(x, size.height * 0.87), Offset(x + 9, size.height * 0.87), guide);
    }
    final ink = Paint()
      ..color = HarfColors.plum
      ..style = PaintingStyle.stroke
      ..strokeWidth = brush
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final st in strokes) {
      if (st.length == 1) {
        canvas.drawCircle(st.first, brush / 2, Paint()..color = ink.color);
        continue;
      }
      final path = Path()..moveTo(st.first.dx, st.first.dy);
      for (final p in st.skip(1)) {
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path, ink);
    }
  }

  @override
  bool shouldRepaint(_FreeInkPainter old) => true;
}
