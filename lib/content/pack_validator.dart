import 'art_ids.dart';
import 'pack.dart';

/// Checks a pack against the content rules in CONTENT_GUIDE.md.
/// Returns human-readable problems; an empty list means the pack is valid.
class PackValidator {
  static const minWords = 20;
  static const maxWords = 30;
  static const storiesRequired = 3;
  static const minStorySentences = 5;
  static const maxStorySentences = 6;

  static const _tatweel = '\u0640';

  static List<String> validate(Pack p) {
    final issues = <String>[];
    void check(bool ok, String msg) {
      if (!ok) issues.add('${p.id}: $msg');
    }

    void picture(String pic, String what) {
      check(pic.isNotEmpty, '$what has no picture');
      final art = artIdOf(pic);
      check(art == null || artPictureIds.contains(art), '$what uses unknown drawn picture "$pic"');
    }

    check(p.id.isNotEmpty, 'id is empty');
    check(p.ttsLocale.contains('-'), 'ttsLocale "${p.ttsLocale}" should look like en-US');
    check(p.unitSize >= 2 && p.unitSize <= 8, 'unitSize must be 2..8');
    check(p.letters.isNotEmpty, 'no letters');

    final letterIds = <String>{};
    final glyphs = <String>{};
    for (final l in p.letters) {
      check(letterIds.add(l.id), 'duplicate letter id ${l.id}');
      check(glyphs.add(l.glyph), 'duplicate glyph ${l.glyph}');
      check(l.glyph.isNotEmpty, 'letter ${l.id} has no glyph');
      check(l.name.isNotEmpty, 'letter ${l.id} has no name');
      check(l.soundSpeak.isNotEmpty, 'letter ${l.id} has no soundSpeak');
      check(l.exampleWord.isNotEmpty, 'letter ${l.id} has no exampleWord');
      picture(l.picture, 'letter ${l.id}');
      if (p.hasLetterForms) {
        final f = l.forms;
        check(f != null, 'letter ${l.id} needs forms (isolated/initial/medial/final)');
        if (f != null) {
          for (final pos in LetterPosition.values) {
            final form = f.of(pos);
            check(form.isNotEmpty, 'letter ${l.id} form ${pos.name} is empty');
            check(
              form.replaceAll(_tatweel, '').replaceAll('\u200d', '') == l.glyph,
              'letter ${l.id} form ${pos.name} "$form" must be the glyph plus joining marks',
            );
          }
        }
      }
      for (final s in l.strokes) {
        check(s.isNotEmpty, 'letter ${l.id} has an empty stroke');
        for (final pt in s) {
          check(
            pt.dx >= -0.1 && pt.dx <= 1.1 && pt.dy >= -0.1 && pt.dy <= 1.1,
            'letter ${l.id} stroke point $pt outside 0..1',
          );
        }
      }
    }

    check(
      p.words.length >= minWords && p.words.length <= maxWords,
      'needs $minWords-$maxWords words, has ${p.words.length}',
    );
    final wordIds = <String>{};
    for (final w in p.words) {
      check(wordIds.add(w.id), 'duplicate word id ${w.id}');
      picture(w.picture, 'word ${w.id}');
      check(w.letters.isNotEmpty, 'word ${w.id} has no letters');
      final unknown = w.letters.where((id) => !letterIds.contains(id)).toList();
      check(unknown.isEmpty, 'word ${w.id} uses unknown letters $unknown');
      if (unknown.isEmpty) {
        final spelled = w.letters.map((id) => p.letter(id).glyph).join();
        check(spelled == w.text.toLowerCase(), 'word ${w.id}: letters spell "$spelled", text is "${w.text}"');
      }
    }

    final sentenceIds = <String>{};
    check(p.sentences.length >= 2, 'needs at least 2 sentences');
    for (final s in p.sentences) {
      check(sentenceIds.add(s.id), 'duplicate sentence id ${s.id}');
      check(tokenize(s.text).isNotEmpty, 'sentence ${s.id} is empty');
      picture(s.picture, 'sentence ${s.id}');
    }

    check(p.stories.length == storiesRequired, 'needs $storiesRequired stories, has ${p.stories.length}');
    final storyIds = <String>{};
    for (final s in p.stories) {
      check(storyIds.add(s.id), 'duplicate story id ${s.id}');
      check(s.title.isNotEmpty, 'story ${s.id} has no title');
      check(
        s.pages.length >= minStorySentences && s.pages.length <= maxStorySentences,
        'story ${s.id} needs $minStorySentences-$maxStorySentences sentences, has ${s.pages.length}',
      );
      picture(s.cover, 'story ${s.id} cover');
      for (final page in s.pages) {
        check(page.text.trim().isNotEmpty, 'story ${s.id} has an empty page');
        picture(page.picture, 'story ${s.id} page');
      }
      final q = s.question;
      if (q != null) {
        check(q.options.length >= 2, 'story ${s.id} question needs 2+ options');
        check(q.answer >= 0 && q.answer < q.options.length, 'story ${s.id} answer index out of range');
        for (final o in q.options) {
          picture(o.picture, 'story ${s.id} option ${o.label}');
        }
      }
    }
    return issues;
  }
}
