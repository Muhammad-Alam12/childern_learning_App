import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/audio/audio_service.dart';
import '../../core/feedback.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../widgets/bouncy.dart';
import '../../widgets/common.dart';
import '../../widgets/critters/critter.dart';
import '../explore/explore_kit.dart';

/// Every sticker earned, with empty spots for the ones still to come.
class StickerBookScreen extends ConsumerWidget {
  const StickerBookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final child = ref.watch(appProvider).activeChild;
    final owned = <String>{
      if (child != null)
        for (final p in child.progress.values) ...p.stickers,
      if (child != null) ...child.bonusStickers,
    };
    final t = Theme.of(context).textTheme;
    return Scaffold(
      backgroundColor: HarfColors.lilac,
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _PagePainter())),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
                  child: Row(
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
                        child: Text(
                          l.stickerBook,
                          style: t.headlineSmall,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Critter(kind: CritterKind.cat, pose: CritterPose.happy, size: 68),
                    ],
                  ),
                ),
                Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: HarfShadows.card,
                  ),
                  child: Text(l.stickersCount(owned.length), style: t.titleMedium),
                ),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 4,
                    padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 14,
                    children: [
                      for (var i = 0; i < stickerSet.length; i++)
                        _StickerSpot(emoji: stickerSet[i], owned: owned.contains(stickerSet[i]), index: i),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Dotted paper for the sticker book.
class _PagePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.45);
    for (var y = 10.0; y < size.height; y += 26) {
      for (var x = (y ~/ 26).isEven ? 10.0 : 23.0; x < size.width; x += 26) {
        canvas.drawCircle(Offset(x, y), 2.2, p);
      }
    }
  }

  @override
  bool shouldRepaint(_PagePainter old) => false;
}

class _StickerSpot extends ConsumerStatefulWidget {
  const _StickerSpot({required this.emoji, required this.owned, required this.index});
  final String emoji;
  final bool owned;
  final int index;

  @override
  ConsumerState<_StickerSpot> createState() => _StickerSpotState();
}

class _StickerSpotState extends ConsumerState<_StickerSpot> {
  int _wiggle = 0;

  @override
  Widget build(BuildContext context) {
    final spot = Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: widget.owned ? Colors.white : Colors.white.withValues(alpha: 0.5),
        shape: BoxShape.circle,
        border: Border.all(color: widget.owned ? HarfColors.sun : Colors.white, width: widget.owned ? 4 : 2.5),
        boxShadow: widget.owned ? HarfShadows.lip(HarfColors.sunDeep, 4) : null,
      ),
      child: widget.owned
          ? Pic(widget.emoji, size: 36)
          : const Icon(Icons.star_outline_rounded, size: 28, color: Color(0xFFB7A9E6)),
    );
    if (!widget.owned) {
      return Shake(
        trigger: _wiggle,
        child: Bouncy(
          key: ValueKey('sticker-locked-${widget.index}'),
          sound: false,
          onTap: () {
            Fx.tap(ref);
            setState(() => _wiggle++);
            final s = ExploreKit(ref).s;
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text(s.stickerLockedHint, style: const TextStyle(fontSize: 18)),
                  duration: const Duration(seconds: 2),
                ),
              );
          },
          child: spot,
        ),
      );
    }
    return Shake(
      trigger: _wiggle,
      child: Bouncy(
        sound: false,
        onTap: () {
          Fx.play(ref, Sfx.sticker);
          setState(() => _wiggle++);
        },
        child: PopIn(
          delay: Duration(milliseconds: 30 * widget.index),
          child: spot,
        ),
      ),
    );
  }
}
