import 'dart:math';

import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// A letter tile with a face: it blinks now and then and wiggles when tapped,
/// so letters feel like little characters (inspired by talking letters in
/// apps children love).
class LetterBuddy extends StatefulWidget {
  const LetterBuddy({
    super.key,
    required this.glyph,
    required this.fontFamily,
    this.color = HarfColors.coral,
    this.size = 96,
    this.onTap,
    this.wiggleKey = 0,
    this.dimmed = false,
    this.highlight = false,
    this.textDirection = TextDirection.ltr,
    this.semanticLabel,
  });

  final String glyph;
  final String fontFamily;
  final Color color;
  final double size;
  final VoidCallback? onTap;

  /// Change to make the buddy wiggle.
  final int wiggleKey;
  final bool dimmed;
  final bool highlight;
  final TextDirection textDirection;
  final String? semanticLabel;

  @override
  State<LetterBuddy> createState() => _LetterBuddyState();
}

class _LetterBuddyState extends State<LetterBuddy> with TickerProviderStateMixin {
  // One slow loop; the eyes close briefly at the end of each loop.
  late final AnimationController _blink = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: 3600 + Random().nextInt(2400)),
  );
  late final AnimationController _wiggle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 600),
  );

  @override
  void initState() {
    super.initState();
    _blink.value = Random().nextDouble();
    _blink.repeat();
  }

  double get _closed {
    final v = _blink.value;
    return v < 0.95 ? 0 : sin((v - 0.95) / 0.05 * pi);
  }

  @override
  void didUpdateWidget(LetterBuddy old) {
    super.didUpdateWidget(old);
    if (old.wiggleKey != widget.wiggleKey) _wiggle.forward(from: 0);
  }

  @override
  void dispose() {
    _blink.dispose();
    _wiggle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.size;
    final tile = AnimatedBuilder(
      animation: Listenable.merge([_blink, _wiggle]),
      builder: (context, _) {
        final w = _wiggle.value;
        final angle = sin(w * pi * 5) * 0.18 * (1 - w);
        final squash = 1 + sin(w * pi * 2) * 0.08 * (1 - w);
        return Transform.rotate(
          angle: angle,
          child: Transform.scale(
            scaleX: squash,
            scaleY: 2 - squash,
            child: AnimatedOpacity(
              opacity: widget.dimmed ? 0.35 : 1,
              duration: const Duration(milliseconds: 200),
              child: Container(
                width: s,
                height: s * 1.1,
                decoration: BoxDecoration(
                  color: widget.color,
                  borderRadius: BorderRadius.circular(s * 0.28),
                  border: widget.highlight ? Border.all(color: HarfColors.sun, width: 5) : null,
                  boxShadow: [
                    BoxShadow(color: widget.color.withValues(alpha: 0.45), blurRadius: 0, offset: Offset(0, s * 0.06)),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned(top: s * 0.1, left: s * 0.24, child: _eye(s, _closed)),
                    Positioned(top: s * 0.1, right: s * 0.24, child: _eye(s, _closed)),
                    Positioned.fill(
                      top: s * 0.3,
                      bottom: s * 0.08,
                      left: s * 0.08,
                      right: s * 0.08,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          widget.glyph,
                          textDirection: widget.textDirection,
                          style: contentStyle(
                            widget.fontFamily,
                            s * 0.5,
                            color: Colors.white,
                            weight: FontWeight.w700,
                          ).copyWith(height: widget.fontFamily == 'NotoNastaliqUrdu' ? 1.5 : 1.1),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    return Semantics(
      label: widget.semanticLabel ?? widget.glyph,
      button: widget.onTap != null,
      child: GestureDetector(
        onTap: widget.onTap == null
            ? null
            : () {
                _wiggle.forward(from: 0);
                widget.onTap!();
              },
        child: tile,
      ),
    );
  }

  Widget _eye(double s, double blink) {
    final d = s * 0.15;
    return Container(
      width: d,
      height: d * (1 - blink * 0.85),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(d)),
      alignment: Alignment.center,
      child: blink > 0.6
          ? null
          : Container(
              width: d * 0.5,
              height: d * 0.5 * (1 - blink),
              decoration: const BoxDecoration(color: HarfColors.ink, shape: BoxShape.circle),
            ),
    );
  }
}
