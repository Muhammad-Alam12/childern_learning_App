import '../../content/pack.dart';

/// Content for the Explore corner (full alphabets, memory games, tests and
/// numbers). The lesson path still reads only the language packs; this file
/// adds extra picture words per letter (an animal and a thing where the
/// language has one) and the numbers 0-20 in English and Urdu.

/// Where the letter sits in the word, so a child is never told "starts with"
/// for a letter that never starts a word (ڑ, ھ, ے ...).
enum LetterSpot { start, inside, end }

class PicWord {
  const PicWord(this.text, this.picture, {this.spot = LetterSpot.start});
  final String text;
  final String picture;
  final LetterSpot spot;
}

/// One letter as the Explore corner shows it.
class AbcItem {
  AbcItem({required this.letter, required this.words, required this.index});
  final Letter letter;

  /// The pack's example word first, then the extras.
  final List<PicWord> words;

  /// Position in alphabetical order (0-based).
  final int index;

  String get id => letter.id;
  String get glyph => letter.glyph;
  String get upper => letter.upper ?? letter.glyph;
  String get display => letter.upper == null ? letter.glyph : '${letter.upper}${letter.glyph}';
  String get picture => words.first.picture;
}

/// Extra picture words. Keys are letter ids from the packs.
const Map<String, List<PicWord>> _enExtra = {
  'a': [PicWord('alligator', '🐊'), PicWord('apple', '🍎')],
  'b': [PicWord('bear', '🐻'), PicWord('banana', '🍌')],
  'c': [PicWord('cow', '🐄'), PicWord('car', '🚗')],
  'd': [PicWord('duck', '🦆'), PicWord('drum', '🥁')],
  'e': [PicWord('elephant', '🐘'), PicWord('envelope', '✉️')],
  'f': [PicWord('frog', '🐸'), PicWord('flower', '🌸')],
  'g': [PicWord('giraffe', '🦒'), PicWord('grapes', '🍇')],
  'h': [PicWord('horse', '🐴'), PicWord('house', '🏠')],
  'i': [PicWord('iguana', '🦎'), PicWord('ice cream', '🍦')],
  'j': [PicWord('jaguar', '🐆'), PicWord('jet', '✈️')],
  'k': [PicWord('kangaroo', '🦘'), PicWord('king', '🤴')],
  'l': [PicWord('llama', '🦙'), PicWord('leaf', '🍃')],
  'm': [PicWord('monkey', '🐒'), PicWord('milk', '🥛')],
  'n': [PicWord('nut', '🥜'), PicWord('net', '🥅')],
  'o': [PicWord('owl', '🦉'), PicWord('orange', '🍊')],
  'p': [PicWord('penguin', '🐧'), PicWord('pizza', '🍕')],
  'q': [PicWord('quail', '🐦'), PicWord('question', '❓')],
  'r': [PicWord('rooster', '🐓'), PicWord('rainbow', '🌈')],
  's': [PicWord('snake', '🐍'), PicWord('star', '⭐')],
  't': [PicWord('turtle', '🐢'), PicWord('train', '🚂')],
  'u': [PicWord('unicorn', '🦄'), PicWord('up', '⬆️')],
  'v': [PicWord('violin', '🎻'), PicWord('volcano', '🌋')],
  'w': [PicWord('wolf', '🐺'), PicWord('watch', '⌚')],
  'x': [PicWord('ox', '🐂', spot: LetterSpot.end), PicWord('box', '📦', spot: LetterSpot.end)],
  'y': [PicWord('yarn', '🧶'), PicWord('yacht', '⛵')],
  'z': [PicWord('zebra', '🦓'), PicWord('zoo', '🦁')],
};

