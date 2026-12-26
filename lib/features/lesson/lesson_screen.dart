import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app.dart';
import '../../core/audio/audio_service.dart';
import '../../core/feedback.dart';
import '../../core/providers.dart';
import '../../core/storage/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import '../../learning/curriculum.dart';
import '../../learning/lesson_plan.dart';
import '../../widgets/bouncy.dart';
import '../../widgets/common.dart';
import '../../widgets/confetti.dart';
import '../../widgets/critters/critter.dart';
import '../../widgets/ui/components.dart';
import 'activities/letter_activities.dart';
import 'activities/reading_activities.dart';
import 'activities/trace_activity.dart';
import 'activities/word_activities.dart';
import 'guide.dart';
import 'lesson_context.dart';
import 'sticker_reveal.dart';

class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key, required this.lang, required this.nodeId, this.random});
  final String lang;
  final String nodeId;
  final Random? random;

  @override
  ConsumerState<LessonScreen> createState() => _LessonScreenState();
}

class _QueuedItem {
  _QueuedItem(this.item, {this.retry = false});
  final LessonItem item;
  final bool retry;
}

class _LessonScreenState extends ConsumerState<LessonScreen> {
  late final List<_QueuedItem> _queue;
  late final AudioService _audio = ref.read(audioProvider);
  final GuideController _guide = GuideController();
  PathNode? _node;
  int _index = 0;
  int _tries = 0;
  bool _firstAnswerRecorded = false;
  final List<double> _points = [];
  int _burst = 0;
  int _originalCount = 0;

  // Results
  bool _finished = false;
  double _score = 0;
  String? _sticker;

  @override
  void initState() {
    super.initState();
    _audio; // resolve now, while ref is still usable (needed in dispose)
    final cur = ref.read(curriculumProvider(widget.lang));
    final child = ref.read(appProvider).activeChild;
    _node = cur?.node(widget.nodeId);
    if (cur == null || child == null || _node == null) {
      _queue = [];
      return;
    }
    final planner = LessonPlanner(cur.pack, cur, random: widget.random);
    final items = planner.plan(_node!, child.progressFor(widget.lang), today: dayNumber(ref.read(clockProvider)()));
    _queue = items.map(_QueuedItem.new).toList();
    _originalCount = _queue.length;
  }

  LessonItem get _current => _queue[_index].item;

  void _onAttempt(bool correct) {
    _tries++;
    final item = _current;
    final letterId = item.letterId;
    if (!_firstAnswerRecorded && letterId != null && item.scored && !_queue[_index].retry) {
      _firstAnswerRecorded = true;
      ref.read(appProvider.notifier).recordAnswer(widget.lang, letterId, correct: correct);
    }
    _guide.react(correct);
    if (correct) {
      Fx.correct(ref);
      setState(() => _burst++);
    } else {
      Fx.tryAgain(ref);
    }
  }

  void _onDone() {
    if (!mounted || _finished) return;
    final q = _queue[_index];
    if (q.item.scored && !q.retry) {
      final pts = Progression.pointsFor(_tries == 0 ? 1 : _tries);
      _points.add(pts);
      // Mastery: anything that took more than one try comes back once at the end.
      if (_tries > 1) _queue.add(_QueuedItem(q.item, retry: true));
    }
    if (_index + 1 >= _queue.length) {
      _finish();
      return;
    }
    setState(() {
      _index++;
      _tries = 0;
      _firstAnswerRecorded = false;
    });
  }

  void _finish() {
    final score = Progression.lessonScore(_points);
    final sticker = ref.read(appProvider.notifier).finishLesson(widget.lang, widget.nodeId, score);
    setState(() {
      _finished = true;
      _score = score;
      _sticker = sticker;
      _burst++;
    });
    final passed = Progression.passed(score);
    final l = AppLocalizations.of(context);
    final ui = effectiveUiLocale(ref.read(appProvider).settings.uiLocale);
    if (passed) {
      Fx.success(ref);
      if (sticker != null) {
        Future<void>.delayed(const Duration(milliseconds: 900), () {
          if (mounted) ref.read(audioProvider).sfx(Sfx.sticker);
        });
      }
    }
    final praise = [l.praise1, l.praise2, l.praise3, l.praise4][Random().nextInt(4)];
    ref
        .read(audioProvider)
        .say(
          Utterance(
            lang: ui,
            locale: ttsLocaleForUi(ui),
            text: passed ? '$praise ${sticker != null ? l.newSticker : ''}' : l.lessonPractice,
          ),
        );
  }

  void _close() {
    ref.read(audioProvider).stop();
    context.go('/home');
  }

  void _next() {
    final cur = ref.read(curriculumProvider(widget.lang))!;
    final i = cur.indexOf(widget.nodeId);
    ref.read(audioProvider).stop();
    if (Progression.passed(_score) && i + 1 < cur.nodes.length) {
      context.pushReplacement('/lesson/${widget.lang}/${cur.nodes[i + 1].id}');
    } else {
      context.go('/home');
    }
  }

  void _retry() {
    ref.read(audioProvider).stop();
    context.pushReplacement('/lesson/${widget.lang}/${widget.nodeId}');
  }

