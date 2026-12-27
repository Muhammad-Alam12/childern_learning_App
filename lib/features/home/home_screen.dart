import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart';
import '../../core/audio/audio_service.dart';
import '../../core/feedback.dart';
import '../../core/providers.dart';
import '../../core/storage/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../explore/explore_strings.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../learning/curriculum.dart';
import '../../widgets/bouncy.dart';
import '../../widgets/common.dart';
import '../../widgets/ui/components.dart';
import '../parent/parent_gate_dialog.dart';
import '../parent/parent_screen.dart';
import 'world_map.dart';

export 'world_map.dart' show WorldMap;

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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _homeHintSpoken) return;
      _homeHintSpoken = true;
      final ui = effectiveUiLocale(ref.read(appProvider).settings.uiLocale);
      ref
          .read(audioProvider)
          .say(
            Utterance(
              lang: ui,
              locale: ttsLocaleForUi(ui),
              text: AppLocalizations.of(context).voiceHomeHint,
              clipId: 'ui-home-hint',
            ),
          );
    });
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
                          Container(
                            width: 80,
                            height: 80,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: c.id == s.activeChildId ? HarfColors.peach : Colors.white,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: c.id == s.activeChildId ? HarfColors.coral : HarfColors.line,
                                width: 3,
                              ),
                            ),
                            child: Pic(c.avatar, size: 40),
                          ),
                          const SizedBox(height: 4),
                          Text(c.name, style: Theme.of(ctx).textTheme.titleMedium),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                key: const ValueKey('edit-active-child'),
                onPressed: () async {
                  Navigator.pop(ctx);
                  final child = ref.read(appProvider).activeChild;
                  if (child == null) return;
                  if (await showParentGate(context) && mounted) {
                    // ignore: use_build_context_synchronously
                    await showChildEditor(context, ref, child: child);
                  }
                },
                icon: const Icon(Icons.edit_rounded),
                label: Text(
                  ExploreStrings.of(effectiveUiLocale(s.settings.uiLocale)).changeNameAge,
                  style: const TextStyle(fontSize: 18),
                ),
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
    final theme = MapTheme.forUnit(
      cur.nodes[cur.currentIndex(progress.nodeScores).clamp(0, cur.nodes.length - 1)].unit,
    );

    return Scaffold(
      backgroundColor: theme.top,
      body: Stack(
        children: [
          Positioned.fill(
            child: WorldMap(
              key: ValueKey('map-${child.id}-$lang'),
              pack: pack,
              curriculum: cur,
              scores: progress.nodeScores,
              onOpen: (node) {
                Fx.correct(ref);
                context.push('/lesson/$lang/${node.id}');
              },
              topInset: MediaQuery.paddingOf(context).top + 84 + (child.languages.length > 1 ? 72 : 0),
            ),
          ),
          // The ABC and 123 corner: full alphabets, games, tests and numbers.
          PositionedDirectional(
            end: 16,
            bottom: MediaQuery.paddingOf(context).bottom + 20,
            child: Chunky(
              key: const ValueKey('open-explore'),
              onTap: () => context.push('/explore'),
              semanticLabel: ExploreStrings.of(effectiveUiLocale(s.settings.uiLocale)).explore,
              color: HarfColors.sun,
              lipColor: HarfColors.sunDeep,
              radius: 32,
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Pic('🔤', size: 26),
                  const SizedBox(width: 8),
                  Text('ABC 123', style: displayStyle(context, 20, weight: FontWeight.w700)),
                ],
              ),
            ),
          ),
          // Top bar floats over the map on a soft frosted strip.
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    HarfColors.cream,
                    HarfColors.cream.withValues(alpha: 0.92),
                    HarfColors.cream.withValues(alpha: 0),
                  ],
                  stops: const [0, 0.75, 1],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 0, 0, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const PhoolBand(height: 28),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                Chunky(
                                  onTap: () => _switchChild(s),
                                  semanticLabel: child.name,
                                  shape: const CircleBorder(),
                                  color: Colors.white,
                                  lipColor: HarfColors.line,
                                  depth: 4,
                                  width: 58,
                                  height: 58,
                                  child: CircleAvatar(
                                    radius: 25,
                                    backgroundColor: HarfColors.peach,
                                    child: Pic(child.avatar, size: 30),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: GestureDetector(
                                    key: const ValueKey('home-hello'),
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => _switchChild(s),
                                    child: Container(
                                      constraints: const BoxConstraints(minHeight: 56),
                                      alignment: AlignmentDirectional.centerStart,
                                      child: Text(
                                        l.hello(child.name),
                                        style: displayStyle(context, 24, weight: FontWeight.w700),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ),
                                _TopButton(
                                  emoji: '🌻',
                                  label: l.garden,
                                  color: HarfColors.mint,
                                  onTap: () => context.push('/garden'),
                                ),
                                const SizedBox(width: 6),
                                _TopButton(
                                  emoji: '⭐',
                                  label: l.stickerBook,
                                  color: HarfColors.butter,
                                  onTap: () => context.push('/stickers'),
                                ),
                                const SizedBox(width: 6),
                                RoundButton(
                                  icon: Icons.lock_rounded,
                                  onTap: _openParent,
                                  size: 56,
                                  label: l.forGrownUps,
                                  iconColor: HarfColors.inkSoft,
                                ),
                              ],
                            ),
                            if (child.languages.length > 1) ...[
                              const SizedBox(height: 6),
                              SizedBox(
                                height: 66,
                                child: ListView(
                                  scrollDirection: Axis.horizontal,
                                  children: [
                                    for (final code in child.languages.where(packs.containsKey))
                                      Padding(
                                        padding: const EdgeInsetsDirectional.only(end: 8),
                                        child: HarfChip(
                                          selected: code == lang,
                                          semanticLabel: packs[code]!.nativeName,
                                          onTap: () => ref.read(appProvider.notifier).setActiveLanguage(code),
                                          child: Text(
                                            packs[code]!.nativeName,
                                            style: contentStyle(
                                              packs[code]!.fontFamily,
                                              18,
                                              weight: FontWeight.w700,
                                            ).copyWith(height: 1.3),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                            if (limit.isNearlyOver)
                              Container(
                                margin: const EdgeInsets.only(top: 6),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                                decoration: BoxDecoration(
                                  color: HarfColors.butter,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Text('🌤️ ${l.almostTime}', style: Theme.of(context).textTheme.bodyLarge),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopButton extends StatelessWidget {
  const _TopButton({required this.emoji, required this.label, required this.onTap, this.color = Colors.white});
  final String emoji;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Chunky(
    onTap: onTap,
    semanticLabel: label,
    shape: const CircleBorder(),
    color: color,
    lipColor: HarfColors.deep(color, 0.12),
    depth: 4,
    width: 56,
    height: 56,
    child: Pic(emoji, size: 26),
  );
}
