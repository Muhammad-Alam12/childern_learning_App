/// Content for the "My Deen" corner: Islamic basics for young children.
///
/// The family picks Sunni or Shia once (a grown-up can change it). Topics that
/// are the same for both (duas, surahs, the five prayers, names of Allah,
/// manners, Qaida) are shared; the Kalima, the pillars, wudu, the prayer
/// positions and some notes on the Islamic months follow the family's choice.
///
/// Arabic is shown in full with harakat. The app's phone voice reads only the
/// meanings (Urdu or English) and single Qaida sounds, never Quran recitation.
library;

const sunni = 'sunni';
const shia = 'shia';

/// One card: an emoji, an optional title, Arabic, its Latin spelling, and the
/// meaning in English and Urdu.
class DeenCard {
  const DeenCard({
    this.emoji = '',
    this.titleEn = '',
    this.titleUr = '',
    this.arabic = '',
    this.translit = '',
    required this.en,
    required this.ur,
  });
  final String emoji;
  final String titleEn;
  final String titleUr;
  final String arabic;
  final String translit;
  final String en;
  final String ur;

  String title(String ui) => ui == 'ur' ? titleUr : titleEn;
  String meaning(String ui) => ui == 'ur' ? ur : en;
}

/// A titled group of cards.
class DeenSection {
  const DeenSection({this.titleEn = '', this.titleUr = '', required this.cards});
  final String titleEn;
  final String titleUr;
  final List<DeenCard> cards;
  String title(String ui) => ui == 'ur' ? titleUr : titleEn;
}

const deenTopics = ['kalima', 'pillars', 'wudu', 'namaz', 'duas', 'surahs', 'names', 'adab', 'months'];

List<DeenSection> deenTopic(String id, String sect) => switch (id) {
  'kalima' => [
    DeenSection(cards: [sect == shia ? _kalimaShia : _kalimaSunni]),
  ],
  'pillars' => sect == shia ? _pillarsShia : _pillarsSunni,
  'wudu' => [DeenSection(cards: wuduSteps(sect))],
  'namaz' => [
    DeenSection(
      titleEn: 'The five prayers',
      titleUr: 'پانچ نمازیں',
      cards: [..._prayers, sect == shia ? _prayerNoteShia : _prayerNoteSunni],
    ),
    DeenSection(titleEn: 'How we pray', titleUr: 'نماز کیسے پڑھتے ہیں', cards: _positions(sect)),
  ],
  'duas' => [const DeenSection(cards: _duas)],
  'surahs' => [const DeenSection(cards: _surahs)],
  'names' => [const DeenSection(cards: _names)],
  'adab' => [const DeenSection(cards: _adab)],
  'months' => [DeenSection(cards: islamicMonths(sect))],
  _ => const [],
};

// ------------------------------------------------------------------ kalima

const _kalimaSunni = DeenCard(
  emoji: '☝️',
  titleEn: 'Kalima Tayyiba',
  titleUr: 'کلمہ طیبہ',
  arabic: 'لَا إِلٰهَ إِلَّا اللّٰهُ مُحَمَّدٌ رَّسُوْلُ اللّٰهِ',
  translit: 'Lā ilāha illallāh, Muḥammadur rasūlullāh',
  en: 'There is no god but Allah. Muhammad is the Messenger of Allah.',
  ur: 'اللہ کے سوا کوئی معبود نہیں، محمد ﷺ اللہ کے رسول ہیں۔',
);

const _kalimaShia = DeenCard(
  emoji: '☝️',
  titleEn: 'Kalima',
  titleUr: 'کلمہ',
  arabic: 'لَا إِلٰهَ إِلَّا اللّٰهُ مُحَمَّدٌ رَّسُوْلُ اللّٰهِ عَلِيٌّ وَّلِيُّ اللّٰهِ',
  translit: 'Lā ilāha illallāh, Muḥammadur rasūlullāh, ʿAliyyun waliyyullāh',
  en: 'There is no god but Allah. Muhammad is the Messenger of Allah. Ali is the wali (friend) of Allah.',
  ur: 'اللہ کے سوا کوئی معبود نہیں، محمد ﷺ اللہ کے رسول ہیں، علیؑ اللہ کے ولی ہیں۔',
);

// ------------------------------------------------------------------ pillars

const _pillarsSunni = [
  DeenSection(
    titleEn: 'The five pillars of Islam',
    titleUr: 'اسلام کے پانچ ارکان',
    cards: [
      DeenCard(
        emoji: '☝️',
        titleEn: 'Kalima (Shahadah)',
        titleUr: 'کلمہ',
        en: 'Believe and say that Allah is One and Muhammad ﷺ is His Messenger.',
        ur: 'دل سے ماننا اور کہنا کہ اللہ ایک ہے اور محمد ﷺ اس کے رسول ہیں۔',
      ),
      DeenCard(
        emoji: '🕌',
        titleEn: 'Namaz (Salah)',
        titleUr: 'نماز',
        en: 'Pray five times every day.',
        ur: 'دن میں پانچ وقت نماز پڑھنا۔',
      ),
      DeenCard(
        emoji: '🌙',
        titleEn: 'Roza (Sawm)',
        titleUr: 'روزہ',
        en: 'Fast in the month of Ramadan.',
        ur: 'رمضان کے مہینے میں روزے رکھنا۔',
      ),
      DeenCard(
        emoji: '💝',
        titleEn: 'Zakat',
        titleUr: 'زکوٰۃ',
        en: 'Give part of our money to people in need.',
        ur: 'اپنے مال کا کچھ حصہ ضرورت مندوں کو دینا۔',
      ),
      DeenCard(
        emoji: '🕋',
        titleEn: 'Hajj',
        titleUr: 'حج',
        en: 'Visit the Kaaba in Makkah once in life, if we are able.',
        ur: 'طاقت ہو تو زندگی میں ایک بار مکہ جا کر حج کرنا۔',
      ),
    ],
  ),
];

