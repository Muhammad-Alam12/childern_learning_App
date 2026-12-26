# What the best reading apps do, and what Harf adopted

A short, bounded research pass (about 15 minutes, December 2026) before the v1 design was
finalised. Sources are linked; each finding is followed by what Harf v1 does about it.

## 1. Science of Reading

**Findings**

- Effective early reading teaches five things explicitly and systematically: phonemic
  awareness, phonics, fluency, vocabulary and comprehension
  ([NCIL overview](https://improvingliteracy.org/resource/the-science-of-reading-an-overview),
  [National Reading Panel findings](https://www.nichd.nih.gov/publications/pubs/nrp/findings)).
- Children should hear and play with sounds, learn letter-sound links, then **blend sounds
  left to right** (or in reading order) into words, and read decodable words in isolation and
  in text ([IES/WWC Foundational Skills practice guide](https://ies.ed.gov/ncee/wwc/Docs/practiceGuide/wwc_foundationalreading_040717.pdf)).
- **Decodable texts** let beginners apply the letter-sounds they have been taught; they should
  follow the same sequence as the phonics lessons
  ([Iowa Reading Research Center](https://irrc.education.uiowa.edu/blog/2020/11/role-decodable-readers-phonics-instruction),
  [NSW Education](https://education.nsw.gov.au/teaching-and-learning/curriculum/literacy-and-numeracy/teaching-and-learning-resources/literacy/effective-reading-in-the-early-years-of-school/decodable-texts)).

**Adopted**

- The learning path is Sounds (phonemic awareness) -> Letters (see, hear, trace) -> Letter
  shapes (Urdu/Arabic) -> Blending -> Words (vocabulary) -> Sentences (fluency, read-along)
  -> Stories (fluency + one comprehension question).
- English letters follow a synthetic-phonics order (s a t p i n m d ...) so real words can be
  blended after the second unit.
- Blending and Words stops pick the **most decodable words** for the letters taught so far
  (`Curriculum.pickWords`), so practice matches teaching. Stories use short, mostly
  decodable sentences plus a small list of sight words per pack.
- Blending is animated: tap each letter to hear its sound, then push the letters together to
  hear the word (the same decode-then-blend sequence Duolingo ABC animates).

## 2. What top apps do best

| App | What it does best | Source |
| --- | --- | --- |
| Duolingo ABC | Lessons of 5 minutes or less; a clear path; tracing, read-along with highlighting; animations that show decoding step by step | [How we teach](https://abc.duolingo.com/how-we-teach), [Android engineering blog](https://blog.duolingo.com/a-good-read-building-duolingo-abc-for-android), [Common Sense](https://www.commonsensemedia.org/app-reviews/duolingo-abc-learn-to-read) |
| Khan Academy Kids | Non-profit, no ads; adapts to age and performance; read-to-me with word highlighting; every text element can be tapped to hear it; an expressive guide character that celebrates | [Khan Kids ELA](https://www.khanacademy.org/kids/ela), [ELL design notes](https://blog.khanacademy.org/supporting-english-language-acquisition-with-khan-academy-kids) |
| Endless Alphabet / Reader | Letters that come alive (wiggle, blink, say their sound) when touched; immediate response to every touch; no high scores, failures or stress | [Horn Book review](https://www.hbook.com/story/endless-alphabet-app-review), [Originator](https://www.originatorkids.com/endless-reader-2), [Kidscreen interview](https://kidscreen.com/2014/05/22/endless-alphabet-creator-spells-out-success-tactics) |
| Teach Your Monster to Read | The child teaches a character; few fail conditions and funny, low-cost mistakes; simplified screens when a new letter-sound is introduced to avoid overload | [Overview](https://www.teachyourmonster.org/teach-your-monster-to-read-overview), [Design Q&A](https://edugameshub.org/qa-team-behind-teach-your-monster-read), [Balancing fun and learning](https://www.teachyourmonster.org/monster-news/making-monster-magic-5-finding-the-balance-between-fun-and-learning) |
| Reading Eggs | Map-based progression; placement so children start at their level; mastery before moving on; rewards tied to lessons | [Why it works](https://readingeggs.com/about/why-it-works/), [Placement](http://readingeggs.com/articles/getting-started-guide-parents) |
| Starfall | Careful phonics order with decodable books using only taught sounds | [Comparison](https://learningappforkids.com/blog/reading-apps-for-kids) |
| Lingokids | Adaptive suggestions so activities are neither too easy nor too hard; no ads | [CORDIS](https://cordis.europa.eu/article/id/421664-digital-english-learning-at-your-child-s-own-pace) |

**Adopted**

- **Home map** of the learning path with a glowing "you are here" stop (Reading Eggs, Duolingo ABC).
- **About 5-minute lessons** of 8-12 steps (Duolingo ABC).
- **Letter buddies**: letter tiles with eyes that blink and wiggle when tapped, and say their
  sound (Endless Alphabet). Used in Letters, Letter shapes and Blending.
- **Read-along with word highlighting**, and every word can be tapped to hear it (Khan Kids, Duolingo ABC).
- **Voice instructions on every screen** and icon-only navigation, so no reading is needed to use the app (Khan Kids).
- **Gentle mistakes**: a wrong card shakes softly and fades, the child keeps trying, nothing is taken away (Endless, Teach Your Monster).
- **Mastery and adaptivity**: a stop is passed at 80%; anything that took more than one try comes back at the end of the lesson; the number of answer choices adapts (2 to 4) from recent lessons and starts lower for 3-4 year olds (Reading Eggs, Lingokids, Khan Kids).
- **Placement**: a grown-up can mark a child as "knows some letters" to skip the first two units (Reading Eggs placement, simplified).
- **Spaced review** (Leitner boxes) of older letters woven into new lessons, plus review stops.
- **Simplified intro screens** for each new letter: one big letter, its name, its sound and one picture word (Teach Your Monster).

## 3. Why parents leave bad reviews

**Findings**

- In a hand-coded study of 727 critical reviews of 18 kids' learning apps, the main reason was
  reliability and access in **34%** (bugs, loading, crashes, **lost progress**, offline) and
  money and trust in **32%** (surprise charges, paywalls, upsells to children). Teaching was
  the main reason in 19%. Parents also asked for a parent check a child cannot guess, for
  scores that do not drop after mistakes, and for offline play
  ([NibQuest, Nov 2026](https://nibquest.com/research/kids-learning-app-reviews)).
- A larger App Store study found money in 47% of 1-2 star learning-app reviews
  ([SnackIQ 2026](https://snackiq.app/research/learning-app-complaints-2026)).

**Adopted**

- **Never lose progress**: progress is saved on the phone after every answer; the previous good
  copy is kept as a backup and used if the main copy is ever unreadable (`ProgressStore`).
  Portrait-only so rotation cannot reset a lesson.
- **Instant load**: packs are bundled and parsed before the first frame; no accounts, no sign-in, no downloads.
- **Fully offline**: no network code at all and no INTERNET permission in the manifest.
- **No money anywhere**: no purchases, no paywall, no ads, no trackers.
- **Scores never go down**: the best score per stop is kept; wrong answers cost nothing visible.
- **A grown-up gate a child cannot guess**: two two-digit numbers to add, typed on a keypad; three misses bring a new sum.

## 4. Dark patterns to avoid (Radesky et al., 2022)

**Findings**

In apps used by 160 children aged 3-5, 80% of apps had manipulative design: **parasocial
relationship pressure** (characters that beg or guilt the child), **time pressure**,
**navigation constraints** (no way out, auto-advance, pop-ups) and **lures** (sparkly
rewards that push more play or purchases)
([JAMA Network Open](https://jamanetwork.com/journals/jamanetworkopen/fullarticle/10.1001/jamanetworkopen.2022.17641),
[Michigan Medicine summary](https://www.michiganmedicine.org/health-lab/design-tricks-commonly-used-monetize-young-childrens-app-use)).

**Adopted**

- No streaks, no daily reminders, no characters that beg or are sad when the child leaves, no timers inside lessons, no leaderboards.
- A close button on every lesson screen; finishing returns home or offers the next stop, never auto-plays more.
- Stickers and the garden reward finished learning only; there is nothing to buy or unlock with them.
- The daily time limit ends with a calm "time to play outside" screen, and a two-minute heads-up before it.

## 5. Polish

- Micro-animations: springy buttons, pop-in cards, shaking wrong answers, confetti on correct answers and lesson completion, a pulsing current stop, a swaying garden.
- Sound effects: seven short cheerful sounds generated from code (`tool/gen_sfx.py`, released as CC0 with the app). Haptics on taps and answers (can be turned off by a grown-up).

## Not adopted in v1 (and why)

- Speech recognition ("say the word"): needs microphone permission and on-device models per language; out of scope for an offline, no-permissions v1.
- Recorded human voices: none exist yet. Text-to-speech is used, and recorded clips dropped into a pack override it automatically.
- A large e-book library: v1 ships 3 original stories per language; packs can add more.
