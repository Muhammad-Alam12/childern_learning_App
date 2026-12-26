import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'bouncy.dart';

enum AnswerState { idle, correct, wrong }

/// A big tappable answer card (picture, word or letter inside).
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
    final border = switch (state) {
      AnswerState.correct => HarfColors.leaf,
      AnswerState.wrong => HarfColors.locked,
      AnswerState.idle => Colors.transparent,
    };
    return Shake(
      trigger: shake,
      child: Bouncy(
        onTap: onTap,
        sound: false,
        semanticLabel: semanticLabel,
        child: AnimatedScale(
          scale: state == AnswerState.correct ? 1.08 : 1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.elasticOut,
          child: AnimatedOpacity(
            opacity: state == AnswerState.wrong ? 0.45 : 1,
            duration: const Duration(milliseconds: 250),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: width,
              height: height,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: state == AnswerState.correct ? const Color(0xFFE9F9EE) : Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: border, width: 5),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 0, offset: const Offset(0, 6))],
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// An emoji picture, sized.
class Pic extends StatelessWidget {
  const Pic(this.emoji, {super.key, this.size = 72});
  final String emoji;
  final double size;
  @override
  Widget build(BuildContext context) => Text(
    emoji,
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
    style: emojiStyle.copyWith(fontSize: size),
  );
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
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, child) => Transform.scale(scale: 1 + 0.06 * Curves.easeInOut.transform(_c.value), child: child),
    child: RoundButton(
      icon: Icons.volume_up_rounded,
      onTap: widget.onTap,
      size: widget.size,
      color: HarfColors.sky,
      iconColor: Colors.white,
      label: widget.label,
    ),
  );
}

/// Arrow that points forward; Material mirrors it automatically in RTL.
const forwardIcon = Icons.arrow_forward_rounded;
