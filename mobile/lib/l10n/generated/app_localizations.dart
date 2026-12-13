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
