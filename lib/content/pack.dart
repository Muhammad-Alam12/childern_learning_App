import 'package:flutter/widgets.dart';

/// A language content pack, loaded from `assets/packs/<id>/pack.json`.
///
/// The app never hard-codes language content: everything a child sees or hears
/// in a lesson comes from a pack. Adding a language means adding a pack.
class Pack {
  const Pack({
    required this.schemaVersion,
    required this.id,
    required this.name,
    required this.nativeName,
    required this.direction,
    required this.ttsLocale,
    required this.fontFamily,
    required this.hasLetterForms,
    required this.unitSize,
    required this.sightWords,
    required this.letters,
    required this.words,
    required this.sentences,
    required this.stories,
  });

  final int schemaVersion;
  final String id;
  final String name;
  final String nativeName;
  final TextDirection direction;
  final String ttsLocale;
  final String fontFamily;
  final bool hasLetterForms;
  final int unitSize;
  final List<String> sightWords;
  final List<Letter> letters;
  final List<Word> words;
  final List<Sentence> sentences;
  final List<Story> stories;

  bool get isRtl => direction == TextDirection.rtl;

  Letter letter(String id) => letters.firstWhere((l) => l.id == id);
  Word word(String id) => words.firstWhere((w) => w.id == id);
  Sentence sentence(String id) => sentences.firstWhere((s) => s.id == id);
  Story story(String id) => stories.firstWhere((s) => s.id == id);

  Letter? letterOrNull(String id) {
    for (final l in letters) {
      if (l.id == id) return l;
    }
    return null;
  }

