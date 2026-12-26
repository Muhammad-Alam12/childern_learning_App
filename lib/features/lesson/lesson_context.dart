import 'package:flutter/material.dart';

import '../../content/pack.dart';
import '../../core/audio/audio_service.dart';
import '../../core/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../l10n/gen/app_localizations.dart';
import 'guide.dart';

/// What an activity needs from the lesson around it.
class LessonContext {
  LessonContext({
    required this.pack,
    required this.uiLang,
    required this.audio,
    required this.l10n,
    required this.childAge,
    required this.onAttempt,
    required this.onDone,
    GuideController? guide,
  }) : guide = guide ?? GuideController();

  final Pack pack;
  final String uiLang;
  final AudioService audio;
  final AppLocalizations l10n;
  final int childAge;

  /// Report one answer. The lesson plays feedback and keeps score.
  final void Function(bool correct) onAttempt;

  /// Move on to the next step.
  final VoidCallback onDone;

  /// The fox guide: shows every instruction in its speech bubble.
  final GuideController guide;

  String get lang => pack.id;
  TextDirection get dir => pack.direction;
  String get font => pack.fontFamily;

  TextStyle text(double size, {Color color = HarfColors.ink, FontWeight? weight}) =>
      contentStyle(font, size, color: color, weight: weight);

  /// Speaks an instruction in the interface language; the guide's speech
  /// bubble shows the same words.
  Future<void> instruct(String text, {String? key}) {
    guide.say(text);
    return audio.say(
      Utterance(lang: uiLang, locale: ttsLocaleForUi(uiLang), text: text, clipId: key == null ? null : 'ui-$key'),
    );
  }

  /// Speaks content in the pack's language.
  Future<void> say(String text, {String? clipId, void Function(int)? onWord}) => audio.say(
    Utterance(lang: lang, locale: pack.ttsLocale, text: text, clipId: clipId),
    onWord: onWord,
  );

  Future<void> sayLetterName(Letter l) => say(l.name, clipId: 'letter-${l.id}-name');
  Future<void> sayLetterSound(Letter l) => say(l.soundSpeak, clipId: 'letter-${l.id}-sound');
  Future<void> sayExample(Letter l) => say(l.exampleWord, clipId: 'example-${l.id}');
  Future<void> sayWord(Word w) => say(w.text, clipId: 'word-${w.id}');
}
