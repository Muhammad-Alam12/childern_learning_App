import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_service.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../widgets/critters/critter.dart';
import '../../widgets/harf_logo.dart';

/// Picks up from the native splash (same cream colour and logo) with a short
/// playful animation, then goes to onboarding or the home map.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key, this.autoAdvance = true});
  final bool autoAdvance;

  static const duration = Duration(milliseconds: 1900);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: SplashScreen.duration);
  bool _chimed = false;

  @override
  void initState() {
    super.initState();
    _c.forward().whenComplete(() {
      if (!mounted || !widget.autoAdvance) return;
      final s = ref.read(appProvider);
      context.go(s.settings.onboardingDone && s.children.isNotEmpty ? '/home' : '/onboarding');
    });
    _c.addListener(() {
      if (!_chimed && _c.value > 0.34) {
        _chimed = true;
        ref.read(audioProvider).sfx(Sfx.sticker);
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: HarfColors.cream,
      body: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          final textT = Curves.easeOut.transform(((t - 0.55) / 0.35).clamp(0.0, 1.0));
          final foxT = Curves.easeOutBack.transform(((t - 0.4) / 0.4).clamp(0.0, 1.0));
          return Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _FloatingLettersPainter(t))),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        HarfLogo(size: 176, progress: (t / 0.8).clamp(0.0, 1.0)),
                        PositionedDirectional(
                          bottom: -18,
                          end: -70,
                          child: Opacity(
                            opacity: foxT.clamp(0.0, 1.0),
                            child: Transform.translate(
                              offset: Offset(0, 30 * (1 - foxT)),
                              child: const Critter(kind: CritterKind.fox, pose: CritterPose.happy, size: 96),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                    Opacity(
                      opacity: textT,
                      child: Transform.translate(
                        offset: Offset(0, 16 * (1 - textT)),
                        child: Column(
                          children: [
                            Text(
                              l.appTitle,
                              style: Theme.of(
                                context,
                              ).textTheme.displaySmall?.copyWith(color: HarfColors.coralDark, fontSize: 48),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l.tagline,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: HarfColors.inkSoft),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Soft letter bubbles drifting up behind the logo (English, Urdu, Arabic).
class _FloatingLettersPainter extends CustomPainter {
  _FloatingLettersPainter(this.t);
  final double t;

  static const _letters = [
    ('a', 0.14, 0.18, HarfColors.skyLight, 'Andika'),
    ('ب', 0.84, 0.14, HarfColors.mint, 'NotoNaskhArabic'),
    ('پ', 0.1, 0.72, HarfColors.lilac, 'NotoNaskhArabic'),
    ('s', 0.88, 0.76, HarfColors.peach, 'Andika'),
    ('ح', 0.22, 0.88, HarfColors.butter, 'NotoNaskhArabic'),
    ('m', 0.8, 0.88, HarfColors.rose, 'Andika'),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < _letters.length; i++) {
      final (g, x, y, bg, font) = _letters[i];
      final appear = Curves.easeOutBack.transform(((t - i * 0.06) / 0.4).clamp(0.0, 1.0));
      if (appear <= 0) continue;
      final c = Offset(size.width * x, size.height * y - 18 * t);
      canvas.drawCircle(c, 30 * appear, Paint()..color = bg);
      final tp = TextPainter(
        text: TextSpan(
          text: g,
          style: TextStyle(fontFamily: font, fontSize: 28 * appear, color: HarfColors.inkSoft, height: 1.1),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(_FloatingLettersPainter old) => old.t != t;
}
