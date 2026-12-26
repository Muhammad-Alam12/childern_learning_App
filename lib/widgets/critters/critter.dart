import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Harf's cast, all drawn in code (original artwork, no image assets):
///
/// * **Fox** (Faza) - the main guide; curious, warm, talks the child through lessons.
/// * **Owl** (Dana) - calm and wise; appears where grown-up things happen and on choices.
/// * **Turtle** (Tito) - patient gardener; lives in the garden and the "play outside" screen.
/// * **Cat** (Mishi) - playful sticker collector.
enum CritterKind { fox, owl, turtle, cat }

/// idle: blinks and breathes. talk: mouth moves. happy: smiles and waves.
/// thinking: looks up with a paw on the chin. cheer: jumps with arms up.
enum CritterPose { idle, talk, happy, thinking, cheer }

class Critter extends StatefulWidget {
  const Critter({
    super.key,
    required this.kind,
    this.pose = CritterPose.idle,
    this.size = 96,
    this.semanticLabel,
    this.animate = true,
  });
  final CritterKind kind;
  final CritterPose pose;
  final double size;
  final String? semanticLabel;

  /// False draws a still frame (screenshots of icons, reduced motion).
  final bool animate;

  @override
  State<Critter> createState() => _CritterState();
}

class _CritterState extends State<Critter> with TickerProviderStateMixin {
  late final AnimationController _loop = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 3800 + Random().nextInt(1800)),
  );
  bool _running = false;

  void _sync(bool on) {
    if (on == _running) return;
    _running = on;
    if (on) {
      _loop.repeat();
      _blink.repeat();
    } else {
      _loop.stop();
      _blink.stop();
      _loop.value = 0;
      _blink.value = 0;
    }
  }

  bool get _wanted => widget.animate && !HarfMotion.reduced(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync(_wanted);
  }

  @override
  void didUpdateWidget(Critter old) {
    super.didUpdateWidget(old);
    _sync(_wanted);
  }

  @override
  void dispose() {
    _loop.dispose();
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticLabel,
      image: widget.semanticLabel != null,
      excludeSemantics: true,
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: Listenable.merge([_loop, _blink]),
          builder: (_, _) {
            final b = _blink.value;
            final closed = b < 0.94 ? 0.0 : sin((b - 0.94) / 0.06 * pi);
            return CustomPaint(
              size: Size.square(widget.size),
              painter: CritterPainter(kind: widget.kind, pose: widget.pose, t: _loop.value, blink: closed),
            );
          },
        ),
      ),
    );
  }
}

class _Palette {
  const _Palette(this.fur, this.deep, this.belly, this.accent, this.inner);
  final Color fur, deep, belly, accent, inner;
}

const _palettes = {
  CritterKind.fox: _Palette(
    Color(0xFFF28C38),
    Color(0xFFCF6A1C),
    Color(0xFFFFF1DE),
    Color(0xFF5A3A2A),
    Color(0xFFFFC9A8),
  ),
  CritterKind.owl: _Palette(
    Color(0xFF8A6FD6),
    Color(0xFF6A50BA),
    Color(0xFFF1E9FF),
    Color(0xFFF59F00),
    Color(0xFFFFEFB8),
  ),
  CritterKind.turtle: _Palette(
    Color(0xFF8BD17C),
    Color(0xFF5FAE55),
    Color(0xFFFFF1C9),
    Color(0xFF2F9E6E),
    Color(0xFF6CCB98),
  ),
  CritterKind.cat: _Palette(
    Color(0xFFF6A5BE),
    Color(0xFFDB7C9C),
    Color(0xFFFFF0F4),
    Color(0xFFE48AA8),
    Color(0xFFFFD3E0),
  ),
};

/// Paints a critter in a 100x100 box scaled to the canvas.
class CritterPainter extends CustomPainter {
  CritterPainter({required this.kind, required this.pose, this.t = 0, this.blink = 0});
  final CritterKind kind;
  final CritterPose pose;

  /// Loop phase 0..1 (bob, wave, talk).
  final double t;

  /// 0 open .. 1 closed.
  final double blink;

  _Palette get _p => _palettes[kind]!;
  static const ink = Color(0xFF2A2140);

