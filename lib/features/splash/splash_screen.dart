import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_service.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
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
      body: Center(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            final textT = Curves.easeOut.transform(((t - 0.55) / 0.35).clamp(0.0, 1.0));
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                HarfLogo(size: 180, progress: (t / 0.8).clamp(0.0, 1.0)),
                const SizedBox(height: 24),
                Opacity(
                  opacity: textT,
                  child: Transform.translate(
                    offset: Offset(0, 16 * (1 - textT)),
                    child: Column(
                      children: [
                        Text(l.appTitle, style: Theme.of(context).textTheme.displaySmall?.copyWith(color: HarfColors.coralDark)),
                        const SizedBox(height: 4),
                        Text(l.tagline, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: HarfColors.inkSoft)),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
