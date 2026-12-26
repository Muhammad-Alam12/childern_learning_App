import 'package:flutter/material.dart';

import '../content/art_ids.dart';
import '../core/theme/app_theme.dart';
import 'art/art_pictures.dart';
import 'bouncy.dart';
import 'ui/chunky.dart';

enum AnswerState { idle, correct, wrong }

/// A big tappable answer card (picture, word or letter inside): a chunky white
/// tile that presses down; green and springy when right, soft and faded when not.
class AnswerCard extends StatelessWidget {
  const AnswerCard({
    super.key,
    required this.child,
    required this.onTap,
    this.state = AnswerState.idle,
    this.shake = 0,
    this.width = 140,
    this.height = 140,
    this.semanticLabel,
  });
  final Widget child;
  final VoidCallback? onTap;
  final AnswerState state;
  final int shake;
  final double width;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final (bg, lip, border) = switch (state) {
      AnswerState.correct => (const Color(0xFFE6F8EC), HarfColors.leaf, HarfColors.leaf),
      AnswerState.wrong => (const Color(0xFFF4F1EC), HarfColors.locked, HarfColors.locked),
      AnswerState.idle => (Colors.white, HarfColors.line, HarfColors.line),
    };
    return Shake(
      trigger: shake,
      child: AnimatedScale(
        scale: state == AnswerState.correct ? 1.06 : 1,
        duration: HarfMotion.of(context, const Duration(milliseconds: 300)),
        curve: Curves.elasticOut,
        child: AnimatedOpacity(
          opacity: state == AnswerState.wrong ? 0.5 : 1,
          duration: HarfMotion.of(context, const Duration(milliseconds: 250)),
          child: Chunky(
            onTap: onTap,
            sound: false,
            semanticLabel: semanticLabel,
            color: bg,
            lipColor: lip,
            border: BorderSide(color: border, width: 3),
            radius: 30,
            depth: 7,
            width: width,
            height: height,
            child: child,
          ),
        ),
      ),
    );
  }
}

/// A picture, sized: an emoji, or one of Harf's own drawings (`art:<id>`).
class Pic extends StatelessWidget {
  const Pic(this.emoji, {super.key, this.size = 72});
  final String emoji;
  final double size;
  @override
  Widget build(BuildContext context) {
    final art = artIdOf(emoji);
    if (art != null) return ArtPicture(art, size: size);
    return Text(
      emoji,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
      style: emojiStyle.copyWith(fontSize: size),
    );
  }
}

/// A big speaker button that pulses gently to invite a tap.
class SpeakerButton extends StatefulWidget {
  const SpeakerButton({super.key, required this.onTap, this.size = 88, required this.label});
  final VoidCallback onTap;
  final double size;
  final String label;

  @override
  State<SpeakerButton> createState() => _SpeakerButtonState();
}

class _SpeakerButtonState extends State<SpeakerButton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = HarfMotion.reduced(context);
    if (reduced && _c.isAnimating) _c.stop();
    if (!reduced && !_c.isAnimating) _c.repeat(reverse: true);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final v = Curves.easeInOut.transform(_c.value);
        return Stack(
          alignment: Alignment.center,
          children: [
            // soft sound rings
            Container(
              width: s * (1.18 + 0.12 * v),
              height: s * (1.18 + 0.12 * v),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: HarfColors.sky.withValues(alpha: 0.14 * (1 - v) + 0.06),
              ),
            ),
            Transform.scale(scale: 1 + 0.04 * v, child: child),
          ],
        );
      },
      child: RoundButton(
        icon: Icons.volume_up_rounded,
        onTap: widget.onTap,
        size: s,
        color: HarfColors.sky,
        iconColor: Colors.white,
        label: widget.label,
      ),
    );
  }
}

/// Arrow that points forward; Material mirrors it automatically in RTL.
const forwardIcon = Icons.arrow_forward_rounded;
