import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart';
import '../../content/pack.dart';
import '../../core/audio/audio_service.dart';
import '../../core/feedback.dart';
import '../../core/providers.dart';
import '../../core/storage/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../learning/curriculum.dart';
import '../../widgets/bouncy.dart';
import '../../widgets/common.dart';
import '../parent/parent_gate_dialog.dart';

String stageEmoji(NodeType t) => switch (t) {
  NodeType.sounds => '👂',
  NodeType.letters => '✏️',
  NodeType.forms => '🔗',
  NodeType.blend => '🤝',
  NodeType.words => '🖼️',
  NodeType.sentences => '💬',
  NodeType.story => '📖',
  NodeType.review => '🔁',
};

String stageName(AppLocalizations l, NodeType t) => switch (t) {
  NodeType.sounds => l.stageSounds,
  NodeType.letters => l.stageLetters,
  NodeType.forms => l.stageForms,
  NodeType.blend => l.stageBlend,
  NodeType.words => l.stageWords,
  NodeType.sentences => l.stageSentences,
  NodeType.story => l.stageStory,
  NodeType.review => l.stageReview,
};

/// Spoken once per app run, so the map explains itself without reading.
bool _homeHintSpoken = false;

@visibleForTesting
void resetHomeHint() => _homeHintSpoken = false;

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scroll = ScrollController();
  String? _scrolledFor;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _homeHintSpoken) return;
      _homeHintSpoken = true;
      final ui = effectiveUiLocale(ref.read(appProvider).settings.uiLocale);
      ref.read(audioProvider).say(Utterance(
        lang: ui,
        locale: ttsLocaleForUi(ui),
        text: AppLocalizations.of(context).voiceHomeHint,
        clipId: 'ui-home-hint',
      ));
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _openParent() async {
    if (await showParentGate(context) && mounted) context.push('/parent');
  }

  void _switchChild(AppState s) {
    final l = AppLocalizations.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l.whoIsPlaying, style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              Wrap(
                spacing: 16,
                runSpacing: 16,
                alignment: WrapAlignment.center,
                children: [
                  for (final c in s.children)
                    Bouncy(
                      onTap: () {
                        ref.read(appProvider.notifier).setActiveChild(c.id);
                        Navigator.pop(ctx);
                      },
                      semanticLabel: c.name,
                      child: Column(
                        children: [
                          CircleAvatar(radius: 38, backgroundColor: Colors.white, child: Pic(c.avatar, size: 40)),
                          const SizedBox(height: 4),
                          Text(c.name, style: Theme.of(ctx).textTheme.titleMedium),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final s = ref.watch(appProvider);
    final child = s.activeChild;
    final packs = ref.watch(packsProvider);
    if (child == null || packs.isEmpty) return const Scaffold(body: SizedBox.shrink());
    final lang = packs.containsKey(child.activeLanguage) ? child.activeLanguage : packs.keys.first;
    final pack = packs[lang]!;
    final cur = ref.watch(curriculumProvider(lang))!;
    final progress = child.progressFor(lang);
    final limit = ref.watch(timeLimitProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(
                children: [
                  Bouncy(
                    onTap: s.children.length > 1 ? () => _switchChild(s) : null,
                    semanticLabel: child.name,
                    child: CircleAvatar(radius: 28, backgroundColor: Colors.white, child: Pic(child.avatar, size: 32)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(l.hello(child.name),
                        style: Theme.of(context).textTheme.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  _TopButton(emoji: '🌻', label: l.garden, onTap: () => context.push('/garden')),
                  const SizedBox(width: 8),
                  _TopButton(emoji: '⭐', label: l.stickerBook, onTap: () => context.push('/stickers')),
                  const SizedBox(width: 8),
                  RoundButton(icon: Icons.lock_rounded, onTap: _openParent, size: 48, label: l.forGrownUps, iconColor: HarfColors.inkSoft),
                ],
              ),
            ),
            if (child.languages.length > 1)
              SizedBox(
                height: 56,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final code in child.languages.where(packs.containsKey))
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 8),
                        child: ChoiceChip(
                          label: Text(packs[code]!.nativeName,
                              style: contentStyle(packs[code]!.fontFamily, 17, weight: FontWeight.w700).copyWith(height: 1.3)),
                          selected: code == lang,
                          onSelected: (_) {
                            Fx.tap(ref);
                            ref.read(appProvider.notifier).setActiveLanguage(code);
                          },
                        ),
                      ),
                  ],
                ),
              ),
            if (limit.isNearlyOver)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text('🌤️ ${l.almostTime}', style: Theme.of(context).textTheme.bodyLarge),
              ),
            Expanded(
              child: PathMap(
                key: ValueKey('map-${child.id}-$lang'),
                pack: pack,
                curriculum: cur,
                scores: progress.nodeScores,
                controller: _scroll,
                onOpen: (node) => context.push('/lesson/$lang/${node.id}'),
                onScrolledToCurrent: () => _scrolledFor = '${child.id}-$lang',
                shouldAutoScroll: _scrolledFor != '${child.id}-$lang',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopButton extends StatelessWidget {
  const _TopButton({required this.emoji, required this.label, required this.onTap});
  final String emoji;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Bouncy(
    onTap: onTap,
    semanticLabel: label,
    child: Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 8, offset: const Offset(0, 3))],
      ),
      child: Pic(emoji, size: 24),
    ),
  );
}

/// The winding learning path: unit headers and lesson stops along a road.
class PathMap extends ConsumerStatefulWidget {
  const PathMap({
    super.key,
    required this.pack,
    required this.curriculum,
    required this.scores,
    required this.onOpen,
    this.controller,
    this.onScrolledToCurrent,
    this.shouldAutoScroll = true,
  });
  final Pack pack;
  final Curriculum curriculum;
  final Map<String, double> scores;
  final ValueChanged<PathNode> onOpen;
  final ScrollController? controller;
  final VoidCallback? onScrolledToCurrent;
  final bool shouldAutoScroll;

  static const nodeGap = 118.0;
  static const headerHeight = 96.0;

  @override
  ConsumerState<PathMap> createState() => _PathMapState();
}

class _Slot {
  _Slot.header(this.unit, this.y) : node = null, index = -1;
  _Slot.node(this.node, this.index, this.y) : unit = node!.unit;
  final PathNode? node;
  final int index;
  final int unit;
  final double y;
}

class _PathMapState extends ConsumerState<PathMap> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
    ..repeat(reverse: true);
  final Map<String, int> _wiggle = {};

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  List<_Slot> _layout() {
    final slots = <_Slot>[];
    var y = 16.0;
    var unit = -1;
    for (var i = 0; i < widget.curriculum.nodes.length; i++) {
      final n = widget.curriculum.nodes[i];
      if (n.unit != unit) {
        unit = n.unit;
        slots.add(_Slot.header(unit, y));
        y += PathMap.headerHeight;
      }
      slots.add(_Slot.node(n, i, y));
      y += PathMap.nodeGap;
    }
    return slots;
  }

  double _xFor(int i, double width) => width / 2 + sin(i * 0.95) * min(110.0, width * 0.27);

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final slots = _layout();
    final current = widget.curriculum.currentIndex(widget.scores);
    final height = slots.last.y + PathMap.nodeGap + 40;

    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final nodeSlots = slots.where((s) => s.node != null).toList();
        final centers = [for (final s in nodeSlots) Offset(_xFor(s.index, w), s.y + 40)];
        if (widget.shouldAutoScroll) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            final c = widget.controller;
            if (c == null || !c.hasClients) return;
            final target = (nodeSlots[current].y - box.maxHeight * 0.4).clamp(0.0, c.position.maxScrollExtent);
            c.jumpTo(target);
            widget.onScrolledToCurrent?.call();
          });
        }
        return SingleChildScrollView(
          controller: widget.controller,
          child: SizedBox(
            height: height,
            child: Stack(
              children: [
                Positioned.fill(child: CustomPaint(painter: _RoadPainter(centers, current))),
                for (final s in slots)
                  if (s.node == null)
                    Positioned(
                      top: s.y,
                      left: 20,
                      right: 20,
                      child: _UnitHeader(unit: s.unit, pack: widget.pack, curriculum: widget.curriculum, label: l.unitTitle(s.unit + 1)),
                    )
                  else
                    Positioned(
                      top: s.y,
                      left: _xFor(s.index, w) - 60,
                      width: 120,
                      child: _stop(context, l, s.node!, s.index, current),
                    ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _stop(BuildContext context, AppLocalizations l, PathNode node, int index, int current) {
    final done = widget.curriculum.isComplete(node.id, widget.scores);
    final isCurrent = index == current && !done;
    final locked = !done && !isCurrent;
    final color = done ? HarfColors.leaf : (isCurrent ? HarfColors.coral : HarfColors.locked);
    final story = node.storyId == null ? null : widget.pack.story(node.storyId!);
    final circle = Container(
      width: 80,
      height: 80,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 5),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 0, offset: const Offset(0, 6))],
      ),
      child: Opacity(opacity: locked ? 0.55 : 1, child: Pic(story?.cover ?? stageEmoji(node.type), size: 34)),
    );
    return Shake(
      trigger: _wiggle[node.id] ?? 0,
      child: Bouncy(
        semanticLabel: stageName(l, node.type),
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
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                if (isCurrent)
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (_, _) => Container(
                      width: 80 + 26 * _pulse.value,
                      height: 80 + 26 * _pulse.value,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: HarfColors.sun.withValues(alpha: 0.55 * (1 - _pulse.value) + 0.15),
                      ),
                    ),
                  ),
                circle,
                if (done) const PositionedDirectional(top: -6, end: -6, child: Pic('⭐', size: 26)),
                if (locked) const PositionedDirectional(bottom: -4, end: -2, child: Pic('🔒', size: 20)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              stageName(l, node.type),
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(color: locked ? HarfColors.inkSoft : HarfColors.ink, height: 1.2),
            ),
          ],
        ),
      ),
    );
  }
}

class _UnitHeader extends StatelessWidget {
  const _UnitHeader({required this.unit, required this.pack, required this.curriculum, required this.label});
  final int unit;
  final Pack pack;
  final Curriculum curriculum;
  final String label;

  @override
  Widget build(BuildContext context) {
    final letters = curriculum.units[unit].map((id) => pack.letter(id).glyph).toList();
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: HarfColors.tiles[unit % HarfColors.tiles.length],
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white, height: 1.2)),
          const Spacer(),
          Directionality(
            textDirection: pack.direction,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final g in letters)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: 42,
                    height: 46,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                    child: Text(g, style: contentStyle(pack.fontFamily, 24, weight: FontWeight.w700).copyWith(height: 1.1)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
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

    final road = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 26
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(pathFor(0, centers.length - 1), road);
    final done = Paint()
      ..color = HarfColors.sun
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;
    if (current > 0) canvas.drawPath(pathFor(0, current.clamp(0, centers.length - 1)), done);
  }

  @override
  bool shouldRepaint(_RoadPainter old) => old.current != current || old.centers.length != centers.length;
}
