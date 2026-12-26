import 'dart:math';

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'chunky.dart';
import 'phool.dart';

export 'chunky.dart';
export 'phool.dart';

enum HarfButtonKind { primary, go, listen, secondary }

/// A pill button with a label (and optional icon), pressed depth included.
class HarfButton extends StatelessWidget {
  const HarfButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.kind = HarfButtonKind.primary,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final HarfButtonKind kind;
  final bool expand;

  (Color, Color, Color) get _colors => switch (kind) {
    HarfButtonKind.primary => (HarfColors.coral, HarfColors.coralDark, Colors.white),
    HarfButtonKind.go => (HarfColors.leaf, HarfColors.leafDeep, Colors.white),
    HarfButtonKind.listen => (HarfColors.sky, HarfColors.skyDeep, Colors.white),
    HarfButtonKind.secondary => (Colors.white, HarfColors.line, HarfColors.ink),
  };

  @override
  Widget build(BuildContext context) {
    final (bg, lip, fg) = _colors;
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: displayStyle(context, 20, color: fg),
    );
    return Chunky(
      onTap: onTap,
      color: bg,
      lipColor: lip,
      semanticLabel: label,
      height: kChildTapTarget + 4,
      padding: const EdgeInsets.symmetric(horizontal: 26),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (icon != null) ...[Icon(icon, color: fg, size: 26), const SizedBox(width: 10)],
          Flexible(child: text),
        ],
      ),
    );
  }
}

/// A soft rounded card on a pastel ground.
class HarfCard extends StatelessWidget {
  const HarfCard({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.padding = const EdgeInsets.all(18),
    this.radius = HarfRadii.card,
  });
  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final double radius;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(radius), boxShadow: HarfShadows.card),
    child: CustomPaint(
      foregroundPainter: PhoolCornersPainter(radius: radius),
      child: Padding(padding: padding, child: child),
    ),
  );
}

/// A selectable chunky chip (language, age, avatar choices).
class HarfChip extends StatelessWidget {
  const HarfChip({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.semanticLabel,
    this.accent = HarfColors.coral,
  });
  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final String? semanticLabel;
  final Color accent;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: Chunky(
      onTap: onTap,
      semanticLabel: semanticLabel,
      color: selected ? Color.alphaBlend(accent.withValues(alpha: 0.14), Colors.white) : Colors.white,
      lipColor: selected ? accent : HarfColors.line,
      border: BorderSide(color: selected ? accent : HarfColors.line, width: 2.5),
      radius: HarfRadii.chip,
      depth: 4,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: child,
    ),
  );
}

/// Chunky lesson progress: a rounded track with a striped fill and a shine.
class HarfProgressBar extends StatelessWidget {
  const HarfProgressBar({super.key, required this.value, this.color = HarfColors.leaf, this.height = 20});
  final double value;
  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    value: '${(value * 100).round()}%',
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: value.clamp(0.0, 1.0)),
      duration: HarfMotion.of(context, const Duration(milliseconds: 500)),
      curve: HarfMotion.enter,
      builder: (_, v, _) => CustomPaint(size: Size(double.infinity, height), painter: _BarPainter(v, color)),
    ),
  );
}

class _BarPainter extends CustomPainter {
  _BarPainter(this.v, this.color);
  final double v;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(size.height / 2);
    final track = RRect.fromRectAndRadius(Offset.zero & size, r);
    canvas.drawRRect(track, Paint()..color = Colors.white);
    canvas.drawRRect(
      track.deflate(1),
      Paint()
        ..color = HarfColors.line
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    if (v <= 0) return;
    final w = max(size.height, size.width * v);
    final fill = RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, w, size.height), r);
    canvas.save();
    canvas.clipRRect(fill);
    canvas.drawRect(Offset.zero & size, Paint()..color = color);
    final stripe = Paint()..color = Colors.white.withValues(alpha: 0.16);
    for (var x = -size.height; x < w; x += size.height * 1.2) {
      canvas.drawPath(
        Path()
          ..moveTo(x, size.height)
          ..lineTo(x + size.height * 0.5, size.height)
          ..lineTo(x + size.height, 0)
          ..lineTo(x + size.height * 0.5, 0)
          ..close(),
        stripe,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.height * 0.35, size.height * 0.2, max(0, w - size.height * 0.7), size.height * 0.22),
        r,
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.35),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BarPainter old) => old.v != v || old.color != color;
}

/// A speech bubble whose tail points at the speaker on the start side.
class SpeechBubble extends StatelessWidget {
  const SpeechBubble({super.key, required this.text, this.maxLines = 3, this.style});
  final String text;
  final int maxLines;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return CustomPaint(
      painter: _BubblePainter(rtl: rtl),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 10, 16, 12),
        child: Text(
          text,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: style ?? Theme.of(context).textTheme.titleMedium?.copyWith(height: null),
        ),
      ),
    );
  }
}

class _BubblePainter extends CustomPainter {
  _BubblePainter({required this.rtl});
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    const tail = 10.0;
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(tail, 0, size.width - tail, size.height),
      const Radius.circular(22),
    );
    final p = Path()..addRRect(body);
    final ty = min(size.height - 14, 30.0);
    p.moveTo(tail + 2, ty - 9);
    p.lineTo(0, ty + 4);
    p.lineTo(tail + 6, ty + 6);
    p.close();
    canvas.save();
    if (rtl) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }
    canvas.drawPath(p.shift(const Offset(0, 4)), Paint()..color = HarfColors.line);
    canvas.drawPath(p, Paint()..color = Colors.white);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BubblePainter old) => old.rtl != rtl;
}

/// A friendly dialog: rounded, pastel, with a big title and chunky actions.
class HarfDialog extends StatelessWidget {
  const HarfDialog({super.key, this.icon, required this.title, this.body, this.actions = const [], this.child});
  final Widget? icon;
  final String title;
  final String? body;
  final Widget? child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[icon!, const SizedBox(height: 8)],
            Text(title, style: t.titleLarge, textAlign: TextAlign.center),
            if (body != null) ...[
              const SizedBox(height: 6),
              Text(
                body!,
                style: t.bodyMedium?.copyWith(color: HarfColors.inkSoft),
                textAlign: TextAlign.center,
              ),
            ],
            if (child != null) ...[const SizedBox(height: 12), child!],
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 16),
              Wrap(alignment: WrapAlignment.center, spacing: 12, runSpacing: 8, children: actions),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shows [HarfDialog] with a soft pop (or a plain fade with reduced motion).
Future<T?> showHarfDialog<T>(BuildContext context, WidgetBuilder builder, {bool dismissible = true}) =>
    showGeneralDialog<T>(
      context: context,
      barrierDismissible: dismissible,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: HarfColors.ink.withValues(alpha: 0.35),
      transitionDuration: HarfMotion.of(context, HarfMotion.base),
      pageBuilder: (ctx, _, _) => Builder(builder: builder),
      transitionBuilder: (ctx, a, _, child) => FadeTransition(
        opacity: a,
        child: ScaleTransition(
          scale: Tween(begin: 0.9, end: 1.0).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
          child: child,
        ),
      ),
    );
