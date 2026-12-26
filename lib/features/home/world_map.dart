import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../content/pack.dart';
import '../../core/feedback.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../learning/curriculum.dart';
import '../../widgets/bouncy.dart';
import '../../widgets/critters/critter.dart';

/// The look of one region of the world map. One region per unit, cycling.
class MapTheme {
  const MapTheme({
    required this.id,
    required this.top,
    required this.bottom,
    required this.banner,
    required this.islandTop,
    required this.islandSide,
    required this.far,
    required this.near,
    this.dark = false,
  });
  final String id;
  final Color top, bottom, banner, islandTop, islandSide, far, near;
  final bool dark;

  static const all = [
    MapTheme(
      id: 'meadow',
      top: Color(0xFFEAF8DF),
      bottom: Color(0xFFCDEDB8),
      banner: Color(0xFF237032),
      islandTop: Color(0xFF8BD46E),
      islandSide: Color(0xFF9C6B3C),
      far: Color(0xFFB6E39C),
      near: Color(0xFF5DBB63),
    ),
    MapTheme(
      id: 'beach',
      top: Color(0xFFFFF4D6),
      bottom: Color(0xFFFFE6B0),
      banner: Color(0xFF0B7285),
      islandTop: Color(0xFFFFE08A),
      islandSide: Color(0xFFE0A85A),
      far: Color(0xFFA5E1F2),
      near: Color(0xFF3BC9DB),
    ),
    MapTheme(
      id: 'forest',
      top: Color(0xFFDDF0D8),
      bottom: Color(0xFFBFE0B6),
      banner: Color(0xFF2F6B3A),
      islandTop: Color(0xFF6FBF73),
      islandSide: Color(0xFF7A5230),
      far: Color(0xFF9ACD98),
      near: Color(0xFF2F9E44),
    ),
    MapTheme(
      id: 'mountains',
      top: Color(0xFFEEF0FA),
      bottom: Color(0xFFD5DBF3),
      banner: Color(0xFF4C5BB0),
      islandTop: Color(0xFFC5CCE8),
      islandSide: Color(0xFF8A93B8),
      far: Color(0xFFC3CBEB),
      near: Color(0xFF7C88C2),
    ),
    MapTheme(
      id: 'dunes',
      top: Color(0xFFFFEBD6),
      bottom: Color(0xFFFFD7AE),
      banner: Color(0xFFC2410C),
      islandTop: Color(0xFFF7C68B),
      islandSide: Color(0xFFC98A4B),
      far: Color(0xFFFFC98F),
      near: Color(0xFF2F9E44),
    ),
    MapTheme(
      id: 'night',
      top: Color(0xFF3A3478),
      bottom: Color(0xFF26215A),
      banner: Color(0xFF3B2F7A),
      islandTop: Color(0xFFB4A7F5),
      islandSide: Color(0xFF6C5FC7),
      far: Color(0xFF4A4390),
      near: Color(0xFFFFE066),
      dark: true,
    ),
    MapTheme(
      id: 'snow',
      top: Color(0xFFF1F9FF),
      bottom: Color(0xFFDCEEFB),
      banner: Color(0xFF1864AB),
      islandTop: Color(0xFFFFFFFF),
      islandSide: Color(0xFF9CC7E8),
      far: Color(0xFFCFE6F7),
      near: Color(0xFF4DABF7),
    ),
    MapTheme(
      id: 'reef',
      top: Color(0xFFD6F4F6),
      bottom: Color(0xFFB1E5EB),
      banner: Color(0xFF087F8C),
      islandTop: Color(0xFFFFA8A8),
      islandSide: Color(0xFFE8738A),
      far: Color(0xFF99DDE5),
      near: Color(0xFFFF8787),
    ),
  ];

  static MapTheme forUnit(int unit) => all[unit % all.length];
}

String regionName(AppLocalizations l, int unit) => [
  l.region0,
  l.region1,
  l.region2,
  l.region3,
  l.region4,
  l.region5,
  l.region6,
  l.region7,
][unit % MapTheme.all.length];