  factory Pack.fromJson(Map<String, dynamic> j) {
    final dir = j['direction'];
    return Pack(
      schemaVersion: (j['schemaVersion'] as num?)?.toInt() ?? 1,
      id: j['id'] as String,
      name: j['name'] as String,
      nativeName: (j['nativeName'] as String?) ?? j['name'] as String,
      direction: dir == 'rtl' ? TextDirection.rtl : TextDirection.ltr,
      ttsLocale: j['ttsLocale'] as String,
      fontFamily: (j['fontFamily'] as String?) ?? 'Andika',
      hasLetterForms: (j['hasLetterForms'] as bool?) ?? false,
      unitSize: (j['unitSize'] as num?)?.toInt() ?? 4,
      sightWords: ((j['sightWords'] as List?) ?? const []).cast<String>(),
      letters: ((j['letters'] as List?) ?? const []).map((e) => Letter.fromJson(e as Map<String, dynamic>)).toList(),
      words: ((j['words'] as List?) ?? const []).map((e) => Word.fromJson(e as Map<String, dynamic>)).toList(),
      sentences: ((j['sentences'] as List?) ?? const [])
          .map((e) => Sentence.fromJson(e as Map<String, dynamic>))
          .toList(),
      stories: ((j['stories'] as List?) ?? const []).map((e) => Story.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}

enum LetterPosition { isolated, initial, medial, finalForm }

class LetterForms {
  const LetterForms({required this.isolated, required this.initial, required this.medial, required this.finalForm});
  final String isolated;
  final String initial;
  final String medial;
  final String finalForm;

  String of(LetterPosition p) => switch (p) {
    LetterPosition.isolated => isolated,
    LetterPosition.initial => initial,
    LetterPosition.medial => medial,
    LetterPosition.finalForm => finalForm,
  };

  factory LetterForms.fromJson(Map<String, dynamic> j) => LetterForms(
    isolated: j['isolated'] as String? ?? '',
    initial: j['initial'] as String? ?? '',
    medial: j['medial'] as String? ?? '',
    finalForm: j['final'] as String? ?? '',
  );
}

class Letter {
  const Letter({
    required this.id,
    required this.glyph,
    this.upper,
    required this.name,
    required this.sound,
    required this.soundSpeak,
    required this.exampleWord,
    required this.picture,
    this.forms,
    this.joins = true,
    this.strokes = const [],
  });

  final String id;
  final String glyph;
  final String? upper;
  final String name;

  /// Short label for the sound, e.g. `/s/` or `بَ`.
  final String sound;

  /// What text-to-speech should say to make the sound.
  final String soundSpeak;
  final String exampleWord;

  /// A picture: an emoji (drawn by the system font) or `art:<id>`, an
  /// illustration Harf draws itself (lib/widgets/art).
  final String picture;
  final LetterForms? forms;
  final bool joins;

  /// Optional stroke-order hints: polylines in the glyph's ink box, 0..1, y down.
  final List<List<Offset>> strokes;

  factory Letter.fromJson(Map<String, dynamic> j) => Letter(
    id: j['id'] as String,
    glyph: j['glyph'] as String,
    upper: j['upper'] as String?,
    name: j['name'] as String,
    sound: (j['sound'] as String?) ?? '',
    soundSpeak: (j['soundSpeak'] as String?) ?? (j['sound'] as String? ?? ''),
    exampleWord: (j['exampleWord'] as String?) ?? '',
    picture: (j['picture'] as String?) ?? '',
    forms: j['forms'] == null ? null : LetterForms.fromJson(j['forms'] as Map<String, dynamic>),
    joins: (j['joins'] as bool?) ?? true,
    strokes: ((j['strokes'] as List?) ?? const [])
        .map(
          (s) => (s as List).map((p) {
            final pt = (p as List).cast<num>();
            return Offset(pt[0].toDouble(), pt[1].toDouble());
          }).toList(),
        )
        .toList(),
  );
}

class Word {
  const Word({required this.id, required this.text, required this.picture, required this.letters});
  final String id;
  final String text;
  final String picture;

  /// Letter ids, in reading order, used for blending.
  final List<String> letters;

  factory Word.fromJson(Map<String, dynamic> j) => Word(
    id: j['id'] as String,
    text: j['text'] as String,
    picture: (j['picture'] as String?) ?? '',
    letters: ((j['letters'] as List?) ?? const []).cast<String>(),
  );
}

class Sentence {
  const Sentence({required this.id, required this.text, required this.picture});
  final String id;
  final String text;
  final String picture;

  factory Sentence.fromJson(Map<String, dynamic> j) =>
      Sentence(id: j['id'] as String, text: j['text'] as String, picture: (j['picture'] as String?) ?? '');
}

class StoryPage {
  const StoryPage({required this.text, required this.picture});
  final String text;
  final String picture;
  factory StoryPage.fromJson(Map<String, dynamic> j) =>
      StoryPage(text: j['text'] as String, picture: (j['picture'] as String?) ?? '');
}

class StoryOption {
  const StoryOption({required this.picture, required this.label});
  final String picture;
  final String label;
}

class StoryQuestion {
  const StoryQuestion({required this.prompt, required this.options, required this.answer});
  final String prompt;
  final List<StoryOption> options;
  final int answer;

  factory StoryQuestion.fromJson(Map<String, dynamic> j) => StoryQuestion(
    prompt: j['prompt'] as String,
    options: ((j['options'] as List?) ?? const []).map((o) {
      final m = o as Map<String, dynamic>;
      return StoryOption(picture: (m['picture'] as String?) ?? '', label: (m['label'] as String?) ?? '');
    }).toList(),
    answer: (j['answer'] as num?)?.toInt() ?? 0,
  );
}

class Story {
  const Story({required this.id, required this.title, required this.cover, required this.pages, this.question});
  final String id;
  final String title;
  final String cover;
  final List<StoryPage> pages;
  final StoryQuestion? question;

  factory Story.fromJson(Map<String, dynamic> j) => Story(
    id: j['id'] as String,
    title: j['title'] as String,
    cover: (j['cover'] as String?) ?? '',
    pages: ((j['pages'] as List?) ?? const []).map((p) => StoryPage.fromJson(p as Map<String, dynamic>)).toList(),
    question: j['question'] == null ? null : StoryQuestion.fromJson(j['question'] as Map<String, dynamic>),
  );
}

/// Splits running text into words for read-along. Keeps punctuation attached
/// to the word for display; [bareWord] strips it for comparison.
List<String> tokenize(String text) => text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

String bareWord(String token) => token.replaceAll(RegExp(r'''[.,!?;:"'“”‘’()\-–—۔،؟!«»]'''), '').toLowerCase();
