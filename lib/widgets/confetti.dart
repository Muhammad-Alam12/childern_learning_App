import 'dart:math';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// A burst of confetti. Change [burst] to fire again.
class Confetti extends StatefulWidget {
  const Confetti({super.key, required this.burst, this.count = 36, this.big = false});
  final int burst;
  final int count;
  final bool big;

  @override
  State<Confetti> createState() => _ConfettiState();
}

class _Particle {
  _Particle(Random r, bool big)
    : angle = -pi / 2 + (r.nextDouble() - 0.5) * pi * 1.4,
      speed = (big ? 520 : 340) + r.nextDouble() * 260,
      spin = (r.nextDouble() - 0.5) * 12,
      size = 7 + r.nextDouble() * 8,
      color = HarfColors.tiles[r.nextInt(HarfColors.tiles.length)],
      round = r.nextBool();
  final double angle, speed, spin, size;
  final Color color;
  final bool round;
}

class _ConfettiState extends State<Confetti> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));
  List<_Particle> _ps = [];

  @override
  void didUpdateWidget(Confetti old) {
    super.didUpdateWidget(old);
    if (old.burst != widget.burst && widget.burst > 0) {
      final r = Random(widget.burst);
      _ps = List.generate(widget.count, (_) => _Particle(r, widget.big));
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: _c,
      builder: (_, _) =>
          CustomPaint(painter: _ConfettiPainter(_ps, _c.isAnimating ? _c.value : 0), size: Size.infinite),
    ),
  );
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.ps, this.t);
  final List<_Particle> ps;
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t <= 0 || t >= 1) return;
    final origin = Offset(size.width / 2, size.height * 0.55);
    final secs = t * 1.3;
    for (final p in ps) {
      final v = Offset(cos(p.angle), sin(p.angle)) * p.speed;
      final pos = origin + v * secs + Offset(0, 700 * secs * secs);
      final paint = Paint()..color = p.color.withValues(alpha: (1 - t).clamp(0, 1));
      canvas.save();
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(p.spin * secs);
      if (p.round) {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: p.size, height: p.size * 0.5),
            const Radius.circular(2),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.t != t || old.ps != ps;
}
