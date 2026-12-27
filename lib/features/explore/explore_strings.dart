/// Interface words for the Explore corner in the three interface languages.
///
/// Kept beside the feature (not in the ARB files) so the existing lessons and
/// their translations stay exactly as they were.
class ExploreStrings {
  const ExploreStrings._(this._m, this.code);
  final Map<String, String> _m;
  final String code;

  factory ExploreStrings.of(String code) =>
      ExploreStrings._(_all[code] ?? _all['en']!, _all.containsKey(code) ? code : 'en');

  String _(String k) => _m[k] ?? _all['en']![k] ?? k;

  String get explore => _('explore');
  String get hubHint => _('hubHint');
  String get alphabet => _('alphabet');
  String get trace => _('trace');
  String get traceAll => _('traceAll');
  String get games => _('games');
  String get tests => _('tests');
  String get numbers => _('numbers');
  String get math => _('math');
  String get mathTests => _('mathTests');
  String get name => _('name');
  String get sound => _('sound');
  String get sing => _('sing');
  String get next => _('next');
  String get previous => _('previous');
  String get clear => _('clear');
  String get check => _('check');
  String get guide => _('guide');
  String get drawAlone => _('drawAlone');
  String get countWithMe => _('countWithMe');
  String get waysToRemember => _('waysToRemember');
  String get lookTip => _('lookTip');
  String get listenTip => _('listenTip');
  String get singTip => _('singTip');
  String get traceTip => _('traceTip');
  String get shapesTip => _('shapesTip');
  String get start => _('start');
  String get inside => _('inside');
  String get end => _('end');
  String get playAgain => _('playAgain');
  String get nextLevel => _('nextLevel');
  String get back => _('back');
  String get english => _('english');
  String get urdu => _('urdu');

  // Games
  String get gameMatch => _('gameMatch');
  String get gameSound => _('gameSound');
  String get gameShadow => _('gameShadow');
  String get gameBigSmall => _('gameBigSmall');
  String get gameForms => _('gameForms');
  String get gameFirst => _('gameFirst');
  String get gameOrder => _('gameOrder');
  String get gameMissing => _('gameMissing');

  // Letter test levels
  String get lvListen => _('lvListen');
  String get lvPicture => _('lvPicture');
  String get lvSound => _('lvSound');
  String get lvMissing => _('lvMissing');
  String get lvDraw => _('lvDraw');

  // Math levels
  String get lvCount => _('lvCount');
  String get lvFindNumber => _('lvFindNumber');
  String get lvMore => _('lvMore');
  String get lvAdd => _('lvAdd');
  String get lvTakeAway => _('lvTakeAway');
  String get lvOrder => _('lvOrder');

  // Spoken prompts
  String get vPick => _('vPick');
  String get vTapLetter => _('vTapLetter');
  String get vTrace => _('vTrace');
  String get vDrawAlone => _('vDrawAlone');
  String get vFindLetter => _('vFindLetter');
  String get vWhichSound => _('vWhichSound');
  String get vWhichStarts => _('vWhichStarts');
  String get vShadow => _('vShadow');
  String get vPairs => _('vPairs');
  String get vSame => _('vSame');
  String get vNext => _('vNext');
  String get vMissing => _('vMissing');
  String get vHowMany => _('vHowMany');
  String get vFindNumber => _('vFindNumber');
  String get vMore => _('vMore');
  String get vAdd => _('vAdd');
  String get vTakeAway => _('vTakeAway');
  String get vTraceNumber => _('vTraceNumber');
  String get vWellDone => _('vWellDone');
  String get vKeepGoing => _('vKeepGoing');
  String get spell => _('spell');
  String get vSpell => _('vSpell');
  String get pairs => _('pairs');
  String get deen => _('deen');
  String get chooseSect => _('chooseSect');
  String get sectHint => _('sectHint');
  String get sunni => _('sunni');
  String get shia => _('shia');
  String get kalima => _('kalima');
  String get pillars => _('pillars');
  String get wudu => _('wudu');
  String get wuduGame => _('wuduGame');
  String get namaz => _('namaz');
  String get duas => _('duas');
  String get surahs => _('surahs');
  String get names => _('names');
  String get qaida => _('qaida');
  String get adab => _('adab');
  String get months => _('months');
  String get deenQuiz => _('deenQuiz');
  String get wuduGameHint => _('wuduGameHint');
  String get wuduDone => _('wuduDone');
  String get deenListen => _('deenListen');
  String get qaidaHint => _('qaidaHint');
  String get stickerLockedHint => _('stickerLockedHint');
  String get gardenHint => _('gardenHint');
  String get gardenPlay => _('gardenPlay');
  String get changeNameAge => _('changeNameAge');
  String get people => _('people');
  String get wordByWord => _('wordByWord');
  String get tapWord => _('tapWord');
  String get letterExplorer => _('letterExplorer');
  String get moreDuasTitle => _('moreDuasTitle');
  String get dailyDuasTitle => _('dailyDuasTitle');
  String get vToUrdu => _('vToUrdu');
  String get vToEnglish => _('vToEnglish');
  String get learn => _('learn');
  String get play => _('play');

