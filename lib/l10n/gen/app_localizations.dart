import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar'), Locale('en'), Locale('ur')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Harf'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Learn to read, letter by letter'**
  String get tagline;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Let\'s start!'**
  String get start;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @onboardWhoTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading for ages 3 to 7'**
  String get onboardWhoTitle;

  /// No description provided for @onboardWhoBody.
  ///
  /// In en, this message translates to:
  /// **'Short, playful lessons for sounds, letters, words and stories in your child\'s own language. No ads, no tracking, no internet needed.'**
  String get onboardWhoBody;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @onboardLanguagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Which languages will your child learn?'**
  String get onboardLanguagesTitle;

  /// No description provided for @onboardLanguagesBody.
  ///
  /// In en, this message translates to:
  /// **'Pick one or more. You can change this later.'**
  String get onboardLanguagesBody;

  /// No description provided for @onboardChildTitle.
  ///
  /// In en, this message translates to:
  /// **'Who is learning?'**
  String get onboardChildTitle;

  /// No description provided for @childName.
  ///
  /// In en, this message translates to:
  /// **'Child\'s name'**
  String get childName;

  /// No description provided for @childAge.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get childAge;

  /// No description provided for @chooseAvatar.
  ///
  /// In en, this message translates to:
  /// **'Pick a friend'**
  String get chooseAvatar;

  /// No description provided for @onboardReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'All set!'**
  String get onboardReadyTitle;

  /// No description provided for @onboardReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Hand the phone to {name}. Grown-up settings are behind the lock on the home screen.'**
  String onboardReadyBody(String name);

  /// No description provided for @promiseNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ads or purchases'**
  String get promiseNoAds;

  /// No description provided for @promiseOffline.
  ///
  /// In en, this message translates to:
  /// **'Works offline, nothing leaves this phone'**
  String get promiseOffline;

  /// No description provided for @promiseProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress saved after every answer'**
  String get promiseProgress;

  /// No description provided for @promiseCalm.
  ///
  /// In en, this message translates to:
  /// **'No streaks, no pressure'**
  String get promiseCalm;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}!'**
  String hello(String name);

  /// No description provided for @voiceHomeHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the glowing circle to play!'**
  String get voiceHomeHint;

  /// No description provided for @unitTitle.
  ///
  /// In en, this message translates to:
  /// **'Unit {n}'**
  String unitTitle(int n);

  /// No description provided for @stageSounds.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get stageSounds;

  /// No description provided for @stageLetters.
  ///
  /// In en, this message translates to:
  /// **'Letters'**
  String get stageLetters;

  /// No description provided for @stageForms.
  ///
  /// In en, this message translates to:
  /// **'Letter shapes'**
  String get stageForms;

  /// No description provided for @stageBlend.
  ///
  /// In en, this message translates to:
  /// **'Blending'**
  String get stageBlend;

  /// No description provided for @stageWords.
  ///
  /// In en, this message translates to:
  /// **'Words'**
  String get stageWords;

  /// No description provided for @stageSentences.
  ///
  /// In en, this message translates to:
  /// **'Sentences'**
  String get stageSentences;

  /// No description provided for @stageStory.
  ///
  /// In en, this message translates to:
  /// **'Story'**
  String get stageStory;

  /// No description provided for @stageReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get stageReview;

  /// No description provided for @voiceListenPicture.
  ///
  /// In en, this message translates to:
  /// **'Listen. Which picture starts with this sound?'**
  String get voiceListenPicture;

  /// No description provided for @voiceMeetLetter.
  ///
  /// In en, this message translates to:
  /// **'Meet a new letter!'**
  String get voiceMeetLetter;

  /// No description provided for @voiceTrace.
  ///
  /// In en, this message translates to:
  /// **'Trace the letter with your finger.'**
  String get voiceTrace;

  /// No description provided for @voiceTapLetter.
  ///
  /// In en, this message translates to:
  /// **'Tap the letter you hear.'**
  String get voiceTapLetter;

  /// No description provided for @voiceFormsIntro.
  ///
  /// In en, this message translates to:
  /// **'Letters change shape when they hold hands.'**
  String get voiceFormsIntro;

  /// No description provided for @voiceFindForm.
  ///
  /// In en, this message translates to:
  /// **'Which letter is this?'**
  String get voiceFindForm;

  /// No description provided for @voiceBlend.
  ///
  /// In en, this message translates to:
  /// **'Tap each letter. Then push them together!'**
  String get voiceBlend;

  /// No description provided for @voiceWhichPicture.
  ///
  /// In en, this message translates to:
  /// **'Which picture is it?'**
  String get voiceWhichPicture;

  /// No description provided for @voiceWordToPicture.
  ///
  /// In en, this message translates to:
  /// **'Tap the picture for this word.'**
  String get voiceWordToPicture;

  /// No description provided for @voicePictureToWord.
  ///
  /// In en, this message translates to:
  /// **'Tap the word for this picture.'**
  String get voicePictureToWord;

  /// No description provided for @voiceReadAlong.
  ///
  /// In en, this message translates to:
  /// **'Listen and read along.'**
  String get voiceReadAlong;

  /// No description provided for @voiceFindWord.
  ///
  /// In en, this message translates to:
  /// **'Tap the word you hear.'**
  String get voiceFindWord;

  /// No description provided for @voiceStoryTime.
  ///
  /// In en, this message translates to:
  /// **'Story time!'**
  String get voiceStoryTime;

  /// No description provided for @voiceTheEnd.
  ///
  /// In en, this message translates to:
  /// **'The end!'**
  String get voiceTheEnd;

  /// No description provided for @praise1.
  ///
  /// In en, this message translates to:
  /// **'Great job!'**
  String get praise1;

  /// No description provided for @praise2.
  ///
  /// In en, this message translates to:
  /// **'You did it!'**
  String get praise2;

  /// No description provided for @praise3.
  ///
  /// In en, this message translates to:
  /// **'Wonderful!'**
  String get praise3;

  /// No description provided for @praise4.
  ///
  /// In en, this message translates to:
  /// **'Super reading!'**
  String get praise4;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Let\'s try again!'**
  String get tryAgain;

  /// No description provided for @keepGoing.
  ///
  /// In en, this message translates to:
  /// **'Keep going, cover the whole letter!'**
  String get keepGoing;

  /// No description provided for @lessonDone.
  ///
  /// In en, this message translates to:
  /// **'Lesson complete!'**
  String get lessonDone;

  /// No description provided for @lessonPractice.
  ///
  /// In en, this message translates to:
  /// **'Good practice! Let\'s play this one again.'**
  String get lessonPractice;

  /// No description provided for @newSticker.
  ///
  /// In en, this message translates to:
  /// **'A new sticker for your book!'**
  String get newSticker;

  /// No description provided for @gardenGrew.
  ///
  /// In en, this message translates to:
  /// **'Your garden grew!'**
  String get gardenGrew;

  /// No description provided for @stickerBook.
  ///
  /// In en, this message translates to:
  /// **'Sticker book'**
  String get stickerBook;

  /// No description provided for @stickersCount.
  ///
  /// In en, this message translates to:
  /// **'{n} stickers'**
  String stickersCount(int n);

  /// No description provided for @garden.
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get garden;

  /// No description provided for @gardenEmpty.
  ///
  /// In en, this message translates to:
  /// **'Finish a lesson to plant your first flower.'**
  String get gardenEmpty;

  /// No description provided for @timeUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to play outside!'**
  String get timeUpTitle;

  /// No description provided for @timeUpBody.
  ///
  /// In en, this message translates to:
  /// **'You learned so much today. See you tomorrow!'**
  String get timeUpBody;

  /// No description provided for @almostTime.
  ///
  /// In en, this message translates to:
  /// **'A little more, then time for a break.'**
  String get almostTime;

  /// No description provided for @forGrownUps.
  ///
  /// In en, this message translates to:
  /// **'For grown-ups'**
  String get forGrownUps;

  /// No description provided for @gateQuestion.
  ///
  /// In en, this message translates to:
  /// **'What is {a} + {b}?'**
  String gateQuestion(int a, int b);

  /// No description provided for @gateWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite, try again.'**
  String get gateWrong;

  /// No description provided for @gateHint.
  ///
  /// In en, this message translates to:
  /// **'Type the answer to open the grown-up area.'**
  String get gateHint;

  /// No description provided for @parentTitle.
  ///
  /// In en, this message translates to:
  /// **'Grown-ups'**
  String get parentTitle;

  /// No description provided for @children.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get children;

  /// No description provided for @addChild.
  ///
  /// In en, this message translates to:
  /// **'Add a child'**
  String get addChild;

  /// No description provided for @editChild.
  ///
  /// In en, this message translates to:
  /// **'Edit child'**
  String get editChild;

  /// No description provided for @upToFour.
  ///
  /// In en, this message translates to:
  /// **'Up to 4 children'**
  String get upToFour;

  /// No description provided for @languages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get languages;

  /// No description provided for @dailyLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily time limit'**
  String get dailyLimit;

  /// No description provided for @limitOff.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get limitOff;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{n} min'**
  String minutesShort(int n);

  /// No description provided for @progressReport.
  ///
  /// In en, this message translates to:
  /// **'Progress report'**
  String get progressReport;

  /// No description provided for @lettersLearned.
  ///
  /// In en, this message translates to:
  /// **'{learned} of {total} letters learned'**
  String lettersLearned(int learned, int total);

  /// No description provided for @lessonsDone.
  ///
  /// In en, this message translates to:
  /// **'{n} lessons done'**
  String lessonsDone(int n);

  /// No description provided for @minutesToday.
  ///
  /// In en, this message translates to:
  /// **'{n} min today'**
  String minutesToday(int n);

  /// No description provided for @minutesWeek.
  ///
  /// In en, this message translates to:
  /// **'{n} min in the last 7 days'**
  String minutesWeek(int n);

  /// No description provided for @practiseNext.
  ///
  /// In en, this message translates to:
  /// **'Practise next'**
  String get practiseNext;

  /// No description provided for @nothingToPractise.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. Shaky letters show up here.'**
  String get nothingToPractise;

  /// No description provided for @voices.
  ///
  /// In en, this message translates to:
  /// **'Voices'**
  String get voices;

  /// No description provided for @voiceReady.
  ///
  /// In en, this message translates to:
  /// **'{language} voice ready'**
  String voiceReady(String language);

  /// No description provided for @voiceMissing.
  ///
  /// In en, this message translates to:
  /// **'No {language} voice on this phone. Words are shown as text. Add it in Settings > Text-to-speech, or add recorded clips to the pack.'**
  String voiceMissing(String language);

  /// No description provided for @showIntro.
  ///
  /// In en, this message translates to:
  /// **'Show the introduction again'**
  String get showIntro;

  /// No description provided for @soundEffects.
  ///
  /// In en, this message translates to:
  /// **'Sound effects'**
  String get soundEffects;

  /// No description provided for @vibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get vibration;

  /// No description provided for @extraTime.
  ///
  /// In en, this message translates to:
  /// **'Give 10 more minutes'**
  String get extraTime;

  /// No description provided for @whoIsPlaying.
  ///
  /// In en, this message translates to:
  /// **'Who is playing?'**
  String get whoIsPlaying;

  /// No description provided for @privacyNote.
  ///
  /// In en, this message translates to:
  /// **'Harf has no ads, no tracking and never goes online. Progress stays on this phone.'**
  String get privacyNote;

  /// No description provided for @deleteChildConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {name} and all their progress?'**
  String deleteChildConfirm(String name);

  /// No description provided for @startingPoint.
  ///
  /// In en, this message translates to:
  /// **'Starting point'**
  String get startingPoint;

  /// No description provided for @startBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get startBeginner;

  /// No description provided for @startSomeLetters.
  ///
  /// In en, this message translates to:
  /// **'Knows some letters'**
  String get startSomeLetters;

  /// No description provided for @licences.
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get licences;

  /// No description provided for @aboutHarf.
  ///
  /// In en, this message translates to:
  /// **'About Harf'**
  String get aboutHarf;

  /// No description provided for @formAlone.
  ///
  /// In en, this message translates to:
  /// **'alone'**
  String get formAlone;

  /// No description provided for @formStart.
  ///
  /// In en, this message translates to:
  /// **'start'**
  String get formStart;

  /// No description provided for @formMiddle.
  ///
  /// In en, this message translates to:
  /// **'middle'**
  String get formMiddle;

  /// No description provided for @formEnd.
  ///
  /// In en, this message translates to:
  /// **'end'**
  String get formEnd;

  /// No description provided for @playSound.
  ///
  /// In en, this message translates to:
  /// **'Play sound'**
  String get playSound;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @readAgain.
  ///
  /// In en, this message translates to:
  /// **'Read again'**
  String get readAgain;

  /// No description provided for @nextLesson.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get nextLesson;

  /// No description provided for @trace.
  ///
  /// In en, this message translates to:
  /// **'Trace'**
  String get trace;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @yearsOld.
  ///
  /// In en, this message translates to:
  /// **'{n} years'**
  String yearsOld(int n);

  /// No description provided for @calmMotion.
  ///
  /// In en, this message translates to:
  /// **'Calmer motion'**
  String get calmMotion;

  /// No description provided for @calmMotionHint.
  ///
  /// In en, this message translates to:
  /// **'Fewer bouncing and moving animations'**
  String get calmMotionHint;

  /// No description provided for @region0.
  ///
  /// In en, this message translates to:
  /// **'Sunny Meadow'**
  String get region0;

  /// No description provided for @region1.
  ///
  /// In en, this message translates to:
  /// **'Shell Beach'**
  String get region1;

  /// No description provided for @region2.
  ///
  /// In en, this message translates to:
  /// **'Whisper Forest'**
  String get region2;

  /// No description provided for @region3.
  ///
  /// In en, this message translates to:
  /// **'Cloud Mountains'**
  String get region3;

  /// No description provided for @region4.
  ///
  /// In en, this message translates to:
  /// **'Golden Dunes'**
  String get region4;

  /// No description provided for @region5.
  ///
  /// In en, this message translates to:
  /// **'Starry Sky'**
  String get region5;

  /// No description provided for @region6.
  ///
  /// In en, this message translates to:
  /// **'Snowy Valley'**
  String get region6;

  /// No description provided for @region7.
  ///
  /// In en, this message translates to:
  /// **'Coral Sea'**
  String get region7;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
