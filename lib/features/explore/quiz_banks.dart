import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/common.dart';
import 'explore_data.dart';
import 'explore_kit.dart';
import 'quiz.dart';

/// Question makers for the letter tests, the memory games and the math games.

/// [n] distinct items from [pool] other than [answer], plus [answer], shuffled.
/// Returns the list and the answer's index.
(List<T>, int) choicesFor<T>(T answer, List<T> pool, int n, Random rnd, {bool Function(T a, T b)? same}) {
  final eq = same ?? (a, b) => a == b;
  final others = pool.where((p) => !eq(p, answer)).toList()..shuffle(rnd);
  final picks = <T>[answer];
  for (final o in others) {
    if (picks.length >= n) break;
    if (picks.any((p) => eq(p, o))) continue;
    picks.add(o);
  }
  picks.shuffle(rnd);
  return (picks, picks.indexWhere((p) => eq(p, answer)));
}

/// How many choices suit the child: 2 for the youngest, otherwise [n].
int choiceCount(ExploreKit k, int n) => k.age <= 4 ? max(2, n - 1) : n;

Widget _glyph(ExploreKit k, String lang, String text, {double size = 64, Color color = HarfColors.ink}) => Text(
  text,
  textDirection: k.dir(lang),
  style: k.content(lang, size, color: color, weight: FontWeight.w700).copyWith(height: lang == 'ur' ? 1.6 : 1.1),
);

QuizOption letterOption(ExploreKit k, String lang, AbcItem a, {bool upperToo = true}) => QuizOption(
  label: a.letter.name,
  build: (_) => _glyph(k, lang, upperToo ? a.display : a.glyph),
  speak: (k) => k.sayName(lang, a.letter),
);

QuizOption numberOption(ExploreKit k, String lang, int n) => QuizOption(
  label: '$n',
  build: (_) => _glyph(k, lang, numbers[n].digits(lang), size: 60, color: HarfColors.plum),
  speak: (k) => k.sayNumber(lang, numbers[n]),
);

Widget _bigPicture(String picture) => Pic(picture, size: 110);

// ------------------------------------------------------------ letter tests

/// Letter test levels, easiest first.
List<String> letterLevelNames(ExploreKit k) => [k.s.lvListen, k.s.lvPicture, k.s.lvSound, k.s.lvMissing, k.s.lvDraw];

List<QuizQuestion> letterTest(ExploreKit k, String lang, int level, Random rnd) => switch (level) {
  1 => _listenAndFind(k, lang, rnd, 8, choiceCount(k, 3)),
  2 => _pictureToLetter(k, lang, rnd, 8, choiceCount(k, 3)),
  3 => _soundToLetter(k, lang, rnd, 8, choiceCount(k, 4)),
  4 => _missingLetter(k, lang, rnd, 8, choiceCount(k, 4)),
  _ => _drawFromMemory(k, lang, rnd, 5),
};

List<QuizQuestion> _listenAndFind(ExploreKit k, String lang, Random rnd, int count, int n) {
  final abc = k.alphabet(lang);
  final targets = [...abc]..shuffle(rnd);
  return [
    for (final a in targets.take(count))
      () {
        final (opts, idx) = choicesFor(a, abc, n, rnd, same: (x, y) => x.id == y.id);
        return QuizQuestion(
          prompt: k.s.vFindLetter,
          speak: (k) => k.sayName(lang, a.letter),
          options: [for (final o in opts) letterOption(k, lang, o)],
          correct: idx,
        );
      }(),
  ];
}

List<QuizQuestion> _pictureToLetter(ExploreKit k, String lang, Random rnd, int count, int n) {
  final abc = k.alphabet(lang);
  final words = startingWords(abc)..shuffle(rnd);
  final used = <String>{};
  final qs = <QuizQuestion>[];
  for (final (a, w) in words) {
    if (qs.length >= count) break;
    if (!used.add(a.id)) continue;
    final (opts, idx) = choicesFor(a, abc, n, rnd, same: (x, y) => x.id == y.id || x.glyph == y.glyph);
    qs.add(
      QuizQuestion(
        prompt: k.s.vWhichStarts,
        speak: (k) => k.say(lang, w.text),
        display: (_) => Column(
          children: [
            _bigPicture(w.picture),
            Text(
              w.text,
              textDirection: k.dir(lang),
              style: k.content(lang, 28, color: HarfColors.inkSoft),
            ),
          ],
        ),
        options: [for (final o in opts) letterOption(k, lang, o)],
        correct: idx,
      ),
    );
  }
  return qs;
}

