import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('tr'),
    Locale('en'),
  ];

  /// Bottom navigation tab for the planet journey map.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuk'**
  String get appTabJourney;

  /// Bottom navigation tab for the AI conversation coach.
  ///
  /// In tr, this message translates to:
  /// **'Koç'**
  String get appTabCoach;

  /// Bottom navigation tab for progress and history.
  ///
  /// In tr, this message translates to:
  /// **'İlerleme'**
  String get appTabProgress;

  /// Bottom navigation tab for settings and privacy.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get appTabSettings;

  /// Brand name; keep lowercase with the trailing dot.
  ///
  /// In tr, this message translates to:
  /// **'söz.'**
  String get commonAppName;

  /// Short product tagline under the brand.
  ///
  /// In tr, this message translates to:
  /// **'Akıcı konuşma yolculuğun'**
  String get commonAppTagline;

  /// Generic button to proceed.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get commonContinue;

  /// Generic button to start an activity.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get commonStart;

  /// Generic button to confirm completion.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get commonDone;

  /// Button that finishes an exercise.
  ///
  /// In tr, this message translates to:
  /// **'Bitir'**
  String get commonFinish;

  /// Retry after an error.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get commonRetry;

  /// Cancel an action.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get commonCancel;

  /// Close a sheet or dialog.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get commonClose;

  /// Navigate back.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get commonBack;

  /// Go to the next step.
  ///
  /// In tr, this message translates to:
  /// **'İleri'**
  String get commonNext;

  /// Skip the current step.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get commonSkip;

  /// Save changes.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get commonSave;

  /// Delete an item.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get commonDelete;

  /// Shown while content loads.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor…'**
  String get commonLoading;

  /// Headline for a recoverable error state.
  ///
  /// In tr, this message translates to:
  /// **'Bir şeyler ters gitti'**
  String get commonErrorTitle;

  /// Body text for a recoverable error state.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantını kontrol edip tekrar dene.'**
  String get commonErrorBody;

  /// Short duration in minutes.
  ///
  /// In tr, this message translates to:
  /// **'{count} dk'**
  String commonMinutes(int count);

  /// Experience points earned.
  ///
  /// In tr, this message translates to:
  /// **'{count} XP'**
  String commonXp(int count);

  /// Label for a numbered level on the journey.
  ///
  /// In tr, this message translates to:
  /// **'Seviye {number}'**
  String commonLevelNumber(int number);

  /// Label for a numbered galaxy (stage) on the journey.
  ///
  /// In tr, this message translates to:
  /// **'Galaksi {number}'**
  String commonGalaxyNumber(int number);

  /// Settings entry for the app language.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get commonLanguageTitle;

  /// Follow the device language.
  ///
  /// In tr, this message translates to:
  /// **'Cihaz dili'**
  String get commonLanguageSystem;

  /// Turkish, written in Turkish.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe'**
  String get commonLanguageTurkish;

  /// English, written in English.
  ///
  /// In tr, this message translates to:
  /// **'English'**
  String get commonLanguageEnglish;

  /// Title for the list of references behind an exercise.
  ///
  /// In tr, this message translates to:
  /// **'Kaynaklar'**
  String get commonSourcesTitle;

  /// Medical disclaimer shown on educational and settings screens.
  ///
  /// In tr, this message translates to:
  /// **'söz. bir tedavi değildir ve dil ve konuşma terapistinin yerini tutmaz.'**
  String get commonNotTherapy;

  /// Accessibility label for the scrollable planet map on the journey tab.
  ///
  /// In tr, this message translates to:
  /// **'Galaksi haritası'**
  String get journeyMapLabel;

  /// Shown while the journey content and progress load.
  ///
  /// In tr, this message translates to:
  /// **'Galaksi haritan hazırlanıyor…'**
  String get journeyLoading;

  /// Headline when the journey map cannot be loaded.
  ///
  /// In tr, this message translates to:
  /// **'Harita yüklenemedi'**
  String get journeyErrorTitle;

  /// Body text when the journey map cannot be loaded.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuk içeriği okunurken bir sorun oldu. Yeniden denemek çoğu zaman işe yarar.'**
  String get journeyErrorBody;

  /// Headline when the curriculum contains no levels.
  ///
  /// In tr, this message translates to:
  /// **'Henüz gezegen yok'**
  String get journeyEmptyTitle;

  /// Body text when the curriculum contains no levels.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuk içeriği şu an boş görünüyor. Uygulamayı güncelleyip yeniden dene.'**
  String get journeyEmptyBody;

  /// Number of planets (levels) in a galaxy, shown on the galaxy banner.
  ///
  /// In tr, this message translates to:
  /// **'{count} gezegen'**
  String journeyGalaxyPlanets(int count);

  /// Compact completed/total planets inside the galaxy progress ring.
  ///
  /// In tr, this message translates to:
  /// **'{done}/{total}'**
  String journeyGalaxyProgress(int done, int total);

  /// Screen-reader text for the galaxy progress ring.
  ///
  /// In tr, this message translates to:
  /// **'{total} gezegenden {done} tanesi tamamlandı'**
  String journeyGalaxyProgressSemantics(int done, int total);

  /// Label before the learning goal on a galaxy banner.
  ///
  /// In tr, this message translates to:
  /// **'Hedef'**
  String get journeyGalaxyGoal;

  /// Shown on a locked galaxy banner; number is the level that unlocks it.
  ///
  /// In tr, this message translates to:
  /// **'Seviye {number} tamamlanınca açılır'**
  String journeyGalaxyLocked(int number);

  /// Badge on a galaxy banner once all its levels are completed.
  ///
  /// In tr, this message translates to:
  /// **'Galaksi tamamlandı'**
  String get journeyGalaxyCompleted;

  /// Speech bubble above the planet the learner should start next.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get journeyBubbleStart;

  /// Speech bubble above a planet the learner has started but not finished.
  ///
  /// In tr, this message translates to:
  /// **'Devam'**
  String get journeyBubbleContinue;

  /// Tooltip/accessibility text for the rocket marker on the current planet.
  ///
  /// In tr, this message translates to:
  /// **'Buradasın'**
  String get journeyMarkerHere;

  /// Screen-reader label for a planet on the map, e.g. 'Level 3, Relaxed body, completed, 2 of 3 stars'.
  ///
  /// In tr, this message translates to:
  /// **'Seviye {number}, {title}, {status}'**
  String journeyLevelSemantics(int number, String title, String status);

  /// Level status for screen readers: not yet unlocked.
  ///
  /// In tr, this message translates to:
  /// **'kilitli'**
  String get journeyStatusLocked;

  /// Level status for screen readers: unlocked and not started.
  ///
  /// In tr, this message translates to:
  /// **'başlamaya hazır'**
  String get journeyStatusAvailable;

  /// Level status for screen readers: started but not finished.
  ///
  /// In tr, this message translates to:
  /// **'devam ediyor, {total} egzersizden {done} tanesi tamamlandı'**
  String journeyStatusInProgress(int done, int total);

  /// Level status for screen readers: finished, with stars earned out of the maximum.
  ///
  /// In tr, this message translates to:
  /// **'tamamlandı, {max} yıldızdan {stars} tanesi kazanıldı'**
  String journeyStatusCompleted(int stars, int max);

  /// Floating button that scrolls the map back to the current planet.
  ///
  /// In tr, this message translates to:
  /// **'Kaldığın yere git'**
  String get journeyJumpToCurrent;

  /// Finish-line marker at the end of the map before the journey is complete.
  ///
  /// In tr, this message translates to:
  /// **'Son durak: tüm gezegenleri tamamla'**
  String get journeyFinishPending;

  /// Finish-line marker at the end of the map once every level is completed.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuğu tamamladın!'**
  String get journeyFinishDone;

  /// Consecutive practice days, used as tooltip and screen-reader text for the flame.
  ///
  /// In tr, this message translates to:
  /// **'{count} günlük seri'**
  String journeyHeaderStreak(int count);

  /// Short caption under the streak count on wide screens.
  ///
  /// In tr, this message translates to:
  /// **'Seri'**
  String get journeyHeaderStreakLabel;

  /// Total experience points in the journey header.
  ///
  /// In tr, this message translates to:
  /// **'{count} XP'**
  String journeyHeaderXp(int count);

  /// Screen-reader text for total experience points.
  ///
  /// In tr, this message translates to:
  /// **'Toplam {count} XP'**
  String journeyHeaderXpSemantics(int count);

  /// Short caption under the XP total on wide screens.
  ///
  /// In tr, this message translates to:
  /// **'Toplam'**
  String get journeyHeaderXpLabel;

  /// Minutes practised this week out of the weekly goal, next to the goal ring.
  ///
  /// In tr, this message translates to:
  /// **'{minutes}/{target} dk'**
  String journeyHeaderWeek(int minutes, int target);

  /// Screen-reader text for the weekly goal ring.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık hedef: {target} dakikanın {minutes} dakikası tamamlandı'**
  String journeyHeaderWeekSemantics(int minutes, int target);

  /// Short caption under the weekly minutes on wide screens.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta'**
  String get journeyHeaderWeekLabel;

  /// Section title above the exercise list in the level sheet.
  ///
  /// In tr, this message translates to:
  /// **'Egzersizler'**
  String get journeySheetExercises;

  /// Exercises completed in this level, next to the exercise list title.
  ///
  /// In tr, this message translates to:
  /// **'{done}/{total} tamamlandı'**
  String journeySheetProgress(int done, int total);

  /// Primary button in the level sheet when no exercise has been done yet.
  ///
  /// In tr, this message translates to:
  /// **'Seviyeye başla'**
  String get journeySheetStartLevel;

  /// Primary button in the level sheet when some exercises are done.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki egzersize başla'**
  String get journeySheetStartNext;

  /// Primary button in the level sheet for a completed level.
  ///
  /// In tr, this message translates to:
  /// **'Seviyeyi yeniden oyna'**
  String get journeySheetReplay;

  /// Names the exercise the primary button will open.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki: {title}'**
  String journeySheetNextUp(String title);

  /// Explains how replays earn stars, shown for completed levels below the maximum.
  ///
  /// In tr, this message translates to:
  /// **'Seviyeyi baştan sona her tekrarlayışın bir yıldız daha kazandırır (en fazla {max}).'**
  String journeySheetReplayHint(int max);

  /// Shown in the level sheet once a level has the maximum stars.
  ///
  /// In tr, this message translates to:
  /// **'Tüm yıldızları topladın. Tekrar etmek becerilerini taze tutar.'**
  String get journeySheetAllStars;

  /// How many times an exercise has been completed, under its check mark.
  ///
  /// In tr, this message translates to:
  /// **'{count} kez'**
  String journeySheetDoneCount(int count);

  /// Level sheet headline for a locked level.
  ///
  /// In tr, this message translates to:
  /// **'Bu gezegen henüz kilitli'**
  String get journeySheetLockedTitle;

  /// Explains why a level is locked; number is the level to finish first.
  ///
  /// In tr, this message translates to:
  /// **'Seviye {number} tamamlanınca burası açılır. Seviyeler sırayla açılır, böylece her beceri bir öncekinin üzerine kurulur.'**
  String journeySheetLockedBody(int number);

  /// Screen-reader label for an exercise row in the level sheet.
  ///
  /// In tr, this message translates to:
  /// **'{title}, {kind}, {minutes} dakika, {xp} XP, {status}'**
  String journeyExerciseSemantics(
    String title,
    String kind,
    int minutes,
    int xp,
    String status,
  );

  /// Exercise status for screen readers: completed this many times.
  ///
  /// In tr, this message translates to:
  /// **'{count} kez tamamlandı'**
  String journeyExerciseDone(int count);

  /// Exercise status for screen readers: not completed yet.
  ///
  /// In tr, this message translates to:
  /// **'henüz yapılmadı'**
  String get journeyExerciseTodo;

  /// Exercise type: short information cards with a quiz.
  ///
  /// In tr, this message translates to:
  /// **'Bilgi'**
  String get journeyKindLearn;

  /// Exercise type: 0–8 stuttering severity self-rating.
  ///
  /// In tr, this message translates to:
  /// **'Öz değerlendirme'**
  String get journeyKindSelfRating;

  /// Exercise type: paced breathing.
  ///
  /// In tr, this message translates to:
  /// **'Nefes'**
  String get journeyKindBreathing;

  /// Exercise type: timed, narrated steps such as relaxation.
  ///
  /// In tr, this message translates to:
  /// **'Rehberli çalışma'**
  String get journeyKindGuided;

  /// Exercise type: easy onset and light contact with microphone feedback.
  ///
  /// In tr, this message translates to:
  /// **'Ses başlangıcı'**
  String get journeyKindOnset;

  /// Exercise type: syllable-paced speech.
  ///
  /// In tr, this message translates to:
  /// **'Tempo'**
  String get journeyKindPacing;

  /// Exercise type: reading with planned pauses.
  ///
  /// In tr, this message translates to:
  /// **'Duraklama'**
  String get journeyKindPhrasing;

  /// Exercise type: reading aloud with optional recording.
  ///
  /// In tr, this message translates to:
  /// **'Sesli okuma'**
  String get journeyKindReading;

  /// Exercise type: describing a picture aloud.
  ///
  /// In tr, this message translates to:
  /// **'Resim anlatma'**
  String get journeyKindPicture;

  /// Exercise type: animated technique demonstration to watch and try.
  ///
  /// In tr, this message translates to:
  /// **'Video model'**
  String get journeyKindVideo;

  /// Exercise type: step-by-step speech technique practice.
  ///
  /// In tr, this message translates to:
  /// **'Teknik'**
  String get journeyKindTechnique;

  /// Exercise type: desensitisation ladder rated 0–100.
  ///
  /// In tr, this message translates to:
  /// **'Korku merdiveni'**
  String get journeyKindLadder;

  /// Exercise type: CBT thought record.
  ///
  /// In tr, this message translates to:
  /// **'Düşünce kaydı'**
  String get journeyKindThoughtRecord;

  /// Exercise type: conversation rehearsal with the AI coach.
  ///
  /// In tr, this message translates to:
  /// **'Rol oyunu'**
  String get journeyKindRoleplay;

  /// Celebration headline when a level is completed for the first time.
  ///
  /// In tr, this message translates to:
  /// **'Gezegen tamamlandı!'**
  String get journeyCelebrateComplete;

  /// Celebration headline when a replay earns another star.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bir yıldız kazandın!'**
  String get journeyCelebrateNewStar;

  /// Celebration headline when a level reaches the maximum stars.
  ///
  /// In tr, this message translates to:
  /// **'Üç yıldızın hepsi senin!'**
  String get journeyCelebrateAllStars;

  /// Experience points gained by the run that finished the level.
  ///
  /// In tr, this message translates to:
  /// **'+{count} XP'**
  String journeyCelebrateXp(int count);

  /// Screen-reader text for the stars shown in the celebration.
  ///
  /// In tr, this message translates to:
  /// **'{max} yıldızdan {stars} tanesi'**
  String journeyCelebrateStars(int stars, int max);

  /// Caption above the next level that the completion unlocked.
  ///
  /// In tr, this message translates to:
  /// **'Yeni gezegen açıldı'**
  String get journeyCelebrateUnlockedPlanet;

  /// Caption when the completion opened the next galaxy.
  ///
  /// In tr, this message translates to:
  /// **'Yeni galaksi açıldı: {title}'**
  String journeyCelebrateUnlockedGalaxy(String title);

  /// Celebration text after the final level of the journey.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuğun tamamını bitirdin! Becerilerini taze tutmak için istediğin gezegene geri dönebilirsin.'**
  String get journeyCelebrateJourneyDone;

  /// Celebration button that closes it and scrolls to the unlocked planet.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki gezegene uç'**
  String get journeyCelebrateFlyNext;

  /// Position in the onboarding flow.
  ///
  /// In tr, this message translates to:
  /// **'Adım {current} / {total}'**
  String onboardingStepLabel(int current, int total);

  /// Screen reader label for the progress dots.
  ///
  /// In tr, this message translates to:
  /// **'{total} adımdan {current}. adım'**
  String onboardingStepSemantics(int current, int total);

  /// Title of the first onboarding step.
  ///
  /// In tr, this message translates to:
  /// **'söz.\'e hoş geldin'**
  String get onboardingWelcomeTitle;

  /// Subtitle of the first onboarding step.
  ///
  /// In tr, this message translates to:
  /// **'Akıcı konuşma pratiği için kanıta dayalı, adım adım bir yolculuk.'**
  String get onboardingWelcomeBody;

  /// Welcome fact title: evidence.
  ///
  /// In tr, this message translates to:
  /// **'Kanıta dayalı'**
  String get onboardingWelcomeEvidenceTitle;

  /// Welcome fact body: evidence.
  ///
  /// In tr, this message translates to:
  /// **'Egzersizler, kekemelik alanındaki kılavuz ve araştırmalara dayanır. Kaynakları Ayarlar\'da görebilirsin.'**
  String get onboardingWelcomeEvidenceBody;

  /// Welcome fact title: not therapy.
  ///
  /// In tr, this message translates to:
  /// **'Terapi ya da tanı değil'**
  String get onboardingWelcomeNotTherapyTitle;

  /// Welcome fact body: not therapy.
  ///
  /// In tr, this message translates to:
  /// **'söz. bir tedavi değildir ve tanı koymaz. Bir dil ve konuşma terapistinin yerini tutmaz.'**
  String get onboardingWelcomeNotTherapyBody;

  /// Welcome fact title: works with an SLP.
  ///
  /// In tr, this message translates to:
  /// **'Terapistinle birlikte'**
  String get onboardingWelcomeSlpTitle;

  /// Welcome fact body: works with an SLP.
  ///
  /// In tr, this message translates to:
  /// **'Bir terapistle çalışıyorsan, söz. pratiklerini onun önerileriyle birlikte kullanabilirsin.'**
  String get onboardingWelcomeSlpBody;

  /// Welcome fact title: own pace.
  ///
  /// In tr, this message translates to:
  /// **'Kendi hızında'**
  String get onboardingWelcomePaceTitle;

  /// Welcome fact body: own pace.
  ///
  /// In tr, this message translates to:
  /// **'Günde 10–15 dakika yeterli. Hesap açman gerekmez.'**
  String get onboardingWelcomePaceBody;

  /// Primary button on the welcome step.
  ///
  /// In tr, this message translates to:
  /// **'Başlayalım'**
  String get onboardingWelcomeAction;

  /// Title of the language step.
  ///
  /// In tr, this message translates to:
  /// **'Hangi dilde devam edelim?'**
  String get onboardingLanguageTitle;

  /// Body of the language step.
  ///
  /// In tr, this message translates to:
  /// **'Seçimin hemen uygulanır. Ayarlar\'dan istediğin zaman değiştirebilirsin.'**
  String get onboardingLanguageBody;

  /// Title of the age step.
  ///
  /// In tr, this message translates to:
  /// **'Hangi yaş grubundasın?'**
  String get onboardingAgeTitle;

  /// Body of the age step.
  ///
  /// In tr, this message translates to:
  /// **'söz. 18 yaş ve üzeri yetişkinler için tasarlandı. Doğum tarihini sormuyoruz; yalnızca yaş grubunu seç.'**
  String get onboardingAgeBody;

  /// Hint under the adult age option.
  ///
  /// In tr, this message translates to:
  /// **'Tüm pratikler; izin verirsen sesli olanlar da'**
  String get onboardingAgeAdultHint;

  /// Hint under the under-18 option.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca yazılı pratikler'**
  String get onboardingAgeMinorHint;

  /// Notice shown when the under-18 option is chosen.
  ///
  /// In tr, this message translates to:
  /// **'18 yaş altı seçersen yine devam edebilirsin: ses saklama ve konuşma analizi kapalı kalır. Mümkünse güvendiğin bir yetişkinle ve terapistinle birlikte kullan.'**
  String get onboardingAgeMinorNotice;

  /// Title of the goal step.
  ///
  /// In tr, this message translates to:
  /// **'Önce neyi prova etmek istersin?'**
  String get onboardingGoalTitle;

  /// Body of the goal step.
  ///
  /// In tr, this message translates to:
  /// **'Günlük hayatından bir durum seç. İlk önerilerin buna göre şekillenir; sonra değiştirebilirsin.'**
  String get onboardingGoalBody;

  /// Title of the privacy step.
  ///
  /// In tr, this message translates to:
  /// **'Verilerin, senin kararın'**
  String get onboardingPrivacyTitle;

  /// Body of the privacy step.
  ///
  /// In tr, this message translates to:
  /// **'Önce kısa özet. Ayrıntılar gizlilik bildiriminde.'**
  String get onboardingPrivacyBody;

  /// Required consent checkbox.
  ///
  /// In tr, this message translates to:
  /// **'Profilimin bu cihazda saklanmasını kabul ediyorum'**
  String get onboardingConsentTitle;

  /// Explanation under the required consent checkbox.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için gerekli. Ses izinlerini kapsamaz.'**
  String get onboardingConsentBody;

  /// Hint while the required consent is not given.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için onay kutusunu işaretle.'**
  String get onboardingConsentRequired;

  /// Heading for the optional permissions.
  ///
  /// In tr, this message translates to:
  /// **'İsteğe bağlı izinler'**
  String get onboardingOptionalTitle;

  /// Explanation of the optional permissions.
  ///
  /// In tr, this message translates to:
  /// **'Bunları şimdi açmak zorunda değilsin. Ayarlar\'dan istediğin zaman değiştirebilirsin.'**
  String get onboardingOptionalBody;

  /// Title of the weekly target step.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık hedefin'**
  String get onboardingTargetTitle;

  /// Body of the weekly target step.
  ///
  /// In tr, this message translates to:
  /// **'Kısa ve düzenli pratik en iyisidir. Hedefi sonra değiştirebilirsin.'**
  String get onboardingTargetBody;

  /// Final button on first-run onboarding.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuğa başla'**
  String get onboardingFinishAction;

  /// Final button when onboarding is redone from settings.
  ///
  /// In tr, this message translates to:
  /// **'Tercihleri kaydet'**
  String get onboardingSaveAction;

  /// Screen reader label while saving.
  ///
  /// In tr, this message translates to:
  /// **'Kaydediliyor…'**
  String get onboardingSaving;

  /// Error when saving onboarding fails.
  ///
  /// In tr, this message translates to:
  /// **'Tercihlerin kaydedilemedi. Hiçbir şey kaybolmadı; yeniden deneyebilirsin.'**
  String get onboardingSaveError;

  /// Error title when the profile cannot be loaded.
  ///
  /// In tr, this message translates to:
  /// **'Profilin açılamadı'**
  String get onboardingLoadErrorTitle;

  /// Error body when the profile cannot be loaded.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazdaki profil okunamadı. Tekrar deneyebilirsin.'**
  String get onboardingLoadErrorBody;

  /// Heading of the profile and privacy page.
  ///
  /// In tr, this message translates to:
  /// **'Profil ve gizlilik'**
  String get profileTitle;

  /// Subtitle under the profile and privacy heading.
  ///
  /// In tr, this message translates to:
  /// **'Misafir profilini ve izinlerini buradan yönet.'**
  String get profileSubtitle;

  /// Shown instead of a name when the user has not added one.
  ///
  /// In tr, this message translates to:
  /// **'Misafir'**
  String get profileGuestName;

  /// Error when the local profile cannot be read.
  ///
  /// In tr, this message translates to:
  /// **'Profilin bu cihazdan okunamadı.'**
  String get profileLoadError;

  /// Age group label for adults.
  ///
  /// In tr, this message translates to:
  /// **'18 yaş ve üzeri'**
  String get profileAgeAdult;

  /// Age group label for people under 18.
  ///
  /// In tr, this message translates to:
  /// **'18 yaş altı'**
  String get profileAgeMinor;

  /// Practice goal: phone calls.
  ///
  /// In tr, this message translates to:
  /// **'Telefon görüşmeleri'**
  String get profileGoalPhone;

  /// Short description of the phone-call goal.
  ///
  /// In tr, this message translates to:
  /// **'Aramak ya da gelen çağrıyı yanıtlamak'**
  String get profileGoalPhoneHint;

  /// Practice goal: speaking at work.
  ///
  /// In tr, this message translates to:
  /// **'İş yerinde konuşmak'**
  String get profileGoalWork;

  /// Short description of the work goal.
  ///
  /// In tr, this message translates to:
  /// **'Toplantıda söz almak, fikrini paylaşmak'**
  String get profileGoalWorkHint;

  /// Practice goal: everyday conversations.
  ///
  /// In tr, this message translates to:
  /// **'Günlük sohbetler'**
  String get profileGoalDaily;

  /// Short description of the everyday-conversation goal.
  ///
  /// In tr, this message translates to:
  /// **'Tanışmak, sipariş vermek, sohbet başlatmak'**
  String get profileGoalDailyHint;

  /// Label of the optional display name field.
  ///
  /// In tr, this message translates to:
  /// **'Ad ya da takma ad'**
  String get profileNameLabel;

  /// Helper text under the display name field.
  ///
  /// In tr, this message translates to:
  /// **'İsteğe bağlı. Yalnızca bu cihazda saklanır.'**
  String get profileNameHelper;

  /// Button that saves the display name.
  ///
  /// In tr, this message translates to:
  /// **'Adı kaydet'**
  String get profileNameSave;

  /// Validation error for an empty display name.
  ///
  /// In tr, this message translates to:
  /// **'Bir ad ya da takma ad yaz.'**
  String get profileNameEmpty;

  /// Validation error for a display name that is too long.
  ///
  /// In tr, this message translates to:
  /// **'En fazla {max} karakter yazabilirsin.'**
  String profileNameTooLong(int max);

  /// Confirmation after saving the display name.
  ///
  /// In tr, this message translates to:
  /// **'Adın kaydedildi.'**
  String get profileNameSaved;

  /// Error after the display name failed to save.
  ///
  /// In tr, this message translates to:
  /// **'Adın kaydedilemedi. Yeniden deneyebilirsin.'**
  String get profileNameSaveError;

  /// Section heading for optional permissions.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik tercihleri'**
  String get profilePrivacyTitle;

  /// Explanation above the optional permission switches.
  ///
  /// In tr, this message translates to:
  /// **'İsteğe bağlı izinleri istediğin zaman açıp kapatabilirsin.'**
  String get profilePrivacyBody;

  /// Notice that voice features are disabled for minors.
  ///
  /// In tr, this message translates to:
  /// **'18 yaş altında ses saklama ve konuşma analizi kapalıdır. Yazılı pratikleri kullanabilirsin.'**
  String get profileMinorNotice;

  /// Switch: keep voice recordings on the device.
  ///
  /// In tr, this message translates to:
  /// **'Ses kayıtlarını cihazda sakla'**
  String get profileLocalAudioTitle;

  /// Explanation of the local audio switch.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlarını sonra dinleyebilirsin. Hiçbiri buluta yüklenmez.'**
  String get profileLocalAudioBody;

  /// Confirmation after changing the local audio permission.
  ///
  /// In tr, this message translates to:
  /// **'Ses saklama tercihin güncellendi.'**
  String get profileLocalAudioSaved;

  /// Error after the local audio permission failed to save.
  ///
  /// In tr, this message translates to:
  /// **'Ses saklama tercihin güncellenemedi. Yeniden dene.'**
  String get profileLocalAudioError;

  /// Switch: allow speech analysis.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma analizine izin ver'**
  String get profileAnalysisTitle;

  /// Explanation of the speech analysis switch.
  ///
  /// In tr, this message translates to:
  /// **'Her kayıt için ayrıca onay istenir; yalnızca onayladığın kayıt analiz servisine gönderilir.'**
  String get profileAnalysisBody;

  /// Confirmation after changing the speech analysis permission.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma analizi tercihin güncellendi.'**
  String get profileAnalysisSaved;

  /// Error after the speech analysis permission failed to save.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma analizi tercihin güncellenemedi. Yeniden dene.'**
  String get profileAnalysisError;

  /// Disabled switch: cloud audio storage.
  ///
  /// In tr, this message translates to:
  /// **'Bulutta ses sakla'**
  String get profileCloudTitle;

  /// Explains that cloud storage does not exist in this version.
  ///
  /// In tr, this message translates to:
  /// **'Kullanılamaz · Bu sürümde bulut depolama yok.'**
  String get profileCloudBody;

  /// Disabled switch: usage logs.
  ///
  /// In tr, this message translates to:
  /// **'Kullanım günlükleri'**
  String get profileUsageLogsTitle;

  /// Explains that no usage logs or analytics are collected.
  ///
  /// In tr, this message translates to:
  /// **'Bu sürüm kullanım günlüğü ya da analitik toplamaz.'**
  String get profileUsageLogsBody;

  /// When the local profile consent was given and which notice version it covers.
  ///
  /// In tr, this message translates to:
  /// **'Profil onayı: {date} · Bildirim sürümü {version}'**
  String profileConsentRecorded(String date, int version);

  /// Link that opens the full privacy notice.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik bildiriminin tamamını oku'**
  String get profileReadNotice;

  /// Heading when the profile setup is not complete.
  ///
  /// In tr, this message translates to:
  /// **'Kurulum tamamlanmadı'**
  String get profileSetupMissingTitle;

  /// Explanation when the profile setup is not complete.
  ///
  /// In tr, this message translates to:
  /// **'Profilini ve izinlerini yönetmek için kısa kurulumu tamamla. Şu an ses saklama ve analiz kapalı.'**
  String get profileSetupMissingBody;

  /// Button that opens the onboarding flow.
  ///
  /// In tr, this message translates to:
  /// **'Kurulumu aç'**
  String get profileOpenSetup;

  /// Heading of the consent withdrawal card.
  ///
  /// In tr, this message translates to:
  /// **'Profil onayı'**
  String get profileWithdrawSectionTitle;

  /// Explanation on the consent withdrawal card.
  ///
  /// In tr, this message translates to:
  /// **'Onayını geri alırsan profil bilgilerin silinir ve kurulum ekranına dönersin.'**
  String get profileWithdrawSectionBody;

  /// Button that starts consent withdrawal.
  ///
  /// In tr, this message translates to:
  /// **'Profil onayını geri al'**
  String get profileWithdrawAction;

  /// Title of the consent withdrawal confirmation dialog.
  ///
  /// In tr, this message translates to:
  /// **'Profil onayı geri alınsın mı?'**
  String get profileWithdrawTitle;

  /// Body of the consent withdrawal dialog; explains what is removed and what stays.
  ///
  /// In tr, this message translates to:
  /// **'Adın, yaş grubun ve pratik hedefin silinir; ses saklama ve analiz izinlerin kapanır. Ardından kurulum ekranına dönersin. Pratik geçmişin ve ses kayıtların bu cihazda kalır; onları \"Tüm yerel verileri sil\" ile kaldırabilirsin.'**
  String get profileWithdrawBody;

  /// Confirm button in the withdrawal dialog.
  ///
  /// In tr, this message translates to:
  /// **'Onayı geri al'**
  String get profileWithdrawConfirm;

  /// Confirmation after consent withdrawal.
  ///
  /// In tr, this message translates to:
  /// **'Profil onayın geri alındı.'**
  String get profileWithdrawDone;

  /// Error after consent withdrawal failed.
  ///
  /// In tr, this message translates to:
  /// **'Profil onayın geri alınamadı. Yeniden deneyebilirsin.'**
  String get profileWithdrawError;

  /// Heading of the delete-everything card.
  ///
  /// In tr, this message translates to:
  /// **'Tüm yerel verileri sil'**
  String get profileDeleteAllTitle;

  /// Explains what deleting all local data removes.
  ///
  /// In tr, this message translates to:
  /// **'Profilin, izin kararların, pratik geçmişin, ses kayıtların ve dil tercihin bu cihazdan kalıcı olarak silinir.'**
  String get profileDeleteAllBody;

  /// Button that starts deleting all local data.
  ///
  /// In tr, this message translates to:
  /// **'Tüm verileri sil'**
  String get profileDeleteAllAction;

  /// Title of the delete-all confirmation dialog.
  ///
  /// In tr, this message translates to:
  /// **'Her şey silinsin mi?'**
  String get profileDeleteAllConfirmTitle;

  /// Body of the delete-all confirmation dialog.
  ///
  /// In tr, this message translates to:
  /// **'Profilin, izin kararların, pratik geçmişin, öz değerlendirme puanların, ses kayıtların ve dil tercihin kalıcı olarak silinecek. Bu işlem geri alınamaz. Ardından söz. ilk açılıştaki gibi başlar.'**
  String get profileDeleteAllConfirmBody;

  /// Destructive confirm button in the delete-all dialog.
  ///
  /// In tr, this message translates to:
  /// **'Evet, hepsini sil'**
  String get profileDeleteAllConfirmAction;

  /// Confirmation after all local data was deleted.
  ///
  /// In tr, this message translates to:
  /// **'Tüm yerel veriler silindi.'**
  String get profileDeleteAllDone;

  /// Error after deleting all data failed.
  ///
  /// In tr, this message translates to:
  /// **'Veriler silinemedi. Hiçbir şey kaybolmadı; yeniden deneyebilirsin.'**
  String get profileDeleteAllError;

  /// Privacy summary: data stays on the device (title).
  ///
  /// In tr, this message translates to:
  /// **'Verilerin cihazında kalır'**
  String get profileSummaryDeviceTitle;

  /// Privacy summary: what is stored and where.
  ///
  /// In tr, this message translates to:
  /// **'Yaş grubun, hedefin, ilerlemen ve izin kararların yalnızca bu cihazda saklanır. Hesap, e-posta ya da doğum tarihi istemeyiz.'**
  String get profileSummaryDeviceBody;

  /// Privacy summary: audio (title).
  ///
  /// In tr, this message translates to:
  /// **'Ses kayıtları senin iznine bağlı'**
  String get profileSummaryAudioTitle;

  /// Privacy summary: audio stays local unless the user opts in.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlar yalnızca izin verirsen cihazında saklanır, buluta yüklenmez. Konuşma analizi ayrı bir izindir.'**
  String get profileSummaryAudioBody;

  /// Privacy summary: AI coach (title).
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ koçu'**
  String get profileSummaryCoachTitle;

  /// Privacy summary: typed coach text is sent only after separate consent.
  ///
  /// In tr, this message translates to:
  /// **'Koça yazdığın metin, yalnızca koç ekranında ayrıca onay verirsen koç servisine gönderilir.'**
  String get profileSummaryCoachBody;

  /// Privacy summary: no tracking (title).
  ///
  /// In tr, this message translates to:
  /// **'İzleme yok'**
  String get profileSummaryTrackingTitle;

  /// Privacy summary: no ads, analytics or usage logs.
  ///
  /// In tr, this message translates to:
  /// **'Reklam, analitik ya da kullanım günlüğü yok.'**
  String get profileSummaryTrackingBody;

  /// Privacy summary: withdrawal and deletion (title).
  ///
  /// In tr, this message translates to:
  /// **'Kontrol her zaman sende'**
  String get profileSummaryControlTitle;

  /// Privacy summary: how to withdraw consent and delete data.
  ///
  /// In tr, this message translates to:
  /// **'İzinlerini Ayarlar\'dan geri alabilir, tüm yerel verilerini istediğin an silebilirsin.'**
  String get profileSummaryControlBody;

  /// Title of the full privacy notice.
  ///
  /// In tr, this message translates to:
  /// **'Gizlilik bildirimi (KVKK ve GDPR)'**
  String get profileNoticeTitle;

  /// Introduction of the full privacy notice.
  ///
  /// In tr, this message translates to:
  /// **'söz. verilerini olabildiğince az ve yalnızca cihazında işler. Bu bildirim, 6698 sayılı Kişisel Verilerin Korunması Kanunu (KVKK) ve AB Genel Veri Koruma Tüzüğü (GDPR) ilkelerine göre hazırlandı.'**
  String get profileNoticeIntro;

  /// Privacy notice section title: data stored.
  ///
  /// In tr, this message translates to:
  /// **'Hangi verileri saklıyoruz?'**
  String get profileNoticeDataTitle;

  /// Privacy notice: list of stored data.
  ///
  /// In tr, this message translates to:
  /// **'Rastgele oluşturulan bir misafir kimliği, yaş grubun (doğum tarihin değil), pratik hedefin, haftalık hedefin, pratik geçmişin ve öz değerlendirme puanların, izin kararların ve istersen eklediğin bir takma ad. Hesap, e-posta ya da telefon numarası istenmez.'**
  String get profileNoticeDataBody;

  /// Privacy notice section title: purpose.
  ///
  /// In tr, this message translates to:
  /// **'Neden?'**
  String get profileNoticePurposeTitle;

  /// Privacy notice: purpose and legal basis.
  ///
  /// In tr, this message translates to:
  /// **'Yolculuğunu, ilerlemeni ve tercihlerini sana gösterebilmek için. Hukuki dayanak, kurulumda verdiğin açık rızadır. Veriler reklam, profilleme ya da satış için kullanılmaz; bu sürüm kullanım günlüğü veya analitik toplamaz.'**
  String get profileNoticePurposeBody;

  /// Privacy notice section title: storage location and retention.
  ///
  /// In tr, this message translates to:
  /// **'Nerede ve ne kadar süre?'**
  String get profileNoticeWhereTitle;

  /// Privacy notice: storage location and retention.
  ///
  /// In tr, this message translates to:
  /// **'Yalnızca bu cihazda (web\'de bu tarayıcıda) ve sen silene kadar. Ayarlar\'dan tüm yerel verileri silmek ya da uygulamayı kaldırmak hepsini kaldırır.'**
  String get profileNoticeWhereBody;

  /// Privacy notice section title: audio and analysis.
  ///
  /// In tr, this message translates to:
  /// **'Ses kayıtları ve konuşma analizi'**
  String get profileNoticeAudioTitle;

  /// Privacy notice: how audio and speech analysis are handled.
  ///
  /// In tr, this message translates to:
  /// **'Ses kayıtları yalnızca \"Ses kayıtlarını cihazda sakla\" iznini verirsen saklanır ve buluta yüklenmez. Konuşma analizi ayrı bir izindir: açarsan her kayıt için yeniden onay istenir ve yalnızca onayladığın kayıt analiz servisine gönderilir. Analiz servisi yapılandırılmamışsa hiçbir şey gönderilmez.'**
  String get profileNoticeAudioBody;

  /// Privacy notice section title: AI coach.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ koçu'**
  String get profileNoticeCoachTitle;

  /// Privacy notice: AI coach data transfer after separate consent.
  ///
  /// In tr, this message translates to:
  /// **'Koça yazdığın metin, yalnızca koç ekranında ayrıca onay verdiğinde ve yalnızca yanıt üretmek için koç servisine gönderilir. Onay vermezsen yazdıkların cihazından çıkmaz. Koça adını, adresini ya da sağlık bilgilerini yazmamanı öneririz.'**
  String get profileNoticeCoachBody;

  /// Privacy notice section title: minors.
  ///
  /// In tr, this message translates to:
  /// **'18 yaş altı'**
  String get profileNoticeMinorsTitle;

  /// Privacy notice: rules for under-18 profiles.
  ///
  /// In tr, this message translates to:
  /// **'söz. yetişkinler için tasarlandı. 18 yaş altını seçersen ses saklama ve konuşma analizi kapalı kalır; yazılı pratikleri kullanabilirsin.'**
  String get profileNoticeMinorsBody;

  /// Privacy notice section title: data subject rights.
  ///
  /// In tr, this message translates to:
  /// **'Hakların'**
  String get profileNoticeRightsTitle;

  /// Privacy notice: rights and how to exercise them in the app.
  ///
  /// In tr, this message translates to:
  /// **'KVKK\'nın 11. maddesi ve GDPR kapsamında verilerine erişme, onları düzeltme, silme ve rızanı geri çekme hakkın var. Veriler cihazında olduğu için bunları doğrudan uygulamadan yaparsın: Ayarlar › Profil ve gizlilik bölümünden izinleri kapatabilir, profil onayını geri alabilir ya da tüm yerel verileri silebilirsin.'**
  String get profileNoticeRightsBody;

  /// Version number of the privacy notice.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim sürümü {version}'**
  String profileNoticeVersion(int version);

  /// Heading of the progress dashboard.
  ///
  /// In tr, this message translates to:
  /// **'İlerleme'**
  String get progressTitle;

  /// Subtitle under the progress heading.
  ///
  /// In tr, this message translates to:
  /// **'Kendi hızında attığın adımlar.'**
  String get progressSubtitle;

  /// Error title when practice history cannot be loaded.
  ///
  /// In tr, this message translates to:
  /// **'İlerlemen okunamadı'**
  String get progressLoadErrorTitle;

  /// Error body when practice history cannot be loaded.
  ///
  /// In tr, this message translates to:
  /// **'Hiçbir şey silinmedi. Tekrar deneyebilirsin.'**
  String get progressLoadErrorBody;

  /// Empty state title on the progress dashboard.
  ///
  /// In tr, this message translates to:
  /// **'İlk adımı atmaya hazır mısın?'**
  String get progressEmptyTitle;

  /// Empty state body inviting the user to start level 1.
  ///
  /// In tr, this message translates to:
  /// **'Seviye 1\'i tamamladığında serin, XP\'in ve haftalık dakikaların burada görünür. Kısa ve düzenli pratik, uzun ve nadir pratikten daha etkilidir.'**
  String get progressEmptyBody;

  /// Button that returns to the journey.
  ///
  /// In tr, this message translates to:
  /// **'Seviye 1\'e başla'**
  String get progressEmptyAction;

  /// Consecutive practice days.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =0{Seri yok} =1{1 günlük seri} other{{count} günlük seri}}'**
  String progressStreakDays(int count);

  /// Encouragement under an active streak.
  ///
  /// In tr, this message translates to:
  /// **'Böyle devam et. Bir gün ara vermek de normal.'**
  String get progressStreakHint;

  /// Encouragement when there is no streak.
  ///
  /// In tr, this message translates to:
  /// **'Bugün kısa bir pratikle yeni bir seri başlat.'**
  String get progressStreakStart;

  /// Total experience points.
  ///
  /// In tr, this message translates to:
  /// **'{count} XP'**
  String progressXpTotal(int count);

  /// Screen reader label of the weekly minutes ring.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta {minutes} dakika, hedef {target} dakika'**
  String progressWeekRingLabel(int minutes, int target);

  /// Label of the completed levels tile.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlanan seviye'**
  String get progressLevelsLabel;

  /// Label of the total stars tile.
  ///
  /// In tr, this message translates to:
  /// **'Toplam yıldız'**
  String get progressStarsLabel;

  /// Heading of the weekly minutes chart.
  ///
  /// In tr, this message translates to:
  /// **'Son 7 gün'**
  String get progressWeekTitle;

  /// Legend of the weekly bar chart.
  ///
  /// In tr, this message translates to:
  /// **'Kesikli çizgi: günlük payın (yaklaşık {minutes} dk)'**
  String progressWeekLegend(int minutes);

  /// Chart summary for an empty week.
  ///
  /// In tr, this message translates to:
  /// **'Son yedi günde pratik yok.'**
  String get progressWeekChartEmpty;

  /// Chart summary of total minutes and active days.
  ///
  /// In tr, this message translates to:
  /// **'Son yedi günde toplam {total} dakika, {days} günde pratik.'**
  String progressWeekChartSummary(int total, int days);

  /// Chart summary naming the best day.
  ///
  /// In tr, this message translates to:
  /// **'En çok pratik: {day}, {minutes} dakika.'**
  String progressWeekChartBest(String day, int minutes);

  /// Chart summary entry for one day.
  ///
  /// In tr, this message translates to:
  /// **'{day}: {minutes} dakika.'**
  String progressDayMinutes(String day, int minutes);

  /// Heading of the Camperdown self-rating chart.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma öz değerlendirmen'**
  String get progressRatingTitle;

  /// Empty state of the rating chart.
  ///
  /// In tr, this message translates to:
  /// **'Henüz öz değerlendirme yok. Yolculukta bir değerlendirme egzersizini tamamlayınca burada görünür.'**
  String get progressRatingEmpty;

  /// Number of self-ratings.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 değerlendirme} other{{count} değerlendirme}}'**
  String progressRatingCount(int count);

  /// First self-rating on the 0 to 8 scale.
  ///
  /// In tr, this message translates to:
  /// **'İlk puan: {rating}'**
  String progressRatingBaseline(int rating);

  /// Latest self-rating on the 0 to 8 scale.
  ///
  /// In tr, this message translates to:
  /// **'Son puan: {rating}'**
  String progressRatingLatest(int rating);

  /// Trend text when the latest rating is lower.
  ///
  /// In tr, this message translates to:
  /// **'İlk puanına göre {points, plural, =1{1 puan} other{{points} puan}} daha düşük: konuşman sana daha kolay geliyor.'**
  String progressRatingEasier(int points);

  /// Trend text when the rating did not change.
  ///
  /// In tr, this message translates to:
  /// **'İlk puanınla aynı. Dalgalanmalar normaldir.'**
  String get progressRatingSame;

  /// Trend text when the latest rating is higher; reassuring.
  ///
  /// In tr, this message translates to:
  /// **'İlk puanına göre {points, plural, =1{1 puan} other{{points} puan}} daha yüksek. Zor dönemler olur; sorun değil, yavaş ve kendi hızında devam et.'**
  String progressRatingHarder(int points);

  /// Plain-language explanation of the self-rating scale.
  ///
  /// In tr, this message translates to:
  /// **'Camperdown ölçeği 0 ile 8 arasındadır: düşük puan konuşmanın sana daha kolay geldiği anlamına gelir. Bu bir tıbbi puan ya da tanı değil; yalnızca kendi gözlemin.'**
  String get progressRatingExplain;

  /// Heading of the recent activity list.
  ///
  /// In tr, this message translates to:
  /// **'Son etkinlikler'**
  String get progressRecentTitle;

  /// Title of a coach session in the activity list.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ koçuyla sohbet'**
  String get progressEntryCoach;

  /// Title of a recording in the activity list.
  ///
  /// In tr, this message translates to:
  /// **'Ses kaydı'**
  String get progressEntryRecording;

  /// Kind label for a journey exercise.
  ///
  /// In tr, this message translates to:
  /// **'Egzersiz'**
  String get progressKindExercise;

  /// Kind label for a coach session.
  ///
  /// In tr, this message translates to:
  /// **'Koç'**
  String get progressKindCoach;

  /// Kind label for a recording.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt'**
  String get progressKindRecording;

  /// Kind label for entries from before the journey.
  ///
  /// In tr, this message translates to:
  /// **'Önceki pratik'**
  String get progressKindLegacy;

  /// Relative date: today.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get progressToday;

  /// Relative date: yesterday.
  ///
  /// In tr, this message translates to:
  /// **'Dün'**
  String get progressYesterday;

  /// Relative date within the last week.
  ///
  /// In tr, this message translates to:
  /// **'{count} gün önce'**
  String progressDaysAgo(int count);

  /// Title of the weekly target tile.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık hedef'**
  String get progressTargetTitle;

  /// Weekly target option in minutes per week.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dakika'**
  String progressTargetValue(int minutes);

  /// Per-day hint under a weekly target option.
  ///
  /// In tr, this message translates to:
  /// **'haftada · günde yaklaşık {minutes} dk'**
  String progressTargetPerDay(int minutes);

  /// Summary on the weekly target tile.
  ///
  /// In tr, this message translates to:
  /// **'Haftada {minutes} dakika · günde yaklaşık {perDay} dk'**
  String progressTargetSummary(int minutes, int perDay);

  /// Badge on the recommended weekly target.
  ///
  /// In tr, this message translates to:
  /// **'Önerilen'**
  String get progressTargetRecommended;

  /// Title of the weekly target picker.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık hedefini seç'**
  String get progressTargetPickerTitle;

  /// Guidance in the weekly target picker.
  ///
  /// In tr, this message translates to:
  /// **'Günde 10–15 dakikalık kısa ve düzenli pratik çoğu insan için yeterlidir. Hedefi istediğin zaman değiştirebilirsin.'**
  String get progressTargetPickerBody;

  /// Snackbar when saving the weekly target failed.
  ///
  /// In tr, this message translates to:
  /// **'Hedef kaydedilemedi. Tekrar dene.'**
  String get progressTargetSaveError;

  /// Weekly target tile error state.
  ///
  /// In tr, this message translates to:
  /// **'Hedef okunamadı. Dokunarak tekrar dene.'**
  String get progressTargetLoadError;

  /// Heading of the settings page.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settingsTitle;

  /// Subtitle of the settings page.
  ///
  /// In tr, this message translates to:
  /// **'Dil, hedef, gizlilik ve kaynaklar.'**
  String get settingsSubtitle;

  /// Settings section title for language.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama dili'**
  String get settingsLanguageTitle;

  /// Hint under the language selector.
  ///
  /// In tr, this message translates to:
  /// **'Arayüz ve egzersiz metinleri seçtiğin dilde gösterilir.'**
  String get settingsLanguageHint;

  /// Settings entry for profile and privacy.
  ///
  /// In tr, this message translates to:
  /// **'Profil ve gizlilik'**
  String get settingsProfileTitle;

  /// Description of the profile and privacy entry.
  ///
  /// In tr, this message translates to:
  /// **'İzinler, onay geri alma ve verilerini silme'**
  String get settingsProfileBody;

  /// Settings entry for recordings.
  ///
  /// In tr, this message translates to:
  /// **'Ses kayıtları'**
  String get settingsRecordingsTitle;

  /// Description of the recordings entry.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlarını dinle, sonuçları aç ya da sil'**
  String get settingsRecordingsBody;

  /// Settings entry to repeat onboarding.
  ///
  /// In tr, this message translates to:
  /// **'Kurulumu yeniden yap'**
  String get settingsRedoTitle;

  /// Description of the redo onboarding entry.
  ///
  /// In tr, this message translates to:
  /// **'Yaş grubunu, hedefini ve izinlerini güncelle'**
  String get settingsRedoBody;

  /// Settings entry and page title for sources.
  ///
  /// In tr, this message translates to:
  /// **'Kaynaklar ve yöntem'**
  String get settingsSourcesTitle;

  /// Description of the sources entry.
  ///
  /// In tr, this message translates to:
  /// **'Egzersizlerin dayandığı kılavuzlar ve makaleler'**
  String get settingsSourcesBody;

  /// Settings entry and page title for safety.
  ///
  /// In tr, this message translates to:
  /// **'Güvenlik ve terapi değil'**
  String get settingsSafetyTitle;

  /// Description of the safety entry.
  ///
  /// In tr, this message translates to:
  /// **'Ne zaman uzmana başvurmalı, acil durumlar'**
  String get settingsSafetyBody;

  /// Settings section title for about.
  ///
  /// In tr, this message translates to:
  /// **'Hakkında'**
  String get settingsAboutTitle;

  /// App version text.
  ///
  /// In tr, this message translates to:
  /// **'Sürüm {version}'**
  String settingsAboutVersion(String version);

  /// Entry that opens the licence page.
  ///
  /// In tr, this message translates to:
  /// **'Açık kaynak lisansları'**
  String get settingsAboutLicenses;

  /// Description of the licences entry.
  ///
  /// In tr, this message translates to:
  /// **'Kullandığımız yazı tipi ve yazılım paketleri'**
  String get settingsAboutLicensesBody;

  /// Short legal line on the licence page.
  ///
  /// In tr, this message translates to:
  /// **'Verilerin bu cihazda kalır. Reklam, analitik ya da izleme yok.'**
  String get settingsAboutLegalese;

  /// Heading of the evidence explanation on the sources page.
  ///
  /// In tr, this message translates to:
  /// **'Yöntemimiz'**
  String get settingsSourcesIntroTitle;

  /// Lead sentence of the evidence explanation.
  ///
  /// In tr, this message translates to:
  /// **'söz. yalnızca kanıtı olan ya da klinik olarak yaygın kabul gören çalışmaları içerir. Aşağıdaki kaynaklar egzersizlerin dayanağıdır.'**
  String get settingsSourcesIntroLead;

  /// Method title: speech restructuring.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmayı yeniden yapılandırma'**
  String get settingsMethodRestructuringTitle;

  /// Method description: speech restructuring.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak başlangıç, hafif dokunuş, sürekli seslendirme, uzatılmış konuşma, hız kontrolü ve duraklama. Yetişkinlerde en güçlü kanıta sahip yaklaşımdır; yolculuğun omurgasını oluşturur.'**
  String get settingsMethodRestructuringBody;

  /// Method title: stuttering modification.
  ///
  /// In tr, this message translates to:
  /// **'Kekemeliği değiştirme'**
  String get settingsMethodModificationTitle;

  /// Method description: stuttering modification.
  ///
  /// In tr, this message translates to:
  /// **'Takılmayı tanıma, duyarsızlaşma ve daha kolay kekeleme (iptal, bloktan sıyrılma, hazırlık). Bu teknikleri bir terapistle birlikte çalışman önerilir.'**
  String get settingsMethodModificationBody;

  /// Method title: CBT.
  ///
  /// In tr, this message translates to:
  /// **'Bilişsel-davranışçı çalışma'**
  String get settingsMethodCbtTitle;

  /// Method description: CBT.
  ///
  /// In tr, this message translates to:
  /// **'Kaygıyı ve kaçınmayı azaltmaya yardım eder. Akıcılığı doğrudan değiştirmez; bu yüzden konuşma teknikleriyle birlikte verilir.'**
  String get settingsMethodCbtBody;

  /// Method title: excluded practices.
  ///
  /// In tr, this message translates to:
  /// **'Neden dudak-dil egzersizi yok?'**
  String get settingsMethodExcludedTitle;

  /// Method description: why oral-motor drills are excluded.
  ///
  /// In tr, this message translates to:
  /// **'Pipetle üfleme, çene ve dil jimnastiği gibi oral-motor egzersizlerin yetişkin kekemeliğinde kanıtı yoktur. Nefes tek başına bir tedavi değildir; yalnızca sesin taşıyıcısı olarak sınırlı kullanılır. Mucize tedavi vaatleri ve elektronik cihaz önerileri kapsam dışıdır.'**
  String get settingsMethodExcludedBody;

  /// Method title: measurement.
  ///
  /// In tr, this message translates to:
  /// **'İlerlemeyi ölçme'**
  String get settingsMethodMeasureTitle;

  /// Method description: measurement.
  ///
  /// In tr, this message translates to:
  /// **'Camperdown 0–8 ölçeğiyle kendi kendini değerlendirirsin. Bu bir tanı ya da tıbbi puan değil, yalnızca senin gözlemin.'**
  String get settingsMethodMeasureBody;

  /// Number of sources in a group.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 kaynak} other{{count} kaynak}}'**
  String settingsSourcesCount(int count);

  /// Source group: guidelines.
  ///
  /// In tr, this message translates to:
  /// **'Kılavuzlar'**
  String get settingsSourceTypeGuideline;

  /// Source group: research.
  ///
  /// In tr, this message translates to:
  /// **'Araştırmalar'**
  String get settingsSourceTypeResearch;

  /// Source group: organisations.
  ///
  /// In tr, this message translates to:
  /// **'Dernekler ve kuruluşlar'**
  String get settingsSourceTypeOrganization;

  /// Source group: clinics.
  ///
  /// In tr, this message translates to:
  /// **'Klinikler ve hastaneler'**
  String get settingsSourceTypeClinic;

  /// Source group: articles.
  ///
  /// In tr, this message translates to:
  /// **'Makaleler'**
  String get settingsSourceTypeArticle;

  /// Button that opens a source in the browser.
  ///
  /// In tr, this message translates to:
  /// **'Aç'**
  String get settingsSourceOpen;

  /// Screen reader label for the open-source button.
  ///
  /// In tr, this message translates to:
  /// **'{title} kaynağını tarayıcıda aç'**
  String settingsSourceOpenLabel(String title);

  /// Snackbar when a source link fails to open.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı açılamadı. Daha sonra tekrar dene.'**
  String get settingsSourceOpenError;

  /// Error title on the sources page.
  ///
  /// In tr, this message translates to:
  /// **'Kaynaklar yüklenemedi'**
  String get settingsSourcesLoadErrorTitle;

  /// Empty state on the sources page.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kaynak yok.'**
  String get settingsSourcesEmpty;

  /// Lead of the safety page.
  ///
  /// In tr, this message translates to:
  /// **'söz. bir tedavi değildir ve tanı koymaz; dil ve konuşma terapistinin (DKT) yerini tutmaz. Konuşma pratiğini destekleyen bir araçtır.'**
  String get settingsSafetyLead;

  /// Safety page section title.
  ///
  /// In tr, this message translates to:
  /// **'Ne zaman bir terapiste başvurmalı?'**
  String get settingsSafetySlpTitle;

  /// Safety page reason to see an SLP.
  ///
  /// In tr, this message translates to:
  /// **'Kekemelik yetişkinlikte yeni başladıysa ya da birden değiştiyse.'**
  String get settingsSafetySlpBody1;

  /// Safety page reason to see an SLP.
  ///
  /// In tr, this message translates to:
  /// **'Konuşman iş, okul ya da ilişkilerini belirgin biçimde etkiliyorsa ya da konuşmaktan kaçınıyorsan.'**
  String get settingsSafetySlpBody2;

  /// Safety page reason to see an SLP.
  ///
  /// In tr, this message translates to:
  /// **'Kişisel bir plan, teknikleri doğru uygulama ya da düzenli geri bildirim istiyorsan.'**
  String get settingsSafetySlpBody3;

  /// Safety page section title for medical warning signs.
  ///
  /// In tr, this message translates to:
  /// **'Bu belirtilerde hemen tıbbi yardım al'**
  String get settingsSafetyMedicalTitle;

  /// Safety page warning about neurological signs.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma bozulması yüz, kol ya da bacakta güçsüzlük, uyuşma, ani baş ağrısı, görme sorunu ya da baş travması ile birlikte ortaya çıktıysa acil yardım iste.'**
  String get settingsSafetyMedicalBody;

  /// Safety page section title for stopping exercises.
  ///
  /// In tr, this message translates to:
  /// **'Egzersiz sırasında'**
  String get settingsSafetyStopTitle;

  /// Safety page guidance to stop exercises.
  ///
  /// In tr, this message translates to:
  /// **'Baş dönmesi, ağrı, nefes darlığı ya da belirgin sıkıntı hissedersen egzersizi bırak ve dinlen. Hiçbir egzersiz tamamlanmak zorunda değil.'**
  String get settingsSafetyStopBody;

  /// Safety page section title for crisis.
  ///
  /// In tr, this message translates to:
  /// **'Acil durum ve kriz'**
  String get settingsSafetyCrisisTitle;

  /// Safety page crisis guidance with emergency numbers.
  ///
  /// In tr, this message translates to:
  /// **'Kendine zarar verme düşüncelerin varsa ya da güvende değilsen: Türkiye\'de 112\'yi ara. Başka bir ülkedeysen yerel acil numarayı ara. Mümkünse güvendiğin birinden şimdi yanında olmasını iste. Yapay zekâ koçu acil destek veremez.'**
  String get settingsSafetyCrisisBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
