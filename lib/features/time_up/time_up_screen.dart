import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart';
import '../../core/audio/audio_service.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../widgets/bouncy.dart';
import '../../widgets/critters/critter.dart';
import '../parent/parent_gate_dialog.dart';

/// Calm end of the day's time: no countdown, no guilt, just a friendly nudge
/// outside. Only a grown-up can add more time.
class TimeUpScreen extends ConsumerStatefulWidget {
  const TimeUpScreen({super.key});

  @override
  ConsumerState<TimeUpScreen> createState() => _TimeUpScreenState();
}

class _TimeUpScreenState extends ConsumerState<TimeUpScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(vsync: this, duration: const Duration(seconds: 4));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (HarfMotion.reduced(context)) {
      _float.stop();
    } else if (!_float.isAnimating) {
      _float.repeat(reverse: true);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      final ui = effectiveUiLocale(ref.read(appProvider).settings.uiLocale);
      ref
          .read(audioProvider)
          .say(
            Utterance(
              lang: ui,
              locale: ttsLocaleForUi(ui),
              text: '${l.timeUpTitle} ${l.timeUpBody}',
              clipId: 'ui-time-up',
            ),
          );
    });
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  Future<void> _grownUp() async {
    if (!await showParentGate(context) || !mounted) return;
    final l = AppLocalizations.of(context);
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.more_time_rounded),
              title: Text(l.extraTime),
              onTap: () => Navigator.pop(ctx, 'more'),
            ),
            ListTile(
              leading: const Icon(Icons.settings_rounded),
              title: Text(l.parentTitle),
              onTap: () => Navigator.pop(ctx, 'parent'),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (choice == 'more') {
      ref.read(appProvider.notifier).grantBonusMinutes(10);
      context.go('/home');
    } else if (choice == 'parent') {
      context.push('/parent');
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: const Color(0xFFE3F4FF),
      body: SafeArea(
        child: Stack(
          children: [
            PositionedDirectional(
              top: 12,
              end: 12,
              child: RoundButton(
                icon: Icons.lock_rounded,
                onTap: _grownUp,
                size: 56,
                label: l.forGrownUps,
                iconColor: HarfColors.inkSoft,
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedBuilder(
                      animation: _float,
                      builder: (_, child) => Transform.translate(offset: Offset(0, -8 * _float.value), child: child),
                      child: const Icon(
                        Icons.wb_sunny_rounded,
                        size: 84,
                        color: HarfColors.sun,
                        shadows: [Shadow(color: HarfColors.sunDeep, offset: Offset(0, 3))],
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Critter(kind: CritterKind.turtle, pose: CritterPose.happy, size: 100),
                        Critter(kind: CritterKind.fox, pose: CritterPose.idle, size: 112),
                        Critter(kind: CritterKind.cat, pose: CritterPose.happy, size: 96),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text(l.timeUpTitle, style: t.headlineMedium, textAlign: TextAlign.center),
                    const SizedBox(height: 10),
                    Text(
                      l.timeUpBody,
                      style: t.titleMedium?.copyWith(color: HarfColors.inkSoft),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