List<QuizQuestion> _soundToLetter(ExploreKit k, String lang, Random rnd, int count, int n) {
  final abc = k.alphabet(lang);
  final targets = [...abc]..shuffle(rnd);
  // Letters that share a sound (c/k, س/ص/ث ...) are never offered together.
  bool sameSound(AbcItem x, AbcItem y) =>
      x.id == y.id || x.letter.soundSpeak == y.letter.soundSpeak || soundGroup(x.id) == soundGroup(y.id);
  return [
    for (final a in targets.take(count))
      () {
        final (opts, idx) = choicesFor(a, abc, n, rnd, same: sameSound);
        return QuizQuestion(
          prompt: k.s.vWhichSound,
          speak: (k) => k.saySound(lang, a.letter),
          display: (_) => const Pic('👂', size: 90),
          options: [for (final o in opts) letterOption(k, lang, o)],
          correct: idx,
        );
      }(),
  ];
}

/// Letters that sound alike to a child; never offered side by side in a
/// listening question.
const _soundGroups = [
  {'c', 'k'},
  {'se', 'sin', 'swad'},
  {'zal', 'ze', 'zwad', 'zoe'},
  {'te', 'toe'},
  {'bari-he', 'choti-he'},
  {'alif', 'ain', 'hamza'},
  {'choti-ye', 'bari-ye'},
];

String soundGroup(String id) {
  for (var i = 0; i < _soundGroups.length; i++) {
    if (_soundGroups[i].contains(id)) return 'g$i';
  }
  return id;
}

List<QuizQuestion> _missingLetter(ExploreKit k, String lang, Random rnd, int count, int n) {
  final abc = k.alphabet(lang);
  final words = startingWords(abc).where((e) => e.$2.text.startsWith(e.$1.glyph)).toList()..shuffle(rnd);
  final used = <String>{};
  final qs = <QuizQuestion>[];
  for (final (a, w) in words) {
    if (qs.length >= count) break;
    if (!used.add(w.text)) continue;
    final rest = w.text.substring(a.glyph.length);
    final (opts, idx) = choicesFor(a, abc, n, rnd, same: (x, y) => x.id == y.id || x.glyph == y.glyph);
    qs.add(
      QuizQuestion(
        prompt: k.s.vMissing,
        speak: (k) => k.say(lang, w.text),
        display: (_) => Column(
          children: [
            _bigPicture(w.picture),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: lang == 'ur' ? '؟' : '_',
                    style: k.content(lang, 44, color: HarfColors.coral, weight: FontWeight.w700),
                  ),
                  TextSpan(
                    text: rest,
                    style: k.content(lang, 44, weight: FontWeight.w700),
                  ),
                ],
              ),
              textDirection: k.dir(lang),
            ),
          ],
        ),
        options: [for (final o in opts) letterOption(k, lang, o, upperToo: false)],
        correct: idx,
      ),
    );
  }
  return qs;
}

List<QuizQuestion> _drawFromMemory(ExploreKit k, String lang, Random rnd, int count) {
  final abc = [...k.alphabet(lang)]..shuffle(rnd);
  return [
    for (final a in abc.take(count))
      QuizQuestion(
        prompt: k.s.vDrawAlone,
        speak: (k) => k.sayName(lang, a.letter),
        draw: a.letter,
        drawFont: k.font(lang),
        drawDir: k.dir(lang),
      ),
  ];
}

// ------------------------------------------------------------ memory games

enum MemoryGame { match, sound, shadow, bigSmall, first, order, missing }

String memoryGameName(ExploreKit k, MemoryGame g, String lang) => switch (g) {
  MemoryGame.match => k.s.gameMatch,
  MemoryGame.sound => k.s.gameSound,
  MemoryGame.shadow => k.s.gameShadow,
  MemoryGame.bigSmall => lang == 'ur' ? k.s.gameForms : k.s.gameBigSmall,
  MemoryGame.first => k.s.gameFirst,
  MemoryGame.order => k.s.gameOrder,
  MemoryGame.missing => k.s.gameMissing,
};

