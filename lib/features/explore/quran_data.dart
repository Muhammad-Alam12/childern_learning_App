/// Qaida lessons, short surahs (ayah by ayah, with word-by-word meanings for
/// the most-taught ones), more duas, and important people for the My Deen
/// corner. Everything here is free and offline.
///
/// Quran text is shown, never recited by the phone voice.
library;

import 'deen_data.dart';

// =================================================================== qaida lessons

/// One Qaida lesson: a title and a list of (Arabic, how it sounds) items.
class QaidaLesson {
  const QaidaLesson(this.id, this.titleEn, this.titleUr, this.hintEn, this.hintUr, this.items);
  final String id;
  final String titleEn;
  final String titleUr;
  final String hintEn;
  final String hintUr;
  final List<(String, String)> items;
  String title(String ui) => ui == 'ur' ? titleUr : titleEn;
  String hint(String ui) => ui == 'ur' ? hintUr : hintEn;
}

const _tatweel = '\u0640';
const tanweenFath = '\u064B', tanweenKasr = '\u064D', tanweenDamm = '\u064C';
const sukoon = '\u0652', shadda = '\u0651';

/// Letters that never join to the letter after them.
const _nonJoining = {'ا', 'د', 'ذ', 'ر', 'ز', 'و'};

List<QaidaLesson> qaidaLessons() {
  final letters = [for (final (l, n, c) in qaidaLetters) (l, n, c)];
  final consonants = letters.skip(1).toList(); // without alif
  return [
    QaidaLesson(
      'letters',
      '1. The letters',
      '۱۔ حروفِ مفردات',
      'Tap each letter to hear its name.',
      'ہر حرف کو چھو کر اس کا نام سنیں۔',
      [for (final (l, n, _) in letters) (l, n)],
    ),
    QaidaLesson(
      'joined',
      '2. Joined shapes',
      '۲۔ مرکبات',
      'Letters change shape at the start, middle and end of a word.',
      'لفظ کے شروع، درمیان اور آخر میں حروف کی شکل بدل جاتی ہے۔',
      [
        for (final (l, n, _) in letters)
          _nonJoining.contains(l) ? ('$l  $_tatweel$l', n) : ('$l$_tatweel  $_tatweel$l$_tatweel  $_tatweel$l', n),
      ],
    ),
    QaidaLesson(
      'harakat',
      '3. Zabar, zer, pesh',
      '۳۔ حرکات: زبر، زیر، پیش',
      'Zabar says a, zer says i, pesh says u.',
      'زبر سے "اَ"، زیر سے "اِ" اور پیش سے "اُ" کی آواز آتی ہے۔',
      [for (var i = 0; i < qaidaLetters.length; i++) ...harakatOf(i)],
    ),
    QaidaLesson(
      'tanween',
      '4. Tanween',
      '۴۔ تنوین',
      'Two zabar say an, two zer say in, two pesh say un.',
      'دو زبر سے "اَن"، دو زیر سے "اِن" اور دو پیش سے "اُن" کی آواز آتی ہے۔',
      [
        for (final (l, _, c) in consonants) ...[
          ('$l$tanweenFath', '${c}an'),
          ('$l$tanweenKasr', '${c}in'),
          ('$l$tanweenDamm', '${c}un'),
        ],
      ],
    ),
    QaidaLesson(
      'madd',
      '5. Long sounds (madd)',
      '۵۔ حروفِ مدہ',
      'Alif, waw and ya make the sound long: baa, bee, boo.',
      'الف، واؤ اور یا آواز کو لمبا کرتے ہیں: با، بی، بو۔',
      [
        for (final (l, _, c) in consonants) ...[
          ('$l$fathaا', '$cā'),
          ('$l$kasra${'ي'}', '$cī'),
          ('$l$damma${'و'}', '$cū'),
        ],
      ],
    ),
    QaidaLesson(
      'sukoon',
      '6. Sukoon (jazm)',
      '۶۔ جزم',
      'Sukoon stops the sound: ab, ib, ub.',
      'جزم والا حرف رک کر پڑھا جاتا ہے: اَب، اِب، اُب۔',
      [
        for (final (l, _, c) in consonants) ...[('أَ$l$sukoon', 'a$c'), ('إِ$l$sukoon', 'i$c'), ('أُ$l$sukoon', 'u$c')],
      ],
    ),
    QaidaLesson(
      'shadda',
      '7. Shadd',
      '۷۔ تشدید',
      'Shadd makes a letter double: abba, ibbi, ubbu.',
      'تشدید والا حرف دو بار پڑھا جاتا ہے: اَبَّ، اِبِّ، اُبُّ۔',
      [
        for (final (l, _, c) in consonants) ...[
          (
            'أَ$l$shadda$fatha',
            'a$c$c'
                'a',
          ),
          (
            'إِ$l$shadda$kasra',
            'i$c$c'
                'i',
          ),
          (
            'أُ$l$shadda$damma',
            'u$c$c'
                'u',
          ),
        ],
      ],
    ),
    const QaidaLesson(
      'words',
      '8. First Quran words',
      '۸۔ قرآن کے پہلے الفاظ',
      'Read short words from the Quran.',
      'قرآن کے چھوٹے الفاظ پڑھیں۔',
      [
        ('اَللّٰهُ', 'Allāh'),
        ('رَبِّ', 'rabbi'),
        ('أَحَدٌ', 'aḥad'),
        ('قُلْ', 'qul'),
        ('هُوَ', 'huwa'),
        ('نُوْرٌ', 'nūr'),
        ('دِيْنٌ', 'dīn'),
        ('كِتَابٌ', 'kitāb'),
        ('قَلَمٌ', 'qalam'),
        ('شَمْسٌ', 'shams'),
        ('قَمَرٌ', 'qamar'),
        ('جَنَّةٌ', 'jannah'),
      ],
    ),
  ];
}

// =================================================================== surahs

