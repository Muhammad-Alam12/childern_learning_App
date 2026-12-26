import 'dart:math';

import 'package:flutter/material.dart';

import '../../../content/pack.dart';
import '../../../core/theme/app_theme.dart';
import '../../../learning/lesson_plan.dart';
import '../../../tracing/glyph_sampler.dart';
import '../../../tracing/tracing_scorer.dart';
import '../../../widgets/bouncy.dart';
import '../../../widgets/common.dart';
import '../lesson_context.dart';

/// Finger tracing over a big letter.
///
/// The letter's ink is sampled once; tracing is scored by coverage and
/// precision with a generous tolerance. A guide shows where to start: the
/// pack's stroke-order hint when it has one (animated, numbered), otherwise a
/// pulsing dot at the top of the letter on the reading-start side.
class TraceView extends StatefulWidget {
  const TraceView({super.key, required this.item, required this.ctx, this.canvasSize = 300});
  final TraceLetter item;
  final LessonContext ctx;
  final double canvasSize;

  @override
  State<TraceView> createState() => _TraceViewState();
}

class _TraceViewState extends State<TraceView> with TickerProviderStateMixin {
  late final AnimationController _hint = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat();
  late final AnimationController _celebrate = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  GlyphSample? _sample;
  final List<List<Offset>> _strokes = [];
  int _checks = 0;
  int _shake = 0;
  bool _done = false;
  int _stars = 0;
  String? _note;

  Letter get letter => widget.ctx.pack.letter(widget.item.letterId);
  double get size => widget.canvasSize;
  double get tolerance => size * 0.065;

  @override
  void initState() {
    super.initState();
    sampleGlyph(letter.glyph, widget.ctx.font, size, widget.ctx.dir).then((s) {
      if (mounted) setState(() => _sample = s);
    });
    widget.ctx.instruct(widget.ctx.l10n.voiceTrace, key: 'trace').then((_) {
      if (mounted) widget.ctx.sayLetterName(letter);
    });
  }

  @override
  void dispose() {
    _hint.dispose();
    _celebrate.dispose();
    super.dispose();
  }

  TracingScorer get scorer => TracingScorer.forAge(widget.ctx.childAge, tolerance);

  void _evaluate({required bool explicit}) {
    final s = _sample;
    if (s == null || _done || _strokes.isEmpty) return;
    final r = scorer.score(s.points, _strokes);
    if (scorer.passes(r)) {
      _succeed(r.stars(scorer));
      return;
    }
    if (!explicit) return;
    _checks++;
    if (_checks >= 3) {
      // Never leave a child stuck: after a few honest tries, celebrate the effort.
      _succeed(1);
      return;
    }
    widget.ctx.onAttempt(false);
    setState(() {
      _shake++;
      _note = widget.ctx.l10n.keepGoing;
    });
    widget.ctx.instruct(widget.ctx.l10n.keepGoing, key: 'keep-going');
  }

  void _succeed(int stars) {
    setState(() {
      _done = true;
      _stars = stars;
      _note = null;
    });
    widget.ctx.onAttempt(true);
    _celebrate.forward(from: 0);
    widget.ctx.sayLetterSound(letter);
    Future<void>.delayed(const Duration(milliseconds: 1600), () {
      if (mounted) widget.ctx.onDone();
    });
  }

