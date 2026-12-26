# Harf design: art direction and design system (v1.3)

> **v1.3, "phool patti".** The palette moved to warm ivory grounds and jewel accents, and three
> decorations drawn in code give Harf a look no other app has: a painted band of bunting and
> five-petal flowers at the top of child screens (`PhoolBand`), a white pinstripe inside every
> coloured button (`PinstripePainter`, applied by `Chunky`), and corner flowers with a dashed painted
> border on cards (`PhoolCornersPainter`, applied by `HarfCard`). Explore screens also sit on a faint
> flower pattern (`PhoolGround`). Decoration stays at the edges so the middle of every screen remains
> calm. All of it lives in `lib/widgets/ui/phool.dart`. The hex values in the table below are from
> v1.1; the current ones are in `lib/core/theme/app_theme.dart`.

Harf's look is our own. The direction took general inspiration from the kind of children's apps that
use a guide character, an illustrated world map and soft chunky cards, but no artwork, layout or
character was copied: every picture in the app is drawn in code in this repository.

**In one line:** a sunny picture book you can press. Pastel grounds keep it calm; a few saturated
accents say "tap me", "right!" and "listen"; everything a child touches is round, chunky and
presses down like a real button.

## Principles

1. **Calm ground, loud meaning.** Backgrounds are pastel; saturated colour is reserved for things that
   carry meaning (the next stop, the correct answer, the speaker). A child should find the one thing
   to tap without reading.
2. **Press, don't hover.** Every control has a solid darker "lip" under it and visibly sinks into it
   when pressed (pressed depth), with the tap sound and a light haptic.
3. **A friend shows the way.** Faza the fox says every instruction aloud, and the same words appear in
   her speech bubble. Friends cheer, never beg; no character ever asks a child to keep playing.
4. **Reading text stays readable.** Display type can be playful; the letters and words a child learns
   are always in the reading fonts (Andika, Noto Nastaliq Urdu, Noto Naskh Arabic), large, high
   contrast, and in the pack's own direction.
5. **Motion explains, then stops.** Animations show cause and effect (letters slide together to
   blend, a sticker flips over, a flower grows) and are short. All of it switches off with reduced
   motion.
6. **Grown-ups get a quieter room.** The parent area drops the bounce, the pastels and the
   characters for a neutral, plain layout.

## Palette

All tokens live in `lib/core/theme/app_theme.dart` (`HarfColors`).

| Role | Token | Hex |
| --- | --- | --- |
| App ground | `cream` | `#FFF6EA` |
| Card / paper | `paper` | `#FFFDF8` |
| Pastels | `peach` `mint` `skyLight` `lilac` `butter` `rose` | `#FFE8DA` `#DFF5E7` `#DDEEFF` `#ECE5FF` `#FFF2C2` `#FFE1EA` |
| Primary action (tangerine) | `coral` / lip `coralDark` | `#E8590C` / `#B4410A` |
| Right, go on, done | `leaf` / `leafDeep` | `#1F8A4C` / `#166B3A` |
| Listen, speak | `sky` / `skyDeep` | `#1C7ED6` / `#1662A8` |
| Words, shapes | `plum` / `plumDeep` | `#7048E8` / `#5230C0` |
| Stars, current stop | `sun` / `sunDeep` | `#FFC93C` / `#E0A500` |
| Text | `ink` / `inkSoft` | `#2A2140` / `#5B5370` |
| Locked, lines | `locked` `lockedDeep` `line` | `#D8D2C8` `#B9B1A4` `#EDE4D6` |
| Grown-up area | `adultBg` `adultAccent` `adultLine` | `#F5F3EF` `#3B5B7A` `#E6E1D8` |

Letter-buddy tiles cycle through eight saturated colours (`HarfColors.tiles`), each holding a white
glyph at 3:1 or more.

**World-map regions** (`MapTheme.all` in `lib/features/home/world_map.dart`), one per unit, cycling:
Sunny Meadow, Shell Beach, Whisper Forest, Cloud Mountains, Golden Dunes, Starry Sky, Snowy Valley,
Coral Sea. Each has a top/bottom ground, a banner colour (white text at 4.5:1+), island top and side
colours, and far/near scenery colours.

### Contrast (WCAG 2.1 AA)

Checked in `test/core/design_tokens_test.dart`:

- `ink` and `inkSoft` reach 4.5:1 on every ground (ink is 11.9:1 or more, inkSoft 5.7:1 or more).
- Every unit-banner colour holds small white text at 4.5:1.
- Accents that carry white icons or large bold labels (20sp+ bold) reach 3:1 (AA large text and
  non-text contrast).