  @override
  void dispose() {
    _audio.stop();
    _guide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final pack = ref.watch(packsProvider)[widget.lang];
    final child = ref.watch(appProvider).activeChild;
    if (pack == null || child == null || _queue.isEmpty) {
      return Scaffold(
        body: Center(
          child: RoundButton(icon: Icons.home_rounded, onTap: _close, label: l.home),
        ),
      );
    }
    final ctx = LessonContext(
      pack: pack,
      uiLang: effectiveUiLocale(ref.read(appProvider).settings.uiLocale),
      audio: ref.read(audioProvider),
      l10n: l,
      childAge: child.age,
      onAttempt: _onAttempt,
      onDone: _onDone,
      guide: _guide,
    );
    final progress = _finished ? 1.0 : (_index / max(_queue.length, _originalCount)).clamp(0.0, 1.0);

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [HarfColors.cream, Color(0xFFFFF0DC)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  const PhoolBand(height: 22, flowers: false),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 8, 14, 4),
                    child: Row(
                      children: [
                        RoundButton(
                          icon: Icons.close_rounded,
                          onTap: _close,
                          size: 56,
                          label: l.home,
                          iconColor: HarfColors.inkSoft,
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: HarfProgressBar(value: progress)),
                        const SizedBox(width: 12),
                        Container(
                          width: 48,
                          height: 48,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(color: HarfColors.peach, shape: BoxShape.circle),
                          child: Pic(child.avatar, size: 28),
                        ),
                      ],
                    ),
                  ),
                  if (!_finished)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 2, 16, 0),
                      child: GuideBar(controller: _guide, height: 78),
                    ),
                  Expanded(
                    child: _finished
                        ? _Complete(score: _score, sticker: _sticker, onHome: _close, onNext: _next, onRetry: _retry)
                        : AnimatedSwitcher(
                            duration: HarfMotion.of(context, const Duration(milliseconds: 380)),
                            switchInCurve: Curves.easeOutCubic,
                            transitionBuilder: (child, a) => FadeTransition(
                              opacity: a,
                              child: SlideTransition(
                                position: Tween(begin: const Offset(0.08, 0), end: Offset.zero).animate(a),
                                child: child,
                              ),
                            ),
                            child: KeyedSubtree(key: ValueKey('item-$_index'), child: _activity(ctx, _current)),
                          ),
                  ),
                ],
              ),
              Positioned.fill(
                child: Confetti(burst: _burst, big: _finished, count: _finished ? 70 : 28),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _activity(LessonContext ctx, LessonItem item) => switch (item) {
    ListenPickPicture() => ListenPickView(item: item, ctx: ctx),
    MeetLetter() => MeetLetterView(item: item, ctx: ctx),
    TraceLetter() => TraceView(item: item, ctx: ctx),
    PickLetter() => PickLetterView(item: item, ctx: ctx),
    FormsIntro() => FormsIntroView(item: item, ctx: ctx),
    PickForm() => PickFormView(item: item, ctx: ctx),
    BlendWord() => BlendView(item: item, ctx: ctx),
    WordToPicture() => WordToPictureView(item: item, ctx: ctx),
    PictureToWord() => PictureToWordView(item: item, ctx: ctx),
    ReadSentence() => ReadSentenceView(item: item, ctx: ctx),
    FindWordInSentence() => FindWordView(item: item, ctx: ctx),
    ReadStory() => StoryView(item: item, ctx: ctx),
  };
}

class _Complete extends StatelessWidget {
  const _Complete({
    required this.score,
    required this.sticker,
    required this.onHome,
    required this.onNext,
    required this.onRetry,
  });
  final double score;
  final String? sticker;
  final VoidCallback onHome;
  final VoidCallback onNext;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final t = Theme.of(context).textTheme;
    final passed = Progression.passed(score);
    final stars = score >= 0.95 ? 3 : (score >= 0.85 ? 2 : (passed ? 1 : 0));
    final pose = passed ? CritterPose.cheer : CritterPose.happy;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 3; i++)
                  PopIn(
                    delay: Duration(milliseconds: 150 * i),
                    child: Icon(
                      Icons.star_rounded,
                      size: i == 1 ? 84 : 64,
                      color: i < stars ? HarfColors.sun : HarfColors.locked,
                      shadows: [
                        Shadow(
                          color: i < stars ? HarfColors.sunDeep : HarfColors.lockedDeep,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(passed ? l.lessonDone : l.lessonPractice, style: t.headlineMedium, textAlign: TextAlign.center),
            if (sticker != null) ...[
              const SizedBox(height: 14),
              StickerReveal(sticker: sticker!, size: 168),
              const SizedBox(height: 8),
              Text(l.newSticker, style: t.titleMedium, textAlign: TextAlign.center),
              const SizedBox(height: 2),
              Text(
                '🌱 ${l.gardenGrew}',
                style: t.bodyLarge?.copyWith(color: HarfColors.inkSoft),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final k in CritterKind.values)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Critter(
                      kind: k,
                      pose: k == CritterKind.fox ? pose : (passed ? CritterPose.happy : CritterPose.idle),
                      size: 70,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RoundButton(icon: Icons.home_rounded, onTap: onHome, size: 72, label: l.home),
                const SizedBox(width: 28),
                if (passed)
                  RoundButton(
                    key: const ValueKey('lesson-next'),
                    icon: forwardIcon,
                    onTap: onNext,
                    size: 96,
                    color: HarfColors.leaf,
                    iconColor: Colors.white,
                    label: l.nextLesson,
                  )
                else
                  RoundButton(
                    key: const ValueKey('lesson-retry'),
                    icon: Icons.replay_rounded,
                    onTap: onRetry,
                    size: 96,
                    color: HarfColors.coral,
                    iconColor: Colors.white,
                    label: l.readAgain,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