const Map<String, List<PicWord>> _urExtra = {
  'alif': [PicWord('اونٹ', '🐫'), PicWord('آم', '🥭')],
  'be': [PicWord('بکری', '🐐'), PicWord('بطخ', '🦆')],
  'pe': [PicWord('پرندہ', '🐦'), PicWord('پھول', '🌸')],
  'te': [PicWord('توتا', '🦜'), PicWord('تارا', '⭐')],
  'tte': [PicWord('ٹوپی', '🧢'), PicWord('ٹرین', '🚆')],
  'se': [PicWord('ثعلب', '🦊'), PicWord('ثانیہ', '⏱️')],
  'jim': [PicWord('جوتا', '👟'), PicWord('جھنڈا', '🚩')],
  'che': [PicWord('چوہا', '🐭'), PicWord('چھتری', '☂️')],
  'bari-he': [PicWord('حلیم', '🍲'), PicWord('حروف', '🔤')],
  'khe': [PicWord('خربوزہ', '🍈'), PicWord('خط', '✉️')],
  'dal': [PicWord('دانت', '🦷'), PicWord('دروازہ', '🚪')],
  'ddal': [PicWord('ڈولفن', '🐬'), PicWord('ڈھول', '🥁')],
  'zal': [PicWord('ذہن', '🧠'), PicWord('ذرہ', '✨')],
  're': [PicWord('ریچھ', '🐻'), PicWord('رنگ', '🎨')],
  'rre': [PicWord('گاڑی', '🚗', spot: LetterSpot.inside), PicWord('پیڑ', '🌳', spot: LetterSpot.end)],
  'ze': [PicWord('زرافہ', '🦒'), PicWord('زیبرا', '🦓')],
  'zhe': [PicWord('ٹیلی ویژن', '📺', spot: LetterSpot.inside)],
  'sin': [PicWord('سانپ', '🐍'), PicWord('سورج', '☀️')],
  'shin': [PicWord('شارک', '🦈'), PicWord('شہد', '🍯')],
  'swad': [PicWord('صابن', '🧼'), PicWord('صندوق', '🧰')],
  'zwad': [PicWord('ضیافت', '🍽️')],
  'toe': [PicWord('طوطا', '🦜'), PicWord('طیارہ', '✈️')],
  'zoe': [PicWord('ظہر', '🕛')],
  'ain': [PicWord('عقاب', '🦅'), PicWord('عمارت', '🏢')],
  'ghain': [PicWord('غسل', '🛁'), PicWord('غار', '⛰️')],
  'fe': [PicWord('فاختہ', '🕊️'), PicWord('فٹ بال', '⚽')],
  'qaf': [PicWord('قینچی', '✂️'), PicWord('قلعہ', '🏰')],
  'kaf': [PicWord('کچھوا', '🐢'), PicWord('کیلا', '🍌')],
  'gaf': [PicWord('گھوڑا', '🐴'), PicWord('گلاب', '🌹')],
  'lam': [PicWord('لومڑی', '🦊'), PicWord('لیموں', '🍋')],
  'mim': [PicWord('مرغی', '🐔'), PicWord('مور', '🦚')],
  'nun': [PicWord('ناریل', '🥥'), PicWord('نلکا', '🚰')],
  'wao': [PicWord('وہیل', '🐳'), PicWord('وین', '🚐')],
  'choti-he': [PicWord('ہرن', '🦌'), PicWord('ہاتھ', '✋')],
  'do-chashmi-he': [PicWord('گھر', '🏠', spot: LetterSpot.inside), PicWord('دودھ', '🥛', spot: LetterSpot.end)],
  'hamza': [PicWord('چائے', '☕', spot: LetterSpot.inside), PicWord('گائے', '🐄', spot: LetterSpot.inside)],
  'choti-ye': [PicWord('یاقوت', '💎'), PicWord('کرسی', '🪑', spot: LetterSpot.end)],
  'bari-ye': [PicWord('گائے', '🐄', spot: LetterSpot.end), PicWord('چائے', '☕', spot: LetterSpot.end)],
};

/// Where the pack's own example word has the letter, when not at the start.
const Map<String, LetterSpot> _exampleSpot = {
  'x': LetterSpot.end, // fox
  'rre': LetterSpot.end, // پہاڑ
  'do-chashmi-he': LetterSpot.inside, // بھالو
  'hamza': LetterSpot.inside, // دائرہ
  'choti-ye': LetterSpot.end, // چابی
  'bari-ye': LetterSpot.end, // پتے
};

