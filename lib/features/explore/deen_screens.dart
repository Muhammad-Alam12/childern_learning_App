import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/feedback.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/bouncy.dart';
import '../../widgets/common.dart';
import '../../widgets/ui/components.dart';
import 'deen_data.dart';
import 'explore_kit.dart';
import 'quiz.dart';
import 'quran_data.dart';

// =================================================================== sect setting

/// The family's choice, Sunni or Shia, kept on the phone. Null until chosen.
class DeenSect extends Notifier<String?> {
  static const prefsKey = 'harf.deen.sect';

  @override
  String? build() {
    try {
      return ref.read(progressStoreProvider).prefs.getString(prefsKey);
    } catch (_) {
      return null;
    }
  }

  void set(String sect) {
    state = sect;
    try {
      ref.read(progressStoreProvider).prefs.setString(prefsKey, sect);
    } catch (_) {}
  }
}

final deenSectProvider = NotifierProvider<DeenSect, String?>(DeenSect.new);

String _sect(WidgetRef ref) => ref.watch(deenSectProvider) ?? sunni;

TextStyle arabicStyle(double size, {Color color = HarfColors.ink}) =>
    contentStyle('NotoNaskhArabic', size, color: color, weight: FontWeight.w700).copyWith(height: 1.9);

/// Sunni / Shia switch for the top bar.
class SectToggle extends ConsumerWidget {
  const SectToggle({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ExploreKit(ref);
    final sect = ref.watch(deenSectProvider);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (id, label) in [(sunni, k.s.sunni), (shia, k.s.shia)])
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 6),
            child: HarfChip(
              key: ValueKey('sect-$id'),
              selected: sect == id,
              semanticLabel: label,
              accent: HarfColors.leaf,
              onTap: () => ref.read(deenSectProvider.notifier).set(id),
              child: Text(label, style: displayStyle(context, 16, weight: FontWeight.w700)),
            ),
          ),
      ],
    );
  }
}

// =================================================================== hub

