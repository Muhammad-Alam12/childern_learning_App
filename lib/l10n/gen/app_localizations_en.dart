// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Harf';

  @override
  String get tagline => 'Learn to read, letter by letter';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get start => 'Let\'s start!';

  @override
  String get done => 'Done';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get close => 'Close';

  @override
  String get skip => 'Skip';

  @override
  String get onboardWhoTitle => 'Reading for ages 3 to 7';

  @override
  String get onboardWhoBody =>
      'Short, playful lessons for sounds, letters, words and stories in your child\'s own language. No ads, no tracking, no internet needed.';

  @override
  String get appLanguage => 'App language';

  @override
  String get onboardLanguagesTitle => 'Which languages will your child learn?';

  @override
  String get onboardLanguagesBody => 'Pick one or more. You can change this later.';

  @override
  String get onboardChildTitle => 'Who is learning?';

  @override
  String get childName => 'Child\'s name';

  @override
  String get childAge => 'Age';

  @override
  String get chooseAvatar => 'Pick a friend';

  @override
  String get onboardReadyTitle => 'All set!';

  @override
  String onboardReadyBody(String name) {
    return 'Hand the phone to $name. Grown-up settings are behind the lock on the home screen.';
  }

  @override
  String get promiseNoAds => 'No ads or purchases';

  @override
  String get promiseOffline => 'Works offline, nothing leaves this phone';

  @override
  String get promiseProgress => 'Progress saved after every answer';

  @override
  String get promiseCalm => 'No streaks, no pressure';

  @override
  String hello(String name) {
    return 'Hi $name!';
  }

  @override
  String get voiceHomeHint => 'Tap the glowing circle to play!';

  @override
  String unitTitle(int n) {
    return 'Unit $n';
  }

  @override
  String get stageSounds => 'Sounds';

  @override
  String get stageLetters => 'Letters';

  @override
  String get stageForms => 'Letter shapes';

  @override
  String get stageBlend => 'Blending';

  @override
  String get stageWords => 'Words';

  @override
  String get stageSentences => 'Sentences';

  @override
  String get stageStory => 'Story';

  @override
  String get stageReview => 'Review';

  @override
  String get voiceListenPicture => 'Listen. Which picture starts with this sound?';

  @override
  String get voiceMeetLetter => 'Meet a new letter!';

  @override
  String get voiceTrace => 'Trace the letter with your finger.';

  @override
  String get voiceTapLetter => 'Tap the letter you hear.';

  @override
  String get voiceFormsIntro => 'Letters change shape when they hold hands.';

  @override
  String get voiceFindForm => 'Which letter is this?';

  @override
  String get voiceBlend => 'Tap each letter. Then push them together!';

  @override
  String get voiceWhichPicture => 'Which picture is it?';

  @override
  String get voiceWordToPicture => 'Tap the picture for this word.';

  @override
  String get voicePictureToWord => 'Tap the word for this picture.';

  @override
  String get voiceReadAlong => 'Listen and read along.';

  @override
  String get voiceFindWord => 'Tap the word you hear.';

  @override
  String get voiceStoryTime => 'Story time!';

  @override
  String get voiceTheEnd => 'The end!';

  @override
  String get praise1 => 'Great job!';

  @override
  String get praise2 => 'You did it!';

  @override
  String get praise3 => 'Wonderful!';

  @override
  String get praise4 => 'Super reading!';

  @override
  String get tryAgain => 'Let\'s try again!';

  @override
  String get keepGoing => 'Keep going, cover the whole letter!';

  @override
  String get lessonDone => 'Lesson complete!';

  @override
  String get lessonPractice => 'Good practice! Let\'s play this one again.';

  @override
  String get newSticker => 'A new sticker for your book!';

  @override
  String get gardenGrew => 'Your garden grew!';

  @override
  String get stickerBook => 'Sticker book';

  @override
  String stickersCount(int n) {
    return '$n stickers';
  }

  @override
  String get garden => 'Garden';

  @override
  String get gardenEmpty => 'Finish a lesson to plant your first flower.';

  @override
  String get timeUpTitle => 'Time to play outside!';

  @override
  String get timeUpBody => 'You learned so much today. See you tomorrow!';

  @override
  String get almostTime => 'A little more, then time for a break.';

  @override
  String get forGrownUps => 'For grown-ups';

  @override
  String gateQuestion(int a, int b) {
    return 'What is $a + $b?';
  }

  @override
  String get gateWrong => 'Not quite, try again.';

  @override
  String get gateHint => 'Type the answer to open the grown-up area.';

  @override
  String get parentTitle => 'Grown-ups';

  @override
  String get children => 'Children';

  @override
  String get addChild => 'Add a child';

  @override
  String get editChild => 'Edit child';

  @override
  String get upToFour => 'Up to 4 children';

  @override
  String get languages => 'Languages';

  @override
  String get dailyLimit => 'Daily time limit';

  @override
  String get limitOff => 'No limit';

  @override
  String minutesShort(int n) {
    return '$n min';
  }

  @override
  String get progressReport => 'Progress report';

  @override
  String lettersLearned(int learned, int total) {
    return '$learned of $total letters learned';
  }

  @override
  String lessonsDone(int n) {
    return '$n lessons done';
  }

  @override
  String minutesToday(int n) {
    return '$n min today';
  }

  @override
  String minutesWeek(int n) {
    return '$n min in the last 7 days';
  }

  @override
  String get practiseNext => 'Practise next';

  @override
  String get nothingToPractise => 'Nothing yet. Shaky letters show up here.';

  @override
  String get voices => 'Voices';

  @override
  String voiceReady(String language) {
    return '$language voice ready';
  }

  @override
  String voiceMissing(String language) {
    return 'No $language voice on this phone. Words are shown as text. Add it in Settings > Text-to-speech, or add recorded clips to the pack.';
  }

  @override
  String get showIntro => 'Show the introduction again';

  @override
  String get soundEffects => 'Sound effects';

  @override
  String get vibration => 'Vibration';

  @override
  String get extraTime => 'Give 10 more minutes';

  @override
  String get whoIsPlaying => 'Who is playing?';

  @override
  String get privacyNote => 'Harf has no ads, no tracking and never goes online. Progress stays on this phone.';

  @override
  String deleteChildConfirm(String name) {
    return 'Delete $name and all their progress?';
  }

  @override
  String get startingPoint => 'Starting point';

  @override
  String get startBeginner => 'Beginner';

  @override
  String get startSomeLetters => 'Knows some letters';

  @override
  String get licences => 'Licences';

  @override
  String get aboutHarf => 'About Harf';

  @override
  String get formAlone => 'alone';

  @override
  String get formStart => 'start';

  @override
  String get formMiddle => 'middle';

  @override
  String get formEnd => 'end';

  @override
  String get playSound => 'Play sound';

  @override
  String get home => 'Home';

  @override
  String get readAgain => 'Read again';

  @override
  String get nextLesson => 'Next';

  @override
  String get trace => 'Trace';

  @override
  String get clear => 'Clear';

  @override
  String get check => 'Check';

  @override
  String yearsOld(int n) {
    return '$n years';
  }

  @override
  String get calmMotion => 'Calmer motion';

  @override
  String get calmMotionHint => 'Fewer bouncing and moving animations';

  @override
  String get region0 => 'Sunny Meadow';

  @override
  String get region1 => 'Shell Beach';

  @override
  String get region2 => 'Whisper Forest';

  @override
  String get region3 => 'Cloud Mountains';

  @override
  String get region4 => 'Golden Dunes';

  @override
  String get region5 => 'Starry Sky';

  @override
  String get region6 => 'Snowy Valley';

  @override
  String get region7 => 'Coral Sea';
}