/// The languages the Explore corner covers.
const exploreLanguages = ['en', 'ur'];

/// The full alphabet of [pack] in alphabetical order, with picture words.
List<AbcItem> alphabetOf(Pack pack) {
  final letters = [...pack.letters];
  if (pack.id == 'en') letters.sort((a, b) => a.glyph.compareTo(b.glyph));
  final extra = pack.id == 'ur' ? _urExtra : (pack.id == 'en' ? _enExtra : const <String, List<PicWord>>{});
  return [
    for (var i = 0; i < letters.length; i++)
      AbcItem(
        letter: letters[i],
        index: i,
        words: [
          PicWord(letters[i].exampleWord, letters[i].picture, spot: _exampleSpot[letters[i].id] ?? LetterSpot.start),
          ...?extra[letters[i].id],
        ],
      ),
  ];
}

/// Every picture word of an alphabet whose letter starts the word.
List<(AbcItem, PicWord)> startingWords(List<AbcItem> abc) => [
  for (final a in abc)
    for (final w in a.words)
      if (w.spot == LetterSpot.start) (a, w),
];

// ------------------------------------------------------------------ numbers

class NumberItem {
  const NumberItem(this.value, this.en, this.ur, this.thing, this.thingEn, this.thingUr);
  final int value;
  final String en;
  final String ur;

  /// The picture counted for this number.
  final String thing;
  final String thingEn;
  final String thingUr;

  static const _urDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];

  String digits(String lang) =>
      lang == 'ur' ? value.toString().split('').map((d) => _urDigits[int.parse(d)]).join() : value.toString();

  String name(String lang) => lang == 'ur' ? ur : en;
  String thingName(String lang) => lang == 'ur' ? thingUr : thingEn;
}

const numbers = [
  NumberItem(0, 'zero', 'صفر', '🥣', 'empty bowl', 'خالی پیالہ'),
  NumberItem(1, 'one', 'ایک', '🍎', 'apple', 'سیب'),
  NumberItem(2, 'two', 'دو', '🐱', 'cats', 'بلیاں'),
  NumberItem(3, 'three', 'تین', '🐟', 'fish', 'مچھلیاں'),
  NumberItem(4, 'four', 'چار', '🌸', 'flowers', 'پھول'),
  NumberItem(5, 'five', 'پانچ', '⭐', 'stars', 'تارے'),
  NumberItem(6, 'six', 'چھ', '🍌', 'bananas', 'کیلے'),
  NumberItem(7, 'seven', 'سات', '🦋', 'butterflies', 'تتلیاں'),
  NumberItem(8, 'eight', 'آٹھ', '🎈', 'balloons', 'غبارے'),
  NumberItem(9, 'nine', 'نو', '🐥', 'chicks', 'چوزے'),
  NumberItem(10, 'ten', 'دس', '🍓', 'strawberries', 'اسٹرابیری'),
  NumberItem(11, 'eleven', 'گیارہ', '🚗', 'cars', 'گاڑیاں'),
  NumberItem(12, 'twelve', 'بارہ', '🥚', 'eggs', 'انڈے'),
  NumberItem(13, 'thirteen', 'تیرہ', '🐞', 'ladybugs', 'بیر بہوٹیاں'),
  NumberItem(14, 'fourteen', 'چودہ', '🍪', 'cookies', 'بسکٹ'),
  NumberItem(15, 'fifteen', 'پندرہ', '🐠', 'fish', 'مچھلیاں'),
  NumberItem(16, 'sixteen', 'سولہ', '🌟', 'stars', 'تارے'),
  NumberItem(17, 'seventeen', 'سترہ', '🍇', 'grapes', 'انگور'),
  NumberItem(18, 'eighteen', 'اٹھارہ', '🐝', 'bees', 'مکھیاں'),
  NumberItem(19, 'nineteen', 'انیس', '🍒', 'cherries', 'چیریاں'),
  NumberItem(20, 'twenty', 'بیس', '🔵', 'dots', 'نقطے'),
];