class DeenHubScreen extends ConsumerWidget {
  const DeenHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ExploreKit(ref);
    final s = k.s;
    final chosen = ref.watch(deenSectProvider);
    if (chosen == null) {
      return ExploreScaffold(
        title: s.deen,
        color: HarfColors.mint,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Pic('🕌', size: 96),
                const SizedBox(height: 12),
                Text(
                  s.chooseSect,
                  textAlign: TextAlign.center,
                  style: displayStyle(context, 26, weight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  s.sectHint,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: HarfColors.inkSoft),
                ),
                const SizedBox(height: 24),
                for (final (id, label, color) in [(sunni, s.sunni, HarfColors.leaf), (shia, s.shia, HarfColors.teal)])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Chunky(
                      key: ValueKey('choose-$id'),
                      semanticLabel: label,
                      color: color,
                      radius: 26,
                      height: 76,
                      width: 260,
                      onTap: () => ref.read(deenSectProvider.notifier).set(id),
                      child: Text(
                        label,
                        style: displayStyle(context, 28, weight: FontWeight.w700, color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
    }

    ExploreTile tile(String id, String label, String emoji, Color color, String route) => ExploreTile(
      key: ValueKey('deen-$id'),
      label: label,
      emoji: emoji,
      color: color,
      onTap: () => context.push(route),
    );

    return ExploreScaffold(
      title: s.deen,
      color: HarfColors.mint,
      trailing: const SectToggle(),
      body: TileGrid(
        children: [
          ExploreTile(
            key: const ValueKey('deen-kalima'),
            label: s.kalima,
            glyph: 'لَا إِلٰهَ إِلَّا اللّٰهُ',
            glyphStyle: arabicStyle(24, color: Colors.white),
            color: HarfColors.leaf,
            onTap: () => context.push('/explore/deen/t/kalima'),
          ),
          tile('pillars', s.pillars, '🕋', HarfColors.plum, '/explore/deen/t/pillars'),
          tile('wudu', s.wudu, '💧', HarfColors.sky, '/explore/deen/t/wudu'),
          tile('wudugame', s.wuduGame, '🚿', HarfColors.teal, '/explore/deen/wudu-game'),
          tile('namaz', s.namaz, '🕌', HarfColors.coral, '/explore/deen/t/namaz'),
          tile('duas', s.duas, '🙏', HarfColors.berry, '/explore/deen/t/duas'),
          tile('surahs', s.surahs, '📖', const Color(0xFF5F3DC4), '/explore/deen/surahs'),
          tile('names', s.names, '✨', const Color(0xFFA61E4D), '/explore/deen/t/names'),
          ExploreTile(
            key: const ValueKey('deen-qaida'),
            label: s.qaida,
            glyph: 'بَ بِ بُ',
            glyphStyle: arabicStyle(32, color: Colors.white),
            color: HarfColors.leaf,
            onTap: () => context.push('/explore/deen/qaida'),
          ),
          tile('people', s.people, '🌟', HarfColors.teal, '/explore/deen/t/people'),
          tile('adab', s.adab, '❤️', HarfColors.sky, '/explore/deen/t/adab'),
          tile('months', s.months, '🌙', HarfColors.plum, '/explore/deen/t/months'),
          tile('quiz', s.deenQuiz, '🏅', HarfColors.coral, '/explore/deen/quiz'),
        ],
      ),
    );
  }
}

// =================================================================== cards

/// A list of cards for one topic. Tap the speaker to hear the meaning.
class DeenTopicScreen extends ConsumerWidget {
  const DeenTopicScreen({super.key, required this.topic});
  final String topic;

  String _title(ExploreKit k) => switch (topic) {
    'kalima' => k.s.kalima,
    'pillars' => k.s.pillars,
    'wudu' => k.s.wudu,
    'namaz' => k.s.namaz,
    'duas' => k.s.duas,
    'surahs' => k.s.surahs,
    'names' => k.s.names,
    'adab' => k.s.adab,
    'months' => k.s.months,
    'people' => k.s.people,
    _ => k.s.deen,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ExploreKit(ref);
    final sect = _sect(ref);
    final sections = topicSections(topic, sect);
    final numbered = topic == 'wudu';
    return ExploreScaffold(
      title: _title(k),
      color: HarfColors.mint,
      trailing:
          topic == 'kalima' ||
              topic == 'pillars' ||
              topic == 'wudu' ||
              topic == 'namaz' ||
              topic == 'months' ||
              topic == 'people'
          ? const SectToggle()
          : null,
      body: ListView(
        key: ValueKey('deen-list-$topic-$sect'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          for (final sec in sections) ...[
            if (sec.title(k.ui).isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
                child: Text(sec.title(k.ui), style: displayStyle(context, 22, weight: FontWeight.w700)),
              ),
            for (final (i, c) in sec.cards.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: DeenCardView(card: c, number: numbered ? i + 1 : null),
              ),
          ],
        ],
      ),
    );
  }
}

class DeenCardView extends ConsumerWidget {
  const DeenCardView({super.key, required this.card, this.number});
  final DeenCard card;
  final int? number;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ExploreKit(ref);
    final ui = k.ui;
    final title = card.title(ui);
    final uiDir = ui == 'en' ? TextDirection.ltr : TextDirection.rtl;
    final meaningFont = ui == 'ur' ? 'NotoNastaliqUrdu' : 'Andika';
    final meaning = ui == 'ar' && card.arabic.isEmpty ? card.en : card.meaning(ui);
    return HarfCard(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (number != null)
                Container(
                  width: 40,
                  height: 40,
                  margin: const EdgeInsetsDirectional.only(end: 10),
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: HarfColors.leaf, shape: BoxShape.circle),
                  child: Text(
                    '$number',
                    style: displayStyle(context, 20, weight: FontWeight.w700, color: Colors.white),
                  ),
                ),
              if (card.emoji.isNotEmpty) Pic(card.emoji, size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  textDirection: uiDir,
                  style: displayStyle(context, 22, weight: FontWeight.w700).copyWith(height: ui == 'ur' ? 1.7 : 1.2),
                ),
              ),
              RoundButton(
                key: ValueKey('deen-say-${card.en.hashCode}'),
                icon: Icons.volume_up_rounded,
                size: 56,
                color: HarfColors.sky,
                iconColor: Colors.white,
                label: k.s.deenListen,
                onTap: () => k.instruct(meaning),
              ),
            ],
          ),
          if (card.arabic.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              card.arabic,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              style: arabicStyle(card.arabic.length > 60 ? 26 : 32, color: HarfColors.plumDeep),
            ),
          ],
          if (card.translit.isNotEmpty && ui == 'en')
            Text(
              card.translit,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic, color: HarfColors.inkSoft),
            ),
          const SizedBox(height: 6),
          Text(
            meaning,
            textAlign: card.arabic.isNotEmpty ? TextAlign.center : TextAlign.start,
            textDirection: ui == 'ar' && card.arabic.isEmpty ? TextDirection.ltr : uiDir,
            style: contentStyle(meaningFont, 19, color: HarfColors.ink).copyWith(height: ui == 'ur' ? 1.9 : 1.35),
          ),
        ],
      ),
    );
  }
}

