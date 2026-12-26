import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../content/pack.dart';
import '../../core/feedback.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/bouncy.dart';
import '../../widgets/common.dart';
import '../../widgets/confetti.dart';
import '../../widgets/ui/components.dart';
import 'explore_data.dart';
import 'explore_kit.dart';
import 'quiz.dart';
import 'quiz_banks.dart';
import 'trace_pad.dart';

/// The content language picked in the Explore corner (null = the default).
final exploreLangProvider = StateProvider<String?>((ref) => null);

String _lang(WidgetRef ref) => ref.watch(exploreLangProvider) ?? ExploreKit(ref).defaultLang();

// =================================================================== hub

/// The ABC and 123 corner: full alphabets, tracing, games, tests, numbers.
class ExploreHubScreen extends ConsumerStatefulWidget {
  const ExploreHubScreen({super.key});

  @override
  ConsumerState<ExploreHubScreen> createState() => _ExploreHubScreenState();
}

class _ExploreHubScreenState extends ConsumerState<ExploreHubScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ExploreKit(ref).instruct(ExploreKit(ref).s.vPick);
    });
  }

  @override
  Widget build(BuildContext context) {
    final k = ExploreKit(ref);
    final s = k.s;
    final lang = _lang(ref);
    final abc = k.alphabet(lang);
    final sample = abc.isEmpty ? '' : abc.take(3).map((a) => a.glyph).join(lang == 'ur' ? ' ' : '');
    final glyphStyle = k.content(lang, 46, weight: FontWeight.w700, color: HarfColors.plum);
    return ExploreScaffold(
      title: s.explore,
      trailing: LangToggle(lang: lang, onChanged: (v) => ref.read(exploreLangProvider.notifier).state = v),
      body: TileGrid(
        children: [
          ExploreTile(
            key: const ValueKey('hub-alphabet'),
            label: s.alphabet,
            glyph: lang == 'ur' ? sample : 'ABC',
            glyphStyle: lang == 'ur' ? glyphStyle.copyWith(height: 1.7) : glyphStyle,
            color: HarfColors.coral,
            onTap: () => context.push('/explore/abc/$lang'),
          ),
          ExploreTile(
            key: const ValueKey('hub-trace'),
            label: s.traceAll,
            emoji: '✍️',
            color: HarfColors.sky,
            onTap: () => context.push('/explore/trace/$lang/0'),
          ),
          ExploreTile(
            key: const ValueKey('hub-games'),
            label: s.games,
            emoji: '🃏',
            color: HarfColors.plum,
            onTap: () => context.push('/explore/games/$lang'),
          ),
          ExploreTile(
            key: const ValueKey('hub-tests'),
            label: s.tests,
            emoji: '🏅',
            color: HarfColors.berry,
            onTap: () => context.push('/explore/tests/$lang'),
          ),
          ExploreTile(
            key: const ValueKey('hub-spell'),
            label: s.spell,
            emoji: '✏️',
            color: HarfColors.leaf,
            onTap: () => context.push('/explore/spell/$lang'),
          ),
          ExploreTile(
            key: const ValueKey('hub-pairs'),
            label: s.pairs,
            glyph: 'cat · بلی',
            glyphStyle: contentStyle(
              'NotoNastaliqUrdu',
              30,
              weight: FontWeight.w700,
              color: HarfColors.plum,
            ).copyWith(height: 1.6),
            color: HarfColors.teal,
            onTap: () => context.push('/explore/pairs'),
          ),
          ExploreTile(
            key: const ValueKey('hub-deen'),
            label: s.deen,
            emoji: '🕌',
            color: HarfColors.leaf,
            onTap: () => context.push('/explore/deen'),
          ),
          ExploreTile(
            key: const ValueKey('hub-numbers'),
            label: s.numbers,
            glyph: lang == 'ur' ? '۱۲۳' : '123',
            glyphStyle: k.content(lang, 46, weight: FontWeight.w700, color: HarfColors.teal),
            color: const Color(0xFF5F3DC4),
            onTap: () => context.push('/explore/numbers/$lang'),
          ),
          ExploreTile(
            key: const ValueKey('hub-math'),
            label: s.mathTests,
            emoji: '➕',
            color: const Color(0xFFA61E4D),
            onTap: () => context.push('/explore/math/$lang'),
          ),
        ],
      ),
    );
  }
}

// =================================================================== alphabet

/// Every letter of the alphabet with its picture.
class AlphabetScreen extends ConsumerStatefulWidget {
  const AlphabetScreen({super.key, required this.lang});
  final String lang;

  @override
  ConsumerState<AlphabetScreen> createState() => _AlphabetScreenState();
}