const _pillarsShia = [
  DeenSection(
    titleEn: 'Usul-e-Deen: the five roots',
    titleUr: 'اصولِ دین',
    cards: [
      DeenCard(emoji: '☝️', titleEn: 'Tawheed', titleUr: 'توحید', en: 'Allah is One.', ur: 'اللہ ایک ہے۔'),
      DeenCard(
        emoji: '⚖️',
        titleEn: 'Adl',
        titleUr: 'عدل',
        en: 'Allah is always fair.',
        ur: 'اللہ ہمیشہ انصاف کرتا ہے۔',
      ),
      DeenCard(
        emoji: '📖',
        titleEn: 'Nubuwwat',
        titleUr: 'نبوت',
        en: 'Allah sent Prophets to guide us. Muhammad ﷺ is the last Prophet.',
        ur: 'اللہ نے ہماری رہنمائی کے لیے نبی بھیجے۔ آخری نبی محمد ﷺ ہیں۔',
      ),
      DeenCard(
        emoji: '🌟',
        titleEn: 'Imamat',
        titleUr: 'امامت',
        en: 'After the Prophet ﷺ, twelve Imams guide us. The first is Imam Ali.',
        ur: 'نبی ﷺ کے بعد بارہ امام ہماری رہنمائی کرتے ہیں۔ پہلے امام علیؑ ہیں۔',
      ),
      DeenCard(
        emoji: '🌅',
        titleEn: 'Qiyamat',
        titleUr: 'قیامت',
        en: 'The Day of Judgement will come.',
        ur: 'قیامت کا دن ضرور آئے گا۔',
      ),
    ],
  ),
  DeenSection(
    titleEn: 'Furu-e-Deen: the ten branches',
    titleUr: 'فروعِ دین',
    cards: [
      DeenCard(emoji: '🕌', titleEn: 'Namaz', titleUr: 'نماز', en: 'Pray every day.', ur: 'روزانہ نماز پڑھنا۔'),
      DeenCard(emoji: '🌙', titleEn: 'Roza', titleUr: 'روزہ', en: 'Fast in Ramadan.', ur: 'رمضان کے روزے رکھنا۔'),
      DeenCard(
        emoji: '🕋',
        titleEn: 'Hajj',
        titleUr: 'حج',
        en: 'Go to Hajj once, if we are able.',
        ur: 'طاقت ہو تو ایک بار حج کرنا۔',
      ),
      DeenCard(
        emoji: '💝',
        titleEn: 'Zakat',
        titleUr: 'زکوٰۃ',
        en: 'Give to people in need.',
        ur: 'ضرورت مندوں کو دینا۔',
      ),
      DeenCard(
        emoji: '💰',
        titleEn: 'Khums',
        titleUr: 'خمس',
        en: 'Give one fifth of the savings left over after a year.',
        ur: 'سال بھر کی بچت کا پانچواں حصہ دینا۔',
      ),
      DeenCard(
        emoji: '💪',
        titleEn: 'Jihad',
        titleUr: 'جہاد',
        en: 'Try our very best in the way of Allah.',
        ur: 'اللہ کی راہ میں پوری کوشش کرنا۔',
      ),
      DeenCard(
        emoji: '👍',
        titleEn: 'Amr bil Maroof',
        titleUr: 'امر بالمعروف',
        en: 'Ask others to do good.',
        ur: 'دوسروں کو نیکی کا کہنا۔',
      ),
      DeenCard(
        emoji: '✋',
        titleEn: 'Nahi anil Munkar',
        titleUr: 'نہی عن المنکر',
        en: 'Stop others from doing wrong.',
        ur: 'دوسروں کو برائی سے روکنا۔',
      ),
      DeenCard(
        emoji: '❤️',
        titleEn: 'Tawalla',
        titleUr: 'تولّیٰ',
        en: 'Love Allah, the Prophet ﷺ and his Ahl al-Bayt.',
        ur: 'اللہ، رسول ﷺ اور اہلِ بیتؑ سے محبت کرنا۔',
      ),
      DeenCard(
        emoji: '🚫',
        titleEn: 'Tabarra',
        titleUr: 'تبرّا',
        en: 'Keep away from the enemies of Allah.',
        ur: 'اللہ کے دشمنوں سے دور رہنا۔',
      ),
    ],
  ),
];

// ------------------------------------------------------------------ wudu

List<DeenCard> wuduSteps(String sect) => sect == shia ? _wuduShia : _wuduSunni;

const _wuduSunni = [
  DeenCard(
    emoji: '💭',
    titleEn: 'Intention',
    titleUr: 'نیت',
    en: 'Make the intention for wudu and say Bismillah.',
    ur: 'وضو کی نیت کریں اور بسم اللہ پڑھیں۔',
  ),
  DeenCard(
    emoji: '🙌',
    titleEn: 'Hands',
    titleUr: 'ہاتھ',
    en: 'Wash both hands up to the wrists, three times.',
    ur: 'دونوں ہاتھ کلائیوں تک تین بار دھوئیں۔',
  ),
  DeenCard(emoji: '👄', titleEn: 'Mouth', titleUr: 'کلی', en: 'Rinse the mouth, three times.', ur: 'تین بار کلی کریں۔'),
  DeenCard(
    emoji: '👃',
    titleEn: 'Nose',
    titleUr: 'ناک',
    en: 'Rinse the nose, three times.',
    ur: 'تین بار ناک میں پانی ڈال کر صاف کریں۔',
  ),
  DeenCard(
    emoji: '😊',
    titleEn: 'Face',
    titleUr: 'چہرہ',
    en: 'Wash the face, three times.',
    ur: 'تین بار چہرہ دھوئیں۔',
  ),
  DeenCard(
    emoji: '💪',
    titleEn: 'Arms',
    titleUr: 'بازو',
    en: 'Wash the right arm up to the elbow, then the left, three times each.',
    ur: 'پہلے دایاں پھر بایاں بازو کہنی تک تین تین بار دھوئیں۔',
  ),
  DeenCard(
    emoji: '💧',
    titleEn: 'Head and ears',
    titleUr: 'سر اور کان',
    en: 'Wipe the head with wet hands, then wipe the ears.',
    ur: 'گیلے ہاتھوں سے سر کا مسح کریں، پھر کانوں کا مسح کریں۔',
  ),
  DeenCard(
    emoji: '👣',
    titleEn: 'Feet',
    titleUr: 'پاؤں',
    en: 'Wash the right foot up to the ankle, then the left, three times each.',
    ur: 'پہلے دایاں پھر بایاں پاؤں ٹخنوں تک تین تین بار دھوئیں۔',
  ),
];