String memoryGameEmoji(MemoryGame g) => switch (g) {
  MemoryGame.match => '🃏',
  MemoryGame.sound => '👂',
  MemoryGame.shadow => '🔦',
  MemoryGame.bigSmall => '🔠',
  MemoryGame.first => '🖼️',
  MemoryGame.order => '➡️',
  MemoryGame.missing => '❓',
};

List<QuizQuestion> memoryGame(ExploreKit k, String lang, MemoryGame g, Random rnd) => switch (g) {
  MemoryGame.sound => _soundToLetter(k, lang, rnd, 8, choiceCount(k, 3)),
  MemoryGame.shadow => _shadow(k, lang, rnd, 8, choiceCount(k, 3)),
  MemoryGame.bigSmall => lang == 'ur' ? _forms(k, rnd, 8, choiceCount(k, 3)) : _bigSmall(k, rnd, 8, choiceCount(k, 3)),
  MemoryGame.first => _pictureToLetter(k, lang, rnd, 8, choiceCount(k, 3)),
  MemoryGame.order => _letterOrder(k, lang, rnd, 8, choiceCount(k, 3)),
  MemoryGame.missing => _missingLetter(k, lang, rnd, 8, choiceCount(k, 3)),
  MemoryGame.match => const [], // its own board (MatchGameScreen)
};

/// The letter as a blurry shadow: children recognise it by its shape alone.
List<QuizQuestion> _shadow(ExploreKit k, String lang, Random rnd, int count, int n) {
  final abc = k.alphabet(lang);
  final targets = [...abc]..shuffle(rnd);
  return [
    for (final a in targets.take(count))
      () {
        final (opts, idx) = choicesFor(a, abc, n, rnd, same: (x, y) => x.id == y.id || x.glyph == y.glyph);
        return QuizQuestion(
          prompt: k.s.vShadow,
          display: (_) => ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
            child: _glyph(k, lang, a.glyph, size: 120, color: HarfColors.ink.withValues(alpha: 0.85)),
          ),
          options: [for (final o in opts) letterOption(k, lang, o, upperToo: false)],
          correct: idx,
        );
      }(),
  ];
}

/// English: show the capital, find the small letter.
List<QuizQuestion> _bigSmall(ExploreKit k, Random rnd, int count, int n) {
  final abc = k.alphabet('en');
  final targets = [...abc]..shuffle(rnd);
  return [
    for (final a in targets.take(count))
      () {
        final (opts, idx) = choicesFor(a, abc, n, rnd, same: (x, y) => x.id == y.id);
        return QuizQuestion(
          prompt: k.s.vSame,
          speak: (k) => k.sayName('en', a.letter),
          display: (_) => _glyph(k, 'en', a.upper, size: 120, color: HarfColors.plum),
          options: [for (final o in opts) letterOption(k, 'en', o, upperToo: false)],
          correct: idx,
        );
      }(),
  ];
}

/// Urdu: show a joined shape of a letter (start, middle or end of a word),
/// find the letter.
List<QuizQuestion> _forms(ExploreKit k, Random rnd, int count, int n) {
  final abc = k.alphabet('ur');
  final joining = abc.where((a) => a.letter.forms != null).toList()..shuffle(rnd);
  return [
    for (final a in joining.take(count))
      () {
        final f = a.letter.forms!;
        final shapes = [f.initial, f.medial, f.finalForm].where((s) => s.isNotEmpty && s != a.glyph).toList();
        final shape = shapes.isEmpty ? f.isolated : shapes[rnd.nextInt(shapes.length)];
        final (opts, idx) = choicesFor(a, abc, n, rnd, same: (x, y) => x.id == y.id || x.glyph == y.glyph);
        return QuizQuestion(
          prompt: k.s.vSame,
          speak: (k) => k.sayName('ur', a.letter),
          display: (_) => _glyph(k, 'ur', shape, size: 110, color: HarfColors.plum),
          options: [for (final o in opts) letterOption(k, 'ur', o, upperToo: false)],
          correct: idx,
        );
      }(),
  ];
}