- Map stop labels sit on white pills, so they read on any region, including the dark night sky.
- `test/widgets/accessibility_test.dart` also runs Flutter's `textContrastGuideline` on the grown-up
  area.

## Type

| Use | Font | Notes |
| --- | --- | --- |
| Display: titles, buttons, greetings (English UI) | **Fredoka** Medium/SemiBold/Bold | Rounded, friendly. Static instances cut from the OFL variable font, bundled in `assets/fonts/`. |
| Display in Urdu / Arabic UI | Noto Nastaliq Urdu / Noto Naskh Arabic | Fredoka has no Arabic script, so titles keep the reading fonts. |
| UI body text | Andika (English), Nastaliq (Urdu), Naskh (Arabic) | Andika is designed for early readers (single-storey a and g). |
| Reading content (letters, words, stories) | the pack's font | Always the pack's font and direction, whatever the UI language. |

Scale (sp): display 40-48 · headline 30 · headline small 25 · title 22 · title medium 16 bold ·
body 16 · label 14 bold. Reading content is bigger: letters 60-170, words 42-72, sentences 32-40.
Line heights: Andika 1.25, Fredoka 1.2, Naskh 1.45, Nastaliq 1.9 (Nastaliq needs the room).

## Spacing, radii, shadows

- **Spacing:** 4-point scale (`HarfSpace`): 4, 8, 12, 16, 24, 32.
- **Radii** (`HarfRadii`): chips 20, buttons 28, cards 28, big cards 36, sheets 32. Circles for icon
  buttons and avatars.
- **Shadows** (`HarfShadows`): a solid lip (no blur) under pressables, 4-7dp deep, in the darker shade
  of the face colour; cards get a cream lip plus one soft ambient shadow. Nothing uses grey drop
  shadows.

## Components

Reusable widgets in `lib/widgets/ui/` and `lib/widgets/`:

| Component | File | What it does |
| --- | --- | --- |
| `Chunky` | `ui/chunky.dart` | The pressable base: face + lip, sinks on press, tap sound + haptic, flattens when disabled, never smaller than 56x56dp. |
| `RoundButton` | `bouncy.dart` | Round icon button on `Chunky` (close, home, next, speaker). |
| `HarfButton` | `ui/components.dart` | Pill button with label (+ icon); kinds primary, go, listen, secondary. |
| `HarfChip` | `ui/components.dart` | Selectable chunky chip (languages, ages, avatars), reports "selected" to screen readers. |
| `HarfCard` | `ui/components.dart` | Soft rounded card with the cream lip. |
| `HarfProgressBar` | `ui/components.dart` | Chunky striped lesson progress with a shine; exposes its value. |
| `SpeechBubble` | `ui/components.dart` | Bubble with a tail toward the speaker; mirrors for RTL. |
| `HarfDialog` / `showHarfDialog` | `ui/components.dart` | Rounded pastel dialog with a soft pop-in (plain fade with reduced motion). |
| `AnswerCard` | `common.dart` | Big answer tile on `Chunky`: green and springy when right, soft and faded when not. |
| `SpeakerButton` | `common.dart` | Pulsing listen button with sound rings. |
| `Critter` | `critters/critter.dart` | The cast (below). |
| `ArtPicture` / `Pic` | `art/art_pictures.dart`, `common.dart` | Original drawings for pack items no emoji matches (`art:<id>`); `Pic` shows an emoji or a drawing. |
| `WorldMap`, `UnitBanner`, `IslandPainter` | `features/home/world_map.dart` | The illustrated home map. |
| `GuideBar` / `GuideController` | `features/lesson/guide.dart` | Fox + speech bubble on lesson screens. |
| `StickerReveal` | `features/lesson/sticker_reveal.dart` | Face-down sticker pack that flips over. |
| `StoryCard` | `features/lesson/activities/reading_activities.dart` | Illustrated story page card. |

## The cast

All four are drawn with `CustomPainter` in a 100x100 box (`CritterPainter`), so they are sharp at any
size and cost no assets.

| Character | Role | Where |
| --- | --- | --- |
| **Faza the fox** | Main guide; speaks every instruction | Lessons (with speech bubble), home map beside the current stop, splash, onboarding |
| **Dana the owl** | Calm and wise | Onboarding (languages), the grown-up gate |
| **Tito the turtle** | Patient gardener | Garden, onboarding (child), "play outside" |
| **Mishi the cat** | Sticker collector | Sticker book, onboarding (ready) |

Poses: `idle` (breathes, blinks at random intervals), `talk` (mouth moves while an instruction is
spoken), `happy` (smiles and waves), `thinking` (looks up, paw on chin, thought dots; shown after a
wrong answer), `cheer` (jumps with arms up and sparkles; shown after a right answer and at the end of
a lesson, where the whole cast cheers).