IconData stageIcon(NodeType t) => switch (t) {
  NodeType.sounds => Icons.hearing_rounded,
  NodeType.letters => Icons.gesture_rounded,
  NodeType.forms => Icons.link_rounded,
  NodeType.blend => Icons.join_inner_rounded,
  NodeType.words => Icons.image_rounded,
  NodeType.sentences => Icons.chat_bubble_rounded,
  NodeType.story => Icons.auto_stories_rounded,
  NodeType.review => Icons.replay_rounded,
};

class _Region {
  _Region(this.unit, this.top);
  final int unit;
  final double top;
  double bottom = 0;
  MapTheme get theme => MapTheme.forUnit(unit);
}

class _Slot {
  _Slot(this.node, this.index, this.y);
  final PathNode node;
  final int index;
  final double y;
}

/// The illustrated world map: one themed region per unit, scrolling upwards
/// in reading order, with parallax scenery, island stops and unit banners.
/// Mirrors for right-to-left languages.
class WorldMap extends ConsumerStatefulWidget {
  const WorldMap({
    super.key,
    required this.pack,
    required this.curriculum,
    required this.scores,
    required this.onOpen,
    this.controller,
    this.onScrolledToCurrent,
    this.shouldAutoScroll = true,
    this.unitLabel,
    this.stageLabel,
    this.topInset = 0,
  });
  final Pack pack;
  final Curriculum curriculum;
  final Map<String, double> scores;
  final ValueChanged<PathNode> onOpen;
  final ScrollController? controller;
  final VoidCallback? onScrolledToCurrent;
  final bool shouldAutoScroll;
  final String Function(int unit)? unitLabel;
  final String Function(NodeType type)? stageLabel;

  /// Room left at the top for the floating top bar.
  final double topInset;

  static const nodeGap = 132.0;
  static const bannerHeight = 104.0;
  static const nodeWidth = 132.0;

  @override
  ConsumerState<WorldMap> createState() => _WorldMapState();
}