const _wuduShia = [
  DeenCard(
    emoji: '💭',
    titleEn: 'Intention',
    titleUr: 'نیت',
    en: 'Make the intention: I do wudu to come closer to Allah.',
    ur: 'نیت کریں: وضو کرتا ہوں قربۃً الی اللہ۔',
  ),
  DeenCard(
    emoji: '🙌',
    titleEn: 'Hands',
    titleUr: 'ہاتھ',
    en: 'Wash both hands (recommended).',
    ur: 'دونوں ہاتھ دھوئیں (مستحب)۔',
  ),
  DeenCard(
    emoji: '👄',
    titleEn: 'Mouth and nose',
    titleUr: 'کلی اور ناک',
    en: 'Rinse the mouth, then the nose (recommended).',
    ur: 'کلی کریں، پھر ناک میں پانی ڈالیں (مستحب)۔',
  ),
  DeenCard(
    emoji: '😊',
    titleEn: 'Face',
    titleUr: 'چہرہ',
    en: 'Wash the face from the forehead down to the chin.',
    ur: 'پیشانی سے ٹھوڑی تک چہرہ اوپر سے نیچے دھوئیں۔',
  ),
  DeenCard(
    emoji: '💪',
    titleEn: 'Arms',
    titleUr: 'بازو',
    en: 'Wash the right arm from the elbow down to the fingertips, then the left.',
    ur: 'پہلے دایاں پھر بایاں بازو کہنی سے انگلیوں کے سرے تک دھوئیں۔',
  ),
  DeenCard(
    emoji: '💧',
    titleEn: 'Head',
    titleUr: 'سر',
    en: 'With the wet right hand, wipe the front part of the head.',
    ur: 'دائیں ہاتھ کی تری سے سر کے اگلے حصے کا مسح کریں۔',
  ),
  DeenCard(
    emoji: '👣',
    titleEn: 'Feet',
    titleUr: 'پاؤں',
    en: 'Wipe the right foot with the right hand, then the left foot with the left hand, from the toes to the ankle.',
    ur: 'دائیں ہاتھ سے دائیں پاؤں کا، پھر بائیں ہاتھ سے بائیں پاؤں کا انگلیوں سے ٹخنے تک مسح کریں۔',
  ),
];

// ------------------------------------------------------------------ namaz

/// Name, emoji, and fard rakats of each daily prayer.
const dailyPrayers = [
  ('Fajr', 'فجر', '🌅', 2, 'At dawn', 'صبح سویرے'),
  ('Zuhr', 'ظہر', '☀️', 4, 'At midday', 'دوپہر کو'),
  ('Asr', 'عصر', '🌤️', 4, 'In the afternoon', 'سہ پہر کو'),
  ('Maghrib', 'مغرب', '🌇', 3, 'At sunset', 'سورج ڈوبنے پر'),
  ('Isha', 'عشاء', '🌙', 4, 'At night', 'رات کو'),
];

final _prayers = [
  for (final (en, ur, emoji, rakats, whenEn, whenUr) in dailyPrayers)
    DeenCard(emoji: emoji, titleEn: en, titleUr: ur, en: '$whenEn. $rakats rakats.', ur: '$whenUr۔ $rakats رکعت۔'),
];

const _prayerNoteSunni = DeenCard(
  emoji: '🕰️',
  en: 'Each prayer is prayed in its own time.',
  ur: 'ہر نماز اپنے وقت پر پڑھی جاتی ہے۔',
);

const _prayerNoteShia = DeenCard(
  emoji: '🕰️',
  en: 'Zuhr and Asr may be prayed together, and Maghrib and Isha together.',
  ur: 'ظہر اور عصر، اور مغرب اور عشاء ملا کر بھی پڑھی جا سکتی ہیں۔',
);

List<DeenCard> _positions(String sect) => [
  const DeenCard(
    emoji: '🙌',
    titleEn: 'Takbir',
    titleUr: 'تکبیر',
    arabic: 'اَللّٰهُ أَكْبَرُ',
    translit: 'Allāhu akbar',
    en: 'Raise the hands and say: Allah is the Greatest.',
    ur: 'ہاتھ اٹھا کر کہیں: اللہ سب سے بڑا ہے۔',
  ),
  DeenCard(
    emoji: '📖',
    titleEn: 'Qiyam',
    titleUr: 'قیام',
    en: sect == shia
        ? 'Stand with the hands at the sides and recite Al-Fatiha and another surah.'
        : 'Stand with the hands folded and recite Al-Fatiha and another surah.',
    ur: sect == shia
        ? 'ہاتھ کھول کر کھڑے ہوں اور سورۃ الفاتحہ اور ایک اور سورت پڑھیں۔'
        : 'ہاتھ باندھ کر کھڑے ہوں اور سورۃ الفاتحہ اور ایک اور سورت پڑھیں۔',
  ),
  DeenCard(
    emoji: '🙇',
    titleEn: 'Ruku',
    titleUr: 'رکوع',
    arabic: sect == shia ? 'سُبْحَانَ رَبِّيَ الْعَظِيْمِ وَبِحَمْدِهٖ' : 'سُبْحَانَ رَبِّيَ الْعَظِيْمِ',
    translit: sect == shia ? 'Subḥāna rabbiyal-ʿaẓīmi wa biḥamdih' : 'Subḥāna rabbiyal-ʿaẓīm',
    en: 'Bow down and say: Glory be to my Lord, the Great.',
    ur: 'جھک کر کہیں: پاک ہے میرا رب جو عظمت والا ہے۔',
  ),
  DeenCard(
    emoji: '⬇️',
    titleEn: 'Sajda',
    titleUr: 'سجدہ',
    arabic: sect == shia ? 'سُبْحَانَ رَبِّيَ الْأَعْلٰى وَبِحَمْدِهٖ' : 'سُبْحَانَ رَبِّيَ الْأَعْلٰى',
    translit: sect == shia ? 'Subḥāna rabbiyal-aʿlā wa biḥamdih' : 'Subḥāna rabbiyal-aʿlā',
    en: sect == shia
        ? 'Put the forehead on the sajdagah (turbah) and say: Glory be to my Lord, the Highest.'
        : 'Put the forehead on the ground and say: Glory be to my Lord, the Highest.',
    ur: sect == shia
        ? 'پیشانی سجدہ گاہ (مٹی) پر رکھ کر کہیں: پاک ہے میرا رب جو سب سے بلند ہے۔'
        : 'پیشانی زمین پر رکھ کر کہیں: پاک ہے میرا رب جو سب سے بلند ہے۔',
  ),
  const DeenCard(
    emoji: '☝️',
    titleEn: 'Sitting',
    titleUr: 'تشہد',
    en: 'Sit and recite the tashahhud.',
    ur: 'بیٹھ کر تشہد پڑھیں۔',
  ),
  const DeenCard(
    emoji: '👋',
    titleEn: 'Salam',
    titleUr: 'سلام',
    arabic: 'اَلسَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللّٰهِ',
    translit: 'As-salāmu ʿalaykum wa raḥmatullāh',
    en: 'End the prayer with salam.',
    ur: 'سلام پھیر کر نماز ختم کریں۔',
  ),
];

