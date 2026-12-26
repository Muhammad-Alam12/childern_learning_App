import 'package:flutter/material.dart';

import '../../../content/pack.dart';
import '../../../core/audio/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../learning/lesson_plan.dart';
import '../../../widgets/bouncy.dart';
import '../../../widgets/common.dart';
import '../../../widgets/confetti.dart';
import '../lesson_context.dart';
import 'choice.dart';

/// Text whose words light up as they are read. Every word can be tapped to
/// hear it again.
class ReadAlongText extends StatelessWidget {
  const ReadAlongText({
    super.key,
    required this.text,
    required this.ctx,
    this.highlight = -1,
    this.size = 34,
    this.onWordTap,
    this.wordStates = const {},
  });
  final String text;
  final LessonContext ctx;
  final int highlight;
  final double size;
  final void Function(int index, String word)? onWordTap;

  /// Optional colour per word index (e.g. green for a found word).
  final Map<int, Color> wordStates;

  @override
  Widget build(BuildContext context) {
    final tokens = tokenize(text);
    return Directionality(
      textDirection: ctx.dir,
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: 2,
        runSpacing: 4,
        children: [
          for (var i = 0; i < tokens.length; i++)
            GestureDetector(
              key: ValueKey('word-$i'),
              onTap: () {
                if (onWordTap != null) {
                  onWordTap!(i, tokens[i]);
                } else {
                  ctx.say(tokens[i]);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: wordStates[i] ?? (i == highlight ? HarfColors.sun : Colors.transparent),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: i == highlight && wordStates[i] == null ? HarfShadows.lip(HarfColors.sunDeep, 3) : null,
                ),
                child: AnimatedScale(
                  scale: i == highlight ? 1.08 : 1,
                  duration: const Duration(milliseconds: 180),
                  child: Text(tokens[i], style: ctx.text(size, weight: FontWeight.w700)),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Sentences: read along, then pick the matching picture.
class ReadSentenceView extends StatefulWidget {
  const ReadSentenceView({super.key, required this.item, required this.ctx});
  final ReadSentence item;
  final LessonContext ctx;

  @override
  State<ReadSentenceView> createState() => _ReadSentenceViewState();
}

class _ReadSentenceViewState extends State<ReadSentenceView> {
  int _hi = -1;
  bool _asking = false;
  Sentence get sentence => widget.ctx.pack.sentence(widget.item.sentenceId);

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _read() async {
    await widget.ctx.say(
      sentence.text,
      clipId: 'sentence-${sentence.id}',
      onWord: (i) {
        if (mounted) setState(() => _hi = i);
      },
    );
    if (mounted) setState(() => _hi = -1);
  }

  Future<void> _run() async {
    await widget.ctx.instruct(widget.ctx.l10n.voiceReadAlong, key: 'read-along');
    if (!mounted) return;
    await _read();
    if (!mounted) return;
    setState(() => _asking = true);
    await widget.ctx.instruct(widget.ctx.l10n.voiceWhichPicture, key: 'which-picture');
  }

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: ReadAlongText(text: sentence.text, ctx: ctx, highlight: _hi, size: 36),
        ),
        const SizedBox(height: 8),
        RoundButton(
          icon: Icons.replay_rounded,
          onTap: _read,
          size: 56,
          color: HarfColors.sky,
          iconColor: Colors.white,
          label: ctx.l10n.readAgain,
        ),
      ],
    );
    if (!_asking) return Center(child: text);
    return ChoiceBoard(
      prompt: text,
      answerId: sentence.id,
      onAttempt: ctx.onAttempt,
      onSolved: ctx.onDone,
      options: [
        for (final id in widget.item.options) ChoiceOption(id: id, child: Pic(ctx.pack.sentence(id).picture, size: 68)),
      ],
    );
  }
}

/// Sentences: hear a word, find it in the sentence.
class FindWordView extends StatefulWidget {
  const FindWordView({super.key, required this.item, required this.ctx});
  final FindWordInSentence item;
  final LessonContext ctx;

  @override
  State<FindWordView> createState() => _FindWordViewState();
}

class _FindWordViewState extends State<FindWordView> {
  final Map<int, Color> _states = {};
  bool _solved = false;
  int _shake = 0;

  Sentence get sentence => widget.ctx.pack.sentence(widget.item.sentenceId);
  String get target => tokenize(sentence.text)[widget.item.wordIndex];

  @override
  void initState() {
    super.initState();
    _intro();
  }

  Future<void> _intro() async {
    await widget.ctx.instruct(widget.ctx.l10n.voiceFindWord, key: 'find-word');
    if (mounted) await _play();
  }

  Future<void> _play() =>
      widget.ctx.say(bareWord(target).isEmpty ? target : target.replaceAll(RegExp(r'''[.,!?;:"“”۔،؟]'''), ''));

  void _tap(int i, String w) {
    if (_solved) return;
    final ok = bareWord(w) == bareWord(target);
    widget.ctx.onAttempt(ok);
    setState(() {
      if (ok) {
        _solved = true;
        _states[i] = HarfColors.leafLight;
      } else {
        _states[i] = HarfColors.locked;
        _shake++;
      }
    });
    if (ok) {
      Future<void>.delayed(const Duration(milliseconds: 1100), () {
        if (mounted) widget.ctx.onDone();
      });
    } else {
      widget.ctx.say(w);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    return Column(
      children: [
        const Spacer(),
        SpeakerButton(onTap: _play, size: 104, label: ctx.l10n.playSound),
        const SizedBox(height: 36),
        Shake(
          trigger: _shake,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ReadAlongText(text: sentence.text, ctx: ctx, size: 40, wordStates: _states, onWordTap: _tap),
          ),
        ),
        const Spacer(flex: 2),
      ],
    );
  }
}

/// Stories: page-by-page reader with read-along, then one question.
class StoryView extends StatefulWidget {
  const StoryView({super.key, required this.item, required this.ctx, this.autoRead = true});
  final ReadStory item;
  final LessonContext ctx;
  final bool autoRead;

  @override
  State<StoryView> createState() => StoryViewState();
}

class StoryViewState extends State<StoryView> {
  /// -1 is the cover; pages.length is the question.
  int page = -1;
  int _hi = -1;
  int _burst = 0;

  Story get story => widget.ctx.pack.story(widget.item.storyId);

  @override
  void initState() {
    super.initState();
    if (widget.autoRead) _readCurrent(first: true);
  }

  Future<void> _readCurrent({bool first = false}) async {
    final ctx = widget.ctx;
    final p = page;
    if (first) await ctx.instruct(ctx.l10n.voiceStoryTime, key: 'story-time');
    if (!mounted || p != page) return;
    if (p == -1) {
      await ctx.say(story.title, clipId: 'story-${story.id}-title');
    } else if (p < story.pages.length) {
      await ctx.say(
        story.pages[p].text,
        clipId: 'story-${story.id}-$p',
        onWord: (i) {
          if (mounted && page == p) setState(() => _hi = i);
        },
      );
      if (mounted && page == p) setState(() => _hi = -1);
    } else {
      final q = story.question;
      if (q != null) await ctx.say(q.prompt, clipId: 'story-${story.id}-question');
    }
  }

  void _turn(int delta) {
    final next = (page + delta).clamp(-1, story.pages.length);
    if (next == page) return;
    widget.ctx.audio.sfx(Sfx.page);
    widget.ctx.audio.stop();
    setState(() {
      page = next;
      _hi = -1;
    });
    if (page == story.pages.length && story.question == null) {
      widget.ctx.onAttempt(true);
      widget.ctx.instruct(widget.ctx.l10n.voiceTheEnd, key: 'the-end');
      Future<void>.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) widget.ctx.onDone();
      });
      return;
    }
    _readCurrent();
  }

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    final atQuestion = page >= story.pages.length;
    Widget body;
    if (page == -1) {
      body = Center(
        key: const ValueKey('cover'),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: StoryCard(
            sceneIndex: story.id.codeUnits.fold(0, (a, b) => a + b),
            picture: story.cover,
            pictureSize: 120,
            sceneHeight: 240,
            child: Text(
              story.title,
              textDirection: ctx.dir,
              textAlign: TextAlign.center,
              style: ctx.text(38, color: HarfColors.coralDark, weight: FontWeight.w700),
            ),
          ),
        ),
      );
    } else if (!atQuestion) {
      final pg = story.pages[page];
      body = Center(
        key: ValueKey('page-$page'),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: StoryCard(
            sceneIndex: page,
            picture: pg.picture,
            badge: '${page + 1}',
            child: ReadAlongText(text: pg.text, ctx: ctx, highlight: _hi, size: 32),
          ),
        ),
      );
    } else {
      final q = story.question!;
      body = Stack(
        key: const ValueKey('question'),
        children: [
          ChoiceBoard(
            prompt: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Bouncy(
                onTap: () => ctx.say(q.prompt),
                child: Text(
                  q.prompt,
                  textDirection: ctx.dir,
                  textAlign: TextAlign.center,
                  style: ctx.text(34, weight: FontWeight.w700),
                ),
              ),
            ),
            answerId: '${q.answer}',
            onAttempt: (ok) {
              ctx.onAttempt(ok);
              if (ok) setState(() => _burst++);
            },
            onSolved: () {
              ctx.instruct(ctx.l10n.voiceTheEnd, key: 'the-end');
              ctx.onDone();
            },
            options: [
              for (var i = 0; i < q.options.length; i++)
                ChoiceOption(
                  id: '$i',
                  label: q.options[i].label,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Pic(q.options[i].picture, size: 54),
                      Text(
                        q.options[i].label,
                        textDirection: ctx.dir,
                        style: ctx.text(20, weight: FontWeight.w700).copyWith(height: 1.3),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          Positioned.fill(child: Confetti(burst: _burst)),
        ],
      );
    }

    return Column(
      children: [
        Expanded(
          child: AnimatedSwitcher(
            duration: HarfMotion.of(context, const Duration(milliseconds: 420)),
            switchInCurve: Curves.easeOutBack,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, a) {
              final dir = ctx.dir == TextDirection.rtl ? -1.0 : 1.0;
              return FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween(begin: Offset(0.25 * dir, 0.02), end: Offset.zero).animate(a),
                  child: RotationTransition(
                    turns: Tween(begin: 0.02 * dir, end: 0.0).animate(a),
                    child: child,
                  ),
                ),
              );
            },
            child: body,
          ),
        ),
        if (!atQuestion)
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
            child: Row(
              children: [
                RoundButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: page > -1 ? () => _turn(-1) : null,
                  size: 64,
                  label: ctx.l10n.back,
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < story.pages.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: i == page ? 22 : 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: i <= page ? HarfColors.coral : HarfColors.locked,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                    ],
                  ),
                ),
                RoundButton(
                  key: const ValueKey('story-next'),
                  icon: forwardIcon,
                  onTap: () => _turn(1),
                  size: 76,
                  color: HarfColors.leaf,
                  iconColor: Colors.white,
                  label: ctx.l10n.next,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// An illustrated story page: a little painted scene with the picture on top,
/// the page text below, on a soft rounded card.
class StoryCard extends StatelessWidget {
  const StoryCard({
    super.key,
    required this.sceneIndex,
    required this.picture,
    required this.child,
    this.badge,
    this.pictureSize = 104,
    this.sceneHeight = 200,
  });
  final int sceneIndex;
  final String picture;
  final Widget child;
  final String? badge;
  final double pictureSize;
  final double sceneHeight;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(maxWidth: 380),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(HarfRadii.bigCard),
      boxShadow: HarfShadows.card,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(HarfRadii.bigCard)),
          child: SizedBox(
            height: sceneHeight,
            width: double.infinity,
            child: CustomPaint(
              painter: StoryScenePainter(sceneIndex),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: PopIn(child: Pic(picture, size: pictureSize)),
                  ),
                  if (badge != null)
                    PositionedDirectional(
                      top: 12,
                      start: 14,
                      child: Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: Text(
                          badge!,
                          style: const TextStyle(
                            fontFamily: 'Fredoka',
                            fontWeight: FontWeight.w600,
                            fontSize: 18,
                            color: HarfColors.ink,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 18), child: child),
      ],
    ),
  );
}

