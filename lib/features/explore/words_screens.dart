import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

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

// =================================================================== spell the word

/// See a picture, hear the word, then tap its letters in order to build it.
class SpellScreen extends ConsumerStatefulWidget {
  const SpellScreen({super.key, required this.lang});
  final String lang;

  @override
  ConsumerState<SpellScreen> createState() => _SpellScreenState();
}

class _Tile {
  _Tile(this.item, this.id);
  final AbcItem item;
  final int id;
  bool used = false;
}

class _SpellScreenState extends ConsumerState<SpellScreen> {
  static const rounds = 6;
  ExploreKit get k => ExploreKit(ref);
  final Random _rnd = Random();
  late List<SpellWord> _words;
  int _i = 0;
  int _filled = 0;
  int _mistakes = 0;
  int _shakeTile = -1;
  int _shake = 0;
  int _burst = 0;
  bool _finished = false;
  List<_Tile> _tiles = [];

  SpellWord get w => _words[_i];
  String get lang => widget.lang;

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  void _newGame() {
    final all = spellWords(k.alphabet(lang), lang)..shuffle(_rnd);
    // Short words first for the youngest.
    if (k.age <= 4) all.sort((a, b) => a.letters.length.compareTo(b.letters.length));
    _words = all.take(rounds).toList()..shuffle(_rnd);
    _i = 0;
    _mistakes = 0;
    _finished = false;
    _deal();
  }

  void _deal() {
    _filled = 0;
    final abc = k.alphabet(lang);
    final extra = k.age <= 4 ? 1 : 2;
    final pool = [...abc]..shuffle(_rnd);
    final distractors = pool.where((a) => !w.letters.any((l) => l.id == a.id)).take(extra);
    var id = 0;
    _tiles = [for (final l in w.letters) _Tile(l, id++), for (final d in distractors) _Tile(d, id++)]..shuffle(_rnd);
    WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
  }

  Future<void> _ask() async {
    if (!mounted || _words.isEmpty || _finished) return;
    final word = w;
    await k.instruct(k.s.vSpell);
    if (!mounted || word != w) return;
    await k.say(lang, word.text);
  }