class _WorldMapState extends ConsumerState<WorldMap> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );
  final Map<String, int> _wiggle = {};
  int? _scrolledTo;
  ScrollController? _own;
  ScrollController get _scroll => widget.controller ?? (_own ??= ScrollController());

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (HarfMotion.reduced(context)) {
      _pulse.stop();
      _pulse.value = 0.4;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    _own?.dispose();
    super.dispose();
  }

  (List<_Region>, List<_Slot>, double) _layout() {
    final regions = <_Region>[];
    final slots = <_Slot>[];
    final start = 12.0 + widget.topInset;
    var y = start;
    var unit = -1;
    for (var i = 0; i < widget.curriculum.nodes.length; i++) {
      final n = widget.curriculum.nodes[i];
      if (n.unit != unit) {
        if (regions.isNotEmpty) regions.last.bottom = y + 10;
        unit = n.unit;
        regions.add(_Region(unit, y == start ? 0 : y + 10));
        y += WorldMap.bannerHeight + 36;
      }
      slots.add(_Slot(n, i, y));
      y += WorldMap.nodeGap;
    }
    y += 40;
    if (regions.isNotEmpty) regions.last.bottom = y;
    return (regions, slots, y);
  }

  double _xFor(int i, double width, bool rtl) {
    final x = width / 2 + sin(i * 0.95) * min(108.0, width * 0.26);
    return rtl ? width - x : x;
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final (regions, slots, height) = _layout();
    final current = widget.curriculum.currentIndex(widget.scores);

    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final centers = [for (final s in slots) Offset(_xFor(s.index, w, rtl), s.y + 46)];
        // Keep the current stop in view: jump on first show, glide when it moves on.
        if (widget.shouldAutoScroll && _scrolledTo != current) {
          final first = _scrolledTo == null;
          _scrolledTo = current;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final c = _scroll;
            if (!mounted || !c.hasClients || slots.isEmpty) return;
            final target =
                (slots[current.clamp(0, slots.length - 1)].y -
                        widget.topInset -
                        (box.maxHeight - widget.topInset) * 0.38)
                    .clamp(0.0, c.position.maxScrollExtent);
            if (first || HarfMotion.reduced(context)) {
              c.jumpTo(target);
            } else {
              c.animateTo(target, duration: const Duration(milliseconds: 700), curve: Curves.easeInOutCubic);
            }
            widget.onScrolledToCurrent?.call();
          });
        }
        final cur = current.clamp(0, slots.length - 1);
        final curDone = widget.curriculum.isComplete(slots[cur].node.id, widget.scores);
        final foxLeft = centers[cur].dx < w / 2;
        return SingleChildScrollView(
          controller: _scroll,
          child: SizedBox(
            height: height,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _ScenePainter(
                        regions: [for (final r in regions) (r.top, r.bottom, r.theme, r.unit)],
                        scroll: _scroll,
                        rtl: rtl,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(child: CustomPaint(painter: _RoadPainter(centers, cur))),
                for (final r in regions)
                  Positioned(
                    top: r.top == 0 ? 12 + widget.topInset : r.top + 14,
                    left: 16,
                    right: 16,
                    child: UnitBanner(
                      unit: r.unit,
                      pack: widget.pack,
                      curriculum: widget.curriculum,
                      label: widget.unitLabel?.call(r.unit) ?? l.unitTitle(r.unit + 1),
                      region: regionName(l, r.unit),
                    ),
                  ),
                for (final s in slots)
                  Positioned(
                    top: s.y,
                    left: centers[s.index].dx - WorldMap.nodeWidth / 2,
                    width: WorldMap.nodeWidth,
                    child: _stop(context, l, s, cur),
                  ),
                if (!curDone)
                  Positioned(
                    top: slots[cur].y - 4,
                    left: foxLeft ? centers[cur].dx + 50 : centers[cur].dx - 50 - 76,
                    child: const IgnorePointer(
                      child: Critter(kind: CritterKind.fox, pose: CritterPose.happy, size: 76),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _stop(BuildContext context, AppLocalizations l, _Slot s, int current) {
    final node = s.node;
    final theme = MapTheme.forUnit(node.unit);
    final done = widget.curriculum.isComplete(node.id, widget.scores);
    final isCurrent = s.index == current && !done;
    final locked = !done && !isCurrent;
    final name = widget.stageLabel?.call(node.type) ?? _stageName(l, node.type);
    final disc = isCurrent ? HarfColors.coral : (done ? theme.banner : HarfColors.lockedDeep);
    Widget island = SizedBox(
      width: WorldMap.nodeWidth,
      height: 96,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: 30,
            child: CustomPaint(
              size: const Size(116, 62),
              painter: IslandPainter(theme: theme, locked: locked),
            ),
          ),
          if (isCurrent)
            Positioned(
              top: -6,
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (_, _) {
                  final v = _pulse.value;
                  return Container(
                    width: 84 + 22 * v,
                    height: 84 + 22 * v,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: HarfColors.sun.withValues(alpha: 0.5 * (1 - v) + 0.18),
                    ),
                  );
                },
              ),
            ),
          Positioned(
            top: 4 - (isCurrent ? 4 : 0),
            child: Container(
              width: isCurrent ? 78 : 68,
              height: isCurrent ? 78 : 68,
              decoration: BoxDecoration(
                color: disc,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 5),
                boxShadow: HarfShadows.lip(HarfColors.deep(disc, 0.15), 5),
              ),
              child: Icon(stageIcon(node.type), color: Colors.white, size: isCurrent ? 38 : 32),
            ),
          ),
          if (done)
            PositionedDirectional(
              top: -2,
              end: 22,
              child: Icon(
                Icons.star_rounded,
                color: HarfColors.sun,
                size: 30,
                shadows: [Shadow(color: HarfColors.sunDeep.withValues(alpha: 0.8), offset: const Offset(0, 2))],
              ),
            ),
          if (locked)
            const PositionedDirectional(
              top: 48,
              end: 26,
              child: CircleAvatar(
                radius: 13,
                backgroundColor: Colors.white,
                child: Icon(Icons.lock_rounded, size: 16, color: HarfColors.inkSoft),
              ),
            ),
        ],
      ),
    );
    return Shake(
      trigger: _wiggle[node.id] ?? 0,
      child: Bouncy(
        semanticLabel: name,
        onTap: () {
          if (locked) {
            Fx.tryAgain(ref);
            setState(() => _wiggle[node.id] = (_wiggle[node.id] ?? 0) + 1);
            return;
          }
          widget.onOpen(node);
        },
        child: Column(
          children: [
            Opacity(opacity: locked ? 0.72 : 1, child: island),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: locked ? 0.8 : 0.95),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: locked ? HarfColors.inkSoft : HarfColors.ink, height: 1.25),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _stageName(AppLocalizations l, NodeType t) => switch (t) {
  NodeType.sounds => l.stageSounds,
  NodeType.letters => l.stageLetters,
  NodeType.forms => l.stageForms,
  NodeType.blend => l.stageBlend,
  NodeType.words => l.stageWords,
  NodeType.sentences => l.stageSentences,
  NodeType.story => l.stageStory,
  NodeType.review => l.stageReview,
};

/// A ribbon at the start of each region: unit number, region name, and the
/// letters the unit teaches (in the pack's own direction).
class UnitBanner extends StatelessWidget {
  const UnitBanner({
    super.key,
    required this.unit,
    required this.pack,
    required this.curriculum,
    required this.label,
    required this.region,
  });
  final int unit;
  final Pack pack;
  final Curriculum curriculum;
  final String label;
  final String region;

  @override
  Widget build(BuildContext context) {
    final theme = MapTheme.forUnit(unit);
    final letters = curriculum.units[unit].map((id) => pack.letter(id).glyph).toList();
    final t = Theme.of(context).textTheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 84),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: theme.banner,
        borderRadius: BorderRadius.circular(26),
        boxShadow: HarfShadows.lip(HarfColors.deep(theme.banner, 0.12), 6),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.titleLarge?.copyWith(color: Colors.white, height: 1.25),
                ),
                Text(
                  region,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodyMedium?.copyWith(color: Colors.white, fontWeight: FontWeight.w700, height: 1.35),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Directionality(
            textDirection: pack.direction,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final g in letters)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 2.5),
                    width: 40,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(13),
                      boxShadow: HarfShadows.lip(HarfColors.deep(theme.banner, 0.05), 3),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        g,
                        style: contentStyle(
                          pack.fontFamily,
                          24,
                          color: theme.banner,
                          weight: FontWeight.w700,
                        ).copyWith(height: 1.15),
                      ),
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

/// A themed island/stone a stop stands on: a flat top over a darker side.
class IslandPainter extends CustomPainter {
  IslandPainter({required this.theme, this.locked = false});
  final MapTheme theme;
  final bool locked;

  Color _c(Color c) {
    if (!locked) return c;
    final g = (0.3 * c.r + 0.59 * c.g + 0.11 * c.b);
    return Color.lerp(c, Color.from(alpha: 1, red: g, green: g, blue: g), 0.7)!;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawOval(Rect.fromLTWH(w * 0.1, h * 0.78, w * 0.8, h * 0.2), Paint()..color = const Color(0x22000000));
    final side = Path()
      ..moveTo(0, h * 0.3)
      ..quadraticBezierTo(w * 0.08, h * 0.95, w * 0.5, h * 0.88)
      ..quadraticBezierTo(w * 0.92, h * 0.95, w, h * 0.3)
      ..close();
    canvas.drawPath(side, Paint()..color = _c(theme.islandSide));
    canvas.drawOval(Rect.fromLTWH(0, 0, w, h * 0.6), Paint()..color = _c(theme.islandTop));
    canvas.drawOval(
      Rect.fromLTWH(w * 0.12, h * 0.06, w * 0.5, h * 0.18),
      Paint()..color = Colors.white.withValues(alpha: 0.3),
    );
    // tiny themed details on the rim
    final d = Paint()..color = _c(theme.near);
    switch (theme.id) {
      case 'meadow' || 'forest':
        for (final x in [0.12, 0.86]) {
          canvas.drawCircle(Offset(w * x, h * 0.34), 5, d);
          canvas.drawCircle(Offset(w * x + 6, h * 0.38), 4, d);
        }
      case 'beach':
        canvas.drawCircle(Offset(w * 0.88, h * 0.36), 4, Paint()..color = _c(const Color(0xFFFF8787)));
      case 'night':
        canvas.drawCircle(Offset(w * 0.15, h * 0.3), 3, d);
        canvas.drawCircle(Offset(w * 0.86, h * 0.36), 2.5, d);
      case 'reef':
        canvas.drawCircle(Offset(w * 0.14, h * 0.34), 4, Paint()..color = _c(const Color(0xFFFFD43B)));
      default:
        break;
    }
  }

  @override
  bool shouldRepaint(IslandPainter old) => old.theme != theme || old.locked != locked;
}

class _RoadPainter extends CustomPainter {
  _RoadPainter(this.centers, this.current);
  final List<Offset> centers;
  final int current;

  @override
  void paint(Canvas canvas, Size size) {
    if (centers.length < 2) return;
    Path pathFor(int from, int to) {
      final p = Path()..moveTo(centers[from].dx, centers[from].dy);
      for (var i = from + 1; i <= to; i++) {
        final a = centers[i - 1], b = centers[i];
        final midY = (a.dy + b.dy) / 2;
        p.cubicTo(a.dx, midY, b.dx, midY, b.dx, b.dy);
      }
      return p;
    }

    final all = pathFor(0, centers.length - 1);
    canvas.drawPath(
      all,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 30
        ..strokeCap = StrokeCap.round,
    );
    // stepping stones along the path
    final dot = Paint()..color = Colors.white;
    final gold = Paint()..color = HarfColors.sun;
    final doneLen = current > 0 ? _len(pathFor(0, current)) : 0.0;
    for (final m in all.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 26) {
        final pos = m.getTangentForOffset(d)!.position;
        canvas.drawCircle(pos, 5.5, d <= doneLen ? gold : dot);
      }
    }
  }

  double _len(Path p) => p.computeMetrics().fold(0.0, (a, m) => a + m.length);

  @override
  bool shouldRepaint(_RoadPainter old) =>
      old.current != current ||
      old.centers.length != centers.length ||
      (centers.isNotEmpty && old.centers.first != centers.first);
}