  void _clear() => setState(() {
    _strokes.clear();
    _note = null;
  });

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    final s = _sample;
    return Column(
      children: [
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < 3; i++)
                AnimatedScale(
                  scale: _done && i < _stars ? 1 : 0.0,
                  duration: Duration(milliseconds: 400 + i * 150),
                  curve: Curves.elasticOut,
                  child: const Padding(padding: EdgeInsets.symmetric(horizontal: 4), child: Pic('⭐', size: 30)),
                ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: Shake(
              trigger: _shake,
              child: Container(
                width: size + 24,
                height: size + 24,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(40),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 0, offset: const Offset(0, 8))],
                ),
                child: GestureDetector(
                  key: const ValueKey('trace-canvas'),
                  onPanStart: _done ? null : (d) => setState(() => _strokes.add([d.localPosition])),
                  onPanUpdate: _done
                      ? null
                      : (d) => setState(() {
                          if (_strokes.isEmpty) _strokes.add([]);
                          _strokes.last.add(d.localPosition);
                        }),
                  onPanEnd: _done ? null : (_) => _evaluate(explicit: false),
                  child: AnimatedBuilder(
                    animation: Listenable.merge([_hint, _celebrate]),
                    builder: (_, _) => CustomPaint(
                      size: Size.square(size),
                      painter: TracePainter(
                        letter: letter,
                        font: ctx.font,
                        dir: ctx.dir,
                        sample: s,
                        strokes: _strokes,
                        hintT: _hint.value,
                        done: _done,
                        celebrateT: _celebrate.value,
                        brush: tolerance * 0.9,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 34,
          child: _note == null ? null : Text(_note!, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: HarfColors.coralDark)),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 20, top: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              RoundButton(icon: Icons.refresh_rounded, onTap: _done ? null : _clear, size: 64, label: ctx.l10n.clear),
              const SizedBox(width: 20),
              RoundButton(
                icon: Icons.volume_up_rounded,
                onTap: () => ctx.sayLetterName(letter),
                size: 64,
                color: HarfColors.sky,
                iconColor: Colors.white,
                label: ctx.l10n.playSound,
              ),
              const SizedBox(width: 20),
              RoundButton(
                key: const ValueKey('trace-check'),
                icon: Icons.check_rounded,
                onTap: _done || _strokes.isEmpty ? null : () => _evaluate(explicit: true),
                size: 76,
                color: HarfColors.leaf,
                iconColor: Colors.white,
                label: ctx.l10n.check,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class TracePainter extends CustomPainter {
  TracePainter({
    required this.letter,
    required this.font,
    required this.dir,
    required this.sample,
    required this.strokes,
    required this.hintT,
    required this.done,
    required this.celebrateT,
    required this.brush,
  });

  final Letter letter;
  final String font;
  final TextDirection dir;
  final GlyphSample? sample;
  final List<List<Offset>> strokes;
  final double hintT;
  final bool done;
  final double celebrateT;
  final double brush;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final smp = sample;
    // Faint filled letter with an outline as the guide (once it is measured).
    if (smp != null) {
      final fill = glyphPainter(letter.glyph, font, s, dir,
          color: done ? const Color(0xFFBFEBC9) : const Color(0xFFF1EBE0), fontSize: smp.fontSize);
      fill.paint(canvas, smp.origin);
      final outline = glyphPainter(
        letter.glyph,
        font,
        s,
        dir,
        fontSize: smp.fontSize,
        foreground: Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = done ? HarfColors.leaf : const Color(0xFFB8AC98),
      );
      outline.paint(canvas, smp.origin);
    } else {
      final fill = glyphPainter(letter.glyph, font, s, dir, color: const Color(0xFFF1EBE0));
      fill.paint(canvas, glyphOrigin(fill, s));
    }

    // Child's strokes.
    final ink = Paint()
      ..color = done ? HarfColors.leaf : HarfColors.coral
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

    if (smp == null || done) {
      if (done && celebrateT > 0 && celebrateT < 1) {
        final p = Paint()..color = HarfColors.sun.withValues(alpha: 1 - celebrateT);
        for (var i = 0; i < 10; i++) {
          final a = i * pi / 5;
          canvas.drawCircle(Offset(s / 2 + cos(a) * s * 0.42 * celebrateT, s / 2 + sin(a) * s * 0.42 * celebrateT), 7, p);
        }
      }
      return;
    }

    // Stroke-order hint.
    if (letter.strokes.isNotEmpty && strokes.isEmpty) {
      final n = letter.strokes.length;
      final per = 1 / n;
      for (var k = 0; k < n; k++) {
        final pts = letter.strokes[k].map(smp.fromInkBox).toList();
        final local = ((hintT - k * per) / per).clamp(0.0, 1.0);
        // numbered start bubble
        _bubble(canvas, pts.first, '${k + 1}', k == (hintT / per).floor().clamp(0, n - 1));
        if (local > 0 && local < 1) {
          final pos = _along(pts, local);
          canvas.drawCircle(pos, brush * 0.55, Paint()..color = HarfColors.sky.withValues(alpha: 0.85));
          canvas.drawCircle(pos, brush * 0.25, Paint()..color = Colors.white);
        }
      }
    } else if (strokes.isEmpty) {
      final start = smp.startPoint(dir);
      final r = brush * (0.6 + 0.25 * sin(hintT * pi * 2));
      canvas.drawCircle(start, r, Paint()..color = HarfColors.sky.withValues(alpha: 0.8));
      canvas.drawCircle(start, brush * 0.25, Paint()..color = Colors.white);
    }
  }

  void _bubble(Canvas canvas, Offset at, String label, bool active) {
    canvas.drawCircle(at, 14, Paint()..color = active ? HarfColors.sky : const Color(0xFF9CCFF5));
    final tp = TextPainter(
      text: TextSpan(text: label, style: const TextStyle(fontFamily: 'Andika', fontSize: 16, color: Colors.white, fontWeight: FontWeight.w700, height: 1)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at - Offset(tp.width / 2, tp.height / 2));
  }

  Offset _along(List<Offset> pts, double t) {
    if (pts.length == 1) return pts.first;
    var total = 0.0;
    for (var i = 1; i < pts.length; i++) {
      total += (pts[i] - pts[i - 1]).distance;
    }
    var target = total * t;
    for (var i = 1; i < pts.length; i++) {
      final d = (pts[i] - pts[i - 1]).distance;
      if (target <= d) return Offset.lerp(pts[i - 1], pts[i], d == 0 ? 0 : target / d)!;
      target -= d;
    }
    return pts.last;
  }

  @override
  bool shouldRepaint(TracePainter old) => true;
}
