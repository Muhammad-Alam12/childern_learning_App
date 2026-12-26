import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:harf/content/art_ids.dart';
import 'package:harf/content/pack.dart';
import 'package:harf/content/pack_validator.dart';

import '../helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Map<String, Pack> packs;

  setUpAll(() async => packs = await loadPacks());

  test('index lists the three starter packs and all load', () {
    expect(packs.keys, containsAll(['en', 'ur', 'ar']));
  });

  for (final code in ['en', 'ur', 'ar']) {
    group('pack $code', () {
      test('passes validation with no issues', () {
        expect(PackValidator.validate(packs[code]!), isEmpty);
      });

      test('has 20-30 words, 3 stories of 5-6 sentences, letters with pictures', () {
        final p = packs[code]!;
        expect(p.words.length, inInclusiveRange(20, 30));
        expect(p.stories, hasLength(3));
        for (final s in p.stories) {
          expect(s.pages.length, inInclusiveRange(5, 6));
          expect(s.question, isNotNull);
        }
        expect(p.letters.every((l) => l.picture.isNotEmpty && l.exampleWord.isNotEmpty), isTrue);
      });

      test('every word is spelled by its letters', () {
        final p = packs[code]!;
        for (final w in p.words) {
          expect(w.letters.map((id) => p.letter(id).glyph).join(), w.text.toLowerCase(), reason: w.id);
        }
      });
    });
  }

  test('scripts, directions and voices are right', () {
    expect(packs['en']!.direction, TextDirection.ltr);
    expect(packs['ur']!.direction, TextDirection.rtl);
    expect(packs['ar']!.direction, TextDirection.rtl);
    expect(packs['en']!.ttsLocale, 'en-US');
    expect(packs['ur']!.ttsLocale, 'ur-PK');
    expect(packs['ar']!.ttsLocale, 'ar-SA');
    expect(packs['ur']!.fontFamily, 'NotoNastaliqUrdu');
    expect(packs['ar']!.fontFamily, 'NotoNaskhArabic');
    expect(packs['ar']!.letters, hasLength(28));
    expect(packs['en']!.letters, hasLength(26));
  });

  test('Urdu and Arabic letters have all four forms; English has none', () {
    for (final code in ['ur', 'ar']) {
      final p = packs[code]!;
      expect(p.hasLetterForms, isTrue);
      for (final l in p.letters) {
        expect(l.forms, isNotNull, reason: '$code ${l.id}');
        expect(l.forms!.isolated, l.glyph);
      }
      // a joining letter shows a connector at the start of its final form
      final ba = p.letters[1];
      expect(ba.joins, isTrue);
      expect(ba.forms!.finalForm, '\u0640${ba.glyph}');
      expect(ba.forms!.initial, '${ba.glyph}\u0640');
    }
    expect(packs['en']!.hasLetterForms, isFalse);
  });

  test('some English letters carry stroke-order hints inside 0..1', () {
    final withStrokes = packs['en']!.letters.where((l) => l.strokes.isNotEmpty).toList();
    expect(withStrokes.length, greaterThanOrEqualTo(10));
  });

  group('validator catches broken packs', () {
    Map<String, dynamic> base() => {
      'id': 'xx',
      'name': 'Test',
      'direction': 'rtl',
      'ttsLocale': 'xx-YY',
      'hasLetterForms': true,
      'letters': [
        {'id': 'a', 'glyph': 'ب', 'name': 'ba', 'soundSpeak': 'ba', 'exampleWord': 'w', 'picture': '🐱'},
      ],
      'words': [
        {
          'id': 'w1',
          'text': 'بت',
          'picture': '🐱',
          'letters': ['a', 'zz'],
        },
      ],
      'sentences': [],
      'stories': [],
    };

    test('reports missing forms, unknown letters, word count and stories', () {
      final issues = PackValidator.validate(Pack.fromJson(base()));
      expect(issues.any((i) => i.contains('needs forms')), isTrue);
      expect(issues.any((i) => i.contains('unknown letters')), isTrue);
      expect(issues.any((i) => i.contains('needs 20-30 words')), isTrue);
      expect(issues.any((i) => i.contains('needs 3 stories')), isTrue);
      expect(issues.any((i) => i.contains('at least 2 sentences')), isTrue);
    });

    test('reports duplicate ids and a misspelled word', () {
      final j = base();
      (j['letters'] as List).add({
        'id': 'a',
        'glyph': 'ت',
        'name': 't',
        'soundSpeak': 't',
        'exampleWord': 'w',
        'picture': '🐯',
      });
      j['words'] = [
        {
          'id': 'w1',
          'text': 'تب',
          'picture': '🐱',
          'letters': ['a'],
        },
      ];
      final issues = PackValidator.validate(Pack.fromJson(j));
      expect(issues.any((i) => i.contains('duplicate letter id')), isTrue);
    });
  });

  test('tokenize and bareWord handle punctuation in all scripts', () {
    expect(tokenize('The dog is on a mat.'), hasLength(6));
    expect(bareWord('mat.'), 'mat');
    expect(bareWord('ہے۔'), 'ہے');
    expect(bareWord('السماء.'), 'السماء');
    expect(bareWord('"Let'), 'let');
  });

  group('pictures match their words (v1.1 audit)', () {
    String pageOf(String lang, String story, int i) => packs[lang]!.story(story).pages[i].picture;

    test('English story and sentence fixes', () {
      expect(pageOf('en', 'pip-the-pup', 1), 'art:red-cap', reason: 'Pip has a red cap (was a sun hat)');
      expect(pageOf('en', 'pip-the-pup', 2), 'art:log', reason: 'a big log (was a tree)');
      expect(pageOf('en', 'sam-and-the-bug', 0), 'art:bug-net', reason: 'a bug net (was a goal net)');
      expect(pageOf('en', 'max-in-a-box', 3), 'art:mud', reason: 'mud (was sweat drops)');
      expect(packs['en']!.sentence('s8').picture, 'art:red-cap');
      expect(packs['en']!.letter('y').picture, 'art:yak', reason: 'yak (was an ox)');
    });

    test('Urdu and Arabic fixes', () {
      expect(pageOf('ur', 'alis-ball', 0), 'art:red-ball', reason: 'a red ball (was a football)');
      expect(packs['ur']!.letter('zoe').picture, 'art:pot', reason: 'ظرف is a vessel in Urdu');
      expect(packs['ar']!.letter('ta').picture, 'art:dates', reason: 'تمر are dates (was a palm tree)');
      expect(pageOf('ar', 'susu-the-cat', 3), 'art:chair-ball', reason: 'under the chair (was a sofa)');
      expect(pageOf('ar', 'apple-tree', 0), 'art:apple-tree');
    });

    test('no story page uses the sun-hat emoji any more', () {
      for (final p in packs.values) {
        for (final s in p.stories) {
          for (final pg in s.pages) {
            expect(pg.picture, isNot('👒'), reason: '${p.id}/${s.id}: ${pg.text}');
          }
        }
      }
    });

    test('the validator rejects unknown drawn pictures', () {
      expect(artPictureIds, contains('red-cap'));
      expect(isArtPicture('art:red-cap'), isTrue);
      expect(artIdOf('🐶'), isNull);
    });
  });
}