// ------------------------------------------------------------------ duas

const _duas = [
  DeenCard(
    emoji: '✨',
    titleEn: 'Bismillah',
    titleUr: 'بسم اللہ',
    arabic: 'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ',
    translit: 'Bismillāhir-raḥmānir-raḥīm',
    en: 'In the name of Allah, the Most Kind, the Most Merciful.',
    ur: 'اللہ کے نام سے جو بڑا مہربان، نہایت رحم والا ہے۔',
  ),
  DeenCard(
    emoji: '🍽️',
    titleEn: 'Before eating',
    titleUr: 'کھانے سے پہلے',
    arabic: 'بِسْمِ اللّٰهِ وَعَلٰى بَرَكَةِ اللّٰهِ',
    translit: 'Bismillāhi wa ʿalā barakatillāh',
    en: 'In the name of Allah, and with the blessings of Allah.',
    ur: 'اللہ کے نام سے اور اللہ کی برکت پر۔',
  ),
  DeenCard(
    emoji: '😋',
    titleEn: 'After eating',
    titleUr: 'کھانے کے بعد',
    arabic: 'اَلْحَمْدُ لِلّٰهِ الَّذِيْ أَطْعَمَنَا وَسَقَانَا وَجَعَلَنَا مُسْلِمِيْنَ',
    translit: 'Al-ḥamdu lillāhil-ladhī aṭʿamanā wa saqānā wa jaʿalanā muslimīn',
    en: 'All praise is for Allah, who gave us food and drink and made us Muslims.',
    ur: 'سب تعریف اللہ کے لیے ہے جس نے ہمیں کھلایا، پلایا اور مسلمان بنایا۔',
  ),
  DeenCard(
    emoji: '😴',
    titleEn: 'Before sleeping',
    titleUr: 'سونے سے پہلے',
    arabic: 'اَللّٰهُمَّ بِاسْمِكَ أَمُوْتُ وَأَحْيَا',
    translit: 'Allāhumma bismika amūtu wa aḥyā',
    en: 'O Allah, with Your name I sleep and wake up.',
    ur: 'اے اللہ! تیرے نام کے ساتھ میں سوتا ہوں اور جاگتا ہوں۔',
  ),
  DeenCard(
    emoji: '🌞',
    titleEn: 'Waking up',
    titleUr: 'جاگنے پر',
    arabic: 'اَلْحَمْدُ لِلّٰهِ الَّذِيْ أَحْيَانَا بَعْدَ مَا أَمَاتَنَا وَإِلَيْهِ النُّشُوْرُ',
    translit: 'Al-ḥamdu lillāhil-ladhī aḥyānā baʿda mā amātanā wa ilayhin-nushūr',
    en: 'All praise is for Allah, who woke us up after sleep, and to Him we return.',
    ur: 'سب تعریف اللہ کے لیے ہے جس نے ہمیں سلانے کے بعد جگایا، اور اسی کی طرف لوٹنا ہے۔',
  ),
  DeenCard(
    emoji: '👋',
    titleEn: 'Salam',
    titleUr: 'سلام',
    arabic: 'اَلسَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللّٰهِ وَبَرَكَاتُهٗ',
    translit: 'As-salāmu ʿalaykum wa raḥmatullāhi wa barakātuh',
    en: 'Peace be upon you, and the mercy and blessings of Allah.',
    ur: 'آپ پر سلامتی ہو، اور اللہ کی رحمت اور برکتیں۔',
  ),
  DeenCard(
    emoji: '🤝',
    titleEn: 'Answering salam',
    titleUr: 'سلام کا جواب',
    arabic: 'وَعَلَيْكُمُ السَّلَامُ وَرَحْمَةُ اللّٰهِ وَبَرَكَاتُهٗ',
    translit: 'Wa ʿalaykumus-salām wa raḥmatullāhi wa barakātuh',
    en: 'And peace be upon you too, and the mercy and blessings of Allah.',
    ur: 'اور آپ پر بھی سلامتی ہو، اور اللہ کی رحمت اور برکتیں۔',
  ),
  DeenCard(
    emoji: '😊',
    titleEn: 'Thank you, Allah',
    titleUr: 'الحمد للہ',
    arabic: 'اَلْحَمْدُ لِلّٰهِ',
    translit: 'Al-ḥamdu lillāh',
    en: 'All praise is for Allah.',
    ur: 'سب تعریف اللہ کے لیے ہے۔',
  ),
  DeenCard(
    emoji: '📚',
    titleEn: 'For more knowledge',
    titleUr: 'علم کے لیے',
    arabic: 'رَبِّ زِدْنِيْ عِلْمًا',
    translit: 'Rabbi zidnī ʿilmā',
    en: 'My Lord, give me more knowledge.',
    ur: 'اے میرے رب! میرے علم میں اضافہ فرما۔',
  ),
  DeenCard(
    emoji: '💚',
    titleEn: 'Durood',
    titleUr: 'درود',
    arabic: 'اَللّٰهُمَّ صَلِّ عَلٰى مُحَمَّدٍ وَّعَلٰى آلِ مُحَمَّدٍ',
    translit: 'Allāhumma ṣalli ʿalā Muḥammadin wa ʿalā āli Muḥammad',
    en: 'O Allah, send blessings on Muhammad and the family of Muhammad.',
    ur: 'اے اللہ! محمد ﷺ اور آلِ محمد پر رحمت نازل فرما۔',
  ),
];

