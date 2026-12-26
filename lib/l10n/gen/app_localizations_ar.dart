// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'حرف';

  @override
  String get tagline => 'تعلّم القراءة حرفًا حرفًا';

  @override
  String get next => 'التالي';

  @override
  String get back => 'رجوع';

  @override
  String get start => 'هيا نبدأ!';

  @override
  String get done => 'تم';

  @override
  String get cancel => 'إلغاء';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get close => 'إغلاق';

  @override
  String get skip => 'تخطٍّ';

  @override
  String get onboardWhoTitle => 'للأطفال من 3 إلى 7 سنوات';

  @override
  String get onboardWhoBody =>
      'دروس قصيرة وممتعة للأصوات والحروف والكلمات والقصص بلغة طفلك. بلا إعلانات، بلا تتبّع، ولا حاجة إلى الإنترنت.';

  @override
  String get appLanguage => 'لغة التطبيق';

  @override
  String get onboardLanguagesTitle => 'ما اللغات التي سيتعلّمها طفلك؟';

  @override
  String get onboardLanguagesBody => 'اختر لغة أو أكثر. يمكنك التغيير لاحقًا.';

  @override
  String get onboardChildTitle => 'من الذي يتعلّم؟';

  @override
  String get childName => 'اسم الطفل';

  @override
  String get childAge => 'العمر';

  @override
  String get chooseAvatar => 'اختر صديقًا';

  @override
  String get onboardReadyTitle => 'كل شيء جاهز!';

  @override
  String onboardReadyBody(String name) {
    return 'أعطِ الهاتف إلى $name. إعدادات الكبار خلف القفل في الشاشة الرئيسية.';
  }

  @override
  String get promiseNoAds => 'بلا إعلانات أو مشتريات';

  @override
  String get promiseOffline => 'يعمل دون إنترنت، ولا يخرج شيء من هذا الهاتف';

  @override
  String get promiseProgress => 'يُحفظ التقدّم بعد كل إجابة';

  @override
  String get promiseCalm => 'بلا ضغط ولا سلاسل أيام';

  @override
  String hello(String name) {
    return 'مرحبًا يا $name!';
  }

  @override
  String get voiceHomeHint => 'المس الدائرة المضيئة لتلعب!';

  @override
  String unitTitle(int n) {
    return 'الوحدة $n';
  }

  @override
  String get stageSounds => 'الأصوات';

  @override
  String get stageLetters => 'الحروف';

  @override
  String get stageForms => 'أشكال الحروف';

  @override
  String get stageBlend => 'التركيب';

  @override
  String get stageWords => 'الكلمات';

  @override
  String get stageSentences => 'الجمل';

  @override
  String get stageStory => 'قصة';

  @override
  String get stageReview => 'مراجعة';

  @override
  String get voiceListenPicture => 'استمع. أي صورة تبدأ بهذا الصوت؟';

  @override
  String get voiceMeetLetter => 'تعرّف على حرف جديد!';

  @override
  String get voiceTrace => 'ارسم الحرف بإصبعك.';

  @override
  String get voiceTapLetter => 'المس الحرف الذي تسمعه.';

  @override
  String get voiceFormsIntro => 'تتغيّر أشكال الحروف عندما تتصل ببعضها.';

  @override
  String get voiceFindForm => 'ما هذا الحرف؟';

  @override
  String get voiceBlend => 'المس كل حرف، ثم اجمعها معًا!';

  @override
  String get voiceWhichPicture => 'أي صورة هي؟';

  @override
  String get voiceWordToPicture => 'المس صورة هذه الكلمة.';

  @override
  String get voicePictureToWord => 'المس كلمة هذه الصورة.';

  @override
  String get voiceReadAlong => 'استمع واقرأ معي.';

  @override
  String get voiceFindWord => 'المس الكلمة التي تسمعها.';

  @override
  String get voiceStoryTime => 'وقت القصة!';

  @override
  String get voiceTheEnd => 'النهاية!';

  @override
  String get praise1 => 'أحسنت!';

  @override
  String get praise2 => 'لقد فعلتها!';

  @override
  String get praise3 => 'رائع!';

  @override
  String get praise4 => 'قراءة ممتازة!';

  @override
  String get tryAgain => 'لنحاول مرة أخرى!';

  @override
  String get keepGoing => 'استمر، غطِّ الحرف كله!';

  @override
  String get lessonDone => 'اكتمل الدرس!';

  @override
  String get lessonPractice => 'تمرين جيد! سنلعب هذا الدرس مرة أخرى.';

  @override
  String get newSticker => 'ملصق جديد لكتابك!';

  @override
  String get gardenGrew => 'حديقتك كبرت!';

  @override
  String get stickerBook => 'كتاب الملصقات';

  @override
  String stickersCount(int n) {
    return '$n ملصق';
  }

  @override
  String get garden => 'الحديقة';

  @override
  String get gardenEmpty => 'أكمل درسًا لتزرع أول زهرة.';

  @override
  String get timeUpTitle => 'حان وقت اللعب في الخارج!';

  @override
  String get timeUpBody => 'تعلّمت الكثير اليوم. نراك غدًا!';

  @override
  String get almostTime => 'قليلًا بعد، ثم استراحة.';

  @override
  String get forGrownUps => 'للكبار';

  @override
  String gateQuestion(int a, int b) {
    return 'كم يساوي $a + $b؟';
  }

  @override
  String get gateWrong => 'ليس تمامًا، حاول مرة أخرى.';

  @override
  String get gateHint => 'اكتب الإجابة لفتح قسم الكبار.';

  @override
  String get parentTitle => 'قسم الكبار';

  @override
  String get children => 'الأطفال';

  @override
  String get addChild => 'أضف طفلًا';

  @override
  String get editChild => 'تعديل بيانات الطفل';

  @override
  String get upToFour => 'حتى 4 أطفال';

  @override
  String get languages => 'اللغات';

  @override
  String get dailyLimit => 'الحد اليومي للوقت';

  @override
  String get limitOff => 'بلا حد';

  @override
  String minutesShort(int n) {
    return '$n دقيقة';
  }

  @override
  String get progressReport => 'تقرير التقدّم';

  @override
  String lettersLearned(int learned, int total) {
    return 'تعلّم $learned من $total حرفًا';
  }

  @override
  String lessonsDone(int n) {
    return '$n درسًا مكتملًا';
  }

  @override
  String minutesToday(int n) {
    return '$n دقيقة اليوم';
  }

  @override
  String minutesWeek(int n) {
    return '$n دقيقة في آخر 7 أيام';
  }

  @override
  String get practiseNext => 'تمرّن على';

  @override
  String get nothingToPractise => 'لا شيء بعد. تظهر هنا الحروف التي تحتاج إلى تمرين.';

  @override
  String get voices => 'الأصوات';

  @override
  String voiceReady(String language) {
    return 'صوت $language جاهز';
  }

  @override
  String voiceMissing(String language) {
    return 'لا يوجد صوت $language على هذا الهاتف. تُعرض الكلمات نصًّا. أضفه من الإعدادات > تحويل النص إلى كلام، أو أضف تسجيلات إلى الحزمة.';
  }

  @override
  String get showIntro => 'اعرض المقدمة مرة أخرى';

  @override
  String get soundEffects => 'المؤثرات الصوتية';

  @override
  String get vibration => 'الاهتزاز';

  @override
  String get extraTime => 'امنح 10 دقائق إضافية';

  @override
  String get whoIsPlaying => 'من يلعب الآن؟';

  @override
  String get privacyNote =>
      'لا يحتوي حرف على إعلانات ولا تتبّع، ولا يتصل بالإنترنت أبدًا. يبقى التقدّم على هذا الهاتف.';

  @override
  String deleteChildConfirm(String name) {
    return 'حذف $name وكل تقدّمه؟';
  }

  @override
  String get startingPoint => 'نقطة البداية';

  @override
  String get startBeginner => 'مبتدئ';

  @override
  String get startSomeLetters => 'يعرف بعض الحروف';

  @override
  String get licences => 'التراخيص';

  @override
  String get aboutHarf => 'عن حرف';

  @override
  String get formAlone => 'منفرد';

  @override
  String get formStart => 'أول';

  @override
  String get formMiddle => 'وسط';

  @override
  String get formEnd => 'آخر';

  @override
  String get playSound => 'تشغيل الصوت';

  @override
  String get home => 'الرئيسية';

  @override
  String get readAgain => 'اقرأ مرة أخرى';

  @override
  String get nextLesson => 'التالي';

  @override
  String get trace => 'ارسم';

  @override
  String get clear => 'امسح';

  @override
  String get check => 'تحقّق';

  @override
  String yearsOld(int n) {
    return '$n سنوات';
  }

  @override
  String get calmMotion => 'حركة أهدأ';

  @override
  String get calmMotionHint => 'رسوم متحركة أقل قفزًا وحركة';

  @override
  String get region0 => 'المرج المشمس';

  @override
  String get region1 => 'شاطئ الأصداف';

  @override
  String get region2 => 'غابة الهمس';

  @override
  String get region3 => 'جبال الغيوم';

  @override
  String get region4 => 'الكثبان الذهبية';

  @override
  String get region5 => 'سماء النجوم';

  @override
  String get region6 => 'الوادي الثلجي';

  @override
  String get region7 => 'بحر المرجان';
}
