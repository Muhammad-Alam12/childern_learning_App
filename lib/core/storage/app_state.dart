/// Everything Harf remembers, stored on the device as one JSON document.
library;

int dayNumber(DateTime t) => DateTime.utc(t.year, t.month, t.day).difference(DateTime.utc(2020)).inDays;

String dayKey(DateTime t) =>
    '${t.year.toString().padLeft(4, '0')}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';

class LetterStat {
  LetterStat({this.box = 0, this.correct = 0, this.attempts = 0, this.lastDay = 0});

  /// Leitner box 0..5. Higher boxes are reviewed less often.
  int box;
  int correct;
  int attempts;
  int lastDay;

  double get accuracy => attempts == 0 ? 0 : correct / attempts;

  Map<String, dynamic> toJson() => {'b': box, 'c': correct, 'a': attempts, 'd': lastDay};
  factory LetterStat.fromJson(Map<String, dynamic> j) => LetterStat(
    box: (j['b'] as num?)?.toInt() ?? 0,
    correct: (j['c'] as num?)?.toInt() ?? 0,
    attempts: (j['a'] as num?)?.toInt() ?? 0,
    lastDay: (j['d'] as num?)?.toInt() ?? 0,
  );
}

class LangProgress {
  LangProgress({
    Map<String, double>? nodeScores,
    Map<String, LetterStat>? letters,
    List<String>? stickers,
    List<double>? recent,
    this.choiceCount = 3,
    this.lessonsCompleted = 0,
  }) : nodeScores = nodeScores ?? {},
       letters = letters ?? {},
       stickers = stickers ?? [],
       recent = recent ?? [];

  /// Best score (0..1) per path node id.
  final Map<String, double> nodeScores;
  final Map<String, LetterStat> letters;
  final List<String> stickers;

  /// Recent lesson scores, newest last (max 6), used for adaptive difficulty.
  final List<double> recent;

  /// How many answers a choice question shows (2..4), adapted to the child.
  int choiceCount;
  int lessonsCompleted;

  LetterStat stat(String letterId) => letters.putIfAbsent(letterId, LetterStat.new);

  Map<String, dynamic> toJson() => {
    'nodes': nodeScores,
    'letters': letters.map((k, v) => MapEntry(k, v.toJson())),
    'stickers': stickers,
    'recent': recent,
    'choices': choiceCount,
    'lessons': lessonsCompleted,
  };

  factory LangProgress.fromJson(Map<String, dynamic> j) => LangProgress(
    nodeScores: ((j['nodes'] as Map?) ?? const {}).map((k, v) => MapEntry(k as String, (v as num).toDouble())),
    letters: ((j['letters'] as Map?) ?? const {}).map(
      (k, v) => MapEntry(k as String, LetterStat.fromJson((v as Map).cast<String, dynamic>())),
    ),
    stickers: ((j['stickers'] as List?) ?? const []).cast<String>().toList(),
    recent: ((j['recent'] as List?) ?? const []).map((e) => (e as num).toDouble()).toList(),
    choiceCount: (j['choices'] as num?)?.toInt() ?? 3,
    lessonsCompleted: (j['lessons'] as num?)?.toInt() ?? 0,
  );
}

class ChildProfile {
  ChildProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.languages,
    required this.activeLanguage,
    this.avatar = '🦊',
    Map<String, LangProgress>? progress,
    this.exploreWins = 0,
    List<String>? bonusStickers,
  }) : progress = progress ?? {},
       bonusStickers = bonusStickers ?? [];

  final String id;
  String name;
  int age;
  List<String> languages;
  String activeLanguage;
  String avatar;
  final Map<String, LangProgress> progress;

  /// Games and tests finished in the ABC, 123 and Deen corners. Each one grows
  /// a flower in the garden.
  int exploreWins;

  /// Stickers won by playing in the corners (every third finished game).
  final List<String> bonusStickers;

  LangProgress progressFor(String lang) =>
      progress.putIfAbsent(lang, () => LangProgress(choiceCount: startingChoiceCount(age)));

  static int startingChoiceCount(int age) => age <= 4 ? 2 : 3;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'age': age,
    'languages': languages,
    'active': activeLanguage,
    'avatar': avatar,
    'progress': progress.map((k, v) => MapEntry(k, v.toJson())),
    'xw': exploreWins,
    'xs': bonusStickers,
  };

  factory ChildProfile.fromJson(Map<String, dynamic> j) {
    final langs = ((j['languages'] as List?) ?? const ['en']).cast<String>().toList();
    return ChildProfile(
      id: j['id'] as String,
      name: (j['name'] as String?) ?? '',
      age: (j['age'] as num?)?.toInt() ?? 5,
      languages: langs,
      activeLanguage: (j['active'] as String?) ?? langs.first,
      avatar: (j['avatar'] as String?) ?? '🦊',
      progress: ((j['progress'] as Map?) ?? const {}).map(
        (k, v) => MapEntry(k as String, LangProgress.fromJson((v as Map).cast<String, dynamic>())),
      ),
      exploreWins: (j['xw'] as num?)?.toInt() ?? 0,
      bonusStickers: ((j['xs'] as List?) ?? const []).cast<String>().toList(),
    );
  }
}