// ------------------------------------------------------------------ surahs

const _surahs = [
  DeenCard(
    emoji: '📖',
    titleEn: 'Al-Fatiha',
    titleUr: 'سورۃ الفاتحہ',
    arabic:
        'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ\n'
        'اَلْحَمْدُ لِلّٰهِ رَبِّ الْعٰلَمِيْنَ\n'
        'الرَّحْمٰنِ الرَّحِيْمِ\n'
        'مٰلِكِ يَوْمِ الدِّيْنِ\n'
        'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِيْنُ\n'
        'اِهْدِنَا الصِّرَاطَ الْمُسْتَقِيْمَ\n'
        'صِرَاطَ الَّذِيْنَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ الْمَغْضُوْبِ عَلَيْهِمْ وَلَا الضَّآلِّيْنَ',
    translit:
        'Bismillāhir-raḥmānir-raḥīm. Al-ḥamdu lillāhi rabbil-ʿālamīn. Ar-raḥmānir-raḥīm. Māliki yawmid-dīn. '
        'Iyyāka naʿbudu wa iyyāka nastaʿīn. Ihdinaṣ-ṣirāṭal-mustaqīm. Ṣirāṭal-ladhīna anʿamta ʿalayhim, '
        'ghayril-maghḍūbi ʿalayhim wa laḍ-ḍāllīn.',
    en:
        'In the name of Allah, the Most Kind, the Most Merciful. All praise is for Allah, Lord of all the worlds, '
        'the Most Kind, the Most Merciful, Master of the Day of Judgement. You alone we worship, and You alone we '
        'ask for help. Guide us on the straight path: the path of those You have blessed, not of those who earned '
        'Your anger, nor of those who went astray.',
    ur:
        'اللہ کے نام سے جو بڑا مہربان، نہایت رحم والا ہے۔ سب تعریفیں اللہ کے لیے ہیں جو سارے جہانوں کا رب ہے۔ '
        'بڑا مہربان، نہایت رحم والا۔ بدلے کے دن کا مالک۔ ہم تیری ہی عبادت کرتے ہیں اور تجھ ہی سے مدد مانگتے ہیں۔ '
        'ہمیں سیدھا راستہ دکھا۔ ان لوگوں کا راستہ جن پر تو نے انعام کیا، نہ ان کا جن پر غضب ہوا اور نہ گمراہوں کا۔',
  ),
  DeenCard(
    emoji: '☝️',
    titleEn: 'Al-Ikhlas',
    titleUr: 'سورۃ الاخلاص',
    arabic:
        'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ\n'
        'قُلْ هُوَ اللّٰهُ أَحَدٌ\n'
        'اَللّٰهُ الصَّمَدُ\n'
        'لَمْ يَلِدْ وَلَمْ يُوْلَدْ\n'
        'وَلَمْ يَكُنْ لَّهٗ كُفُوًا أَحَدٌ',
    translit:
        'Bismillāhir-raḥmānir-raḥīm. Qul huwallāhu aḥad. Allāhuṣ-ṣamad. Lam yalid wa lam yūlad. '
        'Wa lam yakul-lahū kufuwan aḥad.',
    en:
        'Say: He is Allah, the One. Allah needs no one, and everyone needs Him. He has no children, and He was not '
        'born. And there is no one like Him.',
    ur:
        'کہہ دو: وہ اللہ ایک ہے۔ اللہ بے نیاز ہے۔ نہ اس کی کوئی اولاد ہے اور نہ وہ کسی کی اولاد ہے۔ '
        'اور کوئی اس کے برابر نہیں۔',
  ),
  DeenCard(
    emoji: '🌄',
    titleEn: 'Al-Falaq',
    titleUr: 'سورۃ الفلق',
    arabic:
        'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ\n'
        'قُلْ أَعُوْذُ بِرَبِّ الْفَلَقِ\n'
        'مِنْ شَرِّ مَا خَلَقَ\n'
        'وَمِنْ شَرِّ غَاسِقٍ إِذَا وَقَبَ\n'
        'وَمِنْ شَرِّ النَّفّٰثٰتِ فِي الْعُقَدِ\n'
        'وَمِنْ شَرِّ حَاسِدٍ إِذَا حَسَدَ',
    translit:
        'Bismillāhir-raḥmānir-raḥīm. Qul aʿūdhu birabbil-falaq. Min sharri mā khalaq. Wa min sharri ghāsiqin idhā '
        'waqab. Wa min sharrin-naffāthāti fil-ʿuqad. Wa min sharri ḥāsidin idhā ḥasad.',
    en:
        'Say: I seek safety with the Lord of the dawn, from the harm of what He created, from the harm of the dark '
        'night when it comes, from the harm of those who blow on knots, and from the harm of the jealous one when '
        'he is jealous.',
    ur:
        'کہہ دو: میں صبح کے رب کی پناہ مانگتا ہوں، ہر اس چیز کے شر سے جو اس نے پیدا کی، اور اندھیری رات کے شر سے '
        'جب وہ چھا جائے، اور گرہوں میں پھونکنے والیوں کے شر سے، اور حسد کرنے والے کے شر سے جب وہ حسد کرے۔',
  ),
  DeenCard(
    emoji: '🛡️',
    titleEn: 'An-Nas',
    titleUr: 'سورۃ الناس',
    arabic:
        'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ\n'
        'قُلْ أَعُوْذُ بِرَبِّ النَّاسِ\n'
        'مَلِكِ النَّاسِ\n'
        'إِلٰهِ النَّاسِ\n'
        'مِنْ شَرِّ الْوَسْوَاسِ الْخَنَّاسِ\n'
        'الَّذِيْ يُوَسْوِسُ فِيْ صُدُوْرِ النَّاسِ\n'
        'مِنَ الْجِنَّةِ وَالنَّاسِ',
    translit:
        'Bismillāhir-raḥmānir-raḥīm. Qul aʿūdhu birabbin-nās. Malikin-nās. Ilāhin-nās. Min sharril-waswāsil-khannās. '
        'Alladhī yuwaswisu fī ṣudūrin-nās. Minal-jinnati wan-nās.',
    en:
        'Say: I seek safety with the Lord of people, the King of people, the God of people, from the harm of the '
        'one who whispers and hides, who whispers into the hearts of people, from among jinn and people.',
    ur:
        'کہہ دو: میں لوگوں کے رب کی پناہ مانگتا ہوں، لوگوں کے بادشاہ کی، لوگوں کے معبود کی، وسوسہ ڈال کر چھپ جانے '
        'والے کے شر سے، جو لوگوں کے دلوں میں وسوسے ڈالتا ہے، جنوں میں سے اور انسانوں میں سے۔',
  ),
  DeenCard(
    emoji: '🌊',
    titleEn: 'Al-Kawthar',
    titleUr: 'سورۃ الکوثر',
    arabic:
        'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ\n'
        'إِنَّآ أَعْطَيْنٰكَ الْكَوْثَرَ\n'
        'فَصَلِّ لِرَبِّكَ وَانْحَرْ\n'
        'إِنَّ شَانِئَكَ هُوَ الْأَبْتَرُ',
    translit:
        'Bismillāhir-raḥmānir-raḥīm. Innā aʿṭaynākal-kawthar. Faṣalli lirabbika wanḥar. Inna shāniʾaka huwal-abtar.',
    en:
        'We have given you Al-Kawthar (so much good). So pray to your Lord and offer sacrifice. Surely the one who '
        'hates you is the one cut off.',
    ur:
        'بے شک ہم نے آپ کو کوثر عطا کی۔ پس اپنے رب کے لیے نماز پڑھیں اور قربانی کریں۔ بے شک آپ کا دشمن ہی بے نام و '
        'نشان ہے۔',
  ),
  DeenCard(
    emoji: '⏳',
    titleEn: 'Al-Asr',
    titleUr: 'سورۃ العصر',
    arabic:
        'بِسْمِ اللّٰهِ الرَّحْمٰنِ الرَّحِيْمِ\n'
        'وَالْعَصْرِ\n'
        'إِنَّ الْإِنْسَانَ لَفِيْ خُسْرٍ\n'
        'إِلَّا الَّذِيْنَ آمَنُوْا وَعَمِلُوا الصّٰلِحٰتِ وَتَوَاصَوْا بِالْحَقِّ وَتَوَاصَوْا بِالصَّبْرِ',
    translit:
        'Bismillāhir-raḥmānir-raḥīm. Wal-ʿaṣr. Innal-insāna lafī khusr. Illal-ladhīna āmanū wa ʿamiluṣ-ṣāliḥāti '
        'wa tawāṣaw bil-ḥaqqi wa tawāṣaw biṣ-ṣabr.',
    en:
        'By time, people are surely in loss, except those who believe, do good deeds, and remind each other of the '
        'truth and of patience.',
    ur:
        'زمانے کی قسم! بے شک انسان گھاٹے میں ہے، سوائے ان کے جو ایمان لائے اور نیک عمل کیے، اور ایک دوسرے کو حق کی '
        'اور صبر کی تلقین کرتے رہے۔',
  ),
];

