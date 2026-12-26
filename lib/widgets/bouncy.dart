import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/feedback.dart';
import '../core/theme/app_theme.dart';
import 'ui/chunky.dart';

/// Squishes on press, springs back, clicks and buzzes softly.
class Bouncy extends ConsumerStatefulWidget {
  const Bouncy({super.key, required this.child, this.onTap, this.semanticLabel, this.sound = true});
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final bool sound;

  @override
  ConsumerState<Bouncy> createState() => _BouncyState();
}

class _BouncyState extends ConsumerState<Bouncy> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _down = true) : null,
        onTapCancel: enabled ? () => setState(() => _down = false) : null,
        onTapUp: enabled ? (_) => setState(() => _down = false) : null,
        onTap: enabled
            ? () {
                if (widget.sound) Fx.tap(ref);
                widget.onTap!();
              }
            : null,
        child: AnimatedScale(
          scale: _down && !HarfMotion.reduced(context) ? 0.92 : 1,
          duration: HarfMotion.fast,
          curve: _down ? Curves.easeOut : Curves.elasticOut,
          child: widget.child,
        ),
      ),
    );
  }
}

/// A big round icon button for children: no reading needed. Chunky, with a
/// darker lip that it presses into. Never smaller than [kChildTapTarget].
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.color = Colors.white,
    this.iconColor,
    this.size = 64,
    required this.label,
  });
  final IconData icon;
  final VoidCallback? onTap;
  final Color color;
  final Color? iconColor;
  final double size;
  final String label;

  @override
  Widget build(BuildContext context) {
    final s = size < kChildTapTarget ? kChildTapTarget : size;
    final lip = color == Colors.white ? HarfColors.line : HarfColors.deep(color, 0.14);
    return Chunky(
      onTap: onTap,
      semanticLabel: label,
      color: color,
      lipColor: lip,
      shape: const CircleBorder(),
      depth: s * 0.07,
      width: s,
      height: s,
      child: Icon(icon, size: s * 0.5, color: iconColor ?? Theme.of(context).colorScheme.primary),
    );
  }
}

/// Shakes its child sideways when [trigger] changes. Used for gentle "not that one".
class Shake extends StatefulWidget {
  const Shake({super.key, required this.trigger, required this.child});
  final int trigger;
  final Widget child;

  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));

  @override
  void didUpdateWidget(Shake old) {
    super.didUpdateWidget(old);
    if (old.trigger != widget.trigger) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, child) => HarfMotion.reduced(context)
        ? child!
        : Transform.translate(offset: Offset(sin(_c.value * pi * 6) * 10 * (1 - _c.value), 0), child: child),
    child: widget.child,
  );
}

/// Pops in with a springy scale when first shown.
class PopIn extends StatelessWidget {
  const PopIn({super.key, required this.child, this.delay = Duration.zero});
  final Widget child;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    if (HarfMotion.reduced(context)) return child;
    final total = const Duration(milliseconds: 520) + delay;
    final start = delay.inMilliseconds / total.inMilliseconds;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: total,
      builder: (_, t, child) {
        final local = t <= start ? 0.0 : (t - start) / (1 - start);
        return Transform.scale(scale: Curves.elasticOut.transform(local).clamp(0.0, 1.3), child: child);
      },
      child: child,
    );
  }
}
