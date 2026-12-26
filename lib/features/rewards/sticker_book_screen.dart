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

/// Every sticker earned, with empty spots for the ones still to come.
class StickerBookScreen extends ConsumerWidget {
  const StickerBookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final child = ref.watch(appProvider).activeChild;
    final owned = <String>{if (child != null) for (final p in child.progress.values) ...p.stickers};
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  RoundButton(icon: Icons.close_rounded, onTap: () => context.pop(), size: 52, label: l.home),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l.stickerBook, style: Theme.of(context).textTheme.headlineSmall)),
                  Text(l.stickersCount(owned.length), style: Theme.of(context).textTheme.titleMedium),
                ],
              ),
            ),
            Expanded(
              child: GridView.count(
                crossAxisCount: 4,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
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
    );
  }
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
        color: widget.owned ? Colors.white : Colors.white.withValues(alpha: 0.45),
        shape: BoxShape.circle,
        border: Border.all(color: widget.owned ? HarfColors.sun : HarfColors.locked, width: 3),
      ),
      child: widget.owned ? Pic(widget.emoji, size: 38) : const Text('?', style: TextStyle(fontSize: 26, color: HarfColors.locked, fontFamily: 'Andika')),
    );
    if (!widget.owned) return spot;
    return Shake(
      trigger: _wiggle,
      child: Bouncy(
        sound: false,
        onTap: () {
          Fx.play(ref, Sfx.sticker);
          setState(() => _wiggle++);
        },
        child: PopIn(delay: Duration(milliseconds: 30 * widget.index), child: spot),
      ),
    );
  }
}
