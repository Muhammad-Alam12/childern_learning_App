import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_service.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../widgets/bouncy.dart';

/// A garden that grows with progress: a flower for every lesson passed and a
/// tree for every unit finished, in every language the child learns.
class GardenScreen extends ConsumerStatefulWidget {
  const GardenScreen({super.key});

  @override
  ConsumerState<GardenScreen> createState() => _GardenScreenState();
}

class _GardenScreenState extends ConsumerState<GardenScreen> with TickerProviderStateMixin {
  late final AnimationController _grow = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..forward();
  late final AnimationController _sway = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    ref.read(audioProvider).sfx(Sfx.grow);
  }

  @override
  void dispose() {
    _grow.dispose();
    _sway.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final child = ref.watch(appProvider).activeChild;
    var flowers = 0, trees = 0;
    if (child != null) {
      for (final lang in child.languages) {
        final cur = ref.watch(curriculumProvider(lang));
        if (cur == null) continue;
        final scores = child.progressFor(lang).nodeScores;
        flowers += cur.completedCount(scores);
        for (var u = 0; u < cur.units.length; u++) {
          final nodes = cur.nodes.where((n) => n.unit == u);
          if (nodes.every((n) => cur.isComplete(n.id, scores))) trees++;
        }
      }
    }
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: Listenable.merge([_grow, _sway]),
              builder: (_, _) => CustomPaint(painter: GardenPainter(flowers: flowers, trees: trees, grow: _grow.value, sway: _sway.value)),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      RoundButton(icon: Icons.close_rounded, onTap: () => context.pop(), size: 52, label: l.home),
                      const SizedBox(width: 12),
                      Text(l.garden, style: Theme.of(context).textTheme.headlineSmall),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(20)),
                        child: Text('🌸 $flowers   🌳 $trees', style: const TextStyle(fontSize: 20, fontFamily: 'Andika', fontFamilyFallback: emojiFallback)),
                      ),
                    ],
                  ),
                  if (flowers == 0) ...[
                    const SizedBox(height: 40),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.9), borderRadius: BorderRadius.circular(24)),
                      child: Text(l.gardenEmpty, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GardenPainter extends CustomPainter {
  GardenPainter({required this.flowers, required this.trees, this.grow = 1, this.sway = 0.5});
  final int flowers;
  final int trees;
  final double grow;
  final double sway;

  static const petals = [Color(0xFFFF6B4A), Color(0xFFE84393), Color(0xFFFFC93C), Color(0xFF7C4DFF), Color(0xFF3FA9F5), Color(0xFFFF9F1C)];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    // sky
    canvas.drawRect(Offset.zero & size, Paint()
      ..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFBFE6FF), Color(0xFFFFF4E0)])
          .createShader(Offset.zero & size));
    // sun
    final sunC = Offset(w * 0.82, h * 0.16);
    canvas.drawCircle(sunC, 52 + 4 * sway, Paint()..color = HarfColors.sun.withValues(alpha: 0.35));
    canvas.drawCircle(sunC, 40, Paint()..color = HarfColors.sun);
    // clouds
    void cloud(Offset c, double s) {
      final p = Paint()..color = Colors.white.withValues(alpha: 0.9);
      canvas.drawCircle(c, 22 * s, p);
      canvas.drawCircle(c + Offset(24 * s, -10 * s), 28 * s, p);
      canvas.drawCircle(c + Offset(52 * s, 0), 22 * s, p);
    }
    cloud(Offset(w * 0.12 + sway * 12, h * 0.2), 1);
    cloud(Offset(w * 0.45 - sway * 10, h * 0.28), 0.7);
    // hills
    final groundTop = h * 0.5;
    final hill = Path()..moveTo(0, groundTop + 40)..quadraticBezierTo(w * 0.3, groundTop - 30, w * 0.6, groundTop + 20)
      ..quadraticBezierTo(w * 0.85, groundTop + 50, w, groundTop)..lineTo(w, h)..lineTo(0, h)..close();
    canvas.drawPath(hill, Paint()..color = const Color(0xFF8BD39C));
    final front = Path()..moveTo(0, groundTop + 110)..quadraticBezierTo(w * 0.5, groundTop + 60, w, groundTop + 120)
      ..lineTo(w, h)..lineTo(0, h)..close();
    canvas.drawPath(front, Paint()..color = const Color(0xFF5FC27A));

    final rnd = Random(7);
    // trees along the back hill
    for (var i = 0; i < trees; i++) {
      final t = ((grow * 1.4) - i * 0.08).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final x = w * (0.08 + (i * 0.17) % 0.86);
      final y = groundTop + 30 + (i.isEven ? 0 : 14);
      final s = Curves.easeOutBack.transform(t);
      canvas.drawRect(Rect.fromCenter(center: Offset(x, y - 18 * s), width: 12, height: 36 * s), Paint()..color = const Color(0xFF8D6E63));
      canvas.drawCircle(Offset(x, y - 48 * s), 30 * s, Paint()..color = const Color(0xFF2FAE60));
      canvas.drawCircle(Offset(x - 16 * s, y - 36 * s), 20 * s, Paint()..color = const Color(0xFF38C46E));
    }
    // flowers on the front field, row by row
    final shown = min(flowers, 80);
    for (var i = 0; i < shown; i++) {
      final col = i % 8, row = i ~/ 8;
      final x = w * (0.07 + col * 0.123) + rnd.nextDouble() * 14 - 7;
      final y = groundTop + 150 + row * 44 + rnd.nextDouble() * 10;
      if (y > h - 10) break;
      final t = ((grow * 1.6) - i * (0.8 / max(1, shown))).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final s = Curves.elasticOut.transform(t);
      final stemTop = Offset(x + sin(sway * pi + i) * 3, y - 30 * s);
      canvas.drawLine(Offset(x, y), stemTop, Paint()
        ..color = const Color(0xFF2E8B57)
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round);
      final petal = Paint()..color = petals[i % petals.length];
      for (var k = 0; k < 5; k++) {
        final a = k * 2 * pi / 5 + sway * 0.3;
        canvas.drawCircle(stemTop + Offset(cos(a), sin(a)) * 9 * s, 7 * s, petal);
      }
      canvas.drawCircle(stemTop, 6 * s, Paint()..color = HarfColors.sun);
    }
    // butterflies once the garden is busy
    if (flowers >= 6) {
      for (var b = 0; b < min(3, flowers ~/ 6); b++) {
        final c = Offset(w * (0.25 + b * 0.25) + sin(sway * pi * 2 + b) * 20, groundTop + 40 + cos(sway * pi + b) * 16);
        final wing = Paint()..color = petals[(b + 3) % petals.length];
        final flap = 0.6 + 0.4 * sin(sway * pi * 6 + b);
        canvas.drawOval(Rect.fromCenter(center: c + Offset(-7 * flap, 0), width: 14 * flap, height: 18), wing);
        canvas.drawOval(Rect.fromCenter(center: c + Offset(7 * flap, 0), width: 14 * flap, height: 18), wing);
      }
    }
  }

  @override
  bool shouldRepaint(GardenPainter old) => true;
}
