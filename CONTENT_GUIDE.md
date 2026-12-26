# Adding a language to Harf

Everything a child sees or hears in a lesson comes from a **content pack**. The app code has no
language content in it, so a new language is a new pack.

## 1. Create the pack

1. Make a folder `assets/packs/<code>/` (for example `assets/packs/ps/` for Pashto).
2. Add `assets/packs/<code>/pack.json` (format below). Copy `assets/packs/ar/pack.json` as a starting point for a right-to-left script, or `en` for left-to-right.
3. Add an `audio/` folder inside it (it can stay empty).
4. Add the code to `assets/packs/index.json`: `{"packs": ["en", "ur", "ar", "ps"]}`.
5. List the two folders under `flutter: assets:` in `pubspec.yaml`:
   ```yaml
   - assets/packs/ps/
   - assets/packs/ps/audio/
   ```
   (Flutter needs every asset folder listed; this is the only code-side change.)
6. If the script needs a font that is not bundled, add an OFL font under `assets/fonts/`, declare it in `pubspec.yaml` and set `fontFamily` in the pack.
7. Run `flutter test`. `test/content/pack_test.dart` validates every pack in the index with the same rules the app uses (`lib/content/pack_validator.dart`). Add your code to the loop in that test.

The new language then appears in onboarding, the child editor, the home map and the parent report.

## 2. pack.json format

```jsonc
{
  "schemaVersion": 1,
  "id": "ps",                    // same as the folder name
  "name": "Pashto",              // English name (parent area)
  "nativeName": "پښتو",          // shown to children and parents
  "direction": "rtl",            // "ltr" or "rtl"
  "ttsLocale": "ps-AF",          // text-to-speech voice
  "fontFamily": "NotoNaskhArabic",
  "hasLetterForms": true,        // adds the "Letter shapes" stage
  "unitSize": 4,                 // letters per unit on the map (2-8)
  "sightWords": ["دا", "په"],     // common words that need not be decodable
  "letters": [
    {
      "id": "be",                // stable id, used in progress and audio file names
      "glyph": "ب",
      "upper": null,             // optional capital (English)
      "name": "بې",              // spoken letter name
      "sound": "بَ",             // short label shown under the letter
      "soundSpeak": "بَ",        // what text-to-speech says for the sound
      "exampleWord": "بطه",
      "picture": "🦆",           // an emoji (Unicode 9 or older for Android 7) or "art:<id>" (see Pictures)
      "joins": true,             // false for letters that never join to the next one
      "forms": {                 // required when hasLetterForms is true
        "isolated": "ب", "initial": "بـ", "medial": "ـبـ", "final": "ـب"
      },
      "strokes": [[[0.5, 0], [0.5, 1]]]  // optional stroke-order hint, 0..1 in the letter's ink box
    }
  ],
  "words": [                     // 20-30 picturable words
    {"id": "w1", "text": "باب", "picture": "🚪", "letters": ["be", "alif", "be"]}
  ],
  "sentences": [                 // at least 2
    {"id": "s1", "text": "دا کور دی.", "picture": "🏠"}
  ],
  "stories": [                   // exactly 3, each 5-6 sentences, original text only
    {
      "id": "my-story", "title": "...", "cover": "🐟",
      "pages": [{"text": "...", "picture": "🐟"}],
      "question": {"prompt": "...", "options": [{"picture": "🐋", "label": "..."}], "answer": 0}
    }
  ]
}
```

### Rules the validator checks

- Letter ids and glyphs are unique; every letter has a name, `soundSpeak`, example word and picture.
- With `hasLetterForms`, all four forms exist and contain the glyph plus only joining marks (tatweel `ـ` or zero-width joiner).
- 20-30 words; every word's `letters` exist and spell the word exactly (no diacritics, no letters outside the pack).
- At least 2 sentences; exactly 3 stories of 5-6 sentences; question answers are in range.
- Stroke points sit inside 0..1.
- Every picture (letters, words, sentences, story covers, pages and answer options) is set, and an `art:` picture names a drawing Harf has.

### Pictures

A picture must show exactly what the word or sentence says. Use an emoji when one matches; when none does
(no "red cap", "log", "bug net" or "dates" emoji on Android 7), use one of Harf's own drawings, made in code
in `lib/widgets/art/art_pictures.dart`:

| id | shows | used for |
| --- | --- | --- |
| `art:red-cap` | a red baseball cap | "Pip has a red cap", "Dad has a red cap", ٹوپی |
| `art:log` | a log lying down | "Pip runs to a big log" |
| `art:bug-net` | a bug-catching net | "Sam has a net" |
| `art:mud` | a mud puddle | "Max lands in the mud" |
| `art:box-tumble` | a box tipping over | "The box tips and rolls!" |
| `art:pot` | a clay pot | Urdu ظرف (vessel) |
| `art:red-ball` | a plain red ball | Urdu "a red ball" |
| `art:dates` | dates with a palm frond | Arabic تمر |
| `art:chair-ball` | a ball under a chair | Arabic "under the chair" |
| `art:apple-tree` | a tree with red apples | Arabic شجرة التفاح |
| `art:yak` | a yak | English "yak" |

To add one, draw it in that file (a 100x100 box), add its id to `lib/content/art_ids.dart`, and the tests
check that every id has a drawing.

The v1.1 audit replaced these mismatches: sun hat for "red cap", tree for "log", goal net for a bug net,
sweat drops for "mud", whirlwind for "rolls", ox for "yak", football for "a red ball", envelope for Urdu ظرف,
palm tree for "dates", sofa for "chair", plain tree for "apple tree".

### Writing good content

- Order letters for teaching, not alphabetically, when the script allows it (English uses s a t p i n m d ...), so words can be blended early. Arabic-script packs use the traditional order.
- Prefer words made only of letters from early units; the app picks the most decodable words for each Blending stop.
- Keep stories short, warm and original. Do not copy text from books or other apps.
- Have a native speaker and an early-years teacher review every pack before release.

## 3. Recorded audio (optional)

Text-to-speech is used by default. Drop an MP3 into `assets/packs/<code>/audio/` and it replaces
text-to-speech for that item automatically, no code change:

| File | Played for |
| --- | --- |
| `letter-<letterId>-name.mp3` | the letter's name |
| `letter-<letterId>-sound.mp3` | the letter's sound |
| `example-<letterId>.mp3` | the letter's example word |
| `word-<wordId>.mp3` | a word |
| `sentence-<sentenceId>.mp3` | a sentence |
| `story-<storyId>-title.mp3`, `story-<storyId>-<page>.mp3`, `story-<storyId>-question.mp3` | stories (pages from 0) |
| `ui-<key>.mp3` in the folder of an interface language (`en`, `ur`, `ar`) | spoken instructions, e.g. `ui-trace.mp3`, `ui-listen-picture.mp3`, `ui-home-hint.mp3` |

## 4. Interface language (optional)

Children's content and the interface are separate: a Pashto pack works with the interface in
English, Urdu or Arabic. To translate the interface itself, add `lib/l10n/app_<code>.arb`
(copy `app_en.arb`), add the code to `supportedUiLanguages` in `lib/app.dart` and a voice
locale in `ttsLocaleForUi` (`lib/core/providers.dart`).
