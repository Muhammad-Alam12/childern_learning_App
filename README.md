# Harf · حرف

**Learn to read, letter by letter, in your own language.** Harf is a calm, offline Android app
that teaches children aged 3 to 7 to read in **English**, **Urdu** and **Arabic**.
No ads, no purchases, no tracking, no internet.

Repository: [`Muhammad-Alam12/childern_learning_App`](https://github.com/Muhammad-Alam12/childern_learning_App) (the app is called Harf).

| | | | |
| --- | --- | --- | --- |
| ![Splash](docs/screenshots/01_splash.png) | ![Onboarding](docs/screenshots/02_onboarding_languages.png) | ![Home, English](docs/screenshots/04_home_en.png) | ![Home, Urdu](docs/screenshots/05_home_ur.png) |
| Animated splash | Pick languages | Learning map (English) | Learning map (Urdu, RTL) |
| ![Tracing](docs/screenshots/06_letter_tracing.png) | ![Story](docs/screenshots/07_story_reader.png) | ![Parent](docs/screenshots/08_parent_dashboard.png) | ![Arabic letter shapes](docs/screenshots/09_arabic_letter_forms.png) |
| Letter tracing | Story read-along | Grown-up dashboard | Arabic letter shapes |

More: [Urdu onboarding](docs/screenshots/03_onboarding_welcome_ur.png) · [Blending in Urdu](docs/screenshots/10_blending_ur.png)

## Features

**For children**
- A **map of the learning path** in each language: Sounds → Letters → Letter shapes (Urdu, Arabic) → Blending → Words → Sentences → Stories, with spaced Review stops.
- **About 5-minute lessons**. A stop is passed at 80%; anything missed comes back once at the end of the lesson; older letters return for spaced review.
- **Adaptive difficulty**: answer choices grow from 2 to 4 as the child succeeds (3-4 year olds start with 2) and drop back if a child struggles.
- **Letter buddies**: letters with eyes that blink, wiggle and say their sound.
- **Finger tracing** with a guide outline, a stroke-order hint (numbered, animated strokes where the pack has them, otherwise a "start here" dot) and forgiving coverage-based scoring.
- **Blending**: tap each letter to hear its sound, push them together, hear the word, find the picture.
- **Read-along** sentences and three original stories per language, with word highlighting; every word can be tapped.
- **Voice instructions everywhere** and icon-only navigation, so no reading is needed to use the app.
- **Sticker book** and a **garden** that grows a flower for every lesson and a tree for every unit.
- Gentle feedback: soft shake for "not that one", confetti, cheerful sounds and haptics for success. **No streaks, no begging characters, no leaderboards, no timers.**

**For grown-ups** (behind a maths gate: add two two-digit numbers)
- Up to **4 child profiles**, each with their own languages, age, avatar and starting point ("beginner" or "knows some letters").
- **Daily time limit** (10-60 minutes or none) ending with a calm "time to play outside" screen; grown-ups can add 10 minutes.
- **Progress report**: letters learned per language, lessons done, minutes today and over the last 7 days, and the letters to practise next.
- **Voice check**: shows whether the phone has a text-to-speech voice for each language, with how to add one.
- App language (English, اردو, العربية), sound effects and vibration switches, and **"show the introduction again"**.

**Under the hood**
- Flutter, Riverpod, go_router; interface localised with ARB files in English, Urdu and Arabic, with full right-to-left layout.
- Bundled OFL fonts: **Andika** (designed for early readers), **Noto Nastaliq Urdu**, **Noto Naskh Arabic**.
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

Release APKs are signed with the debug key so they install directly ("Install unknown apps"
must be allowed). Use a real keystore before publishing to Google Play.

## Project layout

```
lib/
  content/      pack model, loader, validator
  learning/     curriculum (path), lesson planner, scoring, spaced review
  tracing/      glyph sampling and tolerance-based scoring
  core/         audio, storage, providers, router, theme, time limit, parent gate
  features/     splash, onboarding, home map, lesson + activities, rewards, time-up, parent area
  widgets/      letter buddy, confetti, logo, buttons
assets/packs/   en, ur, ar content packs (+ audio/ for recorded clips)
assets/sfx/     generated sound effects (tool/gen_sfx.py)
```

## Credits and licences

- Fonts: Andika (SIL International), Noto Nastaliq Urdu and Noto Naskh Arabic (Google), all under the SIL Open Font License 1.1 (texts in `assets/fonts/`, also shown in the app's Licences page).
- Sound effects: synthesised from code by `tool/gen_sfx.py`; dedicated to the public domain (CC0).
- Pictures: the phone's emoji font (Unicode 9 emoji, so they show on Android 7+).
- Logo, stories, sentences and word lists: original to this project.