/// One ayah: Arabic, meaning, and (for some surahs) word-by-word meanings.
class Ayah {
  const Ayah(this.arabic, this.en, this.ur, [this.words = const []]);
  final String arabic;
  final String en;
  final String ur;

  /// (Arabic word, English, Urdu)
  final List<(String, String, String)> words;
}

class Surah {
  const Surah(this.number, this.nameEn, this.nameUr, this.nameAr, this.emoji, this.ayat);
  final int number;
  final String nameEn;
  final String nameUr;
  final String nameAr;
  final String emoji;
  final List<Ayah> ayat;
  bool get hasWords => ayat.any((a) => a.words.isNotEmpty);
  String name(String ui) => ui == 'ur' ? nameUr : nameEn;
}

const bismillah = Ayah(
  'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ',
  'In the name of Allah, the Most Kind, the Most Merciful.',
  'اللہ کے نام سے جو بڑا مہربان، نہایت رحم والا ہے۔',
  [
    ('بِسْمِ', 'In the name', 'نام سے'),
    ('اللّٰهِ', 'of Allah', 'اللہ کے'),
    ('الرَّحْمٰنِ', 'the Most Kind', 'بڑا مہربان'),
    ('الرَّحِيْمِ', 'the Most Merciful', 'نہایت رحم والا'),
  ],
);