// ------------------------------------------------------------------ names of Allah

const _names = [
  DeenCard(emoji: '💛', arabic: 'اَلرَّحْمٰنُ', translit: 'Ar-Raḥmān', en: 'The Most Kind', ur: 'بہت مہربان'),
  DeenCard(emoji: '💚', arabic: 'اَلرَّحِيْمُ', translit: 'Ar-Raḥīm', en: 'The Most Merciful', ur: 'نہایت رحم والا'),
  DeenCard(emoji: '👑', arabic: 'اَلْمَلِكُ', translit: 'Al-Malik', en: 'The King', ur: 'بادشاہ'),
  DeenCard(emoji: '🌍', arabic: 'اَلْخَالِقُ', translit: 'Al-Khāliq', en: 'The Creator', ur: 'پیدا کرنے والا'),
  DeenCard(emoji: '🍎', arabic: 'اَلرَّزَّاقُ', translit: 'Ar-Razzāq', en: 'The Provider', ur: 'رزق دینے والا'),
  DeenCard(emoji: '👂', arabic: 'اَلسَّمِيْعُ', translit: 'As-Samīʿ', en: 'The All-Hearing', ur: 'سب کچھ سننے والا'),
  DeenCard(emoji: '👀', arabic: 'اَلْبَصِيْرُ', translit: 'Al-Baṣīr', en: 'The All-Seeing', ur: 'سب کچھ دیکھنے والا'),
  DeenCard(emoji: '🤍', arabic: 'اَلْغَفُوْرُ', translit: 'Al-Ghafūr', en: 'The Forgiving', ur: 'بہت بخشنے والا'),
  DeenCard(emoji: '❤️', arabic: 'اَلْوَدُوْدُ', translit: 'Al-Wadūd', en: 'The Loving', ur: 'بہت محبت کرنے والا'),
  DeenCard(emoji: '📚', arabic: 'اَلْعَلِيْمُ', translit: 'Al-ʿAlīm', en: 'The All-Knowing', ur: 'سب کچھ جاننے والا'),
  DeenCard(emoji: '💪', arabic: 'اَلْقَوِيُّ', translit: 'Al-Qawiyy', en: 'The Strong', ur: 'بڑی طاقت والا'),
  DeenCard(
    emoji: '🕊️',
    arabic: 'اَلسَّلَامُ',
    translit: 'As-Salām',
    en: 'The Source of Peace',
    ur: 'سلامتی دینے والا',
  ),
];

// ------------------------------------------------------------------ adab