/// Three letters in alphabet order, then: which comes next?
List<QuizQuestion> _letterOrder(ExploreKit k, String lang, Random rnd, int count, int n) {
  final abc = k.alphabet(lang);
  if (abc.length < 4) return const [];
  final starts = List.generate(abc.length - 3, (i) => i)..shuffle(rnd);
  return [
    for (final st in starts.take(count))
      () {
        final ans = abc[st + 3];
        final near = abc.sublist(max(0, st - 2), min(abc.length, st + 7));
        final (opts, idx) = choicesFor(ans, near, n, rnd, same: (x, y) => x.id == y.id || x.glyph == y.glyph);
        return QuizQuestion(
          prompt: k.s.vNext,
          display: (_) => Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: k.dir(lang),
            children: [
              for (final a in abc.sublist(st, st + 3))
                Padding(padding: const EdgeInsets.symmetric(horizontal: 8), child: _glyph(k, lang, a.glyph, size: 70)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: _glyph(k, lang, lang == 'ur' ? '؟' : '?', size: 70, color: HarfColors.coral),
              ),
            ],
          ),
          options: [for (final o in opts) letterOption(k, lang, o, upperToo: false)],
          correct: idx,
        );
      }(),
  ];
}

// ------------------------------------------------------------ math

List<String> mathLevelNames(ExploreKit k) => [
  k.s.lvCount,
  k.s.lvFindNumber,
  k.s.lvMore,
  k.s.lvAdd,
  k.s.lvTakeAway,
  k.s.lvOrder,
];

List<QuizQuestion> mathTest(ExploreKit k, String lang, int level, Random rnd) => switch (level) {
  1 => _count(k, lang, rnd, 8),
  2 => _findNumber(k, lang, rnd, 8),
  3 => _more(k, lang, rnd, 8),
  4 => _add(k, lang, rnd, 8),
  5 => _takeAway(k, lang, rnd, 8),
  _ => _numberOrder(k, lang, rnd, 8),
};

int _maxCount(ExploreKit k) => k.age <= 4 ? 5 : 10;

List<int> _numPool(int lo, int hi) => [for (var i = lo; i <= hi; i++) i];

List<QuizQuestion> _count(ExploreKit k, String lang, Random rnd, int count) {
  final top = _maxCount(k);
  return [
    for (var i = 0; i < count; i++)
      () {
        final n = 1 + rnd.nextInt(top);
        final thing = numbers[1 + rnd.nextInt(10)].thing;
        final (opts, idx) = choicesFor(n, _numPool(max(1, n - 3), n + 3), choiceCount(k, 3), rnd);
        return QuizQuestion(
          prompt: k.s.vHowMany,
          display: (_) => SizedBox(
            width: 300,
            child: CountPictures(thing: thing, count: n, size: 44),
          ),
          options: [for (final o in opts) numberOption(k, lang, o)],
          correct: idx,
          optionSize: 100,
        );
      }(),
  ];
}

List<QuizQuestion> _findNumber(ExploreKit k, String lang, Random rnd, int count) {
  final top = k.age <= 4 ? 10 : 20;
  final targets = _numPool(0, top)..shuffle(rnd);
  return [
    for (final n in targets.take(count))
      () {
        final (opts, idx) = choicesFor(n, _numPool(0, top), choiceCount(k, 4), rnd);
        return QuizQuestion(
          prompt: k.s.vFindNumber,
          speak: (k) => k.sayNumber(lang, numbers[n]),
          display: (_) => const Pic('👂', size: 80),
          options: [for (final o in opts) numberOption(k, lang, o)],
          correct: idx,
          optionSize: 100,
        );
      }(),
  ];
}

List<QuizQuestion> _more(ExploreKit k, String lang, Random rnd, int count) {
  final top = _maxCount(k);
  return [
    for (var i = 0; i < count; i++)
      () {
        final a = 1 + rnd.nextInt(top);
        var b = 1 + rnd.nextInt(top);
        if (b == a) b = a == top ? a - 1 : a + 1;
        final thing = numbers[1 + rnd.nextInt(10)].thing;
        final groups = [a, b];
        return QuizQuestion(
          prompt: k.s.vMore,
          options: [
            for (final g in groups)
              QuizOption(
                label: '$g',
                build: (_) => SizedBox(
                  width: 130,
                  child: CountPictures(thing: thing, count: g, size: 26),
                ),
                speak: (k) => k.sayNumber(lang, numbers[g]),
              ),
          ],
          correct: a > b ? 0 : 1,
          optionSize: 150,
        );
      }(),
  ];
}