const surahs = [
  Surah(1, 'Al-Fatiha', 'الفاتحہ', 'الْفَاتِحَة', '📖', [
    bismillah,
    Ayah(
      'اَلْحَمْدُ لِلّٰهِ رَبِّ الْعٰلَمِيْنَ',
      'All praise is for Allah, Lord of all the worlds.',
      'سب تعریفیں اللہ کے لیے ہیں جو سارے جہانوں کا رب ہے۔',
      [
        ('اَلْحَمْدُ', 'All praise', 'سب تعریف'),
        ('لِلّٰهِ', 'is for Allah', 'اللہ کے لیے'),
        ('رَبِّ', 'Lord', 'رب'),
        ('الْعٰلَمِيْنَ', 'of all the worlds', 'سارے جہانوں کا'),
      ],
    ),
    Ayah('الرَّحْمٰنِ الرَّحِيْمِ', 'The Most Kind, the Most Merciful.', 'بڑا مہربان، نہایت رحم والا۔', [
      ('الرَّحْمٰنِ', 'the Most Kind', 'بڑا مہربان'),
      ('الرَّحِيْمِ', 'the Most Merciful', 'نہایت رحم والا'),
    ]),
    Ayah('مٰلِكِ يَوْمِ الدِّيْنِ', 'Master of the Day of Judgement.', 'بدلے کے دن کا مالک۔', [
      ('مٰلِكِ', 'Master', 'مالک'),
      ('يَوْمِ', 'of the Day', 'دن کا'),
      ('الدِّيْنِ', 'of Judgement', 'بدلے کے'),
    ]),
    Ayah(
      'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِيْنُ',
      'You alone we worship, and You alone we ask for help.',
      'ہم تیری ہی عبادت کرتے ہیں اور تجھ ہی سے مدد مانگتے ہیں۔',
      [
        ('إِيَّاكَ', 'You alone', 'تیری ہی'),
        ('نَعْبُدُ', 'we worship', 'ہم عبادت کرتے ہیں'),
        ('وَإِيَّاكَ', 'and You alone', 'اور تجھ ہی سے'),
        ('نَسْتَعِيْنُ', 'we ask for help', 'ہم مدد مانگتے ہیں'),
      ],
    ),
    Ayah('اِهْدِنَا الصِّرَاطَ الْمُسْتَقِيْمَ', 'Guide us on the straight path.', 'ہمیں سیدھا راستہ دکھا۔', [
      ('اِهْدِنَا', 'Guide us', 'ہمیں دکھا'),
      ('الصِّرَاطَ', 'the path', 'راستہ'),
      ('الْمُسْتَقِيْمَ', 'the straight', 'سیدھا'),
    ]),
    Ayah(
      'صِرَاطَ الَّذِيْنَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوْبِ عَلَيْهِمْ وَلَا الضَّآلِّيْنَ',
      'The path of those You have blessed, not of those who earned Your anger, nor of those who went astray.',
      'ان لوگوں کا راستہ جن پر تو نے انعام کیا، نہ ان کا جن پر غضب ہوا اور نہ گمراہوں کا۔',
      [
        ('صِرَاطَ', 'The path', 'راستہ'),
        ('الَّذِيْنَ', 'of those', 'ان کا'),
        ('أَنْعَمْتَ', 'You blessed', 'تو نے انعام کیا'),
        ('عَلَيْهِمْ', 'upon them', 'جن پر'),
        ('غَيْرِ', 'not', 'نہ'),
        ('الْمَغْضُوْبِ', 'those who earned anger', 'جن پر غضب ہوا'),
        ('عَلَيْهِمْ', 'upon them', 'ان پر'),
        ('وَلَا', 'and nor', 'اور نہ'),
        ('الضَّآلِّيْنَ', 'those who went astray', 'گمراہوں کا'),
      ],
    ),
  ]),
  Surah(105, 'Al-Fil', 'الفیل', 'الْفِيْل', '🐘', [
    bismillah,
    Ayah(
      'أَلَمْ تَرَ كَيْفَ فَعَلَ رَبُّكَ بِأَصْحٰبِ الْفِيْلِ',
      'Have you not seen what your Lord did to the people of the elephant?',
      'کیا تم نے نہیں دیکھا کہ تمہارے رب نے ہاتھی والوں کے ساتھ کیا کیا؟',
    ),
    Ayah(
      'أَلَمْ يَجْعَلْ كَيْدَهُمْ فِيْ تَضْلِيْلٍ',
      'Did He not make their plan fail?',
      'کیا اس نے ان کی چال کو ناکام نہیں کر دیا؟',
    ),
    Ayah(
      'وَأَرْسَلَ عَلَيْهِمْ طَيْرًا أَبَابِيْلَ',
      'And He sent against them flocks of birds,',
      'اور ان پر پرندوں کے جھنڈ بھیجے،',
    ),
    Ayah(
      'تَرْمِيْهِمْ بِحِجَارَةٍ مِّنْ سِجِّيْلٍ',
      'throwing stones of baked clay at them,',
      'جو ان پر پکی ہوئی مٹی کے پتھر پھینکتے تھے،',
    ),
    Ayah(
      'فَجَعَلَهُمْ كَعَصْفٍ مَّأْكُوْلٍ',
      'and He made them like eaten straw.',
      'پس انہیں کھائے ہوئے بھوسے کی طرح کر دیا۔',
    ),
  ]),
  Surah(106, 'Quraysh', 'قریش', 'قُرَيْش', '🐪', [
    bismillah,
    Ayah('لِإِيْلٰفِ قُرَيْشٍ', 'For the safety of the Quraysh,', 'قریش کو مانوس رکھنے کے لیے،'),
    Ayah(
      'إٖلٰفِهِمْ رِحْلَةَ الشِّتَآءِ وَالصَّيْفِ',
      'their safe journeys in winter and summer,',
      'سردی اور گرمی کے سفر سے مانوس رکھنے کے لیے،',
    ),
    Ayah(
      'فَلْيَعْبُدُوْا رَبَّ هٰذَا الْبَيْتِ',
      'let them worship the Lord of this House,',
      'انہیں چاہیے کہ اس گھر کے رب کی عبادت کریں،',
    ),
    Ayah(
      'الَّذِيْٓ أَطْعَمَهُمْ مِّنْ جُوْعٍ وَّاٰمَنَهُمْ مِّنْ خَوْفٍ',
      'who fed them when they were hungry and kept them safe from fear.',
      'جس نے انہیں بھوک میں کھانا دیا اور خوف سے امن دیا۔',
    ),
  ]),
  Surah(107, "Al-Ma'un", 'الماعون', 'الْمَاعُوْن', '🤝', [
    bismillah,
    Ayah(
      'أَرَءَيْتَ الَّذِيْ يُكَذِّبُ بِالدِّيْنِ',
      'Have you seen the one who denies the Day of Judgement?',
      'کیا تم نے اسے دیکھا جو بدلے کے دن کو جھٹلاتا ہے؟',
    ),
    Ayah(
      'فَذٰلِكَ الَّذِيْ يَدُعُّ الْيَتِيْمَ',
      'He is the one who pushes away the orphan,',
      'یہی وہ ہے جو یتیم کو دھکے دیتا ہے،',
    ),
    Ayah(
      'وَلَا يَحُضُّ عَلٰى طَعَامِ الْمِسْكِيْنِ',
      'and does not encourage feeding the poor.',
      'اور مسکین کو کھانا کھلانے کی ترغیب نہیں دیتا۔',
    ),
    Ayah('فَوَيْلٌ لِّلْمُصَلِّيْنَ', 'So woe to those who pray', 'پس ان نمازیوں کے لیے خرابی ہے'),
    Ayah(
      'الَّذِيْنَ هُمْ عَنْ صَلَاتِهِمْ سَاهُوْنَ',
      'but are careless about their prayers,',
      'جو اپنی نماز سے غافل ہیں،',
    ),
    Ayah('الَّذِيْنَ هُمْ يُرَآءُوْنَ', 'who only want to be seen,', 'جو دکھاوا کرتے ہیں،'),
    Ayah(
      'وَيَمْنَعُوْنَ الْمَاعُوْنَ',
      'and refuse to lend even small things.',
      'اور برتنے کی معمولی چیزیں بھی نہیں دیتے۔',
    ),
  ]),
  Surah(108, 'Al-Kawthar', 'الکوثر', 'الْكَوْثَر', '🌊', [
    bismillah,
    Ayah(
      'إِنَّآ أَعْطَيْنٰكَ الْكَوْثَرَ',
      'We have given you Al-Kawthar (so much good).',
      'بے شک ہم نے آپ کو کوثر عطا کی۔',
      [
        ('إِنَّآ', 'Surely We', 'بے شک ہم نے'),
        ('أَعْطَيْنٰكَ', 'have given you', 'آپ کو عطا کی'),
        ('الْكَوْثَرَ', 'Al-Kawthar', 'کوثر'),
      ],
    ),
    Ayah(
      'فَصَلِّ لِرَبِّكَ وَانْحَرْ',
      'So pray to your Lord and offer sacrifice.',
      'پس اپنے رب کے لیے نماز پڑھیں اور قربانی کریں۔',
      [
        ('فَصَلِّ', 'So pray', 'پس نماز پڑھیں'),
        ('لِرَبِّكَ', 'to your Lord', 'اپنے رب کے لیے'),
        ('وَانْحَرْ', 'and sacrifice', 'اور قربانی کریں'),
      ],
    ),
    Ayah(
      'إِنَّ شَانِئَكَ هُوَ الْأَبْتَرُ',
      'Surely the one who hates you is the one cut off.',
      'بے شک آپ کا دشمن ہی بے نام و نشان ہے۔',
      [
        ('إِنَّ', 'Surely', 'بے شک'),
        ('شَانِئَكَ', 'the one who hates you', 'آپ کا دشمن'),
        ('هُوَ', 'he is', 'وہی'),
        ('الْأَبْتَرُ', 'the one cut off', 'بے نام و نشان'),
      ],
    ),
  ]),
  Surah(109, 'Al-Kafirun', 'الکافرون', 'الْكَافِرُوْن', '☝️', [
    bismillah,
    Ayah('قُلْ يٰٓأَيُّهَا الْكٰفِرُوْنَ', 'Say: O you who disbelieve,', 'کہہ دو: اے انکار کرنے والو!'),
    Ayah(
      'لَآ أَعْبُدُ مَا تَعْبُدُوْنَ',
      'I do not worship what you worship,',
      'میں ان کی عبادت نہیں کرتا جن کی تم عبادت کرتے ہو،',
    ),
    Ayah(
      'وَلَآ أَنْتُمْ عٰبِدُوْنَ مَآ أَعْبُدُ',
      'and you do not worship what I worship.',
      'اور نہ تم اس کی عبادت کرتے ہو جس کی میں عبادت کرتا ہوں۔',
    ),
    Ayah(
      'وَلَآ أَنَا عَابِدٌ مَّا عَبَدْتُّمْ',
      'And I will not worship what you worship,',
      'اور نہ میں ان کی عبادت کروں گا جن کی تم نے عبادت کی،',
    ),
    Ayah(
      'وَلَآ أَنْتُمْ عٰبِدُوْنَ مَآ أَعْبُدُ',
      'and you will not worship what I worship.',
      'اور نہ تم اس کی عبادت کرو گے جس کی میں عبادت کرتا ہوں۔',
    ),
    Ayah(
      'لَكُمْ دِيْنُكُمْ وَلِيَ دِيْنِ',
      'You have your way, and I have mine.',
      'تمہارے لیے تمہارا دین اور میرے لیے میرا دین۔',
    ),
  ]),
  Surah(110, 'An-Nasr', 'النصر', 'النَّصْر', '🌟', [
    bismillah,
    Ayah(
      'إِذَا جَآءَ نَصْرُ اللّٰهِ وَالْفَتْحُ',
      "When Allah's help and victory come,",
      'جب اللہ کی مدد اور فتح آ جائے،',
    ),
    Ayah(
      'وَرَأَيْتَ النَّاسَ يَدْخُلُوْنَ فِيْ دِيْنِ اللّٰهِ أَفْوَاجًا',
      'and you see people entering the religion of Allah in crowds,',
      'اور تم لوگوں کو اللہ کے دین میں فوج در فوج داخل ہوتا دیکھ لو،',
    ),
    Ayah(
      'فَسَبِّحْ بِحَمْدِ رَبِّكَ وَاسْتَغْفِرْهُ ۚ إِنَّهٗ كَانَ تَوَّابًا',
      'then praise your Lord and ask His forgiveness. He always accepts those who turn to Him.',
      'تو اپنے رب کی حمد کے ساتھ تسبیح کرو اور اس سے مغفرت مانگو۔ بے شک وہ بہت توبہ قبول کرنے والا ہے۔',
    ),
  ]),
  Surah(111, 'Al-Masad', 'اللہب', 'الْمَسَد', '🔥', [
    bismillah,
    Ayah(
      'تَبَّتْ يَدَآ أَبِيْ لَهَبٍ وَّتَبَّ',
      'May the hands of Abu Lahab be ruined, and he is ruined.',
      'ابو لہب کے دونوں ہاتھ ٹوٹ جائیں اور وہ برباد ہو گیا۔',
    ),
    Ayah(
      'مَآ أَغْنٰى عَنْهُ مَالُهٗ وَمَا كَسَبَ',
      'His wealth and what he earned did not help him.',
      'نہ اس کا مال اس کے کام آیا اور نہ جو اس نے کمایا۔',
    ),
    Ayah('سَيَصْلٰى نَارًا ذَاتَ لَهَبٍ', 'He will enter a blazing fire,', 'وہ جلد بھڑکتی ہوئی آگ میں داخل ہو گا،'),
    Ayah(
      'وَّامْرَأَتُهٗ ۖ حَمَّالَةَ الْحَطَبِ',
      'and his wife too, the carrier of firewood,',
      'اور اس کی بیوی بھی، جو لکڑیاں اٹھانے والی ہے،',
    ),
    Ayah(
      'فِيْ جِيْدِهَا حَبْلٌ مِّنْ مَّسَدٍ',
      'with a rope of palm fibre around her neck.',
      'اس کی گردن میں کھجور کی چھال کی رسی ہے۔',
    ),
  ]),
  Surah(112, 'Al-Ikhlas', 'الاخلاص', 'الْإِخْلَاص', '☝️', [
    bismillah,
    Ayah('قُلْ هُوَ اللّٰهُ أَحَدٌ', 'Say: He is Allah, the One.', 'کہہ دو: وہ اللہ ایک ہے۔', [
      ('قُلْ', 'Say', 'کہہ دو'),
      ('هُوَ', 'He is', 'وہ'),
      ('اللّٰهُ', 'Allah', 'اللہ'),
      ('أَحَدٌ', 'the One', 'ایک ہے'),
    ]),
    Ayah('اَللّٰهُ الصَّمَدُ', 'Allah needs no one, and everyone needs Him.', 'اللہ بے نیاز ہے۔', [
      ('اَللّٰهُ', 'Allah', 'اللہ'),
      ('الصَّمَدُ', 'needs no one', 'بے نیاز ہے'),
    ]),
    Ayah(
      'لَمْ يَلِدْ وَلَمْ يُوْلَدْ',
      'He has no children, and He was not born.',
      'نہ اس کی کوئی اولاد ہے اور نہ وہ کسی کی اولاد ہے۔',
      [
        ('لَمْ يَلِدْ', 'He has no children', 'نہ اس نے کسی کو جنا'),
        ('وَلَمْ يُوْلَدْ', 'and He was not born', 'اور نہ وہ جنا گیا'),
      ],
    ),
    Ayah('وَلَمْ يَكُنْ لَّهٗ كُفُوًا أَحَدٌ', 'And there is no one like Him.', 'اور کوئی اس کے برابر نہیں۔', [
      ('وَلَمْ يَكُنْ', 'and there is not', 'اور نہیں ہے'),
      ('لَّهٗ', 'for Him', 'اس کا'),
      ('كُفُوًا', 'equal', 'ہمسر'),
      ('أَحَدٌ', 'anyone', 'کوئی'),
    ]),
  ]),
  Surah(113, 'Al-Falaq', 'الفلق', 'الْفَلَق', '🌄', [
    bismillah,
    Ayah(
      'قُلْ أَعُوْذُ بِرَبِّ الْفَلَقِ',
      'Say: I seek safety with the Lord of the dawn,',
      'کہہ دو: میں صبح کے رب کی پناہ مانگتا ہوں،',
    ),
    Ayah('مِنْ شَرِّ مَا خَلَقَ', 'from the harm of what He created,', 'ہر اس چیز کے شر سے جو اس نے پیدا کی،'),
    Ayah(
      'وَمِنْ شَرِّ غَاسِقٍ إِذَا وَقَبَ',
      'and from the harm of the dark night when it comes,',
      'اور اندھیری رات کے شر سے جب وہ چھا جائے،',
    ),
    Ayah(
      'وَمِنْ شَرِّ النَّفّٰثٰتِ فِي الْعُقَدِ',
      'and from the harm of those who blow on knots,',
      'اور گرہوں میں پھونکنے والیوں کے شر سے،',
    ),
    Ayah(
      'وَمِنْ شَرِّ حَاسِدٍ إِذَا حَسَدَ',
      'and from the harm of the jealous one when he is jealous.',
      'اور حسد کرنے والے کے شر سے جب وہ حسد کرے۔',
    ),
  ]),
  Surah(114, 'An-Nas', 'الناس', 'النَّاس', '🛡️', [
    bismillah,
    Ayah(
      'قُلْ أَعُوْذُ بِرَبِّ النَّاسِ',
      'Say: I seek safety with the Lord of people,',
      'کہہ دو: میں لوگوں کے رب کی پناہ مانگتا ہوں،',
    ),
    Ayah('مَلِكِ النَّاسِ', 'the King of people,', 'لوگوں کے بادشاہ کی،'),
    Ayah('إِلٰهِ النَّاسِ', 'the God of people,', 'لوگوں کے معبود کی،'),
    Ayah(
      'مِنْ شَرِّ الْوَسْوَاسِ الْخَنَّاسِ',
      'from the harm of the one who whispers and hides,',
      'وسوسہ ڈال کر چھپ جانے والے کے شر سے،',
    ),
    Ayah(
      'الَّذِيْ يُوَسْوِسُ فِيْ صُدُوْرِ النَّاسِ',
      'who whispers into the hearts of people,',
      'جو لوگوں کے دلوں میں وسوسے ڈالتا ہے،',
    ),
    Ayah('مِنَ الْجِنَّةِ وَالنَّاسِ', 'from among jinn and people.', 'جنوں میں سے اور انسانوں میں سے۔'),
  ]),
  Surah(103, 'Al-Asr', 'العصر', 'الْعَصْر', '⏳', [
    bismillah,
    Ayah('وَالْعَصْرِ', 'By time,', 'زمانے کی قسم!', [('وَالْعَصْرِ', 'By time', 'زمانے کی قسم')]),
    Ayah('إِنَّ الْإِنْسَانَ لَفِيْ خُسْرٍ', 'people are surely in loss,', 'بے شک انسان گھاٹے میں ہے،', [
      ('إِنَّ', 'Surely', 'بے شک'),
      ('الْإِنْسَانَ', 'people', 'انسان'),
      ('لَفِيْ', 'are in', 'میں ہے'),
      ('خُسْرٍ', 'loss', 'گھاٹے'),
    ]),
    Ayah(
      'إِلَّا الَّذِيْنَ آمَنُوْا وَعَمِلُوا الصّٰلِحٰتِ وَتَوَاصَوْا بِالْحَقِّ وَتَوَاصَوْا بِالصَّبْرِ',
      'except those who believe, do good deeds, and remind each other of the truth and of patience.',
      'سوائے ان کے جو ایمان لائے اور نیک عمل کیے، اور ایک دوسرے کو حق کی اور صبر کی تلقین کرتے رہے۔',
      [
        ('إِلَّا', 'except', 'سوائے'),
        ('الَّذِيْنَ', 'those who', 'ان کے جو'),
        ('آمَنُوْا', 'believe', 'ایمان لائے'),
        ('وَعَمِلُوا', 'and do', 'اور کیے'),
        ('الصّٰلِحٰتِ', 'good deeds', 'نیک عمل'),
        ('وَتَوَاصَوْا', 'and remind each other', 'اور ایک دوسرے کو تلقین کی'),
        ('بِالْحَقِّ', 'of the truth', 'حق کی'),
        ('وَتَوَاصَوْا', 'and remind each other', 'اور ایک دوسرے کو تلقین کی'),
        ('بِالصَّبْرِ', 'of patience', 'صبر کی'),
      ],
    ),
  ]),
];