const _adab = [
  DeenCard(emoji: '👋', en: 'Say salam when you meet someone.', ur: 'کسی سے ملیں تو سلام کریں۔'),
  DeenCard(emoji: '✨', en: 'Say Bismillah before you start.', ur: 'ہر کام سے پہلے بسم اللہ پڑھیں۔'),
  DeenCard(emoji: '✋', en: 'Eat and drink with the right hand.', ur: 'دائیں ہاتھ سے کھائیں اور پئیں۔'),
  DeenCard(emoji: '😊', en: 'Say Alhamdulillah to thank Allah.', ur: 'اللہ کا شکر ادا کرنے کے لیے الحمد للہ کہیں۔'),
  DeenCard(
    emoji: '❤️',
    en: 'Be kind to your parents and listen to them.',
    ur: 'والدین سے پیار کریں اور ان کی بات مانیں۔',
  ),
  DeenCard(emoji: '✅', en: 'Always tell the truth.', ur: 'ہمیشہ سچ بولیں۔'),
  DeenCard(emoji: '🤝', en: 'Share and help others.', ur: 'دوسروں کے ساتھ بانٹیں اور مدد کریں۔'),
  DeenCard(emoji: '🚿', en: 'Keep yourself clean.', ur: 'صاف ستھرے رہیں۔'),
  DeenCard(emoji: '🐱', en: 'Be gentle with animals.', ur: 'جانوروں کے ساتھ نرمی کریں۔'),
  DeenCard(emoji: '🙏', en: 'Say sorry when you make a mistake.', ur: 'غلطی ہو جائے تو معافی مانگیں۔'),
  DeenCard(emoji: '👴', en: 'Respect elders and love younger ones.', ur: 'بڑوں کا ادب کریں اور چھوٹوں سے پیار کریں۔'),
  DeenCard(emoji: '🗑️', en: 'Put rubbish in the bin.', ur: 'کچرا کوڑے دان میں ڈالیں۔'),
];

// ------------------------------------------------------------------ months

List<DeenCard> islamicMonths(String sect) {
  final s = sect == shia;
  DeenCard m(int n, String en, String ur, String arabic, [String noteEn = '', String noteUr = '']) => DeenCard(
    emoji: '🌙',
    titleEn: '$n. $en',
    titleUr: '$n۔ $ur',
    arabic: arabic,
    en: noteEn.isEmpty ? 'Month $n of the Islamic year.' : noteEn,
    ur: noteUr.isEmpty ? 'اسلامی سال کا $n واں مہینہ۔' : noteUr,
  );
  return [
    m(
      1,
      'Muharram',
      'محرم',
      'مُحَرَّم',
      s
          ? 'The Islamic new year. On Ashura, the 10th, we mourn Imam Husain and the martyrs of Karbala.'
          : 'The Islamic new year. On Ashura, the 10th, we remember Imam Husain, and many people fast.',
      s
          ? 'اسلامی سال کا آغاز۔ دس محرم (عاشور) کو امام حسینؑ اور شہدائے کربلا کا غم منایا جاتا ہے۔'
          : 'اسلامی سال کا آغاز۔ دس محرم (عاشورہ) کو امام حسینؓ کو یاد کیا جاتا ہے اور بہت لوگ روزہ رکھتے ہیں۔',
    ),
    m(2, 'Safar', 'صفر', 'صَفَر'),
    m(
      3,
      'Rabi al-Awwal',
      'ربیع الاول',
      'رَبِيْع الْأَوَّل',
      s
          ? 'The Prophet ﷺ was born in this month. Many families celebrate on the 17th.'
          : 'The Prophet ﷺ was born in this month. Many families celebrate on the 12th.',
      s
          ? 'اس مہینے میں نبی ﷺ کی ولادت ہوئی۔ بہت سے گھرانے 17 تاریخ کو خوشی مناتے ہیں۔'
          : 'اس مہینے میں نبی ﷺ کی ولادت ہوئی۔ بہت سے گھرانے 12 تاریخ کو خوشی مناتے ہیں۔',
    ),
    m(4, 'Rabi al-Thani', 'ربیع الثانی', 'رَبِيْع الثَّانِي'),
    m(5, 'Jumada al-Ula', 'جمادی الاول', 'جُمَادَى الْأُوْلَى'),
    m(6, 'Jumada al-Thani', 'جمادی الثانی', 'جُمَادَى الثَّانِيَة'),
    m(
      7,
      'Rajab',
      'رجب',
      'رَجَب',
      s
          ? 'Imam Ali was born on the 13th. On the 27th the Prophet ﷺ was given his mission (Eid-e-Mab\'ath).'
          : 'Shab-e-Miraj, the night journey of the Prophet ﷺ, is remembered on the 27th.',
      s ? '13 رجب کو امام علیؑ کی ولادت ہوئی۔ 27 رجب کو عیدِ مبعث ہے۔' : '27 رجب کو شبِ معراج یاد کی جاتی ہے۔',
    ),
    m(
      8,
      'Shaban',
      'شعبان',
      'شَعْبَان',
      s ? 'Imam Mahdi was born on the 15th.' : 'Shab-e-Barat is on the 15th night.',
      s ? '15 شعبان کو امام مہدیؑ کی ولادت ہوئی۔' : '15 شعبان کی رات شبِ برات ہے۔',
    ),
    m(
      9,
      'Ramadan',
      'رمضان',
      'رَمَضَان',
      'The month of fasting. The Quran was first sent down in this month.',
      'روزوں کا مہینہ۔ اسی مہینے میں قرآن اترنا شروع ہوا۔',
    ),
    m(
      10,
      'Shawwal',
      'شوال',
      'شَوَّال',
      'Eid ul-Fitr is on the 1st, after Ramadan.',
      'یکم شوال کو رمضان کے بعد عید الفطر ہوتی ہے۔',
    ),
    m(11, 'Dhul Qadah', 'ذوالقعدہ', 'ذُو الْقَعْدَة'),
    m(
      12,
      'Dhul Hijjah',
      'ذوالحجہ',
      'ذُو الْحِجَّة',
      s
          ? 'The month of Hajj. Eid ul-Adha is on the 10th and Eid-e-Ghadir on the 18th.'
          : 'The month of Hajj. Eid ul-Adha is on the 10th.',
      s
          ? 'حج کا مہینہ۔ 10 تاریخ کو عید الاضحیٰ اور 18 تاریخ کو عیدِ غدیر ہے۔'
          : 'حج کا مہینہ۔ 10 تاریخ کو عید الاضحیٰ ہے۔',
    ),
  ];
}