class _AlphabetScreenState extends ConsumerState<AlphabetScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ExploreKit(ref).instruct(ExploreKit(ref).s.vTapLetter);
    });
  }

  @override
  Widget build(BuildContext context) {
    final k = ExploreKit(ref);
    final lang = widget.lang;
    final abc = k.alphabet(lang);
    return ExploreScaffold(
      title: lang == 'ur' ? 'حروفِ تہجی' : 'A to Z',
      body: Directionality(
        textDirection: k.dir(lang),
        child: TileGrid(
          columns: 3,
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
          children: [
            for (final a in abc)
              Chunky(
                key: ValueKey('abc-${a.id}'),
                onTap: () {
                  k.sayName(lang, a.letter);
                  context.push('/explore/letter/$lang/${a.index}');
                },
                semanticLabel: a.letter.name,
                color: HarfColors.tiles[a.index % HarfColors.tiles.length],
                lipColor: HarfColors.deep(HarfColors.tiles[a.index % HarfColors.tiles.length], 0.14),
                radius: 24,
                height: lang == 'ur' ? 136 : 124,
                padding: const EdgeInsets.all(6),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: FittedBox(
                        child: Text(
                          lang == 'en' ? '${a.upper} ${a.glyph}' : a.glyph,
                          textDirection: k.dir(lang),
                          style: k
                              .content(lang, 40, weight: FontWeight.w700)
                              .copyWith(height: lang == 'ur' ? 1.5 : 1.1),
                        ),
                      ),
                    ),
                    Pic(a.picture, size: 34),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One letter, big: its name, sound, pictures, ways to remember, and a board
/// to draw it on. Arrows go through the alphabet one letter at a time.
class LetterScreen extends ConsumerStatefulWidget {
  const LetterScreen({super.key, required this.lang, required this.index});
  final String lang;
  final int index;

  @override
  ConsumerState<LetterScreen> createState() => _LetterScreenState();
}

class _LetterScreenState extends ConsumerState<LetterScreen> {
  late int _i = widget.index;
  bool _guide = true;
  bool _traced = false;
  int _wiggle = 0;
  int _singToken = 0;

  ExploreKit get k => ExploreKit(ref);
  List<AbcItem> get abc => k.alphabet(widget.lang);
  AbcItem get item => abc[_i.clamp(0, abc.length - 1)];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _introduce());
  }

  Future<void> _introduce() async {
    if (!mounted) return;
    final a = item;
    await k.sayName(widget.lang, a.letter);
    if (!mounted || a != item) return;
    await k.saySound(widget.lang, a.letter);
    if (!mounted || a != item) return;
    await k.say(widget.lang, a.words.first.text, clipId: 'example-${a.id}');
  }

  void _go(int delta) {
    final n = _i + delta;
    if (n < 0 || n >= abc.length) return;
    _singToken++;
    setState(() {
      _i = n;
      _traced = false;
    });
    _introduce();
  }

  /// "A, ah ah, ant!": the name, the sound twice, then every picture word.
  Future<void> _sing() async {
    final token = ++_singToken;
    final a = item;
    setState(() => _wiggle++);
    final lang = widget.lang;
    final steps = <Future<void> Function()>[
      () => k.sayName(lang, a.letter),
      () => k.saySound(lang, a.letter),
      () => k.saySound(lang, a.letter),
      for (final w in a.words) () => k.say(lang, w.text),
    ];
    for (final step in steps) {
      if (!mounted || token != _singToken) return;
      await step();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = k.s;
    final lang = widget.lang;
    final a = item;
    final l = a.letter;
    final big = k
        .content(lang, 120, weight: FontWeight.w700, color: HarfColors.plum)
        .copyWith(height: lang == 'ur' ? 1.6 : 1.05);
    return ExploreScaffold(
      title: '${_i + 1} / ${abc.length}',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RoundButton(
            key: const ValueKey('letter-prev'),
            icon: Icons.chevron_left_rounded,
            onTap: _i > 0 ? () => _go(-1) : null,
            size: 56,
            label: s.previous,
          ),
          const SizedBox(width: 8),
          RoundButton(
            key: const ValueKey('letter-next'),
            icon: Icons.chevron_right_rounded,
            onTap: _i < abc.length - 1 ? () => _go(1) : null,
            size: 56,
            color: HarfColors.leaf,
            iconColor: Colors.white,
            label: s.next,
          ),
        ],
      ),
      body: ListView(
        key: ValueKey('letter-${a.id}'),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          // The letter itself, tap to hear it.
          HarfCard(
            child: Column(
              children: [
                Shake(
                  trigger: _wiggle,
                  child: Bouncy(
                    onTap: () {
                      setState(() => _wiggle++);
                      k.sayName(lang, l);
                    },
                    semanticLabel: l.name,
                    child: Text(
                      lang == 'en' ? '${a.upper} ${a.glyph}' : a.glyph,
                      textDirection: k.dir(lang),
                      style: big,
                    ),
                  ),
                ),
                Text(
                  l.name,
                  textDirection: k.dir(lang),
                  style: k.content(lang, 26, color: HarfColors.inkSoft),
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    HarfButton(
                      key: const ValueKey('letter-name'),
                      label: s.name,
                      icon: Icons.record_voice_over_rounded,
                      kind: HarfButtonKind.listen,
                      onTap: () => k.sayName(lang, l),
                    ),
                    HarfButton(
                      key: const ValueKey('letter-sound'),
                      label: '${s.sound} ${l.sound}',
                      icon: Icons.volume_up_rounded,
                      kind: HarfButtonKind.listen,
                      onTap: () => k.saySound(lang, l),
                    ),
                    HarfButton(
                      key: const ValueKey('letter-sing'),
                      label: s.sing,
                      icon: Icons.music_note_rounded,
                      kind: HarfButtonKind.primary,
                      onTap: _sing,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Pictures: an animal and a thing for every letter.
          Text(
            s.startsWith(lang == 'en' ? a.upper : a.glyph),
            style: displayStyle(context, 22, weight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final w in a.words)
                Chunky(
                  onTap: () => k.say(lang, w.text),
                  semanticLabel: w.text,
                  color: Colors.white,
                  lipColor: HarfColors.line,
                  border: const BorderSide(color: HarfColors.line, width: 2),
                  radius: 24,
                  width: 112,
                  height: 140,
                  padding: const EdgeInsets.all(6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Pic(w.picture, size: 50),
                      const SizedBox(height: 4),
                      FittedBox(child: _highlighted(w.text, a, w.spot, lang)),
                      if (w.spot != LetterSpot.start)
                        Text(
                          w.spot == LetterSpot.end ? s.end : s.inside,
                          style: displayStyle(context, 12, color: HarfColors.inkSoft),
                        ),
                    ],
                  ),
                ),
            ],
          ),
          if (l.forms != null) ...[
            const SizedBox(height: 16),
            Text(s.shapesTip, style: displayStyle(context, 22, weight: FontWeight.w700)),
            const SizedBox(height: 8),
            HarfCard(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
              child: Wrap(
                alignment: WrapAlignment.spaceEvenly,
                spacing: 16,
                textDirection: TextDirection.rtl,
                children: [
                  for (final f in {l.forms!.isolated, l.forms!.initial, l.forms!.medial, l.forms!.finalForm})
                    if (f.isNotEmpty)
                      Text(f, style: k.content(lang, 44, weight: FontWeight.w700).copyWith(height: 1.7)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          // Ways to remember.
          Text(s.waysToRemember, style: displayStyle(context, 22, weight: FontWeight.w700)),
          const SizedBox(height: 8),
          HarfCard(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
            child: Column(
              children: [
                _tip('👀', s.lookTip, () {
                  setState(() => _wiggle++);
                  k.sayName(lang, l);
                }),
                _tip('👂', s.listenTip, _introduce),
                _tip('🎵', s.singTip, _sing),
                _tip('✍️', s.traceTip, () => k.instruct(_guide ? s.vTrace : s.vDrawAlone)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Draw it.
          Row(
            children: [
              Expanded(
                child: Text(s.trace, style: displayStyle(context, 22, weight: FontWeight.w700)),
              ),
              _GuideSwitch(
                guide: _guide,
                s: s.guide,
                alone: s.drawAlone,
                onChanged: (v) {
                  setState(() {
                    _guide = v;
                    _traced = false;
                  });
                  k.instruct(v ? s.vTrace : s.vDrawAlone);
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: ExploreTracePad(
              key: ValueKey('pad-${a.id}-$_guide'),
              letter: l,
              font: k.font(lang),
              dir: k.dir(lang),
              age: k.age,
              guide: _guide,
              size: 260,
              clearLabel: s.clear,
              checkLabel: s.check,
              onWrong: () {
                Fx.tryAgain(ref);
                k.instruct(s.vKeepGoing);
              },
              onDone: (_) {
                Fx.correct(ref);
                k.saySound(lang, l);
                setState(() => _traced = true);
              },
            ),
          ),
          if (_traced && _i < abc.length - 1) ...[
            const SizedBox(height: 14),
            Center(
              child: HarfButton(
                key: const ValueKey('letter-next-big'),
                label: s.next,
                icon: forwardIcon,
                kind: HarfButtonKind.go,
                onTap: () => _go(1),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// The word with this letter coloured, so the child sees where it sits.
  Widget _highlighted(String word, AbcItem a, LetterSpot spot, String lang) {
    final base = k.content(lang, 22, weight: FontWeight.w700);
    final hi = base.copyWith(color: HarfColors.coral);
    final g = a.glyph;
    // English capitals are shown small in words; match either case.
    final lower = word.toLowerCase();
    final at = switch (spot) {
      LetterSpot.start => lower.startsWith(g) ? 0 : -1,
      LetterSpot.end => lower.lastIndexOf(g),
      LetterSpot.inside => lower.indexOf(g, 1),
    };
    if (at < 0) return Text(word, textDirection: k.dir(lang), style: base);
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: word.substring(0, at), style: base),
          TextSpan(text: word.substring(at, at + g.length), style: hi),
          TextSpan(text: word.substring(at + g.length), style: base),
        ],
      ),
      textDirection: k.dir(lang),
    );
  }

  Widget _tip(String emoji, String text, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: ConstrainedBox(
      constraints: const BoxConstraints(minHeight: kChildTapTarget),
      child: Row(
        children: [
          Pic(emoji, size: 28),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: displayStyle(context, 18))),
          const Icon(Icons.play_circle_fill_rounded, color: HarfColors.sky, size: 32),
        ],
      ),
    ),
  );
}

class _GuideSwitch extends StatelessWidget {
  const _GuideSwitch({required this.guide, required this.s, required this.alone, required this.onChanged});
  final bool guide;
  final String s;
  final String alone;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      HarfChip(
        key: const ValueKey('guide-on'),
        selected: guide,
        accent: HarfColors.sky,
        onTap: () => onChanged(true),
        child: Text(s, style: displayStyle(context, 15)),
      ),
      const SizedBox(width: 6),
      HarfChip(
        key: const ValueKey('guide-off'),
        selected: !guide,
        accent: HarfColors.plum,
        onTap: () => onChanged(false),
        child: Text(alone, style: displayStyle(context, 15)),
      ),
    ],
  );
}

// =================================================================== trace one by one

/// Draw every letter (or number) in order, one after another.
/// [set] is 'en', 'ur', 'num-en' or 'num-ur'.
class TraceSeriesScreen extends ConsumerStatefulWidget {
  const TraceSeriesScreen({super.key, required this.set, required this.index});
  final String set;
  final int index;

  @override
  ConsumerState<TraceSeriesScreen> createState() => _TraceSeriesScreenState();
}

class _TraceSeriesScreenState extends ConsumerState<TraceSeriesScreen> {
  late int _i = widget.index;
  bool _guide = true;
  int _burst = 0;

  ExploreKit get k => ExploreKit(ref);
  bool get isNumbers => widget.set.startsWith('num-');
  String get lang => isNumbers ? widget.set.substring(4) : widget.set;
  int get length => isNumbers ? numbers.length : k.alphabet(lang).length;

  Letter letterAt(int i) => isNumbers ? numberLetter(numbers[i], lang) : k.alphabet(lang)[i].letter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _announce());
  }

  Future<void> _announce() async {
    if (!mounted) return;
    final i = _i;
    await k.instruct(isNumbers ? k.s.vTraceNumber : (_guide ? k.s.vTrace : k.s.vDrawAlone));
    if (!mounted || i != _i) return;
    if (isNumbers) {
      await k.sayNumber(lang, numbers[i]);
    } else {
      await k.sayName(lang, letterAt(i));
    }
  }

  void _go(int delta) {
    final n = (_i + delta).clamp(0, length - 1);
    if (n == _i) return;
    setState(() => _i = n);
    if (isNumbers) {
      k.sayNumber(lang, numbers[n]);
    } else {
      k.sayName(lang, letterAt(n));
    }
  }

  void _done(int stars) {
    Fx.correct(ref);
    setState(() => _burst++);
    final i = _i;
    if (isNumbers) {
      k.sayNumber(lang, numbers[i]);
    } else {
      k.saySound(lang, letterAt(i));
    }
    Future<void>.delayed(const Duration(milliseconds: 1600), () {
      if (!mounted || i != _i) return;
      if (_i < length - 1) {
        _go(1);
      } else {
        Fx.success(ref);
        k.instruct(k.s.vWellDone);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = k.s;
    final l = letterAt(_i);
    final picture = isNumbers ? null : k.alphabet(lang)[_i];
    return ExploreScaffold(
      title: '${s.traceAll}  ${_i + 1}/$length',
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 6,
                  children: [
                    LangSetToggle(set: widget.set, onChanged: (v) => context.pushReplacement('/explore/trace/$v/0')),
                    if (!isNumbers)
                      _GuideSwitch(
                        guide: _guide,
                        s: s.guide,
                        alone: s.drawAlone,
                        onChanged: (v) {
                          setState(() => _guide = v);
                          k.instruct(v ? s.vTrace : s.vDrawAlone);
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 78,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (picture != null) ...[
                      Pic(picture.picture, size: 48),
                      const SizedBox(width: 10),
                      Text(
                        picture.words.first.text,
                        textDirection: k.dir(lang),
                        style: k.content(lang, 26, weight: FontWeight.w700).copyWith(height: lang == 'ur' ? 1.8 : 1.2),
                      ),
                    ] else
                      SizedBox(
                        width: 320,
                        child: CountPictures(thing: numbers[_i].thing, count: min(_i, 20), size: 22),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ExploreTracePad(
                      key: ValueKey('series-${widget.set}-$_i-$_guide'),
                      letter: l,
                      font: isNumbers ? (lang == 'ur' ? 'NotoNastaliqUrdu' : 'Andika') : k.font(lang),
                      dir: isNumbers ? TextDirection.ltr : k.dir(lang),
                      age: k.age,
                      guide: isNumbers || _guide,
                      clearLabel: s.clear,
                      checkLabel: s.check,
                      onWrong: () => Fx.tryAgain(ref),
                      onDone: _done,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    RoundButton(
                      key: const ValueKey('series-prev'),
                      icon: Icons.chevron_left_rounded,
                      onTap: _i > 0 ? () => _go(-1) : null,
                      size: 60,
                      label: s.previous,
                    ),
                    SpeakerButton(onTap: _announce, size: 64, label: s.sound),
                    RoundButton(
                      key: const ValueKey('series-next'),
                      icon: Icons.chevron_right_rounded,
                      onTap: _i < length - 1 ? () => _go(1) : null,
                      size: 60,
                      color: HarfColors.leaf,
                      iconColor: Colors.white,
                      label: s.next,
                    ),
                  ],
                ),
              ),
            ],
          ),
          Positioned.fill(
            child: IgnorePointer(child: Confetti(burst: _burst)),
          ),
        ],
      ),
    );
  }
}

/// Switch between the four tracing sets: ABC, اردو, 123, ۱۲۳.
class LangSetToggle extends StatelessWidget {
  const LangSetToggle({super.key, required this.set, required this.onChanged});
  final String set;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    children: [
      for (final (code, label, font) in const [
        ('en', 'ABC', 'Fredoka'),
        ('ur', 'اب', 'NotoNastaliqUrdu'),
        ('num-en', '123', 'Fredoka'),
        ('num-ur', '۱۲۳', 'NotoNastaliqUrdu'),
      ])
        HarfChip(
          key: ValueKey('set-$code'),
          selected: set == code,
          onTap: () => onChanged(code),
          child: Text(label, style: contentStyle(font, 15, weight: FontWeight.w700).copyWith(height: 1.3)),
        ),
    ],
  );
}

// =================================================================== games

class GamesScreen extends ConsumerWidget {
  const GamesScreen({super.key, required this.lang});
  final String lang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ExploreKit(ref);
    ref.watch(exploreScoresProvider);
    final scores = ref.read(exploreScoresProvider.notifier);
    return ExploreScaffold(
      title: k.s.games,
      body: TileGrid(
        children: [
          for (final (i, g) in MemoryGame.values.indexed)
            ExploreTile(
              key: ValueKey('game-${g.name}'),
              label: memoryGameName(k, g, lang),
              emoji: memoryGameEmoji(g),
              color: HarfColors.tiles[i % HarfColors.tiles.length],
              height: 160,
              footer: StarRow(scores.best('game-$lang-${g.name}', 0), size: 20),
              onTap: () => context.push('/explore/game/$lang/${g.name}'),
            ),
        ],
      ),
    );
  }
}

class MemoryGameScreen extends ConsumerWidget {
  const MemoryGameScreen({super.key, required this.lang, required this.game});
  final String lang;
  final String game;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ExploreKit(ref);
    final g = MemoryGame.values.firstWhere((v) => v.name == game, orElse: () => MemoryGame.match);
    if (g == MemoryGame.match) return MatchGameScreen(lang: lang);
    return QuizScreen(
      title: memoryGameName(k, g, lang),
      testId: 'game-$lang-${g.name}',
      level: 0,
      makeQuestions: (rnd) => memoryGame(k, lang, g, rnd),
    );
  }
}

/// Flip two cards: a letter and a picture whose word has that letter.
class MatchGameScreen extends ConsumerStatefulWidget {
  const MatchGameScreen({super.key, required this.lang});
  final String lang;

  @override
  ConsumerState<MatchGameScreen> createState() => _MatchGameScreenState();
}

class _MatchCard {
  _MatchCard(this.item, this.isPicture);
  final AbcItem item;
  final bool isPicture;
  bool open = false;
  bool matched = false;
}

class _MatchGameScreenState extends ConsumerState<MatchGameScreen> {
  ExploreKit get k => ExploreKit(ref);
  List<_MatchCard> _cards = [];
  final List<int> _open = [];
  int _moves = 0;
  int _burst = 0;
  bool _busy = false;
  bool _won = false;

  int get pairs => k.age <= 4 ? 4 : 6;

  @override
  void initState() {
    super.initState();
    _deal();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) k.instruct(k.s.vPairs);
    });
  }

  void _deal() {
    final rnd = Random();
    final abc = [...k.alphabet(widget.lang)]..shuffle(rnd);
    final picked = <AbcItem>[];
    for (final a in abc) {
      if (picked.length >= pairs) break;
      if (picked.any((p) => p.picture == a.picture)) continue;
      picked.add(a);
    }
    _cards = [
      for (final a in picked) ...[_MatchCard(a, false), _MatchCard(a, true)],
    ]..shuffle(rnd);
    _open.clear();
    _moves = 0;
    _won = false;
  }

  void _flip(int i) {
    final c = _cards[i];
    if (_busy || c.open || c.matched) return;
    Fx.tap(ref);
    setState(() {
      c.open = true;
      _open.add(i);
    });
    if (c.isPicture) {
      k.say(widget.lang, c.item.words.first.text);
    } else {
      k.sayName(widget.lang, c.item.letter);
    }
    if (_open.length < 2) return;
    _moves++;
    final a = _cards[_open[0]], b = _cards[_open[1]];
    if (a.item.id == b.item.id) {
      Fx.correct(ref);
      setState(() {
        a.matched = b.matched = true;
        _open.clear();
      });
      if (_cards.every((c) => c.matched)) {
        final stars = _moves <= pairs + 2 ? 3 : (_moves <= pairs * 2 ? 2 : 1);
        ref.read(exploreScoresProvider.notifier).record('game-${widget.lang}-match', 0, stars);
        Future<void>.delayed(const Duration(milliseconds: 600), () {
          if (!mounted) return;
          Fx.success(ref);
          k.instruct(k.s.vWellDone);
          setState(() {
            _won = true;
            _burst++;
          });
        });
      }
    } else {
      _busy = true;
      Future<void>.delayed(const Duration(milliseconds: 1100), () {
        if (!mounted) return;
        setState(() {
          a.open = b.open = false;
          _open.clear();
          _busy = false;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = widget.lang;
    return ExploreScaffold(
      title: k.s.gameMatch,
      trailing: RoundButton(icon: Icons.replay_rounded, onTap: () => setState(_deal), size: 56, label: k.s.playAgain),
      body: Stack(
        children: [
          TileGrid(
            columns: 3,
            children: [
              for (final (i, c) in _cards.indexed)
                AnimatedSwitcher(
                  duration: HarfMotion.of(context, const Duration(milliseconds: 250)),
                  transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                  child: Chunky(
                    key: ValueKey('card-$i-${c.open || c.matched}'),
                    onTap: () => _flip(i),
                    sound: false,
                    semanticLabel: c.open || c.matched ? c.item.letter.name : '?',
                    color: c.matched ? HarfColors.leafLight : (c.open ? Colors.white : HarfColors.plum),
                    lipColor: c.matched ? HarfColors.leaf : (c.open ? HarfColors.line : HarfColors.plumDeep),
                    radius: 22,
                    height: 110,
                    child: c.open || c.matched
                        ? (c.isPicture
                              ? Pic(c.item.picture, size: 54)
                              : FittedBox(
                                  child: Text(
                                    c.item.glyph,
                                    textDirection: k.dir(lang),
                                    style: k
                                        .content(lang, 56, weight: FontWeight.w700)
                                        .copyWith(height: lang == 'ur' ? 1.6 : 1.1),
                                  ),
                                ))
                        : const Text('⭐', style: TextStyle(fontSize: 36)),
                  ),
                ),
            ],
          ),
          if (_won)
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: HarfCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StarRow(_moves <= pairs + 2 ? 3 : (_moves <= pairs * 2 ? 2 : 1), size: 48),
                      const SizedBox(height: 10),
                      HarfButton(
                        key: const ValueKey('match-again'),
                        label: k.s.playAgain,
                        icon: Icons.replay_rounded,
                        kind: HarfButtonKind.go,
                        onTap: () => setState(_deal),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          Positioned.fill(
            child: IgnorePointer(child: Confetti(burst: _burst, big: true)),
          ),
        ],
      ),
    );
  }
}

// =================================================================== levels

/// A ladder of levels with the stars earned so far. Level n opens once
/// level n-1 has at least one star.
class _LevelsScreen extends ConsumerWidget {
  const _LevelsScreen({required this.title, required this.testId, required this.names, required this.route});
  final String title;
  final String testId;
  final List<String> names;
  final String Function(int level) route;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(exploreScoresProvider);
    final scores = ref.read(exploreScoresProvider.notifier);
    final k = ExploreKit(ref);
    return ExploreScaffold(
      title: title,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          for (var lv = 1; lv <= names.length; lv++)
            () {
              final open = lv == 1 || scores.best(testId, lv - 1) > 0;
              final color = HarfColors.tiles[(lv - 1) % HarfColors.tiles.length];
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Chunky(
                  key: ValueKey('level-$lv'),
                  onTap: open ? () => context.push(route(lv)) : null,
                  semanticLabel: '${k.s.level(lv)} ${names[lv - 1]}',
                  color: open ? color : HarfColors.locked,
                  lipColor: HarfColors.deep(open ? color : HarfColors.locked, 0.14),
                  height: 92,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: Colors.white,
                        child: open
                            ? Text('$lv', style: displayStyle(context, 26, weight: FontWeight.w700))
                            : const Icon(Icons.lock_rounded, color: HarfColors.inkSoft),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              k.s.level(lv),
                              style: displayStyle(context, 15, color: open ? Colors.white : HarfColors.inkSoft),
                            ),
                            Text(
                              names[lv - 1],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: displayStyle(
                                context,
                                21,
                                weight: FontWeight.w700,
                                color: open ? Colors.white : HarfColors.ink,
                              ),
                            ),
                          ],
                        ),
                      ),
                      StarRow(scores.best(testId, lv), size: 24),
                    ],
                  ),
                ),
              );
            }(),
        ],
      ),
    );
  }
}

class TestsScreen extends ConsumerWidget {
  const TestsScreen({super.key, required this.lang});
  final String lang;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ExploreKit(ref);
    return _LevelsScreen(
      title: '${k.s.tests} · ${lang == 'ur' ? 'اردو' : 'ABC'}',
      testId: 'abc-$lang',
      names: letterLevelNames(k),
      route: (lv) => '/explore/test/$lang/$lv',
    );
  }
}

class LetterTestScreen extends ConsumerWidget {
  const LetterTestScreen({super.key, required this.lang, required this.level});
  final String lang;
  final int level;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ExploreKit(ref);
    final names = letterLevelNames(k);
    final lv = level.clamp(1, names.length);
    return QuizScreen(
      key: ValueKey('abc-$lang-$lv'),
      title: '${k.s.level(lv)} · ${names[lv - 1]}',
      testId: 'abc-$lang',
      level: lv,
      makeQuestions: (rnd) => letterTest(k, lang, lv, rnd),
      onNextLevel: lv < names.length ? () => context.pushReplacement('/explore/test/$lang/${lv + 1}') : null,
    );
  }
}

class MathLevelsScreen extends ConsumerWidget {
  const MathLevelsScreen({super.key, required this.lang});
  final String lang;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ExploreKit(ref);
    return _LevelsScreen(
      title: k.s.mathTests,
      testId: 'math-$lang',
      names: mathLevelNames(k),
      route: (lv) => '/explore/mathtest/$lang/$lv',
    );
  }
}

class MathTestScreen extends ConsumerWidget {
  const MathTestScreen({super.key, required this.lang, required this.level});
  final String lang;
  final int level;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ExploreKit(ref);
    final names = mathLevelNames(k);
    final lv = level.clamp(1, names.length);
    return QuizScreen(
      key: ValueKey('math-$lang-$lv'),
      title: '${k.s.level(lv)} · ${names[lv - 1]}',
      testId: 'math-$lang',
      level: lv,
      makeQuestions: (rnd) => mathTest(k, lang, lv, rnd),
      onNextLevel: lv < names.length ? () => context.pushReplacement('/explore/mathtest/$lang/${lv + 1}') : null,
    );
  }
}