/// Region backgrounds with two scenery layers: a far layer that drifts slower
/// than the scroll (parallax) and a near layer that moves with it.
class _ScenePainter extends CustomPainter {
  _ScenePainter({required this.regions, required this.scroll, required this.rtl}) : super(repaint: scroll);
  final List<(double, double, MapTheme, int)> regions;
  final ScrollController scroll;
  final bool rtl;

  static const parallax = 0.45;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final offset = scroll.hasClients ? scroll.offset : 0.0;
    for (var i = 0; i < regions.length; i++) {
      final (top, bottom, theme, unit) = regions[i];
      final edge = i == 0 ? 0.0 : 28.0;
      final band = Path()..moveTo(0, top + edge);
      for (var x = 0.0; x <= w; x += w / 8) {
        band.quadraticBezierTo(
          x + w / 16,
          top + (((x / (w / 8)).round()).isEven ? -edge : edge * 0.2),
          x + w / 8,
          top + edge * 0.3,
        );
      }
      band
        ..lineTo(w, bottom + 30)
        ..lineTo(0, bottom + 30)
        ..close();
      final rect = Rect.fromLTRB(0, top, w, bottom);
      canvas.drawPath(
        band,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [theme.top, theme.bottom],
          ).createShader(rect),
      );
      canvas.save();
      canvas.clipPath(band);
      // Far layer: shifted so it moves at (1 - parallax) of the scroll speed.
      final drift = (offset - top) * parallax;
      canvas.save();
      canvas.translate(0, drift.clamp(-300.0, 300.0));
      _far(canvas, theme, Rect.fromLTRB(0, top - 200, w, bottom + 200), unit);
      canvas.restore();
      _near(canvas, theme, rect, unit);
      canvas.restore();
    }
  }

  double _sideX(Random r, double w) {
    final left = r.nextBool();
    final x = left ? 10 + r.nextDouble() * w * 0.14 : w - 10 - r.nextDouble() * w * 0.14;
    return rtl ? w - x : x;
  }

  void _far(Canvas c, MapTheme t, Rect r, int unit) {
    final rnd = Random(unit * 31 + 7);
    final p = Paint()..color = t.far;
    switch (t.id) {
      case 'night':
        for (var i = 0; i < 40; i++) {
          final o = Offset(rnd.nextDouble() * r.width, r.top + rnd.nextDouble() * r.height);
          c.drawCircle(
            o,
            0.8 + rnd.nextDouble() * 1.8,
            Paint()..color = Colors.white.withValues(alpha: 0.4 + rnd.nextDouble() * 0.5),
          );
        }
        final m = Offset(r.width * (rtl ? 0.18 : 0.82), r.top + 280);
        c.drawCircle(m, 30, Paint()..color = const Color(0xFFFFF3BF));
        c.drawCircle(m + const Offset(12, -8), 26, Paint()..color = t.top);
      case 'mountains' || 'snow':
        for (var y = r.top + 200; y < r.bottom - 100; y += 240) {
          for (var k = 0; k < 2; k++) {
            final cx = (k == 0 ? 0.12 : 0.88) * r.width + rnd.nextDouble() * 20;
            final hgt = 90 + rnd.nextDouble() * 50;
            final peak = Path()
              ..moveTo(cx - 80, y + hgt)
              ..lineTo(cx, y)
              ..lineTo(cx + 80, y + hgt)
              ..close();
            c.drawPath(peak, p);
            c.drawPath(
              Path()
                ..moveTo(cx - 22, y + 28)
                ..lineTo(cx, y)
                ..lineTo(cx + 22, y + 28)
                ..lineTo(cx + 8, y + 22)
                ..lineTo(cx - 6, y + 30)
                ..close(),
              Paint()..color = Colors.white,
            );
          }
        }
      case 'reef':
        for (var i = 0; i < 30; i++) {
          final o = Offset(rnd.nextDouble() * r.width, r.top + rnd.nextDouble() * r.height);
          c.drawCircle(
            o,
            3 + rnd.nextDouble() * 6,
            Paint()
              ..color = Colors.white.withValues(alpha: 0.5)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5,
          );
        }
      case 'beach':
        // sea along one side, with wave lines
        final seaX = rtl ? 0.0 : r.width * 0.86;
        c.drawRect(Rect.fromLTWH(seaX, r.top, r.width * 0.14, r.height), Paint()..color = t.far);
        for (var y = r.top; y < r.bottom; y += 34) {
          c.drawArc(
            Rect.fromLTWH(seaX + 6, y, 18, 10),
            pi,
            pi,
            false,
            Paint()
              ..color = Colors.white.withValues(alpha: 0.8)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2,
          );
        }
        c.drawCircle(Offset(r.width * (rtl ? 0.85 : 0.15), r.top + 300), 26, Paint()..color = const Color(0xFFFFD43B));
      default:
        // soft hills and clouds
        for (var y = r.top + 120; y < r.bottom; y += 220) {
          final left = rnd.nextBool();
          final cx = left ? 0.0 : r.width;
          c.drawOval(Rect.fromCenter(center: Offset(cx, y), width: 220, height: 120), p);
          _cloud(c, Offset(r.width * (0.2 + rnd.nextDouble() * 0.6), y - 60), 0.7 + rnd.nextDouble() * 0.4);
        }
    }
  }

  void _cloud(Canvas c, Offset o, double s) {
    final p = Paint()..color = Colors.white.withValues(alpha: 0.75);
    c.drawCircle(o, 14 * s, p);
    c.drawCircle(o + Offset(16 * s, -7 * s), 18 * s, p);
    c.drawCircle(o + Offset(34 * s, 0), 13 * s, p);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(o.dx - 6 * s, o.dy, 46 * s, 12 * s), Radius.circular(6 * s)), p);
  }

  void _near(Canvas c, MapTheme t, Rect r, int unit) {
    final rnd = Random(unit * 17 + 3);
    final n = (r.height / 150).floor();
    for (var i = 0; i < n; i++) {
      final o = Offset(_sideX(rnd, r.width), r.top + 150 + rnd.nextDouble() * (r.height - 170));
      final kind = rnd.nextInt(3);
      switch (t.id) {
        case 'meadow':
          kind == 0 ? _flower(c, o, rnd) : _tuft(c, o, t.near);
        case 'beach':
          kind == 0 ? _palm(c, o) : (kind == 1 ? _shell(c, o) : _star(c, o));
        case 'forest':
          kind == 2 ? _mushroom(c, o) : _pine(c, o, t.near);
        case 'mountains':
          _rock(c, o, t.near);
        case 'dunes':
          kind == 0 ? _cactus(c, o, t.near) : _rock(c, o, const Color(0xFFD9A066));
        case 'night':
          _sparkle(c, o, t.near, 6 + rnd.nextDouble() * 5);
        case 'snow':
          kind == 0 ? _pine(c, o, const Color(0xFF63A4D8), snow: true) : _flake(c, o, t.near);
        case 'reef':
          kind == 0 ? _weed(c, o) : (kind == 1 ? _coral(c, o, t.near) : _fish(c, o));
      }
    }
  }

  void _flower(Canvas c, Offset o, Random r) {
    c.drawLine(
      o,
      o + const Offset(0, 14),
      Paint()
        ..color = const Color(0xFF2F9E44)
        ..strokeWidth = 2.5,
    );
    final col = [const Color(0xFFFF8787), const Color(0xFFFFD43B), const Color(0xFFB197FC)][r.nextInt(3)];
    for (var k = 0; k < 5; k++) {
      final a = k * 2 * pi / 5;
      c.drawCircle(o + Offset(cos(a), sin(a)) * 5, 4, Paint()..color = col);
    }
    c.drawCircle(o, 3, Paint()..color = const Color(0xFFFFF3BF));
  }

  void _tuft(Canvas c, Offset o, Color col) {
    final p = Paint()
      ..color = col
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    c.drawLine(o, o + const Offset(-6, -12), p);
    c.drawLine(o, o + const Offset(0, -15), p);
    c.drawLine(o, o + const Offset(6, -12), p);
  }

  void _pine(Canvas c, Offset o, Color col, {bool snow = false}) {
    c.drawRect(Rect.fromLTWH(o.dx - 3, o.dy + 18, 6, 10), Paint()..color = const Color(0xFF7A5230));
    for (var k = 0; k < 3; k++) {
      final y = o.dy - 14 + k * 11.0;
      final half = 10 + k * 5.0;
      c.drawPath(
        Path()
          ..moveTo(o.dx, y - 10)
          ..lineTo(o.dx + half, y + 10)
          ..lineTo(o.dx - half, y + 10)
          ..close(),
        Paint()..color = col,
      );
      if (snow) {
        c.drawPath(
          Path()
            ..moveTo(o.dx, y - 10)
            ..lineTo(o.dx + half * 0.4, y - 2)
            ..lineTo(o.dx - half * 0.4, y - 2)
            ..close(),
          Paint()..color = Colors.white,
        );
      }
    }
  }

  void _mushroom(Canvas c, Offset o) {
    c.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(o.dx - 4, o.dy, 8, 12), const Radius.circular(3)),
      Paint()..color = const Color(0xFFFFF4E6),
    );
    c.drawArc(
      Rect.fromCenter(center: o + const Offset(0, 2), width: 24, height: 20),
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFFE03131),
    );
    c.drawCircle(o + const Offset(-4, -3), 2, Paint()..color = Colors.white);
    c.drawCircle(o + const Offset(5, -4), 1.6, Paint()..color = Colors.white);
  }

  void _rock(Canvas c, Offset o, Color col) {
    c.drawPath(
      Path()
        ..moveTo(o.dx - 16, o.dy + 8)
        ..quadraticBezierTo(o.dx - 14, o.dy - 10, o.dx, o.dy - 10)
        ..quadraticBezierTo(o.dx + 16, o.dy - 8, o.dx + 16, o.dy + 8)
        ..close(),
      Paint()..color = col,
    );
    c.drawCircle(o + const Offset(-5, -4), 3, Paint()..color = Colors.white.withValues(alpha: 0.3));
  }

  void _palm(Canvas c, Offset o) {
    c.drawPath(
      Path()
        ..moveTo(o.dx - 2, o.dy + 26)
        ..quadraticBezierTo(o.dx + 4, o.dy + 8, o.dx, o.dy - 10),
      Paint()
        ..color = const Color(0xFFB07445)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );
    final leaf = Paint()
      ..color = const Color(0xFF37B24D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    for (final d in [const Offset(-16, 0), const Offset(16, 0), const Offset(-10, -12), const Offset(10, -12)]) {
      c.drawPath(
        Path()
          ..moveTo(o.dx, o.dy - 10)
          ..quadraticBezierTo(o.dx + d.dx * 0.5, o.dy - 16, o.dx + d.dx, o.dy - 6 + d.dy),
        leaf,
      );
    }
  }

  void _shell(Canvas c, Offset o) {
    c.drawArc(
      Rect.fromCenter(center: o, width: 18, height: 18),
      pi,
      pi,
      true,
      Paint()..color = const Color(0xFFFFA8A8),
    );
    for (var k = -2; k <= 2; k++) {
      c.drawLine(
        o,
        o + Offset(k * 3.5, -8 + k.abs() * 1.0),
        Paint()
          ..color = const Color(0xFFE8738A)
          ..strokeWidth = 1.2,
      );
    }
  }

  void _star(Canvas c, Offset o) {
    final p = Path();
    for (var k = 0; k < 10; k++) {
      final rr = k.isEven ? 10.0 : 4.5;
      final a = -pi / 2 + k * pi / 5;
      final pt = o + Offset(cos(a), sin(a)) * rr;
      k == 0 ? p.moveTo(pt.dx, pt.dy) : p.lineTo(pt.dx, pt.dy);
    }
    c.drawPath(p..close(), Paint()..color = const Color(0xFFFF922B));
  }

  void _cactus(Canvas c, Offset o, Color col) {
    final p = Paint()
      ..color = col
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    c.drawLine(o + const Offset(0, 18), o + const Offset(0, -14), p);
    c.drawLine(o + const Offset(-9, 2), o + const Offset(-9, -6), p..strokeWidth = 6);
    c.drawLine(o + const Offset(-9, 4), o + const Offset(0, 4), p);
    c.drawLine(o + const Offset(9, -2), o + const Offset(9, -10), p);
    c.drawLine(o + const Offset(9, 0), o + const Offset(0, 0), p);
  }

  void _sparkle(Canvas c, Offset o, Color col, double r) {
    c.drawPath(
      Path()
        ..moveTo(o.dx, o.dy - r)
        ..quadraticBezierTo(o.dx, o.dy, o.dx + r, o.dy)
        ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy + r)
        ..quadraticBezierTo(o.dx, o.dy, o.dx - r, o.dy)
        ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy - r)
        ..close(),
      Paint()..color = col,
    );
  }

  void _flake(Canvas c, Offset o, Color col) {
    final p = Paint()
      ..color = col
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (var k = 0; k < 3; k++) {
      final a = k * pi / 3;
      c.drawLine(o + Offset(cos(a), sin(a)) * 8, o - Offset(cos(a), sin(a)) * 8, p);
    }
  }

  void _weed(Canvas c, Offset o) {
    c.drawPath(
      Path()
        ..moveTo(o.dx, o.dy + 20)
        ..quadraticBezierTo(o.dx - 10, o.dy + 6, o.dx, o.dy - 4)
        ..quadraticBezierTo(o.dx + 10, o.dy - 14, o.dx, o.dy - 24),
      Paint()
        ..color = const Color(0xFF2F9E44)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
  }

  void _coral(Canvas c, Offset o, Color col) {
    final p = Paint()
      ..color = col
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round;
    c.drawLine(o + const Offset(0, 16), o + const Offset(0, -6), p);
    c.drawLine(o + const Offset(0, 4), o + const Offset(-10, -8), p);
    c.drawLine(o + const Offset(0, 0), o + const Offset(9, -12), p);
  }

  void _fish(Canvas c, Offset o) {
    final p = Paint()..color = const Color(0xFFFFA94D);
    c.drawOval(Rect.fromCenter(center: o, width: 20, height: 12), p);
    c.drawPath(
      Path()
        ..moveTo(o.dx + 8, o.dy)
        ..lineTo(o.dx + 16, o.dy - 6)
        ..lineTo(o.dx + 16, o.dy + 6)
        ..close(),
      p,
    );
    c.drawCircle(o + const Offset(-5, -1), 1.6, Paint()..color = HarfColors.ink);
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.regions.length != regions.length || old.rtl != rtl;
}
