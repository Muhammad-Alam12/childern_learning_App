import 'dart:math';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// The Harf logo, drawn in code: the letter ح (first letter of حرف, "letter")
/// on a warm tile, with a sprouting leaf and a little Latin "a" friend.
class HarfLogo extends StatelessWidget {
  const HarfLogo({super.key, this.size = 160, this.progress = 1, this.foregroundOnly = false});
  final double size;

  /// 0..1 drives the intro animation (tile pops, letter grows, leaf sprouts).
  final double progress;

  /// For the adaptive launcher icon: no tile, just the marks.
  final bool foregroundOnly;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(size),
    painter: HarfLogoPainter(progress: progress, foregroundOnly: foregroundOnly),
  );
}

class HarfLogoPainter extends CustomPainter {
  HarfLogoPainter({this.progress = 1, this.foregroundOnly = false});
  final double progress;
  final bool foregroundOnly;

  double _seg(double a, double b) => ((progress - a) / (b - a)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final tileT = Curves.elasticOut.transform(_seg(0, 0.45));
    final letterT = Curves.easeOutBack.transform(_seg(0.2, 0.65));
    final leafT = Curves.easeOutBack.transform(_seg(0.5, 0.85));
    final friendT = Curves.elasticOut.transform(_seg(0.6, 1));

    canvas.save();
    canvas.translate(s / 2, s / 2);
    if (!foregroundOnly) {
      canvas.scale(tileT);
      final r = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: s * 0.92, height: s * 0.92),
        Radius.circular(s * 0.26),
      );
      canvas.drawRRect(r.shift(Offset(0, s * 0.035)), Paint()..color = HarfColors.coralDark);
      canvas.drawRRect(
        r,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFF8A5B), HarfColors.coral],
          ).createShader(r.outerRect),
      );
    }
    canvas.restore();

    final scale = foregroundOnly ? 0.62 : 1.0;
    canvas.save();
    canvas.translate(s / 2, s / 2);
    canvas.scale(scale);
    canvas.translate(-s / 2, -s / 2);

    // Leaf sprouting from the top of the letter.
    if (leafT > 0) {
      canvas.save();
      canvas.translate(s * 0.6, s * 0.27);
      canvas.rotate(-0.5);
      canvas.scale(leafT);
      final leaf = Path()
        ..moveTo(0, 0)
        ..quadraticBezierTo(s * 0.13, -s * 0.12, s * 0.24, 0)
        ..quadraticBezierTo(s * 0.13, s * 0.08, 0, 0)
        ..close();
      canvas.drawPath(leaf, Paint()..color = HarfColors.leaf);
      canvas.drawLine(
        Offset.zero,
        Offset(s * 0.18, -s * 0.01),
        Paint()
          ..color = const Color(0xFF1E7F45)
          ..strokeWidth = s * 0.012
          ..strokeCap = StrokeCap.round,
      );
      canvas.restore();
    }

    // The letter ح.
    if (letterT > 0) {
      final tp = TextPainter(
        text: TextSpan(
          text: 'ح',
          style: TextStyle(
            fontFamily: 'NotoNaskhArabic',
            fontSize: s * 0.62,
            height: 1.0,
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      canvas.save();
      canvas.translate(s * 0.47, s * 0.5);
      canvas.scale(letterT);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2 + s * 0.02));
      canvas.restore();
    }

    // Little Latin "a" friend in a sun bubble.
    if (friendT > 0) {
      canvas.save();
      canvas.translate(s * 0.73, s * 0.72);
      canvas.scale(friendT);
      canvas.drawCircle(Offset.zero, s * 0.14, Paint()..color = HarfColors.sun);
      final tp = TextPainter(
        text: TextSpan(
          text: 'a',
          style: TextStyle(
            fontFamily: 'Andika',
            fontSize: s * 0.18,
            height: 1.0,
            color: HarfColors.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2 - s * 0.012));
      // eyes on the bubble, so it is a friend
      final eye = Paint()..color = HarfColors.ink;
      canvas.drawCircle(Offset(-s * 0.045, -s * 0.085), s * 0.012, eye);
      canvas.drawCircle(Offset(s * 0.045, -s * 0.085), s * 0.012, eye);
      canvas.restore();
    }
    canvas.restore();

    // A few sparkles at the end of the intro.
    final sparkT = _seg(0.75, 1);
    if (sparkT > 0 && sparkT < 1 && !foregroundOnly) {
      final p = Paint()..color = HarfColors.sun.withValues(alpha: 1 - sparkT);
      for (var i = 0; i < 6; i++) {
        final a = i * pi / 3 + 0.3;
        final d = s * (0.5 + 0.12 * sparkT);
        canvas.drawCircle(Offset(s / 2 + cos(a) * d, s / 2 + sin(a) * d), s * 0.02 * (1 - sparkT) + 1, p);
      }
    }
  }

  @override
  bool shouldRepaint(HarfLogoPainter old) => old.progress != progress || old.foregroundOnly != foregroundOnly;
}
