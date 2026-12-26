import 'package:flutter/material.dart';

import '../../../content/pack.dart';
import '../../../core/theme/app_theme.dart';
import '../../../learning/lesson_plan.dart';
import '../../../widgets/bouncy.dart';
import '../../../widgets/common.dart';
import '../../../widgets/letter_buddy.dart';
import '../lesson_context.dart';
import 'choice.dart';

Color tileColor(Pack p, String letterId) =>
    HarfColors.tiles[p.letters.indexWhere((l) => l.id == letterId) % HarfColors.tiles.length];

/// Sounds: hear a sound and its word, tap the matching picture.
class ListenPickView extends StatefulWidget {
  const ListenPickView({super.key, required this.item, required this.ctx});
  final ListenPickPicture item;
  final LessonContext ctx;

  @override
  State<ListenPickView> createState() => _ListenPickViewState();
}

class _ListenPickViewState extends State<ListenPickView> {
  Letter get target => widget.ctx.pack.letter(widget.item.letterId);

  @override
  void initState() {
    super.initState();
    _intro();
  }

  Future<void> _intro() async {
    await widget.ctx.instruct(widget.ctx.l10n.voiceListenPicture, key: 'listen-picture');
    if (mounted) await _play();
  }

  Future<void> _play() async {
    await widget.ctx.sayLetterSound(target);
    await widget.ctx.sayExample(target);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.ctx.pack;
    return ChoiceBoard(
      prompt: SpeakerButton(onTap: _play, size: 112, label: widget.ctx.l10n.playSound),
      answerId: target.id,
      onAttempt: widget.ctx.onAttempt,
      onSolved: widget.ctx.onDone,
      onWrongPicked: (id) => widget.ctx.sayExample(p.letter(id)),
      options: [
        for (final id in widget.item.options)
          ChoiceOption(id: id, label: p.letter(id).exampleWord, child: Pic(p.letter(id).picture, size: 70)),
      ],
    );
  }
}

/// Letters: hear a letter, tap it among letter buddies.
class PickLetterView extends StatefulWidget {
  const PickLetterView({super.key, required this.item, required this.ctx});
  final PickLetter item;
  final LessonContext ctx;

  @override
  State<PickLetterView> createState() => _PickLetterViewState();
}

class _PickLetterViewState extends State<PickLetterView> {
  Letter get target => widget.ctx.pack.letter(widget.item.letterId);

  @override
  void initState() {
    super.initState();
    _intro();
  }

  Future<void> _intro() async {
    await widget.ctx.instruct(widget.ctx.l10n.voiceTapLetter, key: 'tap-letter');
    if (mounted) await _play();
  }

  Future<void> _play() async {
    await widget.ctx.sayLetterName(target);
    await widget.ctx.sayLetterSound(target);
  }

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    return ChoiceBoard(
      prompt: SpeakerButton(onTap: _play, size: 112, label: ctx.l10n.playSound),
      answerId: target.id,
      onAttempt: ctx.onAttempt,
      onSolved: ctx.onDone,
      onWrongPicked: (id) => ctx.sayLetterName(ctx.pack.letter(id)),
      options: [
        for (final id in widget.item.options)
          ChoiceOption(
            id: id,
            label: ctx.pack.letter(id).name,
            child: Text(
              ctx.pack.letter(id).glyph,
              textDirection: ctx.dir,
              style: ctx.text(64, color: tileColor(ctx.pack, id), weight: FontWeight.w700).copyWith(height: 1.15),
            ),
          ),
      ],
    );
  }
}

/// Meet a new letter: big friendly letter, its name, sound and a picture word.
class MeetLetterView extends StatefulWidget {
  const MeetLetterView({super.key, required this.item, required this.ctx});
  final MeetLetter item;
  final LessonContext ctx;

  @override
  State<MeetLetterView> createState() => _MeetLetterViewState();
}

class _MeetLetterViewState extends State<MeetLetterView> {
  bool _ready = false;
  int _wiggle = 0;
  Letter get letter => widget.ctx.pack.letter(widget.item.letterId);

  @override
  void initState() {
    super.initState();
    _intro();
  }

  Future<void> _intro() async {
    await widget.ctx.instruct(widget.ctx.l10n.voiceMeetLetter, key: 'meet-letter');
    if (!mounted) return;
    await _play();
    if (mounted) setState(() => _ready = true);
  }