  Paint _f(Color c) => Paint()..color = c;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    final wave = sin(t * 2 * pi);

    // ground shadow
    final lift = switch (pose) {
      CritterPose.cheer => (sin(t * 4 * pi).abs()) * 7,
      CritterPose.happy => (sin(t * 4 * pi).abs()) * 2,
      _ => (wave + 1) * 1.2,
    };
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(50, 97), width: 52 - lift * 2, height: 6),
      _f(ink.withValues(alpha: 0.12)),
    );

    canvas.translate(0, -lift);
    if (pose == CritterPose.happy) {
      canvas.translate(50, 96);
      canvas.rotate(sin(t * 2 * pi) * 0.04);
      canvas.translate(-50, -96);
    }
    // breathing squash
    final squash = pose == CritterPose.cheer ? 0.0 : wave * 0.012;
    canvas.translate(50, 96);
    canvas.scale(1 + squash, 1 - squash);
    canvas.translate(-50, -96);

    switch (kind) {
      case CritterKind.fox:
        _fox(canvas);
      case CritterKind.owl:
        _owl(canvas);
      case CritterKind.turtle:
        _turtle(canvas);
      case CritterKind.cat:
        _cat(canvas);
    }
    canvas.restore();

    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    if (pose == CritterPose.thinking) _thoughtDots(canvas);
    if (pose == CritterPose.cheer) _sparkles(canvas);
    canvas.restore();
  }

  // ---------- shared parts ----------

  Offset get _look => pose == CritterPose.thinking ? const Offset(2.2, -2.2) : Offset.zero;

  void _eyes(Canvas c, Offset l, Offset r, {double w = 7.5, double h = 9.5}) {
    if (pose == CritterPose.cheer) {
      final st = Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round;
      for (final e in [l, r]) {
        c.drawPath(
          Path()
            ..moveTo(e.dx - 4.5, e.dy + 2)
            ..quadraticBezierTo(e.dx, e.dy - 5, e.dx + 4.5, e.dy + 2),
          st,
        );
      }
      return;
    }
    final close = blink.clamp(0.0, 1.0);
    for (final e in [l, r]) {
      final ctr = e + _look;
      final eh = max(1.6, h * (1 - close * 0.9));
      c.drawOval(Rect.fromCenter(center: ctr, width: w, height: eh), _f(ink));
      if (close < 0.5) {
        c.drawCircle(ctr + Offset(-w * 0.18, -eh * 0.22), w * 0.2, _f(Colors.white));
        c.drawCircle(ctr + Offset(w * 0.16, eh * 0.2), w * 0.09, _f(Colors.white.withValues(alpha: 0.8)));
      }
    }
  }

  void _cheeks(Canvas c, Offset l, Offset r) {
    final pk = _f(const Color(0xFFFF7A9A).withValues(alpha: pose == CritterPose.idle ? 0.3 : 0.45));
    c.drawOval(Rect.fromCenter(center: l, width: 9, height: 5.5), pk);
    c.drawOval(Rect.fromCenter(center: r, width: 9, height: 5.5), pk);
  }

  void _mouth(Canvas c, Offset m, {double scale = 1}) {
    final st = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    switch (pose) {
      case CritterPose.idle:
        c.drawPath(
          Path()
            ..moveTo(m.dx - 4 * scale, m.dy)
            ..quadraticBezierTo(m.dx, m.dy + 3.5 * scale, m.dx + 4 * scale, m.dy),
          st,
        );
      case CritterPose.happy:
        c.drawPath(
          Path()
            ..moveTo(m.dx - 6 * scale, m.dy - 1)
            ..quadraticBezierTo(m.dx, m.dy + 6 * scale, m.dx + 6 * scale, m.dy - 1),
          st,
        );
      case CritterPose.thinking:
        c.drawOval(
          Rect.fromCenter(center: m + const Offset(1.5, 1), width: 4.5 * scale, height: 5 * scale),
          _f(const Color(0xFF7A2E3A)),
        );
      case CritterPose.talk:
        final open = 1.5 + 4.5 * (sin(t * 2 * pi * 6).abs());
        final r = Rect.fromCenter(center: m + Offset(0, open / 3), width: 8 * scale, height: open * scale);
        c.drawOval(r, _f(const Color(0xFF7A2E3A)));
        c.drawOval(
          Rect.fromCenter(
            center: r.bottomCenter - Offset(0, r.height * 0.25),
            width: r.width * 0.6,
            height: r.height * 0.4,
          ),
          _f(const Color(0xFFFF8FA3)),
        );
      case CritterPose.cheer:
        final path = Path()
          ..moveTo(m.dx - 7 * scale, m.dy - 1)
          ..quadraticBezierTo(m.dx, m.dy + 12 * scale, m.dx + 7 * scale, m.dy - 1)
          ..close();
        c.drawPath(path, _f(const Color(0xFF7A2E3A)));
        c.drawOval(
          Rect.fromCenter(center: m + Offset(0, 5.5 * scale), width: 7 * scale, height: 3.5 * scale),
          _f(const Color(0xFFFF8FA3)),
        );
    }
  }

  /// Arm angles (radians from straight down, positive = outwards) for each pose.
  (double, double) get _armAngles {
    final w = sin(t * 2 * pi * 2);
    return switch (pose) {
      CritterPose.cheer => (2.6 + w * 0.12, 2.6 - w * 0.12),
      CritterPose.happy => (0.35, 2.5 + w * 0.35),
      CritterPose.thinking => (0.35, -0.2),
      CritterPose.talk => (0.4 + w * 0.1, 0.9 + w * 0.25),
      CritterPose.idle => (0.35, 0.35),
    };
  }

  void _arm(Canvas c, Offset shoulder, double angle, bool left, Color color, {double len = 16, double w = 9}) {
    c.save();
    c.translate(shoulder.dx, shoulder.dy);
    c.rotate(left ? angle : -angle);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-w / 2, -2, w, len), Radius.circular(w / 2)), _f(color));
    c.restore();
  }

  void _thoughtDots(Canvas c) {
    final ph = (t * 3) % 1;
    for (var i = 0; i < 3; i++) {
      final a = ((ph * 3 - i).clamp(0.0, 1.0));
      c.drawCircle(
        Offset(78 + i * 6.0, 26 - i * 8.0),
        2.2 + i * 1.3,
        _f(Colors.white.withValues(alpha: 0.5 + 0.5 * a))..style = PaintingStyle.fill,
      );
      c.drawCircle(
        Offset(78 + i * 6.0, 26 - i * 8.0),
        2.2 + i * 1.3,
        Paint()
          ..color = HarfColors.inkSoft.withValues(alpha: 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }
  }

  void _sparkles(Canvas c) {
    for (var i = 0; i < 4; i++) {
      final ph = (t * 2 + i / 4) % 1;
      final pos = [const Offset(14, 22), const Offset(86, 18), const Offset(8, 56), const Offset(92, 52)][i];
      final s = 2 + 4 * sin(ph * pi);
      _star4(c, pos, s, HarfColors.sun);
    }
  }

  static void _star4(Canvas c, Offset o, double r, Color color) {
    final path = Path()
      ..moveTo(o.dx, o.dy - r)
      ..quadraticBezierTo(o.dx, o.dy, o.dx + r, o.dy)
      ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy + r)
      ..quadraticBezierTo(o.dx, o.dy, o.dx - r, o.dy)
      ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy - r)
      ..close();
    c.drawPath(path, Paint()..color = color);
  }

  Path _ear(Offset base1, Offset tip, Offset base2) => Path()
    ..moveTo(base1.dx, base1.dy)
    ..quadraticBezierTo(tip.dx - (base2.dx - base1.dx) * 0.15, tip.dy + 4, tip.dx, tip.dy)
    ..quadraticBezierTo(tip.dx + (base2.dx - base1.dx) * 0.2, tip.dy + 6, base2.dx, base2.dy)
    ..close();

  // ---------- the cast ----------

  void _fox(Canvas c) {
    final wag = sin(t * 2 * pi * (pose == CritterPose.cheer ? 2 : 1)) * 0.18;
    // tail
    c.save();
    c.translate(64, 84);
    c.rotate(-0.2 + wag);
    final tail = Path()
      ..moveTo(0, 0)
      ..cubicTo(14, 4, 30, -6, 30, -26)
      ..cubicTo(30, -34, 22, -38, 18, -30)
      ..cubicTo(14, -16, 6, -10, -4, -8)
      ..close();
    c.drawPath(tail, _f(_p.fur));
    final tip = Path()
      ..moveTo(30, -26)
      ..cubicTo(30, -34, 22, -38, 18, -30)
      ..cubicTo(19, -26, 24, -22, 30, -22)
      ..close();
    c.drawPath(tip, _f(_p.belly));
    c.restore();

    final (la, ra) = _armAngles;
    // body
    c.drawOval(Rect.fromCenter(center: const Offset(50, 79), width: 40, height: 34), _f(_p.fur));
    c.drawOval(Rect.fromCenter(center: const Offset(50, 83), width: 22, height: 22), _f(_p.belly));
    // feet
    c.drawOval(Rect.fromCenter(center: const Offset(40, 95), width: 13, height: 7), _f(_p.accent));
    c.drawOval(Rect.fromCenter(center: const Offset(60, 95), width: 13, height: 7), _f(_p.accent));
    // arms
    _arm(c, const Offset(33, 72), la, true, _p.deep);
    if (pose == CritterPose.thinking) {
      c.drawOval(Rect.fromCenter(center: const Offset(58, 66), width: 10, height: 9), _f(_p.deep));
    } else {
      _arm(c, const Offset(67, 72), ra, false, _p.deep);
    }
    // ears
    c.drawPath(_ear(const Offset(24, 40), const Offset(27, 9), const Offset(44, 28)), _f(_p.fur));
    c.drawPath(_ear(const Offset(56, 28), const Offset(73, 9), const Offset(76, 40)), _f(_p.fur));
    c.drawPath(_ear(const Offset(29, 34), const Offset(29.5, 15), const Offset(40, 28)), _f(_p.accent));
    c.drawPath(_ear(const Offset(60, 28), const Offset(70.5, 15), const Offset(71, 34)), _f(_p.accent));
    // head
    c.drawOval(Rect.fromCenter(center: const Offset(50, 47), width: 58, height: 46), _f(_p.fur));
    // face mask
    final mask = Path()
      ..moveTo(21, 46)
      ..quadraticBezierTo(30, 70, 50, 69)
      ..quadraticBezierTo(70, 70, 79, 46)
      ..quadraticBezierTo(66, 52, 56, 50)
      ..quadraticBezierTo(50, 56, 44, 50)
      ..quadraticBezierTo(34, 52, 21, 46)
      ..close();
    c.drawPath(mask, _f(_p.belly));
    _eyes(c, const Offset(39, 45), const Offset(61, 45));
    _cheeks(c, const Offset(31, 55), const Offset(69, 55));
    c.drawOval(Rect.fromCenter(center: const Offset(50, 56), width: 8, height: 5.5), _f(ink));
    c.drawCircle(const Offset(48.6, 55), 1.2, _f(Colors.white.withValues(alpha: 0.7)));
    _mouth(c, const Offset(50, 61.5));
  }

  void _owl(Canvas c) {
    final (la, ra) = _armAngles;
    // wings behind body
    c.save();
    c.translate(22, 58);
    c.rotate(la * 0.8);
    c.drawOval(Rect.fromCenter(center: const Offset(0, 14), width: 15, height: 32), _f(_p.deep));
    c.restore();
    c.save();
    c.translate(78, 58);
    c.rotate(pose == CritterPose.thinking ? -0.9 : -ra * 0.8);
    c.drawOval(Rect.fromCenter(center: const Offset(0, 14), width: 15, height: 32), _f(_p.deep));
    c.restore();
    // tufts
    c.drawPath(_ear(const Offset(24, 32), const Offset(22, 10), const Offset(40, 24)), _f(_p.deep));
    c.drawPath(_ear(const Offset(60, 24), const Offset(78, 10), const Offset(76, 32)), _f(_p.deep));
    // body
    c.drawOval(Rect.fromCenter(center: const Offset(50, 58), width: 62, height: 76), _f(_p.fur));
    c.drawOval(Rect.fromCenter(center: const Offset(50, 76), width: 36, height: 34), _f(_p.belly));
    final sc = Paint()
      ..color = _p.fur.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (final row in [
      [const Offset(42, 70), const Offset(50, 70), const Offset(58, 70)],
      [const Offset(46, 78), const Offset(54, 78)],
      [const Offset(50, 86)],
    ]) {
      for (final o in row) {
        c.drawArc(Rect.fromCenter(center: o, width: 7, height: 6), 0.2, pi - 0.4, false, sc);
      }
    }
    // feet
    for (final x in [42.0, 58.0]) {
      for (final d in [-3.0, 0.0, 3.0]) {
        c.drawOval(Rect.fromCenter(center: Offset(x + d, 96), width: 3.6, height: 5), _f(_p.accent));
      }
    }
    // eye discs
    c.drawCircle(const Offset(38, 44), 13, _f(_p.inner));
    c.drawCircle(const Offset(62, 44), 13, _f(_p.inner));
    c.drawCircle(
      const Offset(38, 44),
      13,
      Paint()
        ..color = _p.deep
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    c.drawCircle(
      const Offset(62, 44),
      13,
      Paint()
        ..color = _p.deep
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    _eyes(c, const Offset(38, 44), const Offset(62, 44), w: 9, h: 11);
    _cheeks(c, const Offset(27, 58), const Offset(73, 58));
    // beak (opens for talk/cheer)
    final open = switch (pose) {
      CritterPose.talk => 1 + 3 * sin(t * 2 * pi * 6).abs(),
      CritterPose.cheer => 4.0,
      _ => 0.0,
    };
    c.drawPath(
      Path()
        ..moveTo(45, 54)
        ..lineTo(55, 54)
        ..lineTo(50, 60)
        ..close(),
      _f(_p.accent),
    );
    if (open > 0) {
      c.drawPath(
        Path()
          ..moveTo(46.5, 57 + open)
          ..lineTo(53.5, 57 + open)
          ..lineTo(50, 61 + open)
          ..close(),
        _f(HarfColors.deep(_p.accent, 0.1)),
      );
    }
  }

  void _turtle(Canvas c) {
    final (la, ra) = _armAngles;
    // legs
    for (final x in [30.0, 70.0]) {
      c.drawOval(Rect.fromCenter(center: Offset(x, 94), width: 16, height: 9), _f(_p.fur));
    }
    // neck + head
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: const Offset(50, 60), width: 20, height: 18),
        const Radius.circular(8),
      ),
      _f(_p.fur),
    );
    c.drawOval(Rect.fromCenter(center: const Offset(50, 42), width: 46, height: 40), _f(_p.fur));
    // shell (dome in front, like a backpack seen from the front: a rim around the body)
    final shell = Path()
      ..moveTo(14, 90)
      ..quadraticBezierTo(12, 58, 50, 58)
      ..quadraticBezierTo(88, 58, 86, 90)
      ..close();
    c.drawPath(shell, _f(_p.accent));
    c.save();
    c.clipPath(shell);
    final plate = _f(_p.inner);
    for (final o in [
      const Offset(50, 68),
      const Offset(34, 80),
      const Offset(66, 80),
      const Offset(50, 90),
      const Offset(20, 92),
      const Offset(80, 92),
    ]) {
      final hex = Path();
      for (var k = 0; k < 6; k++) {
        final a = k * pi / 3 + pi / 6;
        final pt = o + Offset(cos(a), sin(a)) * 8.5;
        k == 0 ? hex.moveTo(pt.dx, pt.dy) : hex.lineTo(pt.dx, pt.dy);
      }
      hex.close();
      c.drawPath(hex, plate);
    }
    c.restore();
    c.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(12, 86, 76, 7), const Radius.circular(4)),
      _f(const Color(0xFFE9C46A)),
    );
    // front flippers, in front of the shell rim
    _arm(c, const Offset(17, 72), la + 0.3, true, _p.fur, len: 16, w: 11);
    if (pose != CritterPose.thinking) _arm(c, const Offset(83, 72), ra + 0.3, false, _p.fur, len: 16, w: 11);
    // face
    _eyes(c, const Offset(41, 40), const Offset(59, 40));
    _cheeks(c, const Offset(33, 49), const Offset(67, 49));
    _mouth(c, const Offset(50, 51));
    if (pose == CritterPose.thinking) {
      c.drawOval(Rect.fromCenter(center: const Offset(58, 60), width: 10, height: 9), _f(_p.deep));
    }
  }

  void _cat(Canvas c) {
    final sway = sin(t * 2 * pi) * 0.15;
    // tail
    c.save();
    c.translate(66, 88);
    c.rotate(sway);
    final tail = Path()
      ..moveTo(0, 0)
      ..cubicTo(18, 2, 22, -16, 16, -26)
      ..cubicTo(12, -34, 22, -40, 26, -34);
    c.drawPath(
      tail,
      Paint()
        ..color = _p.fur
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8
        ..strokeCap = StrokeCap.round,
    );
    c.drawPath(
      Path()
        ..moveTo(15, -21)
        ..lineTo(21, -19),
      Paint()
        ..color = _p.accent
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
    c.restore();
    final (la, ra) = _armAngles;
    c.drawOval(Rect.fromCenter(center: const Offset(50, 80), width: 38, height: 32), _f(_p.fur));
    c.drawOval(Rect.fromCenter(center: const Offset(50, 84), width: 20, height: 20), _f(_p.belly));
    c.drawOval(Rect.fromCenter(center: const Offset(41, 95), width: 12, height: 7), _f(_p.belly));
    c.drawOval(Rect.fromCenter(center: const Offset(59, 95), width: 12, height: 7), _f(_p.belly));
    _arm(c, const Offset(34, 72), la, true, _p.deep);
    if (pose == CritterPose.thinking) {
      c.drawOval(Rect.fromCenter(center: const Offset(58, 64), width: 10, height: 9), _f(_p.belly));
    } else {
      _arm(c, const Offset(66, 72), ra, false, _p.deep);
    }
    // ears
    c.drawPath(_ear(const Offset(24, 40), const Offset(26, 13), const Offset(44, 28)), _f(_p.fur));
    c.drawPath(_ear(const Offset(56, 28), const Offset(74, 13), const Offset(76, 40)), _f(_p.fur));
    c.drawPath(_ear(const Offset(29, 34), const Offset(29, 19), const Offset(40, 29)), _f(_p.inner));
    c.drawPath(_ear(const Offset(60, 29), const Offset(71, 19), const Offset(71, 34)), _f(_p.inner));
    // head
    c.drawOval(Rect.fromCenter(center: const Offset(50, 48), width: 56, height: 44), _f(_p.fur));
    final stripe = Paint()
      ..color = _p.accent
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    c.drawLine(const Offset(50, 28), const Offset(50, 34), stripe);
    c.drawLine(const Offset(44, 29), const Offset(45, 34), stripe);
    c.drawLine(const Offset(56, 29), const Offset(55, 34), stripe);
    c.drawOval(Rect.fromCenter(center: const Offset(50, 58), width: 26, height: 14), _f(_p.belly));
    _eyes(c, const Offset(39, 47), const Offset(61, 47));
    _cheeks(c, const Offset(31, 56), const Offset(69, 56));
    // nose
    c.drawPath(
      Path()
        ..moveTo(47, 54)
        ..lineTo(53, 54)
        ..lineTo(50, 57.5)
        ..close(),
      _f(const Color(0xFFD9486F)),
    );
    final wh = Paint()
      ..color = HarfColors.inkSoft.withValues(alpha: 0.6)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    c.drawLine(const Offset(36, 57), const Offset(22, 55), wh);
    c.drawLine(const Offset(36, 60), const Offset(23, 62), wh);
    c.drawLine(const Offset(64, 57), const Offset(78, 55), wh);
    c.drawLine(const Offset(64, 60), const Offset(77, 62), wh);
    _mouth(c, const Offset(50, 61), scale: 0.85);
  }

  @override
  bool shouldRepaint(CritterPainter old) => old.t != t || old.blink != blink || old.pose != pose || old.kind != kind;
}