// ------------------------------------------------------------------ qaida

/// The 28 Arabic letters with their names and the Latin sound of the consonant.
const qaidaLetters = [
  ('ا', 'alif', ''), ('ب', 'bā', 'b'), ('ت', 'tā', 't'), ('ث', 'thā', 'th'), //
  ('ج', 'jīm', 'j'), ('ح', 'ḥā', 'ḥ'), ('خ', 'khā', 'kh'), ('د', 'dāl', 'd'),
  ('ذ', 'dhāl', 'dh'), ('ر', 'rā', 'r'), ('ز', 'zāy', 'z'), ('س', 'sīn', 's'),
  ('ش', 'shīn', 'sh'), ('ص', 'ṣād', 'ṣ'), ('ض', 'ḍād', 'ḍ'), ('ط', 'ṭā', 'ṭ'),
  ('ظ', 'ẓā', 'ẓ'), ('ع', 'ʿayn', 'ʿ'), ('غ', 'ghayn', 'gh'), ('ف', 'fā', 'f'),
  ('ق', 'qāf', 'q'), ('ك', 'kāf', 'k'), ('ل', 'lām', 'l'), ('م', 'mīm', 'm'),
  ('ن', 'nūn', 'n'), ('و', 'wāw', 'w'), ('ه', 'hā', 'h'), ('ي', 'yā', 'y'),
];

const fatha = '\u064E', kasra = '\u0650', damma = '\u064F';

/// The letter with zabar, zer and pesh, and how each sounds.
List<(String, String)> harakatOf(int i) {
  final (letter, _, c) = qaidaLetters[i];
  final base = letter == 'ا' ? 'أ' : letter;
  final under = letter == 'ا' ? 'إ' : letter;
  return [('$base$fatha', '${c}a'), ('$under$kasra', '${c}i'), ('$base$damma', '${c}u')];
}

// ------------------------------------------------------------------ quiz

/// A Deen quiz question: prompt and options in English and Urdu.
class DeenQ {
  const DeenQ(this.promptEn, this.promptUr, this.options, {this.correct = 0});
  final String promptEn;
  final String promptUr;

  /// (English, Urdu) labels; [correct] is the right one.
  final List<(String, String)> options;
  final int correct;
}

List<DeenQ> deenQuestions(String sect) => [
  const DeenQ('How many prayers do we pray each day?', 'ہم روزانہ کتنی نمازیں پڑھتے ہیں؟', [
    ('5', '5'),
    ('3', '3'),
    ('7', '7'),
  ]),
  const DeenQ('How many rakats are in Fajr?', 'فجر میں کتنی رکعتیں ہیں؟', [('2', '2'), ('3', '3'), ('4', '4')]),
  const DeenQ('How many rakats are in Maghrib?', 'مغرب میں کتنی رکعتیں ہیں؟', [('3', '3'), ('2', '2'), ('4', '4')]),
  const DeenQ('What do we say before eating?', 'کھانے سے پہلے کیا کہتے ہیں؟', [
    ('Bismillah', 'بسم اللہ'),
    ('Alhamdulillah', 'الحمد للہ'),
    ('Salam', 'سلام'),
  ]),
  const DeenQ('What do we say to thank Allah?', 'اللہ کا شکر ادا کرنے کے لیے کیا کہتے ہیں؟', [
    ('Alhamdulillah', 'الحمد للہ'),
    ('Bismillah', 'بسم اللہ'),
    ('Allahu Akbar', 'اللہ اکبر'),
  ]),
  const DeenQ('In which month do we fast?', 'ہم کس مہینے میں روزے رکھتے ہیں؟', [
    ('Ramadan', 'رمضان'),
    ('Shawwal', 'شوال'),
    ('Safar', 'صفر'),
  ]),
  const DeenQ('What is our holy book?', 'ہماری مقدس کتاب کون سی ہے؟', [
    ('The Quran', 'قرآن'),
    ('A story book', 'کہانی کی کتاب'),
    ('A picture book', 'تصویروں کی کتاب'),
  ]),
  const DeenQ('Who is the last Prophet?', 'آخری نبی کون ہیں؟', [
    ('Muhammad ﷺ', 'محمد ﷺ'),
    ('Ibrahim', 'ابراہیمؑ'),
    ('Musa', 'موسیٰؑ'),
  ]),
  const DeenQ('Allah is...', 'اللہ ہے...', [('One', 'ایک'), ('Two', 'دو'), ('Three', 'تین')]),
  const DeenQ('With which hand do we eat?', 'ہم کس ہاتھ سے کھاتے ہیں؟', [('Right', 'دایاں'), ('Left', 'بایاں')]),
  const DeenQ('Where is the Kaaba?', 'کعبہ کہاں ہے؟', [('Makkah', 'مکہ'), ('Lahore', 'لاہور'), ('London', 'لندن')]),
  if (sect == shia) ...const [
    DeenQ('How many Usul-e-Deen are there?', 'اصولِ دین کتنے ہیں؟', [('5', '5'), ('10', '10'), ('3', '3')]),
    DeenQ('How many Imams are there?', 'امام کتنے ہیں؟', [('12', '12'), ('5', '5'), ('7', '7')]),
    DeenQ('Who is the first Imam?', 'پہلے امام کون ہیں؟', [
      ('Imam Ali', 'امام علیؑ'),
      ('Imam Mahdi', 'امام مہدیؑ'),
      ('Imam Husain', 'امام حسینؑ'),
    ]),
  ] else ...const [
    DeenQ('How many pillars of Islam are there?', 'اسلام کے کتنے ارکان ہیں؟', [('5', '5'), ('10', '10'), ('3', '3')]),
    DeenQ('Which is a pillar of Islam?', 'ان میں سے اسلام کا رکن کون سا ہے؟', [
      ('Zakat', 'زکوٰۃ'),
      ('Playing', 'کھیلنا'),
      ('Sleeping', 'سونا'),
    ]),
  ],
];