/// Soft painted backdrops for story pages, varied by page.
class StoryScenePainter extends CustomPainter {
  StoryScenePainter(this.index);
  final int index;

  static const _skies = [
    (Color(0xFFDDEEFF), Color(0xFFF4FAFF), Color(0xFF9BD88A)),
    (Color(0xFFFFE8DA), Color(0xFFFFF7F0), Color(0xFFF2C48D)),
    (Color(0xFFECE5FF), Color(0xFFF8F5FF), Color(0xFFB8E0A0)),
    (Color(0xFFDFF5E7), Color(0xFFF5FCF7), Color(0xFF7CC47F)),
    (Color(0xFFFFF2C2), Color(0xFFFFFBEA), Color(0xFFA9D98B)),
    (Color(0xFFFFE1EA), Color(0xFFFFF6F9), Color(0xFF9ED7A4)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final (a, b, ground) = _skies[index.abs() % _skies.length];
    final w = size.width, h = size.height;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [a, b],
        ).createShader(Offset.zero & size),
    );
    final sunX = (index.isEven ? 0.82 : 0.18) * w;
    canvas.drawCircle(Offset(sunX, h * 0.2), 22, Paint()..color = const Color(0xFFFFE066).withValues(alpha: 0.8));
    final cloud = Paint()..color = Colors.white.withValues(alpha: 0.85);
    final cx = (index.isEven ? 0.22 : 0.74) * w;
    canvas.drawCircle(Offset(cx, h * 0.22), 12, cloud);
    canvas.drawCircle(Offset(cx + 14, h * 0.18), 15, cloud);
    canvas.drawCircle(Offset(cx + 30, h * 0.22), 11, cloud);
    final hill = Path()
      ..moveTo(0, h * 0.8)
      ..quadraticBezierTo(w * 0.3, h * 0.66, w * 0.6, h * 0.78)
      ..quadraticBezierTo(w * 0.85, h * 0.86, w, h * 0.74)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hill, Paint()..color = ground);
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w / 2, h * 0.9), width: w * 0.42, height: 14),
      Paint()..color = const Color(0x1A2A2140),
    );
  }

  @override
  bool shouldRepaint(StoryScenePainter old) => old.index != index;
}
