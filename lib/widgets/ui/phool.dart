import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// "Phool patti" decoration: Harf's own take on the hand-painted borders of
/// South Asian truck art (flowers, vines, bunting and pinstripes), drawn in
/// code. Used sparingly, at the edges, so the middle of every screen stays
/// calm and the one thing to tap is still easy to find.

/// The jewel colours the borders cycle through.
const phoolColors = [
  HarfColors.coral,
  HarfColors.teal,
  HarfColors.sun,
  HarfColors.berry,
  HarfColors.leaf,
  HarfColors.sky,
];

/// A painted band: a row of bunting triangles hanging from a stripe, with a
/// vine of five-petal flowers on top.
class PhoolBand extends StatelessWidget {
  const PhoolBand({super.key, this.height = 28, this.flowers = true});
  final double height;
  final bool flowers;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size(double.infinity, height),
        painter: PhoolBandPainter(flowers: flowers),
      ),
    ),
  );
}

class PhoolBandPainter extends CustomPainter {
  PhoolBandPainter({this.flowers = true});
  final bool flowers;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final stripeH = h * 0.18;
    // the stripe
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, stripeH), Paint()..color = HarfColors.plumDeep);
    canvas.drawRect(Rect.fromLTWH(0, stripeH, size.width, h * 0.06), Paint()..color = HarfColors.sun);
    // bunting
    final tri = h * 0.62;
    final w = tri * 0.9;
    var i = 0;
    for (var x = 0.0; x < size.width + w; x += w, i++) {
      final top = stripeH + h * 0.06;
      final path = Path()
        ..moveTo(x, top)
        ..lineTo(x + w, top)
        ..lineTo(x + w / 2, top + tri * 0.8)
        ..close();
      canvas.drawPath(path, Paint()..color = phoolColors[i % phoolColors.length]);
      canvas.drawCircle(
        Offset(x + w / 2, top + tri * 0.36),
        w * 0.1,
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
    }
    if (!flowers) return;
    // little flowers riding the stripe
    for (var x = w * 1.5; x < size.width; x += w * 3) {
      drawPhool(canvas, Offset(x, stripeH * 0.5), stripeH * 1.4, HarfColors.sun, HarfColors.coral);
    }
  }

  @override
  bool shouldRepaint(PhoolBandPainter old) => old.flowers != flowers;
}

/// A five-petal flower with a dot in the middle.
void drawPhool(Canvas canvas, Offset c, double size, Color petal, Color heart) {
  final r = size / 2;
  final p = Paint()..color = petal;
  for (var k = 0; k < 5; k++) {
    final a = -pi / 2 + k * 2 * pi / 5;
    canvas.drawCircle(c + Offset(cos(a), sin(a)) * r * 0.55, r * 0.45, p);
  }
  canvas.drawCircle(c, r * 0.35, Paint()..color = heart);
  canvas.drawCircle(c, r * 0.14, Paint()..color = Colors.white);
}

/// A thin painted pinstripe just inside a shape's edge, like the lines
/// painted around truck panels. Drawn over coloured buttons and cards.
class PinstripePainter extends CustomPainter {
  PinstripePainter({required this.radius, this.circle = false, this.color, this.inset = 4, this.width = 2});
  final double radius;
  final bool circle;
  final Color? color;
  final double inset;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < inset * 4 || size.height < inset * 4) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..color = color ?? Colors.white.withValues(alpha: 0.6);
    final rect = (Offset.zero & size).deflate(inset);
    if (circle) {
      canvas.drawOval(rect, paint);
    } else {
      canvas.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(max(0, radius - inset))), paint);
    }
  }

  @override
  bool shouldRepaint(PinstripePainter old) =>
      old.radius != radius || old.circle != circle || old.color != color || old.inset != inset;
}

/// Small flowers in a card's corners with a dashed painted border inside.
class PhoolCornersPainter extends CustomPainter {
  PhoolCornersPainter({required this.radius, this.seed = 0});
  final double radius;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 80 || size.height < 60) return;
    // dashed inner border
    final rect = (Offset.zero & size).deflate(6);
    final rr = RRect.fromRectAndRadius(rect, Radius.circular(max(0, radius - 6)));
    final path = Path()..addRRect(rr);
    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = HarfColors.line;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 14) {
        canvas.drawPath(m.extractPath(d, min(d + 7, m.length)), dash);
      }
    }
    // corner flowers
    final s = 12.0;
    final corners = [
      Offset(rect.left + 8, rect.top + 8),
      Offset(rect.right - 8, rect.top + 8),
      Offset(rect.left + 8, rect.bottom - 8),
      Offset(rect.right - 8, rect.bottom - 8),
    ];
    for (var k = 0; k < corners.length; k++) {
      final c = phoolColors[(seed + k) % phoolColors.length];
      drawPhool(canvas, corners[k], s, c.withValues(alpha: 0.85), HarfColors.sun);
    }
  }

  @override
  bool shouldRepaint(PhoolCornersPainter old) => old.radius != radius || old.seed != seed;
}

/// A faint repeating pattern of tiny flowers and dots for screen grounds.
class PhoolGround extends StatelessWidget {
  const PhoolGround({super.key, required this.child, this.color = HarfColors.cream});
  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _GroundPainter(color), child: child);
}

class _GroundPainter extends CustomPainter {
  _GroundPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    const step = 56.0;
    var row = 0;
    for (var y = 20.0; y < size.height; y += step, row++) {
      for (var x = (row.isEven ? 20.0 : 48.0); x < size.width; x += step) {
        if ((x ~/ step + row) % 3 == 0) {
          drawPhool(
            canvas,
            Offset(x, y),
            10,
            HarfColors.coral.withValues(alpha: 0.09),
            HarfColors.sun.withValues(alpha: 0.18),
          );
        } else {
          canvas.drawCircle(Offset(x, y), 2.2, Paint()..color = HarfColors.plum.withValues(alpha: 0.08));
        }
      }
    }
  }

  @override
  bool shouldRepaint(_GroundPainter old) => old.color != color;
}
