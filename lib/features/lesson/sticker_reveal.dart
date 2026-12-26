import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/common.dart';

/// A new sticker arrives face-down in a little pack, wiggles, then flips over
/// with a burst of light. Shows the sticker straight away with reduced motion.
class StickerReveal extends ConsumerStatefulWidget {
  const StickerReveal({super.key, required this.sticker, this.size = 160});
  final String sticker;
  final double size;

  static const flipAt = 0.55;

  @override
  ConsumerState<StickerReveal> createState() => _StickerRevealState();
}

class _StickerRevealState extends ConsumerState<StickerReveal> with TickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 12));
  bool _buzzed = false;

  @override
  void initState() {
    super.initState();
    _c.addListener(() {
      if (!_buzzed && _c.value > StickerReveal.flipAt + 0.15) {
        _buzzed = true;
        if (ref.read(appProvider).settings.hapticsOn) HapticFeedback.mediumImpact();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (HarfMotion.reduced(context)) {
      _c.value = 1;
      _spin.stop();
    } else {
      if (_c.value == 0) _c.forward();
      if (!_spin.isAnimating) _spin.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return SizedBox(
      width: s * 1.5,
      height: s * 1.15,
      child: AnimatedBuilder(
        animation: Listenable.merge([_c, _spin]),
        builder: (context, _) {
          final t = _c.value;
          final popT = Curves.elasticOut.transform((t / 0.3).clamp(0.0, 1.0));
          final wiggle = t < StickerReveal.flipAt ? sin(t * 40) * 0.06 * (1 - t / StickerReveal.flipAt) : 0.0;
          final flip = ((t - StickerReveal.flipAt) / 0.3).clamp(0.0, 1.0);
          final angle = Curves.easeInOutBack.transform(flip) * pi;
          final front = angle > pi / 2;
          final rays = ((t - StickerReveal.flipAt - 0.1) / 0.3).clamp(0.0, 1.0);
          return Stack(
            alignment: Alignment.center,
            children: [
              if (rays > 0)
                Opacity(
                  opacity: rays,
                  child: Transform.rotate(
                    angle: _spin.value * 2 * pi,
                    child: CustomPaint(size: Size.square(s * 1.45), painter: _RaysPainter()),
                  ),
                ),
              Transform.scale(
                scale: 0.2 + 0.8 * popT,
                child: Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()
                    ..setEntry(3, 2, 0.0012)
                    ..rotateZ(wiggle)
                    ..rotateY(angle),
                  child: front
                      ? Transform(alignment: Alignment.center, transform: Matrix4.rotationY(pi), child: _front(s))
                      : _back(s),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _front(double s) => Container(
    key: const ValueKey('sticker-front'),
    width: s,
    height: s,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Colors.white,
      shape: BoxShape.circle,
      border: Border.all(color: HarfColors.sun, width: 7),
      boxShadow: HarfShadows.lip(HarfColors.sunDeep, 6),
    ),
    child: Pic(widget.sticker, size: s * 0.55),
  );

  Widget _back(double s) => Container(
    width: s * 0.86,
    height: s,
    decoration: BoxDecoration(
      color: HarfColors.plum,
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: Colors.white, width: 5),
      boxShadow: HarfShadows.lip(HarfColors.plumDeep, 6),
    ),
    child: CustomPaint(
      painter: _DotsPainter(),
      child: const Center(child: Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 56)),
    ),
  );
}

class _RaysPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;
    final p = Paint()
      ..shader = RadialGradient(
        colors: [HarfColors.sun.withValues(alpha: 0.55), HarfColors.sun.withValues(alpha: 0)],
      ).createShader(Rect.fromCircle(center: c, radius: r));
    for (var i = 0; i < 12; i++) {
      final a = i * pi / 6;
      canvas.drawPath(
        Path()
          ..moveTo(c.dx, c.dy)
          ..lineTo(c.dx + cos(a - 0.12) * r, c.dy + sin(a - 0.12) * r)
          ..lineTo(c.dx + cos(a + 0.12) * r, c.dy + sin(a + 0.12) * r)
          ..close(),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => false;
}

class _DotsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.18);
    for (var y = 12.0; y < size.height; y += 18) {
      for (var x = (y ~/ 18).isEven ? 12.0 : 21.0; x < size.width; x += 18) {
        canvas.drawCircle(Offset(x, y), 3, p);
      }
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => false;
}