// =================================================================== numbers

class NumbersScreen extends ConsumerWidget {
  const NumbersScreen({super.key, required this.lang});
  final String lang;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ExploreKit(ref);
    return ExploreScaffold(
      title: k.s.numbers,
      trailing: HarfButton(
        key: const ValueKey('numbers-trace'),
        label: k.s.trace,
        icon: Icons.draw_rounded,
        kind: HarfButtonKind.listen,
        onTap: () => context.push('/explore/trace/num-$lang/0'),
      ),
      body: TileGrid(
        columns: 3,
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
        children: [
          for (final n in numbers)
            Chunky(
              key: ValueKey('num-${n.value}'),
              onTap: () {
                k.sayNumber(lang, n);
                context.push('/explore/number/$lang/${n.value}');
              },
              semanticLabel: n.name(lang),
              color: HarfColors.tiles[n.value % HarfColors.tiles.length],
              lipColor: HarfColors.deep(HarfColors.tiles[n.value % HarfColors.tiles.length], 0.14),
              radius: 24,
              height: 112,
              padding: const EdgeInsets.all(6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    n.digits(lang),
                    style: k.content(lang, 40, weight: FontWeight.w700).copyWith(height: lang == 'ur' ? 1.5 : 1.1),
                  ),
                  Pic(n.thing, size: 26),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One number: hear it, count the pictures aloud, draw it.
class NumberScreen extends ConsumerStatefulWidget {
  const NumberScreen({super.key, required this.lang, required this.value});
  final String lang;
  final int value;

  @override
  ConsumerState<NumberScreen> createState() => _NumberScreenState();
}

class _NumberScreenState extends ConsumerState<NumberScreen> {
  late int _v = widget.value.clamp(0, numbers.length - 1);
  int _counting = -1;
  int _token = 0;

  ExploreKit get k => ExploreKit(ref);
  NumberItem get n => numbers[_v];

  Future<void> _countAloud() async {
    final token = ++_token;
    final lang = widget.lang;
    for (var i = 1; i <= n.value; i++) {
      if (!mounted || token != _token) return;
      setState(() => _counting = i - 1);
      await k.sayNumber(lang, numbers[i]);
      await Future<void>.delayed(const Duration(milliseconds: 150));
    }
    if (!mounted || token != _token) return;
    setState(() => _counting = -1);
    await k.say(lang, '${n.name(lang)} ${n.thingName(lang)}');
  }

  void _go(int d) {
    final v = (_v + d).clamp(0, numbers.length - 1);
    if (v == _v) return;
    _token++;
    setState(() {
      _v = v;
      _counting = -1;
    });
    k.sayNumber(widget.lang, numbers[v]);
  }

  @override
  Widget build(BuildContext context) {
    final s = k.s;
    final lang = widget.lang;
    return ExploreScaffold(
      title: s.numbers,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RoundButton(
            icon: Icons.chevron_left_rounded,
            onTap: _v > 0 ? () => _go(-1) : null,
            size: 56,
            label: s.previous,
          ),
          const SizedBox(width: 8),
          RoundButton(
            key: const ValueKey('number-next'),
            icon: Icons.chevron_right_rounded,
            onTap: _v < numbers.length - 1 ? () => _go(1) : null,
            size: 56,
            color: HarfColors.leaf,
            iconColor: Colors.white,
            label: s.next,
          ),
        ],
      ),
      body: ListView(
        key: ValueKey('number-$_v'),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          HarfCard(
            child: Column(
              children: [
                Bouncy(
                  onTap: () => k.sayNumber(lang, n),
                  semanticLabel: n.name(lang),
                  child: Text(
                    n.digits(lang),
                    style: k
                        .content(lang, 110, weight: FontWeight.w700, color: HarfColors.teal)
                        .copyWith(height: lang == 'ur' ? 1.5 : 1.05),
                  ),
                ),
                Text(
                  n.name(lang),
                  textDirection: k.dir(lang),
                  style: k.content(lang, 30, color: HarfColors.inkSoft),
                ),
                if (lang == 'ur')
                  Text('${n.value} · ${n.en}', style: displayStyle(context, 16, color: HarfColors.inkSoft))
                else
                  Text(
                    '${n.digits('ur')} · ${n.ur}',
                    style: contentStyle('NotoNastaliqUrdu', 16, color: HarfColors.inkSoft),
                  ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    HarfButton(
                      key: const ValueKey('number-say'),
                      label: s.sound,
                      icon: Icons.volume_up_rounded,
                      kind: HarfButtonKind.listen,
                      onTap: () => k.sayNumber(lang, n),
                    ),
                    if (n.value > 0)
                      HarfButton(
                        key: const ValueKey('number-count'),
                        label: s.countWithMe,
                        icon: Icons.touch_app_rounded,
                        kind: HarfButtonKind.primary,
                        onTap: _countAloud,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          HarfCard(
            child: n.value == 0
                ? Column(
                    children: [
                      Pic(n.thing, size: 64),
                      Text(n.thingName(lang), textDirection: k.dir(lang), style: k.content(lang, 22)),
                    ],
                  )
                : CountPictures(thing: n.thing, count: n.value, size: 38, highlight: _counting),
          ),
          const SizedBox(height: 16),
          Text(s.trace, style: displayStyle(context, 22, weight: FontWeight.w700)),
          const SizedBox(height: 8),
          Center(
            child: ExploreTracePad(
              key: ValueKey('numpad-$lang-$_v'),
              letter: numberLetter(n, lang),
              font: lang == 'ur' ? 'NotoNastaliqUrdu' : 'Andika',
              dir: TextDirection.ltr,
              age: k.age,
              size: 240,
              clearLabel: s.clear,
              checkLabel: s.check,
              onWrong: () => Fx.tryAgain(ref),
              onDone: (_) {
                Fx.correct(ref);
                k.sayNumber(lang, n);
              },
            ),
          ),
        ],
      ),
    );
  }
}
