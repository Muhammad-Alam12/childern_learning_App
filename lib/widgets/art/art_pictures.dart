import 'dart:math';

import 'package:flutter/material.dart';

import '../../content/art_ids.dart';

/// Small original illustrations, drawn in code, for pack items where no emoji
/// matches the word (a red cap, a log, a bug net ...). Each is drawn in a
/// 100x100 box. Referenced from packs as `art:<id>`.
class ArtPicture extends StatelessWidget {
  const ArtPicture(this.id, {super.key, this.size = 72, this.semanticLabel});
  final String id;
  final double size;
  final String? semanticLabel;

  static bool has(String id) => _painters.containsKey(id);

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    image: true,
    child: CustomPaint(size: Size.square(size * 1.15), painter: ArtPainter(id)),
  );
}

class ArtPainter extends CustomPainter {
  ArtPainter(this.id);
  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    final f = _painters[id];
    if (f == null) return;
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    f(canvas);
    canvas.restore();
  }

  @override
  bool shouldRepaint(ArtPainter old) => old.id != id;
}

Paint _p(Color c) => Paint()..color = c;
Paint _s(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

void _shadow(Canvas c, [double y = 90, double w = 64]) =>
    c.drawOval(Rect.fromCenter(center: Offset(50, y), width: w, height: 8), _p(const Color(0x1F2A2140)));

final Map<String, void Function(Canvas)> _painters = {
  'red-cap': (c) {
    _shadow(c, 80, 76);
    const red = Color(0xFFE03131), deep = Color(0xFFB02525);
    // brim
    final brim = Path()
      ..moveTo(44, 64)
      ..quadraticBezierTo(80, 58, 96, 70)
      ..quadraticBezierTo(80, 78, 46, 74)
      ..close();
    c.drawPath(brim, _p(deep));
    // crown
    final crown = Path()
      ..moveTo(10, 68)
      ..cubicTo(8, 30, 70, 22, 76, 66)
      ..quadraticBezierTo(44, 74, 10, 68)
      ..close();
    c.drawPath(crown, _p(red));
    c.drawPath(
      Path()
        ..moveTo(42, 30)
        ..quadraticBezierTo(38, 50, 40, 70),
      _s(deep, 2),
    );
    c.drawPath(
      Path()
        ..moveTo(42, 30)
        ..quadraticBezierTo(60, 44, 64, 68),
      _s(deep, 2),
    );
    c.drawCircle(const Offset(42, 29), 4, _p(deep));
    c.drawPath(
      Path()
        ..moveTo(18, 52)
        ..quadraticBezierTo(22, 38, 32, 34),
      _s(Colors.white.withValues(alpha: 0.45), 4),
    );
    c.drawCircle(const Offset(54, 52), 6.5, _p(Colors.white));
    c.drawCircle(const Offset(54, 52), 3, _p(const Color(0xFFFFC93C)));
  },
  'log': (c) {
    _shadow(c, 80, 84);
    const bark = Color(0xFF9C6B3C), deep = Color(0xFF7A512B), wood = Color(0xFFE9BF86);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(10, 42, 70, 36), const Radius.circular(18)), _p(bark));
    for (final y in [50.0, 60.0, 70.0]) {
      c.drawLine(Offset(20, y), Offset(60 + (y % 7), y), _s(deep, 2));
    }
    c.drawOval(const Rect.fromLTWH(66, 42, 26, 36), _p(deep));
    c.drawOval(const Rect.fromLTWH(68, 44, 22, 32), _p(wood));
    c.drawOval(const Rect.fromLTWH(73, 50, 12, 20), _s(const Color(0xFFC9955A), 1.8));
    c.drawOval(const Rect.fromLTWH(77, 56, 4, 8), _p(const Color(0xFFC9955A)));
    // sprout
    c.drawLine(const Offset(34, 42), const Offset(34, 30), _s(const Color(0xFF2F9E44), 3));
    c.drawOval(const Rect.fromLTWH(34, 24, 14, 8), _p(const Color(0xFF51CF66)));
    c.drawOval(const Rect.fromLTWH(22, 28, 12, 7), _p(const Color(0xFF40C057)));
  },
  'bug-net': (c) {
    _shadow(c, 92, 50);
    c.drawLine(const Offset(18, 92), const Offset(48, 52), _s(const Color(0xFFA0522D), 6));
    final bag = Path()
      ..moveTo(42, 40)
      ..quadraticBezierTo(50, 86, 72, 80)
      ..quadraticBezierTo(90, 74, 86, 30)
      ..close();
    c.drawPath(bag, _p(Colors.white.withValues(alpha: 0.8)));
    c.save();
    c.clipPath(bag);
    final mesh = _s(const Color(0xFF9AA5B1), 1.2);
    for (var i = 0; i < 12; i++) {
      c.drawLine(Offset(30 + i * 6.0, 20), Offset(20 + i * 6.0, 90), mesh);
      c.drawLine(Offset(20 + i * 6.0, 20), Offset(40 + i * 6.0, 90), mesh);
    }
    c.restore();
    c.drawOval(Rect.fromCenter(center: const Offset(64, 34), width: 46, height: 18), _s(const Color(0xFF495057), 3.5));
    c.drawPath(bag, _s(const Color(0xFF9AA5B1), 1.5));
  },
  'mud': (c) {
    const mud = Color(0xFF8B5E34), deep = Color(0xFF6B4423);
    final blob = Path()
      ..moveTo(8, 74)
      ..cubicTo(8, 60, 30, 62, 40, 60)
      ..cubicTo(56, 56, 70, 62, 84, 62)
      ..cubicTo(98, 64, 96, 84, 80, 86)
      ..cubicTo(60, 90, 30, 90, 16, 86)
      ..cubicTo(6, 84, 8, 78, 8, 74)
      ..close();
    c.drawPath(blob, _p(mud));
    c.drawOval(const Rect.fromLTWH(28, 68, 44, 12), _p(deep));
    c.drawOval(const Rect.fromLTWH(36, 70, 18, 4), _p(Colors.white.withValues(alpha: 0.25)));
    for (final d in [
      (const Offset(26, 46), 4.5),
      (const Offset(40, 36), 3.5),
      (const Offset(62, 40), 5.0),
      (const Offset(76, 50), 3.5),
    ]) {
      c.drawCircle(d.$1, d.$2, _p(mud));
    }
    c.drawCircle(const Offset(64, 74), 3, _s(const Color(0xFFB08968), 1.5));
    c.drawCircle(const Offset(22, 76), 2.2, _s(const Color(0xFFB08968), 1.5));
  },
  'box-tumble': (c) {
    _shadow(c, 88, 60);
    final arc = _s(const Color(0xFF74C0FC), 3);
    c.drawArc(const Rect.fromLTWH(4, 20, 40, 50), 2.6, 1.4, false, arc);
    c.drawArc(const Rect.fromLTWH(10, 30, 30, 40), 2.6, 1.3, false, arc);
    c.save();
    c.translate(56, 54);
    c.rotate(0.38);
    const card = Color(0xFFD9A066), deep = Color(0xFFB07D45);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-26, -22, 52, 44), const Radius.circular(4)), _p(card));
    c.drawPath(
      Path()
        ..moveTo(-26, -22)
        ..lineTo(-34, -34)
        ..lineTo(-4, -34)
        ..lineTo(0, -22)
        ..close(),
      _p(deep),
    );
    c.drawPath(
      Path()
        ..moveTo(26, -22)
        ..lineTo(34, -34)
        ..lineTo(4, -34)
        ..lineTo(0, -22)
        ..close(),
      _p(deep),
    );
    c.drawRect(const Rect.fromLTWH(-5, -22, 10, 44), _p(const Color(0xFFF1D3A3)));
    c.restore();
    for (final o in [const Offset(30, 86), const Offset(22, 82), const Offset(84, 86)]) {
      c.drawCircle(o, 4, _p(const Color(0xFFE9ECEF)));
    }
  },
  'pot': (c) {
    _shadow(c, 92, 60);
    const clay = Color(0xFFC8643B), deep = Color(0xFF9E4A28);
    final body = Path()
      ..moveTo(34, 30)
      ..cubicTo(10, 40, 10, 86, 50, 88)
      ..cubicTo(90, 86, 90, 40, 66, 30)
      ..close();
    c.drawPath(body, _p(clay));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(30, 22, 40, 10), const Radius.circular(5)), _p(deep));
    c.drawOval(const Rect.fromLTWH(34, 20, 32, 6), _p(const Color(0xFF5C2D18)));
    for (var i = 0; i < 7; i++) {
      c.drawCircle(Offset(26 + i * 8.0, 56 + sin(i * 0.9) * 0.5), 2.6, _p(const Color(0xFFFFE8CC)));
    }
    c.drawPath(
      Path()
        ..moveTo(20, 64)
        ..quadraticBezierTo(50, 72, 80, 64),
      _s(const Color(0xFFFFE8CC), 2),
    );
    c.drawPath(
      Path()
        ..moveTo(26, 46)
        ..quadraticBezierTo(24, 60, 30, 72),
      _s(Colors.white.withValues(alpha: 0.3), 4),
    );
  },
  'red-ball': (c) {
    _shadow(c, 90, 56);
    c.drawCircle(const Offset(50, 52), 34, _p(const Color(0xFFE03131)));
    c.drawCircle(const Offset(58, 60), 26, _p(const Color(0xFFC92A2A)));
    c.drawCircle(const Offset(46, 46), 26, _p(const Color(0xFFE03131)));
    c.drawCircle(const Offset(38, 36), 8, _p(Colors.white.withValues(alpha: 0.55)));
    c.drawCircle(const Offset(30, 48), 3, _p(Colors.white.withValues(alpha: 0.4)));
  },
  'dates': (c) {
    _shadow(c, 90, 64);
    final frond = Path()
      ..moveTo(50, 84)
      ..quadraticBezierTo(46, 40, 20, 18);
    c.drawPath(frond, _s(const Color(0xFF2F9E44), 3));
    for (var i = 0; i < 6; i++) {
      final t = i / 6;
      final o = Offset(46 - t * 22, 70 - t * 48);
      c.drawLine(o, o + const Offset(-14, 4), _s(const Color(0xFF51CF66), 3));
      c.drawLine(o, o + const Offset(4, -12), _s(const Color(0xFF51CF66), 3));
    }
    const date = Color(0xFF7B3F1D);
    for (final d in [
      (const Offset(48, 70), 0.3),
      (const Offset(62, 68), -0.4),
      (const Offset(56, 80), 0.1),
      (const Offset(70, 80), -0.2),
      (const Offset(42, 82), 0.5),
    ]) {
      c.save();
      c.translate(d.$1.dx, d.$1.dy);
      c.rotate(d.$2);
      c.drawOval(Rect.fromCenter(center: Offset.zero, width: 12, height: 20), _p(date));
      c.drawOval(const Rect.fromLTWH(-3.5, -7, 3, 7), _p(Colors.white.withValues(alpha: 0.3)));
      c.restore();
    }
  },
  'chair-ball': (c) {
    _shadow(c, 92, 70);
    const wood = Color(0xFFB07445), deep = Color(0xFF8A5A33);
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(24, 14, 52, 32), const Radius.circular(8)), _p(wood));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(32, 20, 36, 8), const Radius.circular(4)), _p(deep));
    c.drawRect(const Rect.fromLTWH(26, 44, 6, 10), _p(deep));
    c.drawRect(const Rect.fromLTWH(68, 44, 6, 10), _p(deep));
    c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(18, 52, 64, 9), const Radius.circular(4)), _p(wood));
    for (final x in [22.0, 72.0]) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, 60, 6, 32), const Radius.circular(3)), _p(deep));
    }
    // the ball under the chair
    c.drawCircle(const Offset(50, 80), 11, _p(const Color(0xFF1C7ED6)));
    c.drawPath(
      Path()
        ..moveTo(40, 76)
        ..quadraticBezierTo(50, 86, 61, 76),
      _s(const Color(0xFFFFC93C), 3.5),
    );
    c.drawCircle(const Offset(46, 75), 2.5, _p(Colors.white.withValues(alpha: 0.6)));
  },
  'apple-tree': (c) {
    _shadow(c, 92, 54);
    c.drawPath(
      Path()
        ..moveTo(44, 92)
        ..lineTo(46, 58)
        ..lineTo(54, 58)
        ..lineTo(57, 92)
        ..close(),
      _p(const Color(0xFF8D5B3A)),
    );
    for (final b in [
      (const Offset(50, 36), 26.0),
      (const Offset(30, 46), 18.0),
      (const Offset(70, 46), 18.0),
      (const Offset(38, 26), 16.0),
      (const Offset(62, 26), 16.0),
    ]) {
      c.drawCircle(b.$1, b.$2, _p(const Color(0xFF37B24D)));
    }
    c.drawCircle(const Offset(42, 28), 8, _p(const Color(0xFF69DB7C)));
    for (final a in [
      const Offset(36, 44),
      const Offset(58, 34),
      const Offset(66, 52),
      const Offset(46, 54),
      const Offset(28, 32),
      const Offset(72, 40),
    ]) {
      c.drawCircle(a, 4.6, _p(const Color(0xFFE03131)));
      c.drawCircle(a + const Offset(-1.4, -1.4), 1.3, _p(Colors.white.withValues(alpha: 0.7)));
    }
  },
  'yak': (c) {
    _shadow(c, 92, 74);
    const fur = Color(0xFF5C4033), light = Color(0xFF7A5A48), horn = Color(0xFFF1E3C8);
    for (final x in [30.0, 42.0, 66.0, 78.0]) {
      c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x - 4, 70, 8, 20), const Radius.circular(3)), _p(fur));
    }
    final body = Path()
      ..moveTo(22, 46)
      ..cubicTo(26, 28, 80, 26, 88, 44)
      ..lineTo(90, 76);
    for (var x = 90.0; x > 20; x -= 7) {
      body.lineTo(x - 3.5, 80);
      body.lineTo(x - 7, 74);
    }
    body.close();
    c.drawPath(body, _p(fur));
    c.drawPath(
      Path()
        ..moveTo(40, 36)
        ..quadraticBezierTo(60, 30, 78, 38),
      _s(light, 3),
    );
    // head
    c.drawOval(const Rect.fromLTWH(8, 40, 28, 30), _p(fur));
    c.drawOval(const Rect.fromLTWH(10, 58, 18, 12), _p(const Color(0xFFB59A86)));
    c.drawPath(
      Path()
        ..moveTo(14, 44)
        ..quadraticBezierTo(2, 40, 6, 28),
      _s(horn, 4.5),
    );
    c.drawPath(
      Path()
        ..moveTo(30, 44)
        ..quadraticBezierTo(42, 40, 38, 28),
      _s(horn, 4.5),
    );
    c.drawCircle(const Offset(16, 52), 2.4, _p(Colors.white));
    c.drawCircle(const Offset(28, 52), 2.4, _p(Colors.white));
    c.drawCircle(const Offset(16, 52), 1.3, _p(const Color(0xFF2A2140)));
    c.drawCircle(const Offset(28, 52), 1.3, _p(const Color(0xFF2A2140)));
    c.drawPath(
      Path()
        ..moveTo(88, 46)
        ..quadraticBezierTo(98, 54, 92, 66),
      _s(fur, 4),
    );
  },
};

/// Every id the content layer knows has a painter (checked in tests).
bool get allArtPainted => artPictureIds.every(_painters.containsKey);
