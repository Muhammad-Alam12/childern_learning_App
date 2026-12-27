# Harf · حرف

**Learn to read, letter by letter, in your own language.** Harf is a calm, offline Android app
that teaches children aged 3 to 7 to read in **English**, **Urdu** and **Arabic**.
No ads, no purchases, no tracking, no internet.

Repository: [`Muhammad-Alam12/childern_learning_App`](https://github.com/Muhammad-Alam12/childern_learning_App) (the app is called Harf).

| | | | |
| --- | --- | --- | --- |
| ![Home, English](docs/screenshots/04_home_en.png) | ![Home, Urdu](docs/screenshots/05_home_ur.png) | ![Tracing](docs/screenshots/06_letter_tracing.png) | ![Story](docs/screenshots/07_story_reader.png) |
| World map (English) | World map (Urdu, right-to-left) | Tracing with a glowing guide | Illustrated story pages |
| ![Rewards](docs/screenshots/11_rewards_sticker.png) | ![Garden](docs/screenshots/12_garden.png) | ![Onboarding](docs/screenshots/02_onboarding_languages.png) | ![Parent](docs/screenshots/08_parent_dashboard.png) |
| Sticker reveal | Growing garden | Onboarding | Grown-up area |

More: [splash](docs/screenshots/01_splash.png) · [Urdu welcome](docs/screenshots/03_onboarding_welcome_ur.png) ·
[Arabic letter shapes](docs/screenshots/09_arabic_letter_forms.png) · [blending in Urdu](docs/screenshots/10_blending_ur.png) ·
[sticker book](docs/screenshots/13_sticker_book.png) · [further along the map](docs/screenshots/14_home_world_map.png) ·
[meet a letter, Urdu](docs/screenshots/15_meet_letter_ur.png)

## Fixed in 1.5.1

- The garden and sticker book now grow from the ABC, 123 and Deen corners too: every finished game or
  test grows a flower, and every third one wins a sticker. An empty garden has a "Go and play" button,
  and tapping the turtle replays the growing.
- Tapping a locked sticker says how to win it.
- Tap the child's picture or name on the home screen to change their name and age (after the grown-up
  check), even with only one child.

## What's new in 1.5: Qaida, Quran and important people (all free)

- **Noorani Qaida in 8 lessons**: the letters, joined shapes, zabar/zer/pesh, tanween, long sounds
  (madd), sukoon, shadd, and first Quran words. Tap any item to hear it.
- **12 short surahs** (Al-Fatiha and Al-Asr, then Al-Fil to An-Nas), ayah by ayah with the meaning in
  Urdu or English. Al-Fatiha, Al-Ikhlas, Al-Kawthar and Al-Asr are **word by word**: tap a word to see
  and hear its meaning.
- **13 more duas**: leaving and coming home, masjid, toilet, clothes, mirror, travel, for parents,
  Rabbana atina, istighfar and sneezing.
- **Important people**: the 14 Masoomeen for Shia families; the Prophet ﷺ, the four Khulafa-e-Rashideen,
  Khadija, Aisha, Fatima, Hasan and Husain, and Bilal for Sunni families.
- Everything is free. Recitation audio will come once a licensed qari recording is available; until
  then the phone voice reads only meanings and single Qaida sounds.

![Surah word by word](docs/screenshots/31_surah_fatiha.png)

## What's new in 1.4: My Deen

A gentle Islamic basics corner for young children, inside ABC and 123 (green "My Deen" tile).

- **Sunni or Shia**: the family picks once (a grown-up can switch at the top of the page). The Kalima,
  the pillars (Arkan-e-Islam, or Usul-e-Deen and Furu-e-Deen), the wudu steps, how we pray, and notes
  on the Islamic months follow that choice. Everything else is shared.
- **Kalima, pillars, wudu step by step, namaz** (the five prayers with their rakats, and the positions
  with what to say), **10 daily duas**, **6 short surahs** (Al-Fatiha, Al-Ikhlas, Al-Falaq, An-Nas,
  Al-Kawthar, Al-Asr), **12 names of Allah**, **good manners**, and the **12 Islamic months**.
- Arabic is shown in full with harakat, with the meaning in Urdu or English (and the Latin spelling in
  English). The speaker reads the meaning; the phone voice never recites Quran.
- **Qaida**: all 28 Arabic letters with zabar, zer and pesh to hear.
- **Wudu game** (tap the steps in order) and a **Deen quiz** with stars.

![My Deen](docs/screenshots/26_deen_kalima.png)

## What's new in 1.3: our own "phool patti" look, spelling and word pairs

- **A look of its own**, inspired by hand-painted South Asian truck art and drawn entirely in code
  (`lib/widgets/ui/phool.dart`): a painted band of bunting and flowers along the top of the screens,
  a white pinstripe painted inside every coloured button, little corner flowers and a dashed painted
  border on cards, a faint flower pattern on Explore grounds, and a warmer jewel-tone palette
  (marigold, peacock teal, emerald, royal blue, magenta). Big buttons, readable fonts, 56dp tap
  targets and AA contrast are unchanged and still checked by tests.