// =================================================================== more duas

const moreDuas = [
  DeenCard(
    emoji: '🚪',
    titleEn: 'Leaving home',
    titleUr: 'گھر سے نکلتے وقت',
    arabic: 'بِسْمِ اللّٰهِ تَوَكَّلْتُ عَلَى اللّٰهِ وَلَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللّٰهِ',
    translit: 'Bismillāhi tawakkaltu ʿalallāh, wa lā ḥawla wa lā quwwata illā billāh',
    en: 'In the name of Allah, I trust in Allah. There is no power and no strength except with Allah.',
    ur: 'اللہ کے نام سے، میں نے اللہ پر بھروسہ کیا۔ اللہ کے سوا نہ کوئی طاقت ہے نہ قوت۔',
  ),
  DeenCard(
    emoji: '🏠',
    titleEn: 'Coming home',
    titleUr: 'گھر میں داخل ہوتے وقت',
    arabic: 'بِسْمِ اللّٰهِ وَلَجْنَا وَبِسْمِ اللّٰهِ خَرَجْنَا وَعَلَى اللّٰهِ رَبِّنَا تَوَكَّلْنَا',
    translit: 'Bismillāhi walajnā, wa bismillāhi kharajnā, wa ʿalallāhi rabbinā tawakkalnā',
    en: 'In the name of Allah we come in, in the name of Allah we go out, and in Allah our Lord we trust.',
    ur: 'اللہ کے نام سے ہم داخل ہوئے، اللہ کے نام سے ہم نکلے، اور اپنے رب اللہ پر ہم نے بھروسہ کیا۔',
  ),
  DeenCard(
    emoji: '🕌',
    titleEn: 'Entering the masjid',
    titleUr: 'مسجد میں داخل ہوتے وقت',
    arabic: 'اَللّٰهُمَّ افْتَحْ لِيْ أَبْوَابَ رَحْمَتِكَ',
    translit: 'Allāhummaftaḥ lī abwāba raḥmatik',
    en: 'O Allah, open for me the doors of Your mercy.',
    ur: 'اے اللہ! میرے لیے اپنی رحمت کے دروازے کھول دے۔',
  ),
  DeenCard(
    emoji: '🌤️',
    titleEn: 'Leaving the masjid',
    titleUr: 'مسجد سے نکلتے وقت',
    arabic: 'اَللّٰهُمَّ إِنِّيْ أَسْأَلُكَ مِنْ فَضْلِكَ',
    translit: 'Allāhumma innī asʾaluka min faḍlik',
    en: 'O Allah, I ask You for Your kindness.',
    ur: 'اے اللہ! میں تجھ سے تیرا فضل مانگتا ہوں۔',
  ),
  DeenCard(
    emoji: '🚽',
    titleEn: 'Going to the toilet',
    titleUr: 'بیت الخلا جاتے وقت',
    arabic: 'اَللّٰهُمَّ إِنِّيْ أَعُوْذُ بِكَ مِنَ الْخُبُثِ وَالْخَبَآئِثِ',
    translit: 'Allāhumma innī aʿūdhu bika minal-khubuthi wal-khabāʾith',
    en: 'O Allah, I seek safety with You from all bad and harmful things.',
    ur: 'اے اللہ! میں ناپاک چیزوں اور برائیوں سے تیری پناہ مانگتا ہوں۔',
  ),
  DeenCard(
    emoji: '💧',
    titleEn: 'Leaving the toilet',
    titleUr: 'بیت الخلا سے نکلتے وقت',
    arabic: 'غُفْرَانَكَ',
    translit: 'Ghufrānak',
    en: 'I ask for Your forgiveness.',
    ur: 'میں تیری بخشش چاہتا ہوں۔',
  ),
  DeenCard(
    emoji: '👕',
    titleEn: 'Wearing clothes',
    titleUr: 'کپڑے پہنتے وقت',
    arabic: 'اَلْحَمْدُ لِلّٰهِ الَّذِيْ كَسَانِيْ هٰذَا وَرَزَقَنِيْهِ مِنْ غَيْرِ حَوْلٍ مِّنِّيْ وَلَا قُوَّةٍ',
    translit: 'Al-ḥamdu lillāhil-ladhī kasānī hādhā wa razaqanīhi min ghayri ḥawlin minnī wa lā quwwah',
    en: 'All praise is for Allah, who gave me these clothes without any power or strength of mine.',
    ur: 'سب تعریف اللہ کے لیے ہے جس نے مجھے یہ کپڑا پہنایا اور میری کسی طاقت اور قوت کے بغیر عطا کیا۔',
  ),
  DeenCard(
    emoji: '✨',
    titleEn: 'Looking in the mirror',
    titleUr: 'آئینہ دیکھتے وقت',
    arabic: 'اَللّٰهُمَّ أَنْتَ حَسَّنْتَ خَلْقِيْ فَحَسِّنْ خُلُقِيْ',
    translit: 'Allāhumma anta ḥassanta khalqī faḥassin khuluqī',
    en: 'O Allah, You made me look good, so make my manners good too.',
    ur: 'اے اللہ! تو نے میری صورت اچھی بنائی، تو میرے اخلاق بھی اچھے کر دے۔',
  ),
  DeenCard(
    emoji: '🚗',
    titleEn: 'Travelling',
    titleUr: 'سواری پر بیٹھتے وقت',
    arabic: 'سُبْحَانَ الَّذِيْ سَخَّرَ لَنَا هٰذَا وَمَا كُنَّا لَهٗ مُقْرِنِيْنَ',
    translit: 'Subḥānal-ladhī sakhkhara lanā hādhā wa mā kunnā lahū muqrinīn',
    en: 'Glory be to Allah, who made this ride easy for us, which we could not have done ourselves.',
    ur: 'پاک ہے وہ ذات جس نے اسے ہمارے قابو میں کر دیا، ورنہ ہم اسے قابو میں نہ کر سکتے تھے۔',
  ),
  DeenCard(
    emoji: '❤️',
    titleEn: 'For parents',
    titleUr: 'والدین کے لیے',
    arabic: 'رَبِّ ارْحَمْهُمَا كَمَا رَبَّيٰنِيْ صَغِيْرًا',
    translit: 'Rabbir-ḥamhumā kamā rabbayānī ṣaghīrā',
    en: 'My Lord, have mercy on them as they cared for me when I was little.',
    ur: 'اے میرے رب! ان دونوں پر رحم فرما جیسے انہوں نے بچپن میں مجھے پالا۔',
  ),
  DeenCard(
    emoji: '🌈',
    titleEn: 'Good in both worlds',
    titleUr: 'دنیا اور آخرت کی بھلائی',
    arabic: 'رَبَّنَآ اٰتِنَا فِي الدُّنْيَا حَسَنَةً وَّفِي الْاٰخِرَةِ حَسَنَةً وَّقِنَا عَذَابَ النَّارِ',
    translit: 'Rabbanā ātinā fid-dunyā ḥasanatan wa fil-ākhirati ḥasanatan wa qinā ʿadhāban-nār',
    en: 'Our Lord, give us good in this world and good in the Hereafter, and save us from the Fire.',
    ur: 'اے ہمارے رب! ہمیں دنیا میں بھلائی دے اور آخرت میں بھلائی دے، اور ہمیں آگ کے عذاب سے بچا۔',
  ),
  DeenCard(
    emoji: '🤍',
    titleEn: 'Saying sorry to Allah',
    titleUr: 'استغفار',
    arabic: 'أَسْتَغْفِرُ اللّٰهَ',
    translit: 'Astaghfirullāh',
    en: 'I ask Allah to forgive me.',
    ur: 'میں اللہ سے معافی مانگتا ہوں۔',
  ),
  DeenCard(
    emoji: '😮',
    titleEn: 'After sneezing',
    titleUr: 'چھینک آنے پر',
    arabic: 'اَلْحَمْدُ لِلّٰهِ ۔ يَرْحَمُكَ اللّٰهُ',
    translit: 'Al-ḥamdu lillāh. (Others reply:) Yarḥamukallāh',
    en: 'We say: All praise is for Allah. Others reply: May Allah have mercy on you.',
    ur: 'چھینکنے والا کہے: الحمد للہ۔ سننے والا کہے: یرحمک اللہ (اللہ تم پر رحم کرے)۔',
  ),
];