// =================================================================== qaida

/// Arabic letters: tap one to hear it with zabar, zer and pesh.
class QaidaScreen extends ConsumerStatefulWidget {
  const QaidaScreen({super.key});
  @override
  ConsumerState<QaidaScreen> createState() => _QaidaScreenState();
}

class _QaidaScreenState extends ConsumerState<QaidaScreen> {
  late final k = ExploreKit(ref);
  int _i = 1;

  @override
  Widget build(BuildContext context) {
    final forms = harakatOf(_i);
    final (letter, name, _) = qaidaLetters[_i];
    final names = k.ui == 'ur' ? const ['زبر', 'زیر', 'پیش'] : const ['zabar', 'zer', 'pesh'];
    return ExploreScaffold(
      title: k.s.qaida,
      color: HarfColors.mint,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              k.s.qaidaHint,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: HarfColors.inkSoft),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: HarfCard(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
              child: Column(
                children: [
                  Chunky(
                    key: const ValueKey('qaida-letter'),
                    semanticLabel: name,
                    color: HarfColors.leaf,
                    radius: 28,
                    width: 120,
                    height: 120,
                    onTap: () => k.say('ar', letter),
                    child: Text(letter, style: arabicStyle(64, color: Colors.white).copyWith(height: 1.3)),
                  ),
                  const SizedBox(height: 4),
                  Text(name, style: displayStyle(context, 20, weight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    textDirection: TextDirection.rtl,
                    children: [
                      for (final (j, (glyph, sound)) in forms.indexed)
                        Column(
                          children: [
                            Chunky(
                              key: ValueKey('qaida-form-$j'),
                              semanticLabel: sound,
                              color: HarfColors.tiles[j + 1],
                              radius: 22,
                              width: 84,
                              height: 84,
                              onTap: () {
                                Fx.tap(ref);
                                k.say('ar', glyph);
                              },
                              child: Text(glyph, style: arabicStyle(42, color: Colors.white).copyWith(height: 1.4)),
                            ),
                            const SizedBox(height: 4),
                            Text(names[j], style: contentStyle(k.ui == 'ur' ? 'NotoNastaliqUrdu' : 'Andika', 16)),
                            Text(
                              sound,
                              style: displayStyle(context, 18, weight: FontWeight.w700, color: HarfColors.plum),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: GridView.count(
              crossAxisCount: 7,
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 20),
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              children: [
                for (final (j, (l, n, _)) in qaidaLetters.indexed)
                  Chunky(
                    key: ValueKey('qaida-$j'),
                    semanticLabel: n,
                    color: j == _i ? HarfColors.sun : Colors.white,
                    radius: 14,
                    padding: EdgeInsets.zero,
                    onTap: () {
                      setState(() => _i = j);
                      k.say('ar', l);
                    },
                    child: Text(l, style: arabicStyle(24).copyWith(height: 1.4)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =================================================================== wudu game

/// Put the steps of wudu in order: tap the next step from shuffled cards.
class WuduGameScreen extends ConsumerStatefulWidget {
  const WuduGameScreen({super.key, this.seed});
  final int? seed;
  @override
  ConsumerState<WuduGameScreen> createState() => _WuduGameScreenState();
}

class _WuduGameScreenState extends ConsumerState<WuduGameScreen> {
  late final k = ExploreKit(ref);
  late List<DeenCard> _steps;
  late List<int> _order;
  int _done = 0;
  int _mistakes = 0;
  int? _wrong;
  int _shake = 0;
  String? _forSect;

  void _deal(String sect) {
    _forSect = sect;
    _steps = wuduSteps(sect);
    _order = List.generate(_steps.length, (i) => i)..shuffle(Random(widget.seed));
    _done = 0;
    _mistakes = 0;
    _wrong = null;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) k.instruct(k.s.wuduGameHint);
    });
  }

  void _tap(int step) {
    if (step == _done) {
      Fx.correct(ref);
      k.instruct(_steps[step].meaning(k.ui == 'ur' ? 'ur' : 'en'));
      setState(() {
        _done++;
        _wrong = null;
      });
      if (_done == _steps.length) {
        final stars = _mistakes == 0 ? 3 : (_mistakes <= 2 ? 2 : 1);
        ref.read(exploreScoresProvider.notifier).record('wudu-$_forSect', 0, stars);
        Fx.success(ref);
        k.instruct(k.s.wuduDone);
      }
    } else if (step > _done) {
      Fx.tryAgain(ref);
      setState(() {
        _mistakes++;
        _wrong = step;
        _shake++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final sect = _sect(ref);
    if (_forSect != sect) _deal(sect);
    final finished = _done == _steps.length;
    final ui = k.ui == 'ur' ? 'ur' : 'en';
    return ExploreScaffold(
      title: k.s.wuduGame,
      color: HarfColors.skyLight,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: HarfProgressBar(value: _done / _steps.length),
          ),
          if (finished)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Pic('🕌', size: 96),
                    Text(
                      k.s.wuduDone,
                      textAlign: TextAlign.center,
                      style: displayStyle(context, 24, weight: FontWeight.w700),
                    ),
                    StarRow(_mistakes == 0 ? 3 : (_mistakes <= 2 ? 2 : 1), size: 52),
                    const SizedBox(height: 16),
                    HarfButton(
                      key: const ValueKey('wudu-again'),
                      label: k.s.playAgain,
                      icon: Icons.replay_rounded,
                      kind: HarfButtonKind.go,
                      onTap: () => setState(() => _deal(sect)),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                k.s.wuduGameHint,
                textAlign: TextAlign.center,
                style: displayStyle(context, 20, weight: FontWeight.w700),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  for (final step in _order)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Shake(
                        trigger: _wrong == step ? _shake : 0,
                        child: Chunky(
                          key: ValueKey('wudu-step-$step'),
                          semanticLabel: _steps[step].en,
                          color: step < _done ? HarfColors.leafLight : Colors.white,
                          border: BorderSide(color: step < _done ? HarfColors.leaf : HarfColors.line, width: 3),
                          radius: 22,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          alignment: AlignmentDirectional.centerStart,
                          onTap: step < _done ? null : () => _tap(step),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: step < _done ? HarfColors.leaf : HarfColors.locked,
                                  shape: BoxShape.circle,
                                ),
                                child: step < _done
                                    ? Text(
                                        '${step + 1}',
                                        style: displayStyle(context, 20, weight: FontWeight.w700, color: Colors.white),
                                      )
                                    : const Icon(Icons.question_mark_rounded, color: Colors.white),
                              ),
                              const SizedBox(width: 10),
                              Pic(_steps[step].emoji, size: 36),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _steps[step].title(ui),
                                  style: contentStyle(
                                    ui == 'ur' ? 'NotoNastaliqUrdu' : 'Andika',
                                    20,
                                    weight: FontWeight.w700,
                                  ).copyWith(height: ui == 'ur' ? 1.7 : 1.2),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// =================================================================== quiz

List<QuizQuestion> deenQuizQuestions(ExploreKit k, String sect, Random rnd, {int count = 8}) {
  final ui = k.ui == 'ur' ? 'ur' : 'en';
  final font = ui == 'ur' ? 'NotoNastaliqUrdu' : 'Fredoka';
  final qs = [...deenQuestions(sect)]..shuffle(rnd);
  return [
    for (final q in qs.take(count))
      () {
        final idx = List.generate(q.options.length, (i) => i)..shuffle(rnd);
        String label((String, String) o) => ui == 'ur' ? o.$2 : o.$1;
        final prompt = ui == 'ur' ? q.promptUr : q.promptEn;
        return QuizQuestion(
          prompt: prompt,
          display: (_) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              prompt,
              textAlign: TextAlign.center,
              textDirection: ui == 'ur' ? TextDirection.rtl : TextDirection.ltr,
              style: contentStyle(font, 26, weight: FontWeight.w700).copyWith(height: ui == 'ur' ? 1.8 : 1.25),
            ),
          ),
          options: [
            for (final i in idx)
              QuizOption(
                label: label(q.options[i]),
                build: (_) => Padding(
                  padding: const EdgeInsets.all(6),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label(q.options[i]),
                      textAlign: TextAlign.center,
                      style: contentStyle(
                        font,
                        26,
                        weight: FontWeight.w700,
                        color: HarfColors.plum,
                      ).copyWith(height: ui == 'ur' ? 1.8 : 1.2),
                    ),
                  ),
                ),
              ),
          ],
          correct: idx.indexOf(q.correct),
          optionSize: 110,
        );
      }(),
  ];
}

class DeenQuizScreen extends ConsumerWidget {
  const DeenQuizScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ExploreKit(ref);
    final sect = _sect(ref);
    return QuizScreen(
      title: k.s.deenQuiz,
      testId: 'deen-$sect',
      level: 0,
      makeQuestions: (rnd) => deenQuizQuestions(k, sect, rnd),
    );
  }
}

// =================================================================== sections with extras

/// The sections a topic page shows, including the extra duas and the
/// important people from quran_data.dart.
List<DeenSection> topicSections(String id, String sect) => switch (id) {
  'duas' => [
    DeenSection(titleEn: 'Daily duas', titleUr: 'روزانہ کی دعائیں', cards: deenTopic('duas', sect).single.cards),
    const DeenSection(titleEn: 'More duas', titleUr: 'مزید دعائیں', cards: moreDuas),
  ],
  'people' => [DeenSection(cards: importantPeople(sect))],
  _ => deenTopic(id, sect),
};

// =================================================================== qaida lessons

class QaidaLessonsScreen extends ConsumerWidget {
  const QaidaLessonsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ExploreKit(ref);
    final ui = k.ui == 'ur' ? 'ur' : 'en';
    final lessons = qaidaLessons();
    return ExploreScaffold(
      title: k.s.qaida,
      color: HarfColors.mint,
      body: TileGrid(
        children: [
          ExploreTile(
            key: const ValueKey('qaida-explore'),
            label: k.s.letterExplorer,
            glyph: 'بَ بِ بُ',
            glyphStyle: arabicStyle(30, color: Colors.white),
            color: HarfColors.leaf,
            onTap: () => context.push('/explore/deen/qaida/explore'),
          ),
          for (final (i, l) in lessons.indexed)
            ExploreTile(
              key: ValueKey('qaida-lesson-${l.id}'),
              label: l.title(ui),
              glyph: l.items.first.$1,
              glyphStyle: arabicStyle(30, color: Colors.white),
              color: HarfColors.tiles[i % HarfColors.tiles.length],
              onTap: () => context.push('/explore/deen/qaida/${l.id}'),
            ),
        ],
      ),
    );
  }
}

class QaidaLessonScreen extends ConsumerWidget {
  const QaidaLessonScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ExploreKit(ref);
    final ui = k.ui == 'ur' ? 'ur' : 'en';
    final lesson = qaidaLessons().firstWhere((l) => l.id == id, orElse: () => qaidaLessons().first);
    final wide = lesson.id == 'joined' || lesson.id == 'words';
    return ExploreScaffold(
      title: lesson.title(ui),
      color: HarfColors.mint,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 2, 18, 8),
            child: Text(
              lesson.hint(ui),
              textAlign: TextAlign.center,
              textDirection: ui == 'ur' ? TextDirection.rtl : TextDirection.ltr,
              style: contentStyle(
                ui == 'ur' ? 'NotoNastaliqUrdu' : 'Andika',
                18,
                color: HarfColors.inkSoft,
              ).copyWith(height: ui == 'ur' ? 1.8 : 1.3),
            ),
          ),
          Expanded(
            child: GridView.count(
              key: ValueKey('qaida-grid-$id'),
              crossAxisCount: wide ? 2 : 3,
              childAspectRatio: wide ? 1.6 : 1,
              padding: const EdgeInsets.fromLTRB(14, 4, 14, 24),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                for (final (i, (ar, sound)) in lesson.items.indexed)
                  Chunky(
                    key: ValueKey('qaida-item-$i'),
                    semanticLabel: sound,
                    color: Colors.white,
                    border: BorderSide(color: HarfColors.tiles[(i ~/ 3) % HarfColors.tiles.length], width: 3),
                    radius: 20,
                    padding: const EdgeInsets.all(4),
                    onTap: () {
                      Fx.tap(ref);
                      k.say('ar', ar.replaceAll('\u0640', '').replaceAll('  ', ' '));
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              ar,
                              textDirection: TextDirection.rtl,
                              style: arabicStyle(34, color: HarfColors.plumDeep).copyWith(height: 1.6),
                            ),
                          ),
                        ),
                        Text(sound, style: displayStyle(context, 15, color: HarfColors.inkSoft)),
                      ],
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

// =================================================================== surahs

class SurahListScreen extends ConsumerWidget {
  const SurahListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = ExploreKit(ref);
    final ui = k.ui == 'ur' ? 'ur' : 'en';
    return ExploreScaffold(
      title: k.s.surahs,
      color: HarfColors.mint,
      body: TileGrid(
        children: [
          for (final (i, sr) in surahs.indexed)
            ExploreTile(
              key: ValueKey('surah-${sr.number}'),
              label: sr.name(ui),
              glyph: sr.nameAr,
              glyphStyle: arabicStyle(26, color: Colors.white),
              color: HarfColors.tiles[i % HarfColors.tiles.length],
              footer: sr.hasWords ? Text(k.s.wordByWord, style: displayStyle(context, 14, color: Colors.white)) : null,
              onTap: () => context.push('/explore/deen/surah/${sr.number}'),
            ),
        ],
      ),
    );
  }
}

class SurahScreen extends ConsumerStatefulWidget {
  const SurahScreen({super.key, required this.number});
  final int number;
  @override
  ConsumerState<SurahScreen> createState() => _SurahScreenState();
}

class _SurahScreenState extends ConsumerState<SurahScreen> {
  late final k = ExploreKit(ref);
  (String, String, String)? _word;

  @override
  Widget build(BuildContext context) {
    final ui = k.ui == 'ur' ? 'ur' : 'en';
    final sr = surahs.firstWhere((s) => s.number == widget.number, orElse: () => surahs.first);
    final meaningFont = ui == 'ur' ? 'NotoNastaliqUrdu' : 'Andika';
    final dir = ui == 'ur' ? TextDirection.rtl : TextDirection.ltr;
    return ExploreScaffold(
      title: sr.name(ui),
      color: HarfColors.mint,
      body: Column(
        children: [
          if (sr.hasWords)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 6),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _word == null ? HarfColors.butter : HarfColors.sun,
                borderRadius: BorderRadius.circular(18),
              ),
              child: _word == null
                  ? Text(
                      k.s.tapWord,
                      key: const ValueKey('surah-word-hint'),
                      textAlign: TextAlign.center,
                      textDirection: dir,
                      style: contentStyle(meaningFont, 17).copyWith(height: ui == 'ur' ? 1.8 : 1.3),
                    )
                  : Row(
                      key: const ValueKey('surah-word-meaning'),
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _word!.$1,
                          textDirection: TextDirection.rtl,
                          style: arabicStyle(26, color: HarfColors.plumDeep),
                        ),
                        const SizedBox(width: 12),
                        Flexible(
                          child: Text(
                            ui == 'ur' ? _word!.$3 : _word!.$2,
                            textDirection: dir,
                            style: contentStyle(
                              meaningFont,
                              20,
                              weight: FontWeight.w700,
                            ).copyWith(height: ui == 'ur' ? 1.8 : 1.3),
                          ),
                        ),
                      ],
                    ),
            ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                for (final (i, a) in sr.ayat.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HarfCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (a.words.isEmpty)
                            Text(
                              a.arabic,
                              textAlign: TextAlign.center,
                              textDirection: TextDirection.rtl,
                              style: arabicStyle(28, color: HarfColors.plumDeep),
                            )
                          else
                            Wrap(
                              alignment: WrapAlignment.center,
                              textDirection: TextDirection.rtl,
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final (j, w) in a.words.indexed)
                                  Chunky(
                                    key: ValueKey('word-$i-$j'),
                                    semanticLabel: w.$2,
                                    color: _word == w ? HarfColors.sun : Colors.white,
                                    border: const BorderSide(color: HarfColors.line, width: 2),
                                    radius: 16,
                                    padding: const EdgeInsets.symmetric(horizontal: 10),
                                    onTap: () {
                                      Fx.tap(ref);
                                      setState(() => _word = w);
                                      k.instruct(ui == 'ur' ? w.$3 : w.$2);
                                    },
                                    child: Text(
                                      w.$1,
                                      textDirection: TextDirection.rtl,
                                      style: arabicStyle(26, color: HarfColors.plumDeep).copyWith(height: 1.7),
                                    ),
                                  ),
                              ],
                            ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  ui == 'ur' ? a.ur : a.en,
                                  textDirection: dir,
                                  style: contentStyle(meaningFont, 18).copyWith(height: ui == 'ur' ? 1.9 : 1.35),
                                ),
                              ),
                              RoundButton(
                                key: ValueKey('ayah-say-$i'),
                                icon: Icons.volume_up_rounded,
                                size: 56,
                                color: HarfColors.sky,
                                iconColor: Colors.white,
                                label: k.s.deenListen,
                                onTap: () => k.instruct(ui == 'ur' ? a.ur : a.en),
                              ),
                            ],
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