## Screens

- **Splash:** logo builds, letter bubbles in three scripts float up, Faza pops up to wave.
- **Onboarding:** each page has its own pastel wash and a friend; chunky language cards and chips.
- **Home - the world map:** one illustrated region per unit, scrolling in learning order. Two scenery
  layers: a far layer (hills, clouds, peaks, stars, sea, bubbles) that drifts at 55% of the scroll
  speed (parallax) and a near layer (flowers, shells, pines, cacti, coral) that moves with the map.
  Stops are themed islands; the current stop is tangerine and pulses with a sun halo and Faza stands
  beside it; done stops carry a star; locked stops are soft-greyed with a small lock and wiggle when
  tapped. Unit banners show the unit, the region name and its letters in the pack's direction. The
  whole map mirrors for Urdu and Arabic and glides to the new current stop after a lesson.
- **Lessons:** chunky progress bar; Faza with the spoken prompt in her bubble; she cheers on right
  answers and looks thoughtful on wrong ones.
  - *Letter intro:* the letter buddy on a soft stage, name, sound and picture word card.
  - *Tracing:* the letter's outline glows softly as a guide path; the child's line is a bright crayon
    with a glow and a shine, and a sparkle trail follows the finger; stars pop in when done.
  - *Blending:* tap each letter buddy, press the push button, the letters slide together and become
    the word.
  - *Word / picture choice:* big answer tiles; the picture prompt sits in a sky-blue circle.
  - *Story reader:* each page is an illustrated card (painted sky, sun, cloud and hill behind the
    picture, page number badge) with the text below; the word being read lights up in sun yellow;
    pages slide in from the reading side.
- **Rewards:** stars pop, the new sticker arrives face-down and flips over with a burst of light and
  a haptic; the whole cast cheers. The garden sprouts only the flowers earned since the last visit,
  with a sparkle as each one opens; Tito watches. The sticker book is a dotted page with sticker
  slots.
- **Grown-up area:** neutral ground, plain bordered cards, slate accent, no bounce or characters
  (except Dana on the gate).

## Motion rules

- Durations: fast 160ms (press), base 280ms, slow 420ms, page 380ms. Springy (`elasticOut`) only for
  things that pop in; `easeOutCubic` for entrances.
- Loops are slow and small: idle breathing, blinking, a gentle pulse on the current stop.
- **Reduced motion:** the phone's "remove animations" setting and the grown-up switch "Calmer motion"
  (parent area) both set `MediaQuery.disableAnimations`. Then: characters stand still, the current
  stop stops pulsing, sticker and garden show their end state, page and screen transitions cut
  straight over, confetti-like sparkles in tracing are skipped. `HarfMotion.reduced(context)` and
  `HarfMotion.of(context, d)` are the only way widgets read this.

## Accessibility

- **Tap targets:** every child-facing control is at least **56x56dp** (`kChildTapTarget`, enforced in
  `Chunky`); tested with a 56dp `MinimumTapTargetGuideline` on home, a lesson and onboarding, and
  Android's 48dp guideline on the grown-up area. Exception: individual words in read-along text are
  tappable at text size (they are a bonus; the page works without tapping them).
- **Contrast:** AA as above.
- **Screen readers:** every control has a label; chips and cards report "selected"; the progress bar
  reports its value; decorative characters are excluded from semantics.
- **No reading needed:** instructions are spoken and shown in the bubble; navigation is icon-only.
- **RTL:** layout, the world map, speech bubbles, page turns and blending all follow the language's
  direction.

## Haptics and sound

Existing sound effects (`assets/sfx`) are kept: tap, correct, try-again, success, sticker, page,
grow. Haptics: selection click on taps and wrong answers, light impact on right answers and opening a
stop, medium impact on lesson success and the sticker flip. Both follow the grown-up switches.

## Fonts and licences

| Font | Licence | Files |
| --- | --- | --- |
| Fredoka (The Fredoka Project Authors) | SIL OFL 1.1 | `assets/fonts/Fredoka-{Medium,SemiBold,Bold}.ttf`, `OFL-Fredoka.txt` |
| Andika (SIL International) | SIL OFL 1.1 | `Andika-{Regular,Bold}.ttf`, `OFL-Andika.txt` |
| Noto Nastaliq Urdu, Noto Naskh Arabic (Google) | SIL OFL 1.1 | `NotoNastaliqUrdu.ttf`, `NotoNaskhArabic.ttf` + OFL texts |

All four are listed on the in-app Licences page.
