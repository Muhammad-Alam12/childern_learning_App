import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

/// The ink of a glyph, sampled on a grid, in a square canvas of [size].
class GlyphSample {
  const GlyphSample({
    required this.size,
    required this.points,
    required this.inkBox,
    required this.fontSize,
    required this.origin,
  });
  final double size;
  final List<Offset> points;
  final Rect inkBox;

  /// Font size and paint origin that put the letter's ink in the middle of
  /// the canvas, filling most of it (small letters like "s" are scaled up).
  final double fontSize;
  final Offset origin;

  /// Maps a stroke-hint point (0..1 in the ink box) to canvas coordinates.
  Offset fromInkBox(Offset unit) =>
      Offset(inkBox.left + unit.dx * inkBox.width, inkBox.top + unit.dy * inkBox.height);

  /// Where a child should start when the pack has no stroke hint: the top of
  /// the letter, on the side reading starts from.
  Offset startPoint(TextDirection dir) {
    if (points.isEmpty) return Offset(size / 2, size / 2);
    final topBand = inkBox.top + inkBox.height * 0.25;
    final band = points.where((p) => p.dy <= topBand).toList();
    final pool = band.isEmpty ? points : band;
    return pool.reduce((a, b) => dir == TextDirection.ltr ? (b.dx < a.dx ? b : a) : (b.dx > a.dx ? b : a));
  }
}

/// Lays out a glyph to fill a square canvas.
TextPainter glyphPainter(
  String glyph,
  String fontFamily,
  double size,
  TextDirection dir, {
  Paint? foreground,
  Color? color,
  double? fontSize,
}) {
  final fixed = fontSize != null;
  var fs = fontSize ?? size * 0.62;
  late TextPainter tp;
  for (var i = 0; i < (fixed ? 1 : 6); i++) {
    tp = TextPainter(
      text: TextSpan(
        text: glyph,
        style: TextStyle(
          fontFamily: fontFamily,
          fontSize: fs,
          height: 1.0,
          color: foreground == null ? (color ?? const Color(0xFF000000)) : null,
          foreground: foreground,
        ),
      ),
      textDirection: dir,
      textAlign: TextAlign.center,
    )..layout();
    if (tp.width <= size * 0.9 && tp.height <= size * 0.95) break;
    fs *= 0.85;
  }
  return tp;
}

Offset glyphOrigin(TextPainter tp, double size) => Offset((size - tp.width) / 2, (size - tp.height) / 2);

/// Renders [glyph] off-screen and samples its ink every [step] pixels.
/// The glyph is measured once, then scaled and centred so its ink fills
/// [fill] of the canvas.
Future<GlyphSample> sampleGlyph(
  String glyph,
  String fontFamily,
  double size,
  TextDirection dir, {
  double step = 5,
  double fill = 0.74,
}) async {
  final first = glyphPainter(glyph, fontFamily, size, dir);
  final firstOrigin = glyphOrigin(first, size);
  final firstPts = await _inkPoints(first, firstOrigin, size, step);
  final firstBox = _box(firstPts, step, size);
  var fontSize = first.text!.style!.fontSize!;
  var origin = firstOrigin;
  if (firstPts.isNotEmpty) {
    final scale = (fill * size / max(firstBox.width, firstBox.height)).clamp(0.5, 3.0);
    fontSize *= scale;
    final tp = glyphPainter(glyph, fontFamily, size, dir, fontSize: fontSize);
    // ink box after scaling, relative to the text origin
    final rel = Rect.fromLTWH(
      (firstBox.left - firstOrigin.dx) * scale,
      (firstBox.top - firstOrigin.dy) * scale,
      firstBox.width * scale,
      firstBox.height * scale,
    );
    origin = Offset(size / 2 - rel.center.dx, size / 2 - rel.center.dy);
    final pts = await _inkPoints(tp, origin, size, step);
    return GlyphSample(size: size, points: pts, inkBox: _box(pts, step, size), fontSize: fontSize, origin: origin);
  }
  return GlyphSample(size: size, points: firstPts, inkBox: firstBox, fontSize: fontSize, origin: origin);
}

Future<List<Offset>> _inkPoints(TextPainter tp, Offset origin, double size, double step) async {
  final px = size.ceil();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  tp.paint(canvas, origin);
  final picture = recorder.endRecording();
  final image = await picture.toImage(px, px);
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  image.dispose();
  picture.dispose();
  final points = <Offset>[];
  if (data != null) {
    final bytes = data.buffer.asUint8List();
    for (double y = step / 2; y < px; y += step) {
      for (double x = step / 2; x < px; x += step) {
        final i = (y.floor() * px + x.floor()) * 4 + 3;
        if (i < bytes.length && bytes[i] > 128) points.add(Offset(x, y));
      }
    }
  }
  return points;
}

Rect _box(List<Offset> pts, double step, double size) {
  if (pts.isEmpty) return Rect.fromLTWH(size * 0.2, size * 0.2, size * 0.6, size * 0.6);
  var l = pts.first.dx, r = l, t = pts.first.dy, b = t;
  for (final p in pts) {
    if (p.dx < l) l = p.dx;
    if (p.dx > r) r = p.dx;
    if (p.dy < t) t = p.dy;
    if (p.dy > b) b = p.dy;
  }
  return Rect.fromLTRB(l - step / 2, t - step / 2, r + step / 2, b + step / 2);
}