class AppSettings {
  AppSettings({
    this.uiLocale,
    this.dailyLimitMinutes = 20,
    this.soundOn = true,
    this.hapticsOn = true,
    this.onboardingDone = false,
    this.calmMotion = false,
  });

  /// 'en', 'ur' or 'ar'; null follows the phone.
  String? uiLocale;

  /// 0 means no limit.
  int dailyLimitMinutes;
  bool soundOn;
  bool hapticsOn;
  bool onboardingDone;

  /// Fewer animations, on top of the phone's own "remove animations" setting.
  bool calmMotion;

  Map<String, dynamic> toJson() => {
    'ui': uiLocale,
    'limit': dailyLimitMinutes,
    'sound': soundOn,
    'haptics': hapticsOn,
    'onboarded': onboardingDone,
    'calm': calmMotion,
  };

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
    uiLocale: j['ui'] as String?,
    dailyLimitMinutes: (j['limit'] as num?)?.toInt() ?? 20,
    soundOn: (j['sound'] as bool?) ?? true,
    hapticsOn: (j['haptics'] as bool?) ?? true,
    onboardingDone: (j['onboarded'] as bool?) ?? false,
    calmMotion: (j['calm'] as bool?) ?? false,
  );
}

class AppState {
  AppState({
    AppSettings? settings,
    List<ChildProfile>? children,
    this.activeChildId,
    Map<String, Map<String, int>>? usageSeconds,
    Map<String, int>? bonusMinutes,
    this.revision = 0,
  }) : settings = settings ?? AppSettings(),
       children = children ?? [],
       usageSeconds = usageSeconds ?? {},
       bonusMinutes = bonusMinutes ?? {};

  static const schemaVersion = 1;
  static const maxChildren = 4;

  final AppSettings settings;
  final List<ChildProfile> children;
  String? activeChildId;

  /// childId -> day key -> seconds used.
  final Map<String, Map<String, int>> usageSeconds;

  /// "childId|dayKey" -> extra minutes a grown-up granted today.
  final Map<String, int> bonusMinutes;

  /// Bumped on every change so listeners see a new value.
  final int revision;

  ChildProfile? get activeChild {
    for (final c in children) {
      if (c.id == activeChildId) return c;
    }
    return children.isEmpty ? null : children.first;
  }

  int secondsUsed(String childId, DateTime now) => usageSeconds[childId]?[dayKey(now)] ?? 0;

  int bonusFor(String childId, DateTime now) => bonusMinutes['$childId|${dayKey(now)}'] ?? 0;

  /// Minutes used per day for the last [days] days, oldest first.
  List<int> minutesLastDays(String childId, DateTime now, int days) => [
    for (var i = days - 1; i >= 0; i--)
      ((usageSeconds[childId]?[dayKey(now.subtract(Duration(days: i)))] ?? 0) / 60).round(),
  ];

  AppState bumped() => AppState(
    settings: settings,
    children: children,
    activeChildId: activeChildId,
    usageSeconds: usageSeconds,
    bonusMinutes: bonusMinutes,
    revision: revision + 1,
  );

  Map<String, dynamic> toJson() => {
    'v': schemaVersion,
    'settings': settings.toJson(),
    'children': children.map((c) => c.toJson()).toList(),
    'active': activeChildId,
    'usage': usageSeconds,
    'bonus': bonusMinutes,
  };

  factory AppState.fromJson(Map<String, dynamic> j) => AppState(
    settings: AppSettings.fromJson(((j['settings'] as Map?) ?? const {}).cast<String, dynamic>()),
    children: ((j['children'] as List?) ?? const [])
        .map((c) => ChildProfile.fromJson((c as Map).cast<String, dynamic>()))
        .toList(),
    activeChildId: j['active'] as String?,
    usageSeconds: ((j['usage'] as Map?) ?? const {}).map(
      (k, v) => MapEntry(k as String, (v as Map).map((d, s) => MapEntry(d as String, (s as num).toInt()))),
    ),
    bonusMinutes: ((j['bonus'] as Map?) ?? const {}).map((k, v) => MapEntry(k as String, (v as num).toInt())),
  );
}