Widget _sum(ExploreKit k, String lang, String thing, int a, String op, int b, {bool crossOut = false}) {
  final style = k.content(lang, 40, weight: FontWeight.w700, color: HarfColors.plum);
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (!crossOut)
        Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          children: [
            SizedBox(
              width: 120,
              child: CountPictures(thing: thing, count: a, size: 26),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text('+', style: style),
            ),
            SizedBox(
              width: 120,
              child: CountPictures(thing: thing, count: b, size: 26),
            ),
          ],
        )
      else
        SizedBox(
          width: 280,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 4,
            children: [
              for (var i = 0; i < a; i++)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Opacity(opacity: i >= a - b ? 0.35 : 1, child: Pic(thing, size: 32)),
                    if (i >= a - b) const Icon(Icons.close_rounded, color: HarfColors.berry, size: 40),
                  ],
                ),
            ],
          ),
        ),
      const SizedBox(height: 10),
      Text(
        '${numbers[a].digits(lang)} $op ${numbers[b].digits(lang)} = ?',
        textDirection: TextDirection.ltr,
        style: style,
      ),
    ],
  );
}

List<QuizQuestion> _add(ExploreKit k, String lang, Random rnd, int count) {
  final top = _maxCount(k);
  return [
    for (var i = 0; i < count; i++)
      () {
        final a = 1 + rnd.nextInt(top ~/ 2 + 1);
        final b = 1 + rnd.nextInt(max(1, top - a));
        final sum = a + b;
        final thing = numbers[1 + rnd.nextInt(10)].thing;
        final (opts, idx) = choicesFor(sum, _numPool(max(0, sum - 3), sum + 3), choiceCount(k, 3), rnd);
        return QuizQuestion(
          prompt: k.s.vAdd,
          display: (_) => _sum(k, lang, thing, a, '+', b),
          options: [for (final o in opts) numberOption(k, lang, o)],
          correct: idx,
          optionSize: 96,
        );
      }(),
  ];
}

List<QuizQuestion> _takeAway(ExploreKit k, String lang, Random rnd, int count) {
  final top = _maxCount(k);
  return [
    for (var i = 0; i < count; i++)
      () {
        final a = 2 + rnd.nextInt(top - 1);
        final b = 1 + rnd.nextInt(a - 1);
        final left = a - b;
        final thing = numbers[1 + rnd.nextInt(10)].thing;
        final (opts, idx) = choicesFor(left, _numPool(max(0, left - 3), left + 3), choiceCount(k, 3), rnd);
        return QuizQuestion(
          prompt: k.s.vTakeAway,
          display: (_) => _sum(k, lang, thing, a, '−', b, crossOut: true),
          options: [for (final o in opts) numberOption(k, lang, o)],
          correct: idx,
          optionSize: 96,
        );
      }(),
  ];
}

List<QuizQuestion> _numberOrder(ExploreKit k, String lang, Random rnd, int count) {
  final top = k.age <= 4 ? 10 : 20;
  final starts = _numPool(0, top - 3)..shuffle(rnd);
  return [
    for (final st in starts.take(count))
      () {
        final ans = st + 3;
        final (opts, idx) = choicesFor(ans, _numPool(max(0, ans - 3), min(20, ans + 3)), choiceCount(k, 3), rnd);
        final style = k.content(lang, 54, weight: FontWeight.w700);
        return QuizQuestion(
          prompt: k.s.vNext,
          display: (_) => Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: TextDirection.ltr,
            children: [
              for (var v = st; v < st + 3; v++)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Text(numbers[v].digits(lang), style: style),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text('?', style: style.copyWith(color: HarfColors.coral)),
              ),
            ],
          ),
          options: [for (final o in opts) numberOption(k, lang, o)],
          correct: idx,
          optionSize: 96,
        );
      }(),
  ];
}
