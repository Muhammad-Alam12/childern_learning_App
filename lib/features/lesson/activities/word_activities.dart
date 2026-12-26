import 'package:flutter/material.dart';

import '../../../content/pack.dart';
import '../../../core/theme/app_theme.dart';
import '../../../learning/lesson_plan.dart';
import '../../../widgets/bouncy.dart';
import '../../../widgets/common.dart';
import '../../../widgets/letter_buddy.dart';
import '../../../widgets/ui/chunky.dart';
import '../lesson_context.dart';
import 'choice.dart';
import 'letter_activities.dart';

/// Blending: tap each letter buddy to hear its sound, push them together to
/// hear the word, then find its picture.
class BlendView extends StatefulWidget {
  const BlendView({super.key, required this.item, required this.ctx});
  final BlendWord item;
  final LessonContext ctx;

  @override
  State<BlendView> createState() => _BlendViewState();
}

class _BlendViewState extends State<BlendView> {
  final Set<int> _tapped = {};
  final Map<int, int> _wiggle = {};
  bool _squeeze = false;
  bool _merged = false;
  bool _asking = false;

  Word get word => widget.ctx.pack.word(widget.item.wordId);

  @override
  void initState() {
    super.initState();
    widget.ctx.instruct(widget.ctx.l10n.voiceBlend, key: 'blend');
  }

  Future<void> _tapLetter(int i) async {
    final l = widget.ctx.pack.letter(word.letters[i]);
    setState(() {
      _tapped.add(i);
      _wiggle[i] = (_wiggle[i] ?? 0) + 1;
    });
    await widget.ctx.sayLetterSound(l);
  }

