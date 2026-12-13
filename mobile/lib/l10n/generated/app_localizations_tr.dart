// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTabJourney => 'Yolculuk';

  @override
  String get appTabCoach => 'Koç';

  @override
  String get appTabProgress => 'İlerleme';

  @override
  String get appTabSettings => 'Ayarlar';

  @override
  String get commonAppName => 'söz.';

  @override
  String get commonAppTagline => 'Akıcı konuşma yolculuğun';

  @override
  String get commonContinue => 'Devam et';

  @override
  String get commonStart => 'Başla';

  @override
  String get commonDone => 'Tamam';

  @override
  String get commonFinish => 'Bitir';

  @override
  String get commonRetry => 'Tekrar dene';

  @override
  String get commonCancel => 'Vazgeç';

  @override
  String get commonClose => 'Kapat';

  @override
  String get commonBack => 'Geri';

  @override
  String get commonNext => 'İleri';

  @override
  String get commonSkip => 'Atla';

  @override
  String get commonSave => 'Kaydet';

  @override
  String get commonDelete => 'Sil';

  @override
  String get commonLoading => 'Yükleniyor…';

  @override
  String get commonErrorTitle => 'Bir şeyler ters gitti';

  @override
  String get commonErrorBody => 'Bağlantını kontrol edip tekrar dene.';

  @override
  String commonMinutes(int count) {
    return '$count dk';
  }

  @override
  String commonXp(int count) {
    return '$count XP';
  }

  @override
  String commonLevelNumber(int number) {
    return 'Seviye $number';
  }

  @override
  String commonGalaxyNumber(int number) {
    return 'Galaksi $number';
  }

  @override
  String get commonLanguageTitle => 'Dil';

  @override
  String get commonLanguageSystem => 'Cihaz dili';

  @override
  String get commonLanguageTurkish => 'Türkçe';

  @override
  String get commonLanguageEnglish => 'English';

  @override
  String get commonSourcesTitle => 'Kaynaklar';

  @override
  String get commonNotTherapy =>
      'söz. bir tedavi değildir ve dil ve konuşma terapistinin yerini tutmaz.';
}