  void _tap(_Tile t) {
    if (t.used || _filled >= w.letters.length) return;
    final want = w.letters[_filled];
    if (t.item.glyph == want.glyph) {
      Fx.correct(ref);
      k.saySound(lang, t.item.letter);
      setState(() {
        t.used = true;
        _filled++;
      });
      if (_filled == w.letters.length) {
        Future<void>.delayed(const Duration(milliseconds: 700), () async {
          if (!mounted) return;
          setState(() => _burst++);
          await k.say(lang, w.text);
          await Future<void>.delayed(const Duration(milliseconds: 600));
          if (!mounted) return;
          if (_i + 1 >= _words.length) {
            final stars = _mistakes <= 1 ? 3 : (_mistakes <= 4 ? 2 : 1);
            ref.read(exploreScoresProvider.notifier).record('spell-$lang', 0, stars);
            Fx.success(ref);
            k.instruct(k.s.vWellDone);
            setState(() => _finished = true);
          } else {
            setState(() => _i++);
            _deal();
          }
        });
      }
    } else {
      Fx.tryAgain(ref);
      setState(() {
        _mistakes++;
        _shakeTile = t.id;
        _shake++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = k.s;
    if (_words.isEmpty) return ExploreScaffold(title: s.spell, body: const SizedBox.shrink());
    final style = k.content(lang, 44, weight: FontWeight.w700).copyWith(height: lang == 'ur' ? 1.6 : 1.1);
    final built = w.letters.take(_filled).map((l) => l.glyph).join();
    return ExploreScaffold(
      title: s.spell,
      trailing: _finished
          ? null
          : RoundButton(
              icon: Icons.volume_up_rounded,
              onTap: _ask,
              size: 56,
              color: HarfColors.sky,
              iconColor: Colors.white,
              label: s.sound,
            ),
      body: Stack(
        children: [
          if (_finished)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Pic('🏆', size: 96),
                  StarRow(_mistakes <= 1 ? 3 : (_mistakes <= 4 ? 2 : 1), size: 56),
                  const SizedBox(height: 20),
                  HarfButton(
                    key: const ValueKey('spell-again'),
                    label: s.playAgain,
                    icon: Icons.replay_rounded,
                    kind: HarfButtonKind.go,
                    onTap: () => setState(_newGame),
                  ),
                ],
              ),
            )
          else
            Column(
              key: ValueKey('spell-$_i'),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                  child: HarfProgressBar(value: _i / _words.length),
                ),
                Expanded(
                  flex: 4,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Bouncy(
                          onTap: () => k.say(lang, w.text),
                          semanticLabel: w.text,
                          child: Pic(w.picture, size: 110),
                        ),
                        const SizedBox(height: 6),
                        // The word so far, joined as it is really written.
                        SizedBox(
                          height: 76,
                          child: Text(
                            built.isEmpty ? ' ' : built,
                            key: const ValueKey('spell-built'),
                            textDirection: k.dir(lang),
                            style: style.copyWith(color: HarfColors.plum),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // One slot per letter, in reading order.
                Directionality(
                  textDirection: k.dir(lang),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      for (var j = 0; j < w.letters.length; j++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 58,
                          height: 66,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: j < _filled ? HarfColors.leafLight : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: j == _filled ? HarfColors.sun : (j < _filled ? HarfColors.leaf : HarfColors.line),
                              width: 3,
                            ),
                          ),
                          child: j < _filled
                              ? FittedBox(
                                  child: Text(
                                    w.letters[j].glyph,
                                    style: k
                                        .content(lang, 34, weight: FontWeight.w700)
                                        .copyWith(height: lang == 'ur' ? 1.6 : 1.1),
                                  ),
                                )
                              : null,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Expanded(
                  flex: 4,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(12),
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final t in _tiles)
                          Shake(
                            trigger: t.id == _shakeTile ? _shake : 0,
                            child: AnimatedOpacity(
                              opacity: t.used ? 0.25 : 1,
                              duration: const Duration(milliseconds: 200),
                              child: Chunky(
                                key: ValueKey('tile-${t.id}'),
                                onTap: t.used ? null : () => _tap(t),
                                sound: false,
                                semanticLabel: t.item.letter.name,
                                color: HarfColors.tiles[t.id % HarfColors.tiles.length],
                                lipColor: HarfColors.deep(HarfColors.tiles[t.id % HarfColors.tiles.length], 0.14),
                                radius: 20,
                                width: 76,
                                height: 80,
                                child: FittedBox(
                                  child: Text(
                                    t.item.glyph,
                                    style: k
                                        .content(lang, 40, weight: FontWeight.w700, color: Colors.white)
                                        .copyWith(height: lang == 'ur' ? 1.6 : 1.1),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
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

// =================================================================== word pairs

/// The same things in English and Urdu: tap a card to hear both words, or
/// play the matching game.
class WordPairsScreen extends ConsumerWidget {
  const WordPairsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ExploreKit(ref);
    ref.watch(exploreScoresProvider);
    final best = ref.read(exploreScoresProvider.notifier).best('pairs', 0);
    return ExploreScaffold(
      title: k.s.pairs,
      trailing: HarfButton(
        key: const ValueKey('pairs-play'),
        label: k.s.play,
        icon: Icons.sports_esports_rounded,
        kind: HarfButtonKind.go,
        onTap: () => context.push('/explore/pairs/play'),
      ),
      body: Column(
        children: [
          if (best > 0) Padding(padding: const EdgeInsets.only(top: 4), child: StarRow(best, size: 26)),
          Expanded(
            child: TileGrid(
              columns: 2,
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
              children: [
                for (final (i, p) in wordPairs.indexed)
                  Chunky(
                    key: ValueKey('pair-${p.en}'),
                    onTap: () async {
                      await k.say('en', p.en);
                      await k.say('ur', p.ur);
                    },
                    semanticLabel: '${p.en} ${p.ur}',
                    color: Colors.white,
                    lipColor: HarfColors.deep(HarfColors.tiles[i % HarfColors.tiles.length], 0.05),
                    border: BorderSide(color: HarfColors.tiles[i % HarfColors.tiles.length], width: 3),
                    radius: 24,
                    height: 160,
                    padding: const EdgeInsets.all(8),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Pic(p.picture, size: 48),
                          Text(p.en, style: k.content('en', 22, weight: FontWeight.w700)),
                          Text(
                            p.ur,
                            textDirection: TextDirection.rtl,
                            style: k
                                .content('ur', 20, weight: FontWeight.w700, color: HarfColors.plum)
                                .copyWith(height: 1.6),
                          ),
                        ],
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

/// Alternating questions: hear an English word, pick the Urdu one; then the
/// other way round.
List<QuizQuestion> wordPairQuestions(ExploreKit k, Random rnd, {int count = 8}) {
  final targets = [...wordPairs]..shuffle(rnd);
  final n = choiceCount(k, 3);
  return [
    for (final (i, p) in targets.take(count).indexed)
      () {
        final toUrdu = i.isEven;
        final (opts, idx) = choicesFor(p, wordPairs, n, rnd, same: (a, b) => a.en == b.en);
        final from = toUrdu ? 'en' : 'ur';
        final to = toUrdu ? 'ur' : 'en';
        String word(WordPair x, String lang) => lang == 'ur' ? x.ur : x.en;
        return QuizQuestion(
          prompt: toUrdu ? k.s.vToUrdu : k.s.vToEnglish,
          speak: (k) => k.say(from, word(p, from)),
          display: (_) => Column(
            children: [
              Pic(p.picture, size: 100),
              Text(
                word(p, from),
                textDirection: k.dir(from),
                style: k.content(from, 34, weight: FontWeight.w700).copyWith(height: from == 'ur' ? 1.7 : 1.2),
              ),
            ],
          ),
          options: [
            for (final o in opts)
              QuizOption(
                label: word(o, to),
                build: (_) => Text(
                  word(o, to),
                  textDirection: k.dir(to),
                  style: k
                      .content(to, 30, weight: FontWeight.w700, color: HarfColors.plum)
                      .copyWith(height: to == 'ur' ? 1.7 : 1.2),
                ),
                speak: (k) => k.say(to, word(o, to)),
              ),
          ],
          correct: idx,
          optionSize: 130,
        );
      }(),
  ];
}

class WordPairsQuizScreen extends ConsumerWidget {
  const WordPairsQuizScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ExploreKit(ref);
    return QuizScreen(title: k.s.pairs, testId: 'pairs', level: 0, makeQuestions: (rnd) => wordPairQuestions(k, rnd));
  }
}