/// A pretend letter for a number, so the tracing pad can draw digits too.
Letter numberLetter(NumberItem n, String lang) => Letter(
  id: 'num-${n.value}',
  glyph: n.digits(lang),
  name: n.name(lang),
  sound: n.digits(lang),
  soundSpeak: n.name(lang),
  exampleWord: n.name(lang),
  picture: n.thing,
);

// ------------------------------------------------------------------ word pairs

/// The same picture word in English and Urdu.
class WordPair {
  const WordPair(this.en, this.ur, this.picture);
  final String en;
  final String ur;
  final String picture;
}

const wordPairs = [
  WordPair('cat', 'بلی', '🐱'),
  WordPair('dog', 'کتا', '🐕'),
  WordPair('fish', 'مچھلی', '🐟'),
  WordPair('lion', 'شیر', '🦁'),
  WordPair('rabbit', 'خرگوش', '🐰'),
  WordPair('bear', 'ریچھ', '🐻'),
  WordPair('elephant', 'ہاتھی', '🐘'),
  WordPair('horse', 'گھوڑا', '🐴'),
  WordPair('cow', 'گائے', '🐄'),
  WordPair('goat', 'بکری', '🐐'),
  WordPair('duck', 'بطخ', '🦆'),
  WordPair('hen', 'مرغی', '🐔'),
  WordPair('parrot', 'توتا', '🦜'),
  WordPair('mouse', 'چوہا', '🐭'),
  WordPair('turtle', 'کچھوا', '🐢'),
  WordPair('snake', 'سانپ', '🐍'),
  WordPair('fox', 'لومڑی', '🦊'),
  WordPair('butterfly', 'تتلی', '🦋'),
  WordPair('apple', 'سیب', '🍎'),
  WordPair('banana', 'کیلا', '🍌'),
  WordPair('grapes', 'انگور', '🍇'),
  WordPair('tomato', 'ٹماٹر', '🍅'),
  WordPair('lemon', 'لیموں', '🍋'),
  WordPair('milk', 'دودھ', '🥛'),
  WordPair('water', 'پانی', '💧'),
  WordPair('tea', 'چائے', '☕'),
  WordPair('sun', 'سورج', '☀️'),
  WordPair('moon', 'چاند', '🌙'),
  WordPair('star', 'تارا', '⭐'),
  WordPair('flower', 'پھول', '🌸'),
  WordPair('house', 'گھر', '🏠'),
  WordPair('door', 'دروازہ', '🚪'),
  WordPair('key', 'چابی', '🔑'),
  WordPair('umbrella', 'چھتری', '☂️'),
  WordPair('ball', 'گیند', '⚽'),
  WordPair('train', 'ریل', '🚂'),
  WordPair('plane', 'جہاز', '✈️'),
  WordPair('nose', 'ناک', '👃'),
  WordPair('hand', 'ہاتھ', '✋'),
  WordPair('tooth', 'دانت', '🦷'),
];

// ------------------------------------------------------------------ spelling

/// A picture word split into the alphabet's letters, for "Spell the word".
class SpellWord {
  const SpellWord(this.text, this.picture, this.letters);
  final String text;
  final String picture;
  final List<AbcItem> letters;
}

/// Short picture words whose every character is a letter of [abc].
List<SpellWord> spellWords(List<AbcItem> abc, String lang) {
  final byGlyph = {for (final a in abc) a.glyph: a};
  final seen = <String>{};
  final out = <SpellWord>[];
  final candidates = [
    for (final a in abc)
      for (final w in a.words) (w.text, w.picture),
    for (final p in wordPairs) lang == 'ur' ? (p.ur, p.picture) : (p.en, p.picture),
  ];
  for (final (text, picture) in candidates) {
    final t = lang == 'en' ? text.toLowerCase() : text;
    final chars = t.split('');
    if (chars.length < 2 || chars.length > (lang == 'en' ? 5 : 5)) continue;
    if (!chars.every(byGlyph.containsKey)) continue;
    if (!seen.add(t)) continue;
    out.add(SpellWord(t, picture, [for (final c in chars) byGlyph[c]!]));
  }
  return out;
}
