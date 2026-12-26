import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../content/pack.dart';
import '../../core/feedback.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/bouncy.dart';
import '../../widgets/common.dart';
import '../../widgets/confetti.dart';
import '../../widgets/ui/components.dart';
import 'explore_kit.dart';
import 'trace_pad.dart';

/// One answer choice.
class QuizOption {
  const QuizOption({required this.label, required this.build, this.speak});
  final String label;
  final WidgetBuilder build;

  /// Said when the option is chosen correctly (e.g. the letter's name).
  final Future<void> Function(ExploreKit k)? speak;
}

/// One question: a spoken prompt, an optional picture, and choices (or a
/// letter to draw from memory).
class QuizQuestion {
  const QuizQuestion({
    required this.prompt,
    this.speak,
    this.display,
    this.options = const [],
    this.correct = 0,
    this.draw,
    this.drawFont = 'Andika',
    this.drawDir = TextDirection.ltr,
    this.optionSize = 120,
  });

  /// Instruction in the interface language.
  final String prompt;

  /// Content said after the instruction (a letter name, a word, a number).
  final Future<void> Function(ExploreKit k)? speak;
  final WidgetBuilder? display;
  final List<QuizOption> options;
  final int correct;
  final double optionSize;

  /// When set, the child draws this letter from memory instead of choosing.
  final Letter? draw;
  final String drawFont;
  final TextDirection drawDir;
}

/// Stars for a score: everyone who finishes gets at least one.
int starsFor(int right, int total) {
  if (total == 0) return 0;
  final r = right / total;
  return r >= 0.9 ? 3 : (r >= 0.6 ? 2 : 1);
}

/// Plays a list of questions, then shows the stars. Used by the tests, the
/// memory games and the math games.
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({
    super.key,
    required this.title,
    required this.testId,
    required this.level,
    required this.makeQuestions,
    this.onNextLevel,
  });

  final String title;
  final String testId;
  final int level;
  final List<QuizQuestion> Function(Random rnd) makeQuestions;
  final VoidCallback? onNextLevel;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  late ExploreKit k = ExploreKit(ref);
  late List<QuizQuestion> _qs;
  int _i = 0;
  int _right = 0;
  bool _missed = false;
  int? _picked;
  final Set<int> _wrong = {};
  int _shake = 0;
  bool _finished = false;
  int _round = 0;
  int _burst = 0;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _qs = widget.makeQuestions(Random());
    _i = 0;
    _right = 0;
    _finished = false;
    _round++;
    _resetQuestion();
    WidgetsBinding.instance.addPostFrameCallback((_) => _ask());
  }

  void _resetQuestion() {
    _picked = null;
    _missed = false;
    _wrong.clear();
  }

  QuizQuestion get q => _qs[_i];

  Future<void> _ask() async {
    if (!mounted || _finished || _qs.isEmpty) return;
    final question = q;
    await k.instruct(question.prompt);
    if (!mounted || question != q) return;
    await question.speak?.call(k);
  }

  void _choose(int idx) {
    if (_picked != null) return;
    if (idx == q.correct) {
      Fx.correct(ref);
      setState(() => _picked = idx);
      if (!_missed) _right++;
      q.options[idx].speak?.call(k);
      Future<void>.delayed(const Duration(milliseconds: 1100), _next);
    } else {
      Fx.tryAgain(ref);
      setState(() {
        _missed = true;
        _wrong.add(idx);
        _shake++;
      });
    }
  }

  void _drawn(int stars) {
    Fx.correct(ref);
    if (stars >= 2) _right++;
    Future<void>.delayed(const Duration(milliseconds: 1400), _next);
  }

  void _next() {
    if (!mounted) return;
    if (_i + 1 >= _qs.length) {
      final stars = starsFor(_right, _qs.length);
      ref.read(exploreScoresProvider.notifier).record(widget.testId, widget.level, stars);
      Fx.success(ref);
      k.instruct(k.s.vWellDone);
      setState(() {
        _finished = true;
        _burst++;
      });
      return;
    }
    setState(() {
      _i++;
      _resetQuestion();
    });
    _ask();
  }

  @override
  Widget build(BuildContext context) {
    final s = k.s;
    return ExploreScaffold(
      title: widget.title,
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
          Positioned.fill(child: _finished ? _result(context) : _question(context)),
          Positioned.fill(
            child: IgnorePointer(child: Confetti(burst: _burst, big: true)),
          ),
        ],
      ),
    );
  }

  Widget _question(BuildContext context) {
    if (_qs.isEmpty) return const SizedBox.shrink();
    final question = q;
    return Column(
      key: ValueKey('q-$_round-$_i'),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
          child: HarfProgressBar(value: _i / _qs.length),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            question.prompt,
            textAlign: TextAlign.center,
            style: displayStyle(context, 20, color: HarfColors.inkSoft),
          ),
        ),
        Expanded(
          child: question.draw != null
              ? Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ExploreTracePad(
                      key: ValueKey('draw-$_round-$_i'),
                      letter: question.draw!,
                      font: question.drawFont,
                      dir: question.drawDir,
                      age: k.age,
                      guide: false,
                      clearLabel: k.s.clear,
                      checkLabel: k.s.check,
                      onDone: _drawn,
                      onWrong: () => Fx.tryAgain(ref),
                    ),
                  ),
                )
              : Column(
                  children: [
                    if (question.display != null)
                      Expanded(
                        flex: 5,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: FittedBox(fit: BoxFit.scaleDown, child: question.display!(context)),
                          ),
                        ),
                      ),
                    Expanded(
                      flex: 6,
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(12),
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 14,
                            runSpacing: 14,
                            children: [
                              for (var o = 0; o < question.options.length; o++)
                                AnswerCard(
                                  key: ValueKey('opt-$o'),
                                  width: question.optionSize,
                                  height: question.optionSize,
                                  semanticLabel: question.options[o].label,
                                  shake: _wrong.contains(o) ? _shake : 0,
                                  state: _picked == o
                                      ? AnswerState.correct
                                      : (_wrong.contains(o) ? AnswerState.wrong : AnswerState.idle),
                                  onTap: () => _choose(o),
                                  child: Padding(
                                    padding: const EdgeInsets.all(6),
                                    child: FittedBox(fit: BoxFit.scaleDown, child: question.options[o].build(context)),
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
    );
  }

  Widget _result(BuildContext context) {
    final stars = starsFor(_right, _qs.length);
    return Stack(
      children: [
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Pic('🏆', size: 96),
                const SizedBox(height: 12),
                StarRow(stars, size: 56),
                const SizedBox(height: 12),
                Text(
                  k.s.stars(stars),
                  key: const ValueKey('quiz-result'),
                  textAlign: TextAlign.center,
                  style: displayStyle(context, 26, weight: FontWeight.w700),
                ),
                Text(k.s.score(_right, _qs.length), style: displayStyle(context, 20, color: HarfColors.inkSoft)),
                const SizedBox(height: 24),
                HarfButton(
                  label: k.s.playAgain,
                  icon: Icons.replay_rounded,
                  kind: HarfButtonKind.listen,
                  onTap: () => setState(_start),
                ),
                if (widget.onNextLevel != null) ...[
                  const SizedBox(height: 14),
                  HarfButton(
                    key: const ValueKey('quiz-next-level'),
                    label: k.s.nextLevel,
                    icon: forwardIcon,
                    kind: HarfButtonKind.go,
                    onTap: widget.onNextLevel,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Shake re-export for other Explore files.
typedef QuizShake = Shake;
