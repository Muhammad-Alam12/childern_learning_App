import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/feedback.dart';
import '../../core/theme/app_theme.dart';
import 'phool.dart';

/// The pressable surface every child control is built on: a face sitting on a
/// darker "lip". Pressing pushes the face down into the lip (pressed depth),
/// plays the tap sound and a light haptic. Disabled controls flatten and fade.
class Chunky extends ConsumerStatefulWidget {
  const Chunky({
    super.key,
    required this.child,
    required this.onTap,
    this.color = Colors.white,
    this.lipColor,
    this.shape,
    this.radius = HarfRadii.button,
    this.depth = 6,
    this.width,
    this.height,
    this.padding,
    this.border,
    this.semanticLabel,
    this.sound = true,
    this.alignment = Alignment.center,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color color;
  final Color? lipColor;

  /// Circle or rounded rectangle (default, with [radius]).
  final ShapeBorder? shape;
  final double radius;
  final double depth;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final BorderSide? border;
  final String? semanticLabel;
  final bool sound;
  final AlignmentGeometry alignment;

  @override
  ConsumerState<Chunky> createState() => _ChunkyState();
}

class _ChunkyState extends ConsumerState<Chunky> {
  bool _down = false;

  void _set(bool v) {
    if (_down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    final lip = widget.lipColor ?? HarfColors.deep(widget.color);
    final pressed = _down && enabled;
    final depth = enabled ? widget.depth : widget.depth * 0.4;
    final offset = pressed ? depth * 0.75 : 0.0;
    final circle = widget.shape is CircleBorder;
    final side = widget.border ?? BorderSide.none;
    final decoration = BoxDecoration(
      color: widget.color,
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: circle ? null : BorderRadius.circular(widget.radius),
      border: side == BorderSide.none ? null : Border.fromBorderSide(side),
      boxShadow: HarfShadows.lip(lip, depth - offset),
    );
    final face = AnimatedContainer(
      duration: HarfMotion.of(context, const Duration(milliseconds: 90)),
      curve: HarfMotion.press,
      width: widget.width,
      height: widget.height,
      constraints: const BoxConstraints(minWidth: kChildTapTarget, minHeight: kChildTapTarget),
      transform: Matrix4.translationValues(0, offset, 0),
      decoration: decoration,
      // A painted pinstripe inside coloured faces (the "phool patti" look).
      child: CustomPaint(
        foregroundPainter: widget.color.computeLuminance() < 0.6
            ? PinstripePainter(radius: widget.radius, circle: circle, inset: circle ? 4 : 5)
            : null,
        child: Padding(
          padding: widget.padding ?? EdgeInsets.zero,
          // Size to the content (at least the tap target) unless a size is given.
          child: Align(
            alignment: widget.alignment,
            widthFactor: widget.width == null ? 1 : null,
            heightFactor: widget.height == null ? 1 : null,
            child: widget.child,
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel,
      excludeSemantics: widget.semanticLabel != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapCancel: enabled ? () => _set(false) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTap: enabled
            ? () {
                if (widget.sound) Fx.tap(ref);
                widget.onTap!();
              }
            : null,
        child: Padding(
          padding: EdgeInsets.only(bottom: widget.depth),
          child: AnimatedOpacity(opacity: enabled ? 1 : 0.5, duration: HarfMotion.fast, child: face),
        ),
      ),
    );
  }
}