  String level(int n) => _('level').replaceAll('{n}', '$n');
  String stars(int n) => _('starsResult').replaceAll('{n}', '$n');
  String score(int right, int total) => _('score').replaceAll('{r}', '$right').replaceAll('{t}', '$total');
  String startsWith(String letter) => _('startsWith').replaceAll('{l}', letter);

  static const Map<String, Map<String, String>> _all = {
    'en': {
      'explore': 'ABC and 123',
      'hubHint': 'Pick something to play!',
      'alphabet': 'Alphabet',
      'trace': 'Trace',
      'traceAll': 'Trace one by one',
      'games': 'Memory games',
      'tests': 'Tests',
      'numbers': 'Numbers',
      'math': 'Math',
      'mathTests': 'Math games',
      'name': 'Name',
      'sound': 'Sound',
      'sing': 'Sing it',
      'next': 'Next',
      'previous': 'Back one',
      'clear': 'Clear',
      'check': 'Check',
      'guide': 'With help',
      'drawAlone': 'On my own',
      'countWithMe': 'Count with me',
      'waysToRemember': 'Ways to remember',
      'lookTip': 'Look at its shape',
      'listenTip': 'Hear its name and sound',
      'singTip': 'Sing: letter, sound, word',
      'traceTip': 'Draw it with your finger',
      'shapesTip': 'Its shapes in a word',
      'start': 'at the start',
      'inside': 'in the middle',
      'end': 'at the end',
      'playAgain': 'Play again',
      'nextLevel': 'Next level',
      'back': 'Back',
      'english': 'English',
      'urdu': 'اردو',
      'gameMatch': 'Memory match',
      'gameSound': 'Sound hunt',
      'gameShadow': 'Shape shadow',
      'gameBigSmall': 'Big and small',
      'gameForms': 'Letter shapes',
      'gameFirst': 'First letter',
      'gameOrder': 'What comes next?',
      'gameMissing': 'Missing letter',
      'lvListen': 'Listen and find',
      'lvPicture': 'Picture to letter',
      'lvSound': 'Sound to letter',
      'lvMissing': 'Missing letter',
      'lvDraw': 'Draw from memory',
      'lvCount': 'Count',
      'lvFindNumber': 'Find the number',
      'lvMore': 'Which is more?',
      'lvAdd': 'Add',
      'lvTakeAway': 'Take away',
      'lvOrder': 'Number order',
      'vPick': 'Pick something to play!',
      'vTapLetter': 'Tap a letter to meet it!',
      'vTrace': 'Trace the letter with your finger.',
      'vDrawAlone': 'Now draw it on your own.',
      'vFindLetter': 'Find the letter',
      'vWhichSound': 'Which letter makes this sound?',
      'vWhichStarts': 'Which letter is in this word?',
      'vShadow': 'Which letter is hiding?',
      'vPairs': 'Find the pairs!',
      'vSame': 'Find the same letter.',
      'vNext': 'What comes next?',
      'vMissing': 'Which letter is missing?',
      'vHowMany': 'How many?',
      'vFindNumber': 'Find the number',
      'vMore': 'Which one has more?',
      'vAdd': 'How many altogether?',
      'vTakeAway': 'How many are left?',
      'vTraceNumber': 'Trace the number with your finger.',
      'vWellDone': 'Well done!',
      'vKeepGoing': 'Keep going!',
      'level': 'Level {n}',
      'starsResult': 'You got {n} stars!',
      'score': '{r} of {t}',
      'startsWith': '{l} is for',
      'spell': 'Spell the word',
      'vSpell': 'Spell the word!',
      'pairs': 'English and Urdu words',
      'deen': 'My Deen',
      'chooseSect': 'Which way does your family follow?',
      'sectHint': 'A grown-up can change this any time with the switch at the top.',
      'sunni': 'Sunni',
      'shia': 'Shia',
      'kalima': 'Kalima',
      'pillars': 'Pillars',
      'wudu': 'Wudu',
      'wuduGame': 'Wudu game',
      'namaz': 'Namaz',
      'duas': 'Duas',
      'surahs': 'Short surahs',
      'names': 'Names of Allah',
      'qaida': 'Qaida',
      'adab': 'Good manners',
      'months': 'Islamic months',
      'deenQuiz': 'Deen quiz',
      'wuduGameHint': 'Tap the next step of wudu.',
      'wuduDone': 'Well done! Your wudu is complete.',
      'deenListen': 'Listen',
      'qaidaHint': 'Tap a letter to hear zabar, zer and pesh.',
      'stickerLockedHint': 'Finish a lesson or a game to win this sticker!',
      'gardenHint': 'Every lesson and every game grows a flower.',
      'gardenPlay': 'Go and play',
      'changeNameAge': 'Change name and age',
      'people': 'Important people',
      'wordByWord': 'Word by word',
      'tapWord': 'Tap a word to see its meaning.',
      'letterExplorer': 'Letter explorer',
      'moreDuasTitle': 'More duas',
      'dailyDuasTitle': 'Daily duas',
      'vToUrdu': 'Which is the Urdu word?',
      'vToEnglish': 'Which is the English word?',
      'learn': 'Learn',
      'play': 'Play',
    },
    'ur': {
      'explore': 'حروف اور گنتی',
      'hubHint': 'کھیلنے کے لیے کچھ چنو!',
      'alphabet': 'حروفِ تہجی',
      'trace': 'لکھو',
      'traceAll': 'ایک ایک کر کے لکھو',
      'games': 'یاد کرنے کے کھیل',
      'tests': 'ٹیسٹ',
      'numbers': 'گنتی',
      'math': 'حساب',
      'mathTests': 'حساب کے کھیل',
      'name': 'نام',
      'sound': 'آواز',
      'sing': 'گاؤ',
      'next': 'اگلا',
      'previous': 'پچھلا',
      'clear': 'مٹاؤ',
      'check': 'دیکھو',
      'guide': 'مدد کے ساتھ',
      'drawAlone': 'خود سے',
      'countWithMe': 'میرے ساتھ گنو',
      'waysToRemember': 'یاد کرنے کے طریقے',
      'lookTip': 'اس کی شکل دیکھو',
      'listenTip': 'نام اور آواز سنو',
      'singTip': 'گاؤ: حرف، آواز، لفظ',
      'traceTip': 'انگلی سے لکھو',
      'shapesTip': 'لفظ میں اس کی شکلیں',
      'start': 'شروع میں',
      'inside': 'درمیان میں',
      'end': 'آخر میں',
      'playAgain': 'پھر کھیلو',
      'nextLevel': 'اگلا درجہ',
      'back': 'واپس',
      'english': 'English',
      'urdu': 'اردو',
      'gameMatch': 'جوڑی ملاؤ',
      'gameSound': 'آواز ڈھونڈو',
      'gameShadow': 'چھپا ہوا حرف',
      'gameBigSmall': 'بڑا اور چھوٹا',
      'gameForms': 'حرف کی شکلیں',
      'gameFirst': 'پہلا حرف',
      'gameOrder': 'آگے کیا ہے؟',
      'gameMissing': 'غائب حرف',
      'lvListen': 'سنو اور ڈھونڈو',
      'lvPicture': 'تصویر سے حرف',
      'lvSound': 'آواز سے حرف',
      'lvMissing': 'غائب حرف',
      'lvDraw': 'یاد سے لکھو',
      'lvCount': 'گنو',
      'lvFindNumber': 'عدد ڈھونڈو',
      'lvMore': 'زیادہ کون؟',
      'lvAdd': 'جمع',
      'lvTakeAway': 'تفریق',
      'lvOrder': 'گنتی کی ترتیب',
      'vPick': 'کھیلنے کے لیے کچھ چنو!',
      'vTapLetter': 'حرف کو چھو کر اس سے ملو!',
      'vTrace': 'انگلی سے حرف پر لکھو۔',
      'vDrawAlone': 'اب خود سے لکھو۔',
      'vFindLetter': 'یہ حرف ڈھونڈو',
      'vWhichSound': 'یہ آواز کس حرف کی ہے؟',
      'vWhichStarts': 'اس لفظ میں کون سا حرف ہے؟',
      'vShadow': 'کون سا حرف چھپا ہے؟',
      'vPairs': 'جوڑیاں ڈھونڈو!',
      'vSame': 'ایک جیسا حرف ڈھونڈو۔',
      'vNext': 'آگے کیا آئے گا؟',
      'vMissing': 'کون سا حرف غائب ہے؟',
      'vHowMany': 'کتنے ہیں؟',
      'vFindNumber': 'یہ عدد ڈھونڈو',
      'vMore': 'کس میں زیادہ ہیں؟',
      'vAdd': 'سب مل کر کتنے ہوئے؟',
      'vTakeAway': 'کتنے بچے؟',
      'vTraceNumber': 'انگلی سے عدد پر لکھو۔',
      'vWellDone': 'شاباش!',
      'vKeepGoing': 'کوشش جاری رکھو!',
      'level': 'درجہ {n}',
      'starsResult': 'تمہیں {n} ستارے ملے!',
      'score': '{t} میں سے {r}',
      'startsWith': '{l} سے',
      'spell': 'لفظ بناؤ',
      'vSpell': 'لفظ بناؤ!',
      'pairs': 'انگریزی اور اردو الفاظ',
      'deen': 'میرا دین',
      'chooseSect': 'آپ کا گھرانہ کس مسلک پر ہے؟',
      'sectHint': 'بڑے اوپر والے بٹن سے اسے کبھی بھی بدل سکتے ہیں۔',
      'sunni': 'سنی',
      'shia': 'شیعہ',
      'kalima': 'کلمہ',
      'pillars': 'ارکان',
      'wudu': 'وضو',
      'wuduGame': 'وضو کا کھیل',
      'namaz': 'نماز',
      'duas': 'دعائیں',
      'surahs': 'چھوٹی سورتیں',
      'names': 'اللہ کے نام',
      'qaida': 'قاعدہ',
      'adab': 'اچھے آداب',
      'months': 'اسلامی مہینے',
      'deenQuiz': 'دین کوئز',
      'wuduGameHint': 'وضو کا اگلا قدم چنیں۔',
      'wuduDone': 'شاباش! آپ کا وضو مکمل ہو گیا۔',
      'deenListen': 'سنیں',
      'qaidaHint': 'حرف چنیں اور زبر، زیر، پیش سنیں۔',
      'stickerLockedHint': 'یہ اسٹیکر جیتنے کے لیے کوئی سبق یا کھیل مکمل کرو!',
      'gardenHint': 'ہر سبق اور ہر کھیل سے ایک پھول اگتا ہے۔',
      'gardenPlay': 'چلو کھیلیں',
      'changeNameAge': 'نام اور عمر بدلیں',
      'people': 'اہم شخصیات',
      'wordByWord': 'لفظ بہ لفظ',
      'tapWord': 'معنی دیکھنے کے لیے لفظ کو چھوئیں۔',
      'letterExplorer': 'حروف کی سیر',
      'moreDuasTitle': 'مزید دعائیں',
      'dailyDuasTitle': 'روزانہ کی دعائیں',
      'vToUrdu': 'اردو لفظ کون سا ہے؟',
      'vToEnglish': 'انگریزی لفظ کون سا ہے؟',
      'learn': 'سیکھو',
      'play': 'کھیلو',
    },
    'ar': {
      'explore': 'الحروف والأرقام',
      'hubHint': 'اختر لعبة!',
      'alphabet': 'الحروف',
      'trace': 'اكتب',
      'traceAll': 'اكتب حرفًا حرفًا',
      'games': 'ألعاب الحفظ',
      'tests': 'اختبارات',
      'numbers': 'الأرقام',
      'math': 'الحساب',
      'mathTests': 'ألعاب الحساب',
      'name': 'الاسم',
      'sound': 'الصوت',
      'sing': 'غنِّ',
      'next': 'التالي',
      'previous': 'السابق',
      'clear': 'امسح',
      'check': 'تحقق',
      'guide': 'مع مساعدة',
      'drawAlone': 'وحدي',
      'countWithMe': 'عُدّ معي',
      'waysToRemember': 'طرق للحفظ',
      'lookTip': 'انظر إلى شكله',
      'listenTip': 'اسمع اسمه وصوته',
      'singTip': 'غنِّ: حرف، صوت، كلمة',
      'traceTip': 'اكتبه بإصبعك',
      'shapesTip': 'أشكاله في الكلمة',
      'start': 'في البداية',
      'inside': 'في الوسط',
      'end': 'في النهاية',
      'playAgain': 'العب مرة أخرى',
      'nextLevel': 'المستوى التالي',
      'back': 'رجوع',
      'english': 'English',
      'urdu': 'اردو',
      'gameMatch': 'لعبة الأزواج',
      'gameSound': 'صيد الأصوات',
      'gameShadow': 'الحرف المختبئ',
      'gameBigSmall': 'كبير وصغير',
      'gameForms': 'أشكال الحرف',
      'gameFirst': 'الحرف الأول',
      'gameOrder': 'ماذا بعد؟',
      'gameMissing': 'الحرف الناقص',
      'lvListen': 'اسمع وابحث',
      'lvPicture': 'من الصورة إلى الحرف',
      'lvSound': 'من الصوت إلى الحرف',
      'lvMissing': 'الحرف الناقص',
      'lvDraw': 'اكتب من الذاكرة',
      'lvCount': 'عُدّ',
      'lvFindNumber': 'ابحث عن الرقم',
      'lvMore': 'أيهما أكثر؟',
      'lvAdd': 'الجمع',
      'lvTakeAway': 'الطرح',
      'lvOrder': 'ترتيب الأرقام',
      'vPick': 'اختر لعبة!',
      'vTapLetter': 'المس حرفًا لتتعرف عليه!',
      'vTrace': 'اكتب الحرف بإصبعك.',
      'vDrawAlone': 'الآن اكتبه وحدك.',
      'vFindLetter': 'ابحث عن الحرف',
      'vWhichSound': 'أي حرف يصدر هذا الصوت؟',
      'vWhichStarts': 'أي حرف في هذه الكلمة؟',
      'vShadow': 'أي حرف مختبئ؟',
      'vPairs': 'ابحث عن الأزواج!',
      'vSame': 'ابحث عن الحرف نفسه.',
      'vNext': 'ماذا يأتي بعد؟',
      'vMissing': 'أي حرف ناقص؟',
      'vHowMany': 'كم عددها؟',
      'vFindNumber': 'ابحث عن الرقم',
      'vMore': 'أيهما فيه أكثر؟',
      'vAdd': 'كم المجموع؟',
      'vTakeAway': 'كم بقي؟',
      'vTraceNumber': 'اكتب الرقم بإصبعك.',
      'vWellDone': 'أحسنت!',
      'vKeepGoing': 'استمر!',
      'level': 'المستوى {n}',
      'starsResult': 'حصلت على {n} نجوم!',
      'score': '{r} من {t}',
      'startsWith': '{l} مثل',
      'spell': 'كوّن الكلمة',
      'vSpell': 'كوّن الكلمة!',
      'pairs': 'كلمات إنجليزية وأردية',
      'deen': 'ديني',
      'chooseSect': 'ما مذهب عائلتك؟',
      'sectHint': 'يمكن للكبار تغييره في أي وقت من الزر في الأعلى.',
      'sunni': 'سُنّي',
      'shia': 'شيعي',
      'kalima': 'الشهادة',
      'pillars': 'الأركان',
      'wudu': 'الوضوء',
      'wuduGame': 'لعبة الوضوء',
      'namaz': 'الصلاة',
      'duas': 'الأدعية',
      'surahs': 'سور قصيرة',
      'names': 'أسماء الله',
      'qaida': 'القاعدة',
      'adab': 'الآداب',
      'months': 'الشهور الهجرية',
      'deenQuiz': 'اختبار ديني',
      'wuduGameHint': 'اختر الخطوة التالية للوضوء.',
      'wuduDone': 'أحسنت! اكتمل وضوؤك.',
      'deenListen': 'استمع',
      'qaidaHint': 'اختر حرفًا لتسمع الفتحة والكسرة والضمة.',
      'stickerLockedHint': 'أكمل درسًا أو لعبة لتربح هذا الملصق!',
      'gardenHint': 'كل درس وكل لعبة تُنبت زهرة.',
      'gardenPlay': 'هيا نلعب',
      'changeNameAge': 'تغيير الاسم والعمر',
      'people': 'شخصيات مهمة',
      'wordByWord': 'كلمة كلمة',
      'tapWord': 'المس كلمة لترى معناها.',
      'letterExplorer': 'استكشاف الحروف',
      'moreDuasTitle': 'أدعية أخرى',
      'dailyDuasTitle': 'أدعية يومية',
      'vToUrdu': 'ما الكلمة الأردية؟',
      'vToEnglish': 'ما الكلمة الإنجليزية؟',
      'learn': 'تعلّم',
      'play': 'العب',
    },
  };
}