- **Spell the word** (English and Urdu): see the picture, hear the word, tap its letters in order. The
  Urdu word joins up as it is built. Short words and fewer extra letters for 3-4 year olds.
- **English and Urdu words**: 40 picture cards (cat · بلی, sun · سورج ...) that say both words, and a
  game that asks for the Urdu word, then the English one.

![Explore hub](docs/screenshots/16_explore_hub.png)

## What's new in 1.2: the ABC and 123 corner

A new **ABC 123** button on the home map opens a free-play corner for **English and Urdu**. The lessons,
world map, rewards and grown-up area are unchanged.

| | | | |
| --- | --- | --- | --- |
| ![Explore hub](docs/screenshots/16_explore_hub.png) | ![English alphabet](docs/screenshots/17_alphabet_en.png) | ![Urdu alphabet](docs/screenshots/18_alphabet_ur.png) | ![Letter page](docs/screenshots/19_letter_page.png) |
| ABC and 123 corner | All 26 English letters | All 38 Urdu letters | One letter: name, sound, pictures, tracing |
| ![Test](docs/screenshots/20_test_ur.png) | ![Number](docs/screenshots/21_number.png) | ![Math](docs/screenshots/22_math_add.png) | ![Trace one by one](docs/screenshots/24_trace_series_ur.png) |
| Leveled tests | Numbers 0-20 | Math games | Trace one by one |