// =================================================================== important people

List<DeenCard> importantPeople(String sect) => sect == shia ? _masoomeen : _sunniPeople;

const _masoomeen = [
  DeenCard(
    emoji: '🌙',
    titleEn: '1. Prophet Muhammad ﷺ',
    titleUr: '۱۔ حضرت محمد مصطفیٰ ﷺ',
    en: 'The last Prophet, born in Makkah. People called him Al-Amin, the trustworthy.',
    ur: 'آخری نبی، مکہ میں پیدا ہوئے۔ لوگ انہیں امین (امانت دار) کہتے تھے۔',
  ),
  DeenCard(
    emoji: '🌸',
    titleEn: '2. Bibi Fatima Zahra (s.a.)',
    titleUr: '۲۔ حضرت فاطمہ زہرا سلام اللہ علیہا',
    en: 'The beloved daughter of the Prophet ﷺ, wife of Imam Ali and mother of Imam Hasan and Imam Husain.',
    ur: 'نبی ﷺ کی پیاری بیٹی، امام علیؑ کی زوجہ اور امام حسنؑ و امام حسینؑ کی والدہ۔',
  ),
  DeenCard(
    emoji: '⚔️',
    titleEn: '3. Imam Ali (a.s.)',
    titleUr: '۳۔ امام علی علیہ السلام',
    en: 'The first Imam, cousin of the Prophet ﷺ, born inside the Kaaba. Called Amir al-Muminin.',
    ur: 'پہلے امام، نبی ﷺ کے چچا زاد بھائی، خانۂ کعبہ میں پیدا ہوئے۔ لقب امیر المومنین۔',
  ),
  DeenCard(
    emoji: '🎁',
    titleEn: '4. Imam Hasan (a.s.)',
    titleUr: '۴۔ امام حسن علیہ السلام',
    en: 'The second Imam, called Al-Mujtaba. Famous for his kindness and generosity.',
    ur: 'دوسرے امام، لقب مجتبیٰ۔ اپنی سخاوت اور مہربانی کے لیے مشہور۔',
  ),
  DeenCard(
    emoji: '🏴',
    titleEn: '5. Imam Husain (a.s.)',
    titleUr: '۵۔ امام حسین علیہ السلام',
    en: 'The third Imam, Sayyid al-Shuhada. He stood for truth at Karbala on Ashura.',
    ur: 'تیسرے امام، سید الشہداء۔ عاشور کے دن کربلا میں حق کے لیے قربانی دی۔',
  ),
  DeenCard(
    emoji: '📿',
    titleEn: '6. Imam Zayn al-Abidin (a.s.)',
    titleUr: '۶۔ امام زین العابدین علیہ السلام',
    en: 'The fourth Imam, called As-Sajjad. His beautiful duas are in As-Sahifa as-Sajjadiyya.',
    ur: 'چوتھے امام، لقب سجاد۔ ان کی خوبصورت دعائیں صحیفۂ سجادیہ میں ہیں۔',
  ),
  DeenCard(
    emoji: '📚',
    titleEn: '7. Imam Muhammad al-Baqir (a.s.)',
    titleUr: '۷۔ امام محمد باقر علیہ السلام',
    en: 'The fifth Imam. Al-Baqir means the one who opens up knowledge.',
    ur: 'پانچویں امام۔ باقر کا مطلب ہے علم کو کھولنے والا۔',
  ),
  DeenCard(
    emoji: '🎓',
    titleEn: "8. Imam Ja'far as-Sadiq (a.s.)",
    titleUr: '۸۔ امام جعفر صادق علیہ السلام',
    en: 'The sixth Imam, a great teacher with thousands of students. The Jafari school is named after him.',
    ur: 'چھٹے امام، عظیم استاد جن کے ہزاروں شاگرد تھے۔ فقہ جعفریہ انہی کے نام سے ہے۔',
  ),
  DeenCard(
    emoji: '🌿',
    titleEn: '9. Imam Musa al-Kazim (a.s.)',
    titleUr: '۹۔ امام موسیٰ کاظم علیہ السلام',
    en: 'The seventh Imam. Al-Kazim means the one who holds back anger. Known for patience.',
    ur: 'ساتویں امام۔ کاظم کا مطلب ہے غصہ پی جانے والا۔ صبر کے لیے مشہور۔',
  ),
  DeenCard(
    emoji: '🕌',
    titleEn: '10. Imam Ali ar-Rida (a.s.)',
    titleUr: '۱۰۔ امام علی رضا علیہ السلام',
    en: 'The eighth Imam. His shrine is in Mashhad, Iran.',
    ur: 'آٹھویں امام۔ ان کا روضہ مشہد، ایران میں ہے۔',
  ),
  DeenCard(
    emoji: '💝',
    titleEn: '11. Imam Muhammad at-Taqi (a.s.)',
    titleUr: '۱۱۔ امام محمد تقی علیہ السلام',
    en: 'The ninth Imam, called Al-Jawad, the generous. He became Imam as a young boy.',
    ur: 'نویں امام، لقب جواد (سخی)۔ بچپن ہی میں امام بنے۔',
  ),
  DeenCard(
    emoji: '⭐',
    titleEn: '12. Imam Ali an-Naqi (a.s.)',
    titleUr: '۱۲۔ امام علی نقی علیہ السلام',
    en: 'The tenth Imam, called Al-Hadi, the guide.',
    ur: 'دسویں امام، لقب ہادی (رہنما)۔',
  ),
  DeenCard(
    emoji: '🏛️',
    titleEn: '13. Imam Hasan al-Askari (a.s.)',
    titleUr: '۱۳۔ امام حسن عسکری علیہ السلام',
    en: 'The eleventh Imam. He lived in Samarra, Iraq.',
    ur: 'گیارہویں امام۔ سامرہ، عراق میں رہے۔',
  ),
  DeenCard(
    emoji: '🌟',
    titleEn: '14. Imam Muhammad al-Mahdi (a.s.)',
    titleUr: '۱۴۔ امام محمد مہدی علیہ السلام',
    en: 'The twelfth Imam, who is hidden from us now. He will return to fill the world with justice.',
    ur: 'بارہویں امام، جو اس وقت غیبت میں ہیں۔ وہ ظاہر ہو کر دنیا کو عدل سے بھر دیں گے۔',
  ),
];

