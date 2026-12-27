import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_service.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../widgets/bouncy.dart';
import '../../widgets/critters/critter.dart';
import '../../widgets/ui/components.dart';
import '../explore/explore_kit.dart';

/// Flowers each child has already seen grow, so only new ones sprout.
final Map<String, int> _seenFlowers = {};

@visibleForTesting
void resetGardenMemory() => _seenFlowers.clear();

/// A garden that grows with progress: a flower for every lesson passed and a
/// tree for every unit finished, in every language the child learns.
class GardenScreen extends ConsumerStatefulWidget {
  const GardenScreen({super.key});

  @override
  ConsumerState<GardenScreen> createState() => _GardenScreenState();
}

class _GardenScreenState extends ConsumerState<GardenScreen> with TickerProviderStateMixin {
  late final AnimationController _grow = AnimationController(vsync: this, duration: const Duration(milliseconds: 2400));
  late final AnimationController _sway = AnimationController(vsync: this, duration: const Duration(seconds: 3));
  int? _fresh;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (HarfMotion.reduced(context)) {
      _grow.value = 1;
      _sway.stop();
    } else {
      if (_grow.value == 0) _grow.forward();
      if (!_sway.isAnimating) _sway.repeat(reverse: true);
    }
  }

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
      flowers += child.exploreWins;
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
    // The first time this screen opens after new lessons, only the new flowers sprout.
    final key = child?.id ?? '';
    _fresh ??= (_seenFlowers[key] ?? 0).clamp(0, flowers);
    _seenFlowers[key] = flowers;
    final fresh = _fresh!;
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedBuilder(
              animation: Listenable.merge([_grow, _sway]),
              builder: (_, _) => CustomPaint(
                painter: GardenPainter(
                  flowers: flowers,
                  trees: trees,
                  grow: _grow.value,
                  sway: _sway.value,
                  freshFrom: fresh,
                ),
              ),
            ),
          ),
          PositionedDirectional(
            bottom: 18,
            end: 12,
            child: Bouncy(
              key: const ValueKey('garden-turtle'),
              sound: false,
              onTap: () {
                ref.read(audioProvider).sfx(Sfx.grow);
                setState(() {
                  _fresh = 0;
                  _grow.forward(from: 0);
                });
              },
              child: Critter(
                kind: CritterKind.turtle,
                pose: flowers > fresh ? CritterPose.cheer : CritterPose.happy,
                size: 110,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      RoundButton(
                        icon: Icons.close_rounded,
                        onTap: () => context.pop(),
                        size: 56,
                        label: l.home,
                        iconColor: HarfColors.inkSoft,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(l.garden, style: t.headlineSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: HarfShadows.card,
                        ),
                        child: Text(
                          '🌸 $flowers   🌳 $trees',
                          style: const TextStyle(
                            fontSize: 20,
                            fontFamily: 'Fredoka',
                            fontWeight: FontWeight.w600,
                            color: HarfColors.ink,
                            fontFamilyFallback: emojiFallback,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (flowers == 0) ...[
                    const SizedBox(height: 40),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.94),
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: HarfShadows.card,
                      ),
                      child: Text(
                        '${l.gardenEmpty}\n${ExploreKit(ref).s.gardenHint}',
                        style: t.titleMedium,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 16),
                    HarfButton(
                      key: const ValueKey('garden-play'),
                      label: ExploreKit(ref).s.gardenPlay,
                      kind: HarfButtonKind.go,
                      onTap: () => context.canPop() ? context.pop() : context.go('/home'),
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
  GardenPainter({required this.flowers, required this.trees, this.grow = 1, this.sway = 0.5, this.freshFrom = 0});
  final int flowers;

  /// Flowers from this index on are new and sprout; older ones are grown.
  final int freshFrom;
  final int trees;
  final double grow;
  final double sway;

  static const petals = [
    Color(0xFFFF6B4A),
    Color(0xFFE84393),
    Color(0xFFFFC93C),
    Color(0xFF7C4DFF),
    Color(0xFF3FA9F5),
    Color(0xFFFF9F1C),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    // sky
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFBFE6FF), Color(0xFFFFF4E0)],
        ).createShader(Offset.zero & size),
    );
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
    final hill = Path()
      ..moveTo(0, groundTop + 40)
      ..quadraticBezierTo(w * 0.3, groundTop - 30, w * 0.6, groundTop + 20)
      ..quadraticBezierTo(w * 0.85, groundTop + 50, w, groundTop)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hill, Paint()..color = const Color(0xFF8BD39C));
    final front = Path()
      ..moveTo(0, groundTop + 110)
      ..quadraticBezierTo(w * 0.5, groundTop + 60, w, groundTop + 120)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(front, Paint()..color = const Color(0xFF5FC27A));

    // little picket fence on the back hill
    final fence = Paint()..color = Colors.white.withValues(alpha: 0.9);
    for (var x = 8.0; x < w; x += 22) {
      final fy = groundTop + 64 + sin(x / w * pi) * -18;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, fy, 9, 30), const Radius.circular(4)), fence);
    }
    for (final dy in [8.0, 20.0]) {
      final path = Path()..moveTo(0, groundTop + 64 + dy);
      for (var x = 0.0; x <= w; x += 10) {
        path.lineTo(x, groundTop + 64 + dy + sin(x / w * pi) * -18);
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    }
    final rnd = Random(7);
    // trees along the back hill
    for (var i = 0; i < trees; i++) {
      final t = ((grow * 1.4) - i * 0.08).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final x = w * (0.08 + (i * 0.17) % 0.86);
      final y = groundTop + 30 + (i.isEven ? 0 : 14);
      final s = Curves.easeOutBack.transform(t);
      canvas.drawRect(
        Rect.fromCenter(center: Offset(x, y - 18 * s), width: 12, height: 36 * s),
        Paint()..color = const Color(0xFF8D6E63),
      );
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
      final newCount = max(1, shown - freshFrom);
      final t = i < freshFrom ? 1.0 : ((grow * 1.6) - (i - freshFrom) * (0.8 / newCount)).clamp(0.0, 1.0);
      if (t <= 0) continue;
      final s = Curves.elasticOut.transform(t);
      if (i >= freshFrom && t > 0.2 && t < 1) {
        // a little sparkle burst as a new flower opens
        final sp = Paint()..color = HarfColors.sun.withValues(alpha: 1 - t);
        for (var k = 0; k < 6; k++) {
          final a = k * pi / 3;
          canvas.drawCircle(Offset(x, y - 30) + Offset(cos(a), sin(a)) * (10 + 22 * t), 3, sp);
        }
      }
      final stemTop = Offset(x + sin(sway * pi + i) * 3, y - 30 * s);
      canvas.drawLine(
        Offset(x, y),
        stemTop,
        Paint()
          ..color = const Color(0xFF2E8B57)
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round,
      );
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