- **Full alphabets**: every English (A-Z) and Urdu (ا to ے) letter with pictures: the pack's example word plus an animal and a thing for each letter (for example B: ball, bear, banana; ب: بلی، بکری، بطخ). Letters that never start a word (ڑ، ھ، ے ...) show where they sit in the word instead.
- **One letter at a time**: big letter (capital and small, or the Urdu joined shapes), buttons for its **name** and its **sound**, a **"Sing it"** chant (letter, sound, sound, every picture word), the word with the letter coloured, and arrows to go through the alphabet one by one.
- **Ways to remember**: look at the shape, hear the name and sound, sing it, draw it, and (Urdu) its shapes at the start, middle and end of a word.
- **Draw every letter**: on each letter page, and in **"Trace one by one"**, which walks through the whole alphabet (or numbers) and moves on after each good drawing. Two modes: **with help** (glowing guide) and **on my own** (blank board; the drawing is fitted to the letter's size and judged on its shape).
- **Memory games**: memory match (letter and picture pairs), sound hunt, shape shadow (a blurred letter), big and small (A/a) or letter shapes (ـبـ to ب), first letter, what comes next, missing letter.
- **Leveled tests**, 5 levels per language: listen and find, picture to letter, sound to letter, missing letter, draw from memory. Stars (1-3) are saved per child; each level opens once the one before has a star. Choices drop to fewer for 3-4 year olds, and look-alike sounds (س/ص/ث, c/k ...) are never offered together.
- **Numbers and math**: numbers 0-20 in English and Urdu (۰-۲۰), with the spoken name, pictures to **count along** (each one grows as it is counted), and tracing. Six math levels: count, find the number, which is more, add, take away, number order.
- Content lives in `lib/features/explore/explore_data.dart`; interface words for English, Urdu and Arabic in `explore_strings.dart`. Recorded clips (`letter-<id>-name.mp3`, `letter-<id>-sound.mp3`) are reused automatically.

## What's new in 1.1

An original redesign ([docs/DESIGN.md](docs/DESIGN.md)): a pastel, chunky look with a rounded display
font (Fredoka), a cast of four friends drawn in code (Faza the fox guides every lesson, with Dana the
owl, Tito the turtle and Mishi the cat), an illustrated **world map** with a themed region per unit
and parallax scenery, glowing tracing with a sparkle trail, illustrated story pages, a flipping
sticker reveal, a garden that sprouts only what is new, and a calmer grown-up area. Pictures that did
not match their words were replaced (for example "Pip has a red cap" now shows a red cap), 56dp tap
targets, AA contrast and a "Calmer motion" switch were added.

## Features

**For children**
- An illustrated **world map** in each language, one themed region per unit (meadow, beach, forest, mountains, dunes, night sky, snow, coral sea), with the learning path: Sounds → Letters → Letter shapes (Urdu, Arabic) → Blending → Words → Sentences → Stories, with spaced Review stops.
- **About 5-minute lessons**. A stop is passed at 80%; anything missed comes back once at the end of the lesson; older letters return for spaced review.
- **Adaptive difficulty**: answer choices grow from 2 to 4 as the child succeeds (3-4 year olds start with 2) and drop back if a child struggles.
- **A guide and friends**: Faza the fox says every instruction and shows it in a speech bubble, cheers right answers and thinks along on wrong ones; her friends cheer at the end of each lesson.
- **Letter buddies**: letters with eyes that blink, wiggle and say their sound.
- **Finger tracing** with a softly glowing guide outline, a sparkle trail, a stroke-order hint (numbered, animated strokes where the pack has them, otherwise a "start here" dot) and forgiving coverage-based scoring.
- **Blending**: tap each letter to hear its sound, push them together, hear the word, find the picture.
- **Read-along** sentences and three original stories per language, with word highlighting; every word can be tapped.
- **Voice instructions everywhere** and icon-only navigation, so no reading is needed to use the app.
- **Sticker book** (each new sticker flips over to reveal itself) and a **garden** that grows a flower for every lesson and a tree for every unit.
- Gentle feedback: soft shake for "not that one", confetti, cheerful sounds and haptics for success. **No streaks, no begging characters, no leaderboards, no timers.**

**For grown-ups** (behind a maths gate: add two two-digit numbers)
- Up to **4 child profiles**, each with their own languages, age, avatar and starting point ("beginner" or "knows some letters").
- **Daily time limit** (10-60 minutes or none) ending with a calm "time to play outside" screen; grown-ups can add 10 minutes.
- **Progress report**: letters learned per language, lessons done, minutes today and over the last 7 days, and the letters to practise next.
- **Voice check**: shows whether the phone has a text-to-speech voice for each language, with how to add one.
- App language (English, اردو, العربية), sound effects, vibration and **calmer motion** switches, and **"show the introduction again"**.

**Under the hood**
- Flutter, Riverpod, go_router; interface localised with ARB files in English, Urdu and Arabic, with full right-to-left layout.
- Bundled OFL fonts: **Fredoka** (rounded display), **Andika** (designed for early readers), **Noto Nastaliq Urdu**, **Noto Naskh Arabic**.
- **Design system** in code: tokens (`lib/core/theme/app_theme.dart`), chunky components (`lib/widgets/ui/`), characters and drawings painted with `CustomPainter` (no image assets). See [docs/DESIGN.md](docs/DESIGN.md).
- **Accessibility**: child tap targets of at least 56dp, WCAG AA text contrast, reduced motion (phone setting or the grown-up switch), screen-reader labels; all checked by tests.
- **Content packs** in `assets/packs/<lang>/pack.json`; the code holds no language content.
- **Audio**: on-device text-to-speech (`flutter_tts`, en-US / ur-PK / ar-SA) through an `AudioService`; a recorded clip at `assets/packs/<lang>/audio/<id>.mp3` overrides speech automatically. If a voice is missing the text is still shown and the parent area says so.
- **Never loses progress**: saved on the phone after every answer, with a backup copy used if the main copy is ever unreadable.
- **No network**: no network code and no INTERNET permission.

## Add a language

Add `assets/packs/<code>/pack.json`, list it in `assets/packs/index.json` and in `pubspec.yaml`
assets, and run the tests (they validate every pack). Full format, rules and audio file names:
**[CONTENT_GUIDE.md](CONTENT_GUIDE.md)**.

## Research

What the best reading apps do well, what parents complain about, the dark patterns to avoid,
and what Harf adopted: **[docs/RESEARCH.md](docs/RESEARCH.md)**.

## Build and test

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release --split-per-abi   # debug-signed, installs directly
```

CI (`.github/workflows/android.yml`, Flutter 3.41.9) runs analyze and tests, builds split-per-ABI
release APKs, checks 16 KB page alignment and uploads the `harf-arm64-v8a` APK as an artifact.

Regenerate the screenshots and brand images (rendered with the real fonts):

```bash
flutter test --update-goldens test/screenshots test/tool
dart run flutter_launcher_icons && dart run flutter_native_splash:create
```

`flutter_native_splash:create` rewrites `AndroidManifest.xml` and drops
`android:screenOrientation="portrait"`; put it back (a test, `test/core/manifest_test.dart`, fails until you do).

Release APKs are signed with the debug key so they install directly ("Install unknown apps"
must be allowed). Use a real keystore before publishing to Google Play.

## Project layout

```
lib/
  content/      pack model, loader, validator
  learning/     curriculum (path), lesson planner, scoring, spaced review
  tracing/      glyph sampling and tolerance-based scoring
  core/         audio, storage, providers, router, theme, time limit, parent gate
  features/     splash, onboarding, home map, lesson + activities, explore (ABC and 123 corner), rewards, time-up, parent area
  widgets/      ui/ (chunky components), critters/ (the cast), art/ (drawn pictures), letter buddy, confetti, logo
assets/packs/   en, ur, ar content packs (+ audio/ for recorded clips)
assets/sfx/     generated sound effects (tool/gen_sfx.py)
```

## Credits and licences

- Fonts: Fredoka (The Fredoka Project Authors), Andika (SIL International), Noto Nastaliq Urdu and Noto Naskh Arabic (Google), all under the SIL Open Font License 1.1 (texts in `assets/fonts/`, also shown in the app's Licences page).
- Sound effects: synthesised from code by `tool/gen_sfx.py`; dedicated to the public domain (CC0).
- Pictures: the phone's emoji font (Unicode 9 emoji, so they show on Android 7+), plus original drawings in code where no emoji matches the word (`art:` pictures, see [CONTENT_GUIDE.md](CONTENT_GUIDE.md#pictures)).
- Characters (fox, owl, turtle, cat), world map, logo, stories, sentences and word lists: original to this project.