const _sunniPeople = [
  DeenCard(
    emoji: '🌙',
    titleEn: 'Prophet Muhammad ﷺ',
    titleUr: 'حضرت محمد مصطفیٰ ﷺ',
    en: 'The last Prophet, born in Makkah. People called him Al-Amin, the trustworthy.',
    ur: 'آخری نبی، مکہ میں پیدا ہوئے۔ لوگ انہیں امین (امانت دار) کہتے تھے۔',
  ),
  DeenCard(
    emoji: '1️⃣',
    titleEn: 'Abu Bakr as-Siddiq (r.a.)',
    titleUr: 'حضرت ابوبکر صدیق رضی اللہ عنہ',
    en: 'The first Caliph and the closest friend of the Prophet ﷺ. As-Siddiq means the truthful.',
    ur: 'پہلے خلیفہ اور نبی ﷺ کے سب سے قریبی دوست۔ صدیق کا مطلب ہے سچا۔',
  ),
  DeenCard(
    emoji: '2️⃣',
    titleEn: 'Umar al-Faruq (r.a.)',
    titleUr: 'حضرت عمر فاروق رضی اللہ عنہ',
    en: 'The second Caliph, famous for his justice. Al-Faruq means the one who tells right from wrong.',
    ur: 'دوسرے خلیفہ، اپنے عدل کے لیے مشہور۔ فاروق کا مطلب ہے حق اور باطل میں فرق کرنے والا۔',
  ),
  DeenCard(
    emoji: '3️⃣',
    titleEn: 'Uthman Ghani (r.a.)',
    titleUr: 'حضرت عثمان غنی رضی اللہ عنہ',
    en: 'The third Caliph, very generous. He had copies of the Quran made and sent to many cities.',
    ur: 'تیسرے خلیفہ، بہت سخی۔ انہوں نے قرآن کے نسخے تیار کروا کر شہروں میں بھیجے۔',
  ),
  DeenCard(
    emoji: '4️⃣',
    titleEn: 'Ali al-Murtaza (r.a.)',
    titleUr: 'حضرت علی المرتضیٰ رضی اللہ عنہ',
    en: 'The fourth Caliph and cousin of the Prophet ﷺ, known for his knowledge and bravery.',
    ur: 'چوتھے خلیفہ اور نبی ﷺ کے چچا زاد بھائی، علم اور بہادری کے لیے مشہور۔',
  ),
  DeenCard(
    emoji: '🌹',
    titleEn: 'Khadija (r.a.)',
    titleUr: 'حضرت خدیجہ رضی اللہ عنہا',
    en: 'The first wife of the Prophet ﷺ and the first person to believe in him.',
    ur: 'نبی ﷺ کی پہلی زوجہ اور سب سے پہلے ایمان لانے والی۔',
  ),
  DeenCard(
    emoji: '📖',
    titleEn: 'Aisha (r.a.)',
    titleUr: 'حضرت عائشہ رضی اللہ عنہا',
    en: 'A wife of the Prophet ﷺ and a great teacher. Many hadith come from her.',
    ur: 'نبی ﷺ کی زوجہ اور عظیم معلمہ۔ بہت سی احادیث ان سے روایت ہیں۔',
  ),
  DeenCard(
    emoji: '🌸',
    titleEn: 'Fatima (r.a.)',
    titleUr: 'حضرت فاطمہ رضی اللہ عنہا',
    en: 'The beloved daughter of the Prophet ﷺ and leader of the women of Paradise.',
    ur: 'نبی ﷺ کی پیاری بیٹی اور جنت کی عورتوں کی سردار۔',
  ),
  DeenCard(
    emoji: '💚',
    titleEn: 'Hasan and Husain (r.a.)',
    titleUr: 'حضرت حسن اور حضرت حسین رضی اللہ عنہما',
    en: 'The grandsons of the Prophet ﷺ, leaders of the youth of Paradise. Husain stood for truth at Karbala.',
    ur: 'نبی ﷺ کے نواسے، جنت کے جوانوں کے سردار۔ امام حسینؓ نے کربلا میں حق کے لیے قربانی دی۔',
  ),
  DeenCard(
    emoji: '📢',
    titleEn: 'Bilal (r.a.)',
    titleUr: 'حضرت بلال رضی اللہ عنہ',
    en: 'The first muezzin, who called the adhan with a beautiful voice.',
    ur: 'اسلام کے پہلے مؤذن، جو خوبصورت آواز میں اذان دیتے تھے۔',
  ),
];
