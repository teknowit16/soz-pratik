// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTabJourney => 'Journey';

  @override
  String get appTabCoach => 'Coach';

  @override
  String get appTabProgress => 'Progress';

  @override
  String get appTabSettings => 'Settings';

  @override
  String get commonAppName => 'söz.';

  @override
  String get commonAppTagline => 'Your fluency journey';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonStart => 'Start';

  @override
  String get commonDone => 'Done';

  @override
  String get commonFinish => 'Finish';

  @override
  String get commonRetry => 'Try again';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonBack => 'Back';

  @override
  String get commonNext => 'Next';

  @override
  String get commonSkip => 'Skip';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonErrorTitle => 'Something went wrong';

  @override
  String get commonErrorBody => 'Check your connection and try again.';

  @override
  String commonMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min',
      one: '1 min',
    );
    return '$_temp0';
  }

  @override
  String commonXp(int count) {
    return '$count XP';
  }

  @override
  String commonLevelNumber(int number) {
    return 'Level $number';
  }

  @override
  String commonGalaxyNumber(int number) {
    return 'Galaxy $number';
  }

  @override
  String get commonLanguageTitle => 'Language';

  @override
  String get commonLanguageSystem => 'Device language';

  @override
  String get commonLanguageTurkish => 'Türkçe';

  @override
  String get commonLanguageEnglish => 'English';

  @override
  String get commonSourcesTitle => 'Sources';

  @override
  String get commonNotTherapy =>
      'söz. is not a treatment and does not replace a speech-language therapist.';
}