  Future<void> _merge() async {
    if (_merged || _squeeze) return;
    // The letters slide together, then become one word.
    setState(() => _squeeze = true);
    await Future<void>.delayed(const Duration(milliseconds: 480));
    if (!mounted) return;
    setState(() => _merged = true);
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    await widget.ctx.sayWord(word);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;
    setState(() => _asking = true);
    await widget.ctx.instruct(widget.ctx.l10n.voiceWhichPicture, key: 'which-picture');
  }

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    if (_asking) {
      return ChoiceBoard(
        prompt: Bouncy(
          onTap: () => ctx.sayWord(word),
          semanticLabel: word.text,
          child: Text(
            word.text,
            textDirection: ctx.dir,
            style: ctx.text(64, weight: FontWeight.w700),
          ),
        ),
        answerId: word.id,
        onAttempt: ctx.onAttempt,
        onSolved: ctx.onDone,
        onWrongPicked: (id) => ctx.sayWord(ctx.pack.word(id)),
        options: [
          for (final id in widget.item.options)
            ChoiceOption(id: id, label: ctx.pack.word(id).text, child: Pic(ctx.pack.word(id).picture, size: 68)),
        ],
      );
    }
    final letters = word.letters.map(ctx.pack.letter).toList();
    final allTapped = _tapped.length == letters.length;
    return Column(
      children: [
        const Spacer(),
        SizedBox(
          height: 170,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              child: _merged
                  ? PopIn(
                      key: const ValueKey('merged'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(36),
                          border: Border.all(color: HarfColors.lilac, width: 4),
                          boxShadow: HarfShadows.lip(HarfColors.plum.withValues(alpha: 0.35), 6),
                        ),
                        child: Text(
                          word.text,
                          textDirection: ctx.dir,
                          style: ctx.text(72, color: HarfColors.plum, weight: FontWeight.w700),
                        ),
                      ),
                    )
                  : LayoutBuilder(
                      key: const ValueKey('tiles'),
                      builder: (context, box) => Row(
                        mainAxisSize: MainAxisSize.min,
                        textDirection: ctx.dir,
                        children: [
                          for (var i = 0; i < letters.length; i++)
                            AnimatedSlide(
                              duration: HarfMotion.of(context, const Duration(milliseconds: 420)),
                              curve: Curves.easeInBack,
                              offset: _squeeze
                                  ? Offset(
                                      ((letters.length - 1) / 2 - i) * 0.6 * (ctx.dir == TextDirection.rtl ? -1 : 1),
                                      0,
                                    )
                                  : Offset.zero,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: LetterBuddy(
                                  key: ValueKey('blend-letter-$i'),
                                  glyph: letters[i].glyph,
                                  fontFamily: ctx.font,
                                  size: ((box.maxWidth - 24) / letters.length - 12).clamp(48.0, 92.0),
                                  color: tileColor(ctx.pack, letters[i].id),
                                  wiggleKey: _wiggle[i] ?? 0,
                                  highlight: _tapped.contains(i),
                                  textDirection: ctx.dir,
                                  onTap: () => _tapLetter(i),
                                  semanticLabel: letters[i].name,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 30),
        const Spacer(),
        AnimatedScale(
          scale: allTapped && !_squeeze ? 1 : 0.0,
          duration: HarfMotion.of(context, const Duration(milliseconds: 400)),
          curve: Curves.elasticOut,
          child: Chunky(
            key: const ValueKey('blend-push'),
            onTap: allTapped ? _merge : null,
            semanticLabel: ctx.l10n.stageBlend,
            color: HarfColors.coral,
            lipColor: HarfColors.coralDark,
            radius: 40,
            depth: 7,
            padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 10),
            child: const Text('👉 👈', style: TextStyle(fontSize: 40, fontFamilyFallback: emojiFallback)),
          ),
        ),
        const SizedBox(height: 36),
      ],
    );
  }
}

/// Words: read (or hear) the word, tap its picture.
class WordToPictureView extends StatefulWidget {
  const WordToPictureView({super.key, required this.item, required this.ctx});
  final WordToPicture item;
  final LessonContext ctx;

  @override
  State<WordToPictureView> createState() => _WordToPictureViewState();
}

class _WordToPictureViewState extends State<WordToPictureView> {
  @override
  void initState() {
    super.initState();
    widget.ctx.instruct(widget.ctx.l10n.voiceWordToPicture, key: 'word-to-picture');
  }

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    final word = ctx.pack.word(widget.item.wordId);
    return ChoiceBoard(
      prompt: Bouncy(
        onTap: () => ctx.sayWord(word),
        semanticLabel: word.text,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(36),
            boxShadow: HarfShadows.card,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: ctx.dir,
            children: [
              Text(
                word.text,
                textDirection: ctx.dir,
                style: ctx.text(64, weight: FontWeight.w700),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.volume_up_rounded, color: HarfColors.sky, size: 32),
            ],
          ),
        ),
      ),
      answerId: word.id,
      onAttempt: (ok) {
        ctx.onAttempt(ok);
        if (ok) ctx.sayWord(word);
      },
      onSolved: ctx.onDone,
      options: [
        for (final id in widget.item.options)
          ChoiceOption(id: id, label: ctx.pack.word(id).text, child: Pic(ctx.pack.word(id).picture, size: 68)),
      ],
    );
  }
}

/// Words: see the picture, tap the word that names it.
class PictureToWordView extends StatefulWidget {
  const PictureToWordView({super.key, required this.item, required this.ctx});
  final PictureToWord item;
  final LessonContext ctx;

  @override
  State<PictureToWordView> createState() => _PictureToWordViewState();
}

class _PictureToWordViewState extends State<PictureToWordView> {
  @override
  void initState() {
    super.initState();
    widget.ctx.instruct(widget.ctx.l10n.voicePictureToWord, key: 'picture-to-word');
  }

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    final word = ctx.pack.word(widget.item.wordId);
    return ChoiceBoard(
      prompt: PopIn(
        child: Container(
          width: 190,
          height: 190,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: HarfColors.skyLight,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 6),
          ),
          child: Pic(word.picture, size: 110),
        ),
      ),
      answerId: word.id,
      cardHeight: 100,
      onAttempt: (ok) {
        ctx.onAttempt(ok);
        if (ok) ctx.sayWord(word);
      },
      onSolved: ctx.onDone,
      onWrongPicked: (id) => ctx.sayWord(ctx.pack.word(id)),
      options: [
        for (final id in widget.item.options)
          ChoiceOption(
            id: id,
            label: ctx.pack.word(id).text,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  ctx.pack.word(id).text,
                  textDirection: ctx.dir,
                  style: ctx.text(42, weight: FontWeight.w700),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