  Future<void> _play() async {
    setState(() => _wiggle++);
    await widget.ctx.sayLetterName(letter);
    await widget.ctx.sayLetterSound(letter);
    await widget.ctx.sayExample(letter);
  }

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    final l = letter;
    return Column(
      children: [
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
          decoration: BoxDecoration(
            color: tileColor(ctx.pack, l.id).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(64),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            textDirection: ctx.dir,
            children: [
              PopIn(
                child: LetterBuddy(
                  glyph: l.glyph,
                  fontFamily: ctx.font,
                  size: 160,
                  color: tileColor(ctx.pack, l.id),
                  wiggleKey: _wiggle,
                  textDirection: ctx.dir,
                  onTap: _play,
                  semanticLabel: l.name,
                ),
              ),
              if (l.upper != null) ...[
                const SizedBox(width: 16),
                PopIn(
                  delay: const Duration(milliseconds: 200),
                  child: LetterBuddy(
                    glyph: l.upper!,
                    fontFamily: ctx.font,
                    size: 110,
                    color: tileColor(ctx.pack, l.id).withValues(alpha: 0.75),
                    textDirection: ctx.dir,
                    onTap: _play,
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          l.name,
          textDirection: ctx.dir,
          style: ctx.text(34, weight: FontWeight.w700),
        ),
        Text(
          l.sound,
          textDirection: ctx.dir,
          style: ctx.text(24, color: HarfColors.inkSoft),
        ),
        const SizedBox(height: 16),
        Bouncy(
          onTap: () => ctx.sayExample(l),
          semanticLabel: l.exampleWord,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: HarfShadows.card,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              textDirection: ctx.dir,
              children: [
                Pic(l.picture, size: 52),
                const SizedBox(width: 14),
                Text(
                  l.exampleWord,
                  textDirection: ctx.dir,
                  style: ctx.text(30, weight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),
        AnimatedOpacity(
          opacity: _ready ? 1 : 0.0,
          duration: const Duration(milliseconds: 300),
          child: RoundButton(
            icon: forwardIcon,
            onTap: _ready ? ctx.onDone : null,
            size: 84,
            color: HarfColors.leaf,
            iconColor: Colors.white,
            label: ctx.l10n.next,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

/// Letter shapes: the four forms of a joining letter, shown in reading order.
class FormsIntroView extends StatefulWidget {
  const FormsIntroView({super.key, required this.item, required this.ctx});
  final FormsIntro item;
  final LessonContext ctx;

  @override
  State<FormsIntroView> createState() => _FormsIntroViewState();
}

class _FormsIntroViewState extends State<FormsIntroView> {
  bool _ready = false;
  int _lit = -1;

  Letter get letter => widget.ctx.pack.letter(widget.item.letterId);

  @override
  void initState() {
    super.initState();
    _intro();
  }

  Future<void> _intro() async {
    await widget.ctx.instruct(widget.ctx.l10n.voiceFormsIntro, key: 'forms-intro');
    for (var i = 0; i < 4 && mounted; i++) {
      setState(() => _lit = i);
      await widget.ctx.sayLetterName(letter);
      await Future<void>.delayed(const Duration(milliseconds: 150));
    }
    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    final f = letter.forms!;
    final l = ctx.l10n;
    final cards = [
      (f.isolated, l.formAlone),
      (f.initial, l.formStart),
      (f.medial, l.formMiddle),
      (f.finalForm, l.formEnd),
    ];
    return Column(
      children: [
        const Spacer(),
        LetterBuddy(
          glyph: letter.glyph,
          fontFamily: ctx.font,
          size: 120,
          color: tileColor(ctx.pack, letter.id),
          textDirection: ctx.dir,
        ),
        const SizedBox(height: 24),
        Directionality(
          textDirection: ctx.dir,
          child: Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              for (var i = 0; i < cards.length; i++)
                Bouncy(
                  onTap: () {
                    setState(() => _lit = i);
                    ctx.sayLetterName(letter);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 82,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: _lit == i ? const Color(0xFFFFF0C2) : Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: _lit == i ? HarfColors.sun : HarfColors.line, width: 4),
                      boxShadow: HarfShadows.lip(_lit == i ? HarfColors.sunDeep : HarfColors.line, 4),
                    ),
                    child: Column(
                      children: [
                        Text(
                          cards[i].$1,
                          textDirection: ctx.dir,
                          style: ctx.text(44, weight: FontWeight.w700).copyWith(height: 1.5),
                        ),
                        Text(
                          cards[i].$2,
                          style: Theme.of(context).textTheme.labelLarge?.copyWith(color: HarfColors.inkSoft),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const Spacer(),
        AnimatedOpacity(
          opacity: _ready ? 1 : 0,
          duration: const Duration(milliseconds: 300),
          child: RoundButton(
            icon: forwardIcon,
            onTap: _ready ? ctx.onDone : null,
            size: 84,
            color: HarfColors.leaf,
            iconColor: Colors.white,
            label: l.next,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

/// Letter shapes quiz: which letter is this shape?
class PickFormView extends StatefulWidget {
  const PickFormView({super.key, required this.item, required this.ctx});
  final PickForm item;
  final LessonContext ctx;

  @override
  State<PickFormView> createState() => _PickFormViewState();
}

class _PickFormViewState extends State<PickFormView> {
  @override
  void initState() {
    super.initState();
    widget.ctx.instruct(widget.ctx.l10n.voiceFindForm, key: 'find-form');
  }

  @override
  Widget build(BuildContext context) {
    final ctx = widget.ctx;
    final target = ctx.pack.letter(widget.item.letterId);
    final form = target.forms!.of(widget.item.position);
    return ChoiceBoard(
      prompt: Container(
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(36),
          boxShadow: HarfShadows.card,
        ),
        child: Text(
          form,
          textDirection: ctx.dir,
          style: ctx.text(96, color: HarfColors.plum, weight: FontWeight.w700),
        ),
      ),
      answerId: target.id,
      onAttempt: (ok) {
        ctx.onAttempt(ok);
        if (ok) ctx.sayLetterName(target);
      },
      onSolved: ctx.onDone,
      onWrongPicked: (id) => ctx.sayLetterName(ctx.pack.letter(id)),
      options: [
        for (final id in widget.item.options)
          ChoiceOption(
            id: id,
            label: ctx.pack.letter(id).name,
            child: Text(
              ctx.pack.letter(id).glyph,
              textDirection: ctx.dir,
              style: ctx.text(60, color: tileColor(ctx.pack, id), weight: FontWeight.w700).copyWith(height: 1.3),
            ),
          ),
      ],
    );
  }
}
