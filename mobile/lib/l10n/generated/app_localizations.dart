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

  /// Title of the baseline assessment screens.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç değerlendirmesi'**
  String get assessmentBaselineTitle;

  /// Spoken step counter of the baseline flow.
  ///
  /// In tr, this message translates to:
  /// **'{current}. adım, toplam {total}'**
  String assessmentStepLabel(int current, int total);

  /// Title of the error note.
  ///
  /// In tr, this message translates to:
  /// **'İşlem tamamlanamadı'**
  String get assessmentErrorTitle;

  /// Small label above the busy heading.
  ///
  /// In tr, this message translates to:
  /// **'Bir an bekle'**
  String get assessmentBusyLabel;

  /// Heading while the microphone or result is prepared.
  ///
  /// In tr, this message translates to:
  /// **'İşlem sürüyor'**
  String get assessmentBusyTitle;

  /// Body while busy.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon ya da sonuç hazırlanıyor.'**
  String get assessmentBusyBody;

  /// Small label above the recording heading.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt alınıyor'**
  String get assessmentRecordingLabel;

  /// Heading while recording.
  ///
  /// In tr, this message translates to:
  /// **'Kendi hızında konuş'**
  String get assessmentRecordingTitle;

  /// Explains the automatic stop.
  ///
  /// In tr, this message translates to:
  /// **'Hazır olduğunda durdur. Kayıt {seconds} saniye sonra kendiliğinden durur.'**
  String assessmentRecordingBody(int seconds);

  /// Small label above the preview heading.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt önizlemesi'**
  String get assessmentPreviewLabel;

  /// Heading of the preview.
  ///
  /// In tr, this message translates to:
  /// **'Ses örneğini dinle'**
  String get assessmentPreviewTitle;

  /// Body of the preview.
  ///
  /// In tr, this message translates to:
  /// **'İstersen kaydını dinle ya da yeniden al. Kaydı saklamak zorunda değilsin.'**
  String get assessmentPreviewBody;

  /// Button that discards the preview recording.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı sil'**
  String get assessmentDiscard;

  /// Title of the preview privacy note.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt ve gizlilik'**
  String get assessmentPrivacyTitle;

  /// Preview privacy when analysis is available.
  ///
  /// In tr, this message translates to:
  /// **'Bu kayda özel onay vermedikçe ses cihazından çıkmaz.'**
  String get assessmentPreviewPrivacyAnalysis;

  /// Preview privacy without analysis.
  ///
  /// In tr, this message translates to:
  /// **'Ses cihazından çıkmaz; örnek sonuç konuşmanı analiz etmez.'**
  String get assessmentPreviewPrivacyLocal;

  /// Preview note when local storage is allowed.
  ///
  /// In tr, this message translates to:
  /// **'Sonucu açtığında kayıt cihazında saklanır.'**
  String get assessmentRetainOn;

  /// Preview note when local storage is off.
  ///
  /// In tr, this message translates to:
  /// **'Saklama izni kapalı; önizlemedeki ses geçicidir.'**
  String get assessmentRetainOff;

  /// Label for the optional baseline recording.
  ///
  /// In tr, this message translates to:
  /// **'İsteğe bağlı'**
  String get assessmentOptionalLabel;

  /// Label for practice recordings and results.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma pratiği'**
  String get assessmentPracticeLabel;

  /// Heading of the baseline intro.
  ///
  /// In tr, this message translates to:
  /// **'Kısa bir ses örneği ver'**
  String get assessmentBaselineIntroTitle;

  /// Body of the baseline intro.
  ///
  /// In tr, this message translates to:
  /// **'İstersen aşağıdaki cümleyi kendi hızında oku. Kayıt vermeden de örnek sonucu görebilirsin.'**
  String get assessmentBaselineIntroBody;

  /// Heading of the practice intro.
  ///
  /// In tr, this message translates to:
  /// **'Kısa bir kayıt al'**
  String get assessmentPracticeIntroTitle;

  /// Body of the practice intro.
  ///
  /// In tr, this message translates to:
  /// **'Kendi hızında oku ya da bir konu hakkında konuş. Hazır hissettiğinde kayda başla.'**
  String get assessmentPracticeIntroBody;

  /// Label of the reading prompt.
  ///
  /// In tr, this message translates to:
  /// **'Okuma örneği'**
  String get assessmentPromptBaselineLabel;

  /// Label of the recording tip.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt ipucu'**
  String get assessmentPromptTipLabel;

  /// Sample sentence to read aloud.
  ///
  /// In tr, this message translates to:
  /// **'“Merhaba, yarın için bir randevu almak istiyorum.”'**
  String get assessmentPromptBaseline;

  /// Encouraging tip before a practice recording.
  ///
  /// In tr, this message translates to:
  /// **'Bir cümleyle başla. Duraklaman sorun değil.'**
  String get assessmentPromptTip;

  /// Title of the pre-recording privacy note.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon ve gizlilik'**
  String get assessmentMicPrivacyTitle;

  /// Pre-recording privacy with analysis.
  ///
  /// In tr, this message translates to:
  /// **'İzin yalnızca kayıt başlatırken istenir. Ses ancak bu kayda özel onayınla analiz için gönderilir.'**
  String get assessmentMicPrivacyAnalysis;

  /// Pre-recording privacy without analysis.
  ///
  /// In tr, this message translates to:
  /// **'İzin yalnızca kayıt başlatırken istenir. Ses cihazında kalır; örnek sonuç konuşmanı analiz etmez.'**
  String get assessmentMicPrivacyLocal;

  /// Button that starts the assessment recording.
  ///
  /// In tr, this message translates to:
  /// **'Kayda başla'**
  String get assessmentStart;

  /// Button that skips the optional baseline recording.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt olmadan devam et'**
  String get assessmentSkip;

  /// Button that asks to analyse the recording.
  ///
  /// In tr, this message translates to:
  /// **'Gerçek analizi seç'**
  String get assessmentRealAnalysis;

  /// Button that shows the fixed example result.
  ///
  /// In tr, this message translates to:
  /// **'Örnek sonucu gör'**
  String get assessmentExampleResult;

  /// Title of the analysis consent dialog.
  ///
  /// In tr, this message translates to:
  /// **'Bu ses kaydı gönderilsin mi?'**
  String get assessmentSendTitle;

  /// Consent text; host is the analysis server.
  ///
  /// In tr, this message translates to:
  /// **'Yalnız bu kayıt, analiz için {host} sunucusuna HTTPS üzerinden gönderilir. Örnek sonuç için ses gönderilmez. Sonuç cihazında saklanır. Kaydın kalıcı olarak saklanması, ayrı ses saklama iznine bağlıdır.'**
  String assessmentSendBody(String host);

  /// Confirm button of the analysis consent dialog.
  ///
  /// In tr, this message translates to:
  /// **'Gönder ve analiz et'**
  String get assessmentSendConfirm;

  /// Error: permission declined.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon izni verilmedi. İstersen tekrar dene.'**
  String get assessmentIssuePermissionDenied;

  /// Error: permission blocked.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon izni kapalı. Kayıt almak için uygulama ya da tarayıcı ayarlarından izin ver.'**
  String get assessmentIssuePermissionBlocked;

  /// Error: no microphone support.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazda ya da tarayıcıda mikrofon kullanılamıyor. Web’de mikrofon için güvenli (https) bağlantı gerekir.'**
  String get assessmentIssueUnsupported;

  /// Error: start failed.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt başlatılamadı. Mikrofonu kontrol edip tekrar dene.'**
  String get assessmentIssueStartFailed;

  /// Error: stop failed.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt tamamlanamadı. Mikrofonu kontrol edip yeniden kaydet.'**
  String get assessmentIssueRecordingFailed;

  /// Error: too short.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt çok kısaydı. Biraz daha uzun kaydet.'**
  String get assessmentIssueTooShort;

  /// Error: discard failed.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt silinemedi. Yeniden dene.'**
  String get assessmentIssueDiscardFailed;

  /// Error: saving the result failed.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç kaydedilemedi. Kaydın cihazında; tekrar dene.'**
  String get assessmentIssueSaveFailed;

  /// Error: draft cleanup failed.
  ///
  /// In tr, this message translates to:
  /// **'Geçici ses kaydı silinemedi. Kaydı silmeyi yeniden dene.'**
  String get assessmentIssueDraftCleanupFailed;

  /// Error: settings cannot be opened.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar açılamadı. Mikrofon iznini cihaz ya da tarayıcı ayarlarından açabilirsin.'**
  String get assessmentIssueSettingsUnavailable;

  /// Analysis error: nothing sent.
  ///
  /// In tr, this message translates to:
  /// **'Ses gönderilmedi. Gerçek analiz için geçerli izin ve bir kayıt gerekli.'**
  String get assessmentAnalysisNotSent;

  /// Analysis error: unreadable.
  ///
  /// In tr, this message translates to:
  /// **'Ses kaydı okunamadı. Yeni bir kayıt alıp tekrar dene.'**
  String get assessmentAnalysisUnreadable;

  /// Analysis error: consent changed.
  ///
  /// In tr, this message translates to:
  /// **'İzin değiştiği için ses gönderilmedi.'**
  String get assessmentAnalysisConsentChanged;

  /// Analysis error: timeout.
  ///
  /// In tr, this message translates to:
  /// **'Analiz zamanında yanıt vermedi. Kaydın cihazında; tekrar deneyebilirsin.'**
  String get assessmentAnalysisTimeout;

  /// Analysis error: invalid reply.
  ///
  /// In tr, this message translates to:
  /// **'Analiz yanıtı doğrulanamadı. Tekrar deneyebilirsin.'**
  String get assessmentAnalysisBadResponse;

  /// Analysis error: unreachable.
  ///
  /// In tr, this message translates to:
  /// **'Analiz hizmetine ulaşılamadı. Bağlantını kontrol edip tekrar dene.'**
  String get assessmentAnalysisUnreachable;

  /// Analysis error: rejected.
  ///
  /// In tr, this message translates to:
  /// **'Analiz hizmeti bu kaydı işleyemedi. Tekrar deneyebilirsin.'**
  String get assessmentAnalysisRejected;

  /// Label above the example result heading.
  ///
  /// In tr, this message translates to:
  /// **'Örnek geri bildirim'**
  String get assessmentExampleLabel;

  /// Heading of the example result.
  ///
  /// In tr, this message translates to:
  /// **'Örnek sonuç'**
  String get assessmentExampleTitle;

  /// Body of the example result.
  ///
  /// In tr, this message translates to:
  /// **'Örnek puanlar sonucun nasıl görüneceğini gösterir. Performansını ölçmez.'**
  String get assessmentExampleBody;

  /// Heading of a real result.
  ///
  /// In tr, this message translates to:
  /// **'Analiz sonucu'**
  String get assessmentResultTitle;

  /// Body of a real result.
  ///
  /// In tr, this message translates to:
  /// **'Bu geri bildirim yalnızca bu ses örneğine aittir.'**
  String get assessmentResultBody;

  /// Title of the example note.
  ///
  /// In tr, this message translates to:
  /// **'Örnek sonuç · konuşman analiz edilmedi'**
  String get assessmentExampleNoteTitle;

  /// Body of the example note.
  ///
  /// In tr, this message translates to:
  /// **'Gösterilen puanlar sabittir; sesin kullanılmadığı için güven düzeyi yoktur.'**
  String get assessmentExampleNoteBody;

  /// Title of the low-confidence note.
  ///
  /// In tr, this message translates to:
  /// **'Güven düzeyi düşük'**
  String get assessmentLowConfidenceTitle;

  /// Body of the low-confidence note.
  ///
  /// In tr, this message translates to:
  /// **'Puan gösterilmiyor. Daha sessiz bir yerde mikrofonu yaklaştır, birkaç cümle söyle ve yeniden dene.'**
  String get assessmentLowConfidenceBody;

  /// Confidence percentage of a real analysis.
  ///
  /// In tr, this message translates to:
  /// **'Analizin güven düzeyi: %{percent}'**
  String assessmentConfidence(int percent);

  /// Label of the example overall score.
  ///
  /// In tr, this message translates to:
  /// **'Örnek puan'**
  String get assessmentScoreExample;

  /// Label of the overall score.
  ///
  /// In tr, this message translates to:
  /// **'Genel puan'**
  String get assessmentScoreOverall;

  /// Rating label.
  ///
  /// In tr, this message translates to:
  /// **'Akıcılık'**
  String get assessmentFluency;

  /// Rating label.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma temposu'**
  String get assessmentPace;

  /// Rating label.
  ///
  /// In tr, this message translates to:
  /// **'Duraklamalar'**
  String get assessmentPauses;

  /// A rating out of one hundred.
  ///
  /// In tr, this message translates to:
  /// **'{rating} / 100'**
  String assessmentRatingOutOf(int rating);

  /// Disclaimer under results.
  ///
  /// In tr, this message translates to:
  /// **'Bu bir pratik geri bildirimidir; seviye tespiti veya tıbbi tanı değildir.'**
  String get assessmentDisclaimer;

  /// Storage note on phones.
  ///
  /// In tr, this message translates to:
  /// **'söz. sonucu ve varsa ses kaydını cihazında saklar. İstediğin zaman ikisini de silebilirsin.'**
  String get assessmentStoredNote;

  /// Storage note on web.
  ///
  /// In tr, this message translates to:
  /// **'söz. sonucu cihazında saklar; ses kaydı bu sekme kapanana kadar tutulur. İstediğin zaman ikisini de silebilirsin.'**
  String get assessmentStoredNoteTab;

  /// Button that deletes a result.
  ///
  /// In tr, this message translates to:
  /// **'Sonucu sil'**
  String get assessmentDeleteResult;

  /// Button that deletes both.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı ve sonucu sil'**
  String get assessmentDeleteRecordingAndResult;

  /// Dialog title.
  ///
  /// In tr, this message translates to:
  /// **'Bu oturum silinsin mi?'**
  String get assessmentDeleteTitle;

  /// Dialog body.
  ///
  /// In tr, this message translates to:
  /// **'Varsa ses kaydı ve bu sonuç cihazından silinir.'**
  String get assessmentDeleteBody;

  /// Spoken label of the deletion progress bar.
  ///
  /// In tr, this message translates to:
  /// **'Oturum siliniyor'**
  String get assessmentDeleting;

  /// Error title.
  ///
  /// In tr, this message translates to:
  /// **'Oturum silinemedi'**
  String get assessmentDeleteFailedTitle;

  /// Error body.
  ///
  /// In tr, this message translates to:
  /// **'Silme işlemini yeniden dene.'**
  String get assessmentDeleteFailedBody;

  /// Button that closes the result.
  ///
  /// In tr, this message translates to:
  /// **'Sonucu kapat'**
  String get assessmentCloseResult;

  /// Name of the "cafe" practice scenario.
  ///
  /// In tr, this message translates to:
  /// **'Kafede sipariş'**
  String get coachScenarioCafeTitle;

  /// One-line description of the "cafe" scenario on its card.
  ///
  /// In tr, this message translates to:
  /// **'İçecek ve atıştırmalık sipariş et, ödemeni yap.'**
  String get coachScenarioCafeBlurb;

  /// Name of the AI partner role in the "cafe" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Barista'**
  String get coachScenarioCafePartner;

  /// Scripted first line spoken by the partner in the "cafe" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba, hoş geldiniz! Ne alırdınız?'**
  String get coachScenarioCafeOpening;

  /// Practice goal for the "cafe" scenario, also sent to the coach as context.
  ///
  /// In tr, this message translates to:
  /// **'Bir içecek ve bir atıştırmalık sipariş et'**
  String get coachScenarioCafeGoal;

  /// Name of the "phone" practice scenario.
  ///
  /// In tr, this message translates to:
  /// **'Telefonla randevu'**
  String get coachScenarioPhoneTitle;

  /// One-line description of the "phone" scenario on its card.
  ///
  /// In tr, this message translates to:
  /// **'Kliniği ara ve uygun bir gün ile saat belirle.'**
  String get coachScenarioPhoneBlurb;

  /// Name of the AI partner role in the "phone" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Resepsiyonist'**
  String get coachScenarioPhonePartner;

  /// Scripted first line spoken by the partner in the "phone" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Alo, iyi günler! Size nasıl yardımcı olabilirim?'**
  String get coachScenarioPhoneOpening;

  /// Practice goal for the "phone" scenario, also sent to the coach as context.
  ///
  /// In tr, this message translates to:
  /// **'Randevu al ve gün ile saati netleştir'**
  String get coachScenarioPhoneGoal;

  /// Name of the "interview" practice scenario.
  ///
  /// In tr, this message translates to:
  /// **'İş görüşmesi'**
  String get coachScenarioInterviewTitle;

  /// One-line description of the "interview" scenario on its card.
  ///
  /// In tr, this message translates to:
  /// **'Kendini tanıt ve deneyimlerini anlat.'**
  String get coachScenarioInterviewBlurb;

  /// Name of the AI partner role in the "interview" scenario.
  ///
  /// In tr, this message translates to:
  /// **'İK uzmanı'**
  String get coachScenarioInterviewPartner;

  /// Scripted first line spoken by the partner in the "interview" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba, hoş geldiniz. Görüşmeye başlayalım mı?'**
  String get coachScenarioInterviewOpening;

  /// Practice goal for the "interview" scenario, also sent to the coach as context.
  ///
  /// In tr, this message translates to:
  /// **'Deneyimini ve motivasyonunu anlat'**
  String get coachScenarioInterviewGoal;

  /// Name of the "introduction" practice scenario.
  ///
  /// In tr, this message translates to:
  /// **'Kendini tanıtma'**
  String get coachScenarioIntroductionTitle;

  /// One-line description of the "introduction" scenario on its card.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bir iş arkadaşıyla tanış.'**
  String get coachScenarioIntroductionBlurb;

  /// Name of the AI partner role in the "introduction" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Yeni iş arkadaşı'**
  String get coachScenarioIntroductionPartner;

  /// Scripted first line spoken by the partner in the "introduction" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba! Ben Deniz, bugün aramıza yeni katıldım. Sen kimsin?'**
  String get coachScenarioIntroductionOpening;

  /// Practice goal for the "introduction" scenario, also sent to the coach as context.
  ///
  /// In tr, this message translates to:
  /// **'Kendini tanıt ve karşındakini tanı'**
  String get coachScenarioIntroductionGoal;

  /// Name of the "directions" practice scenario.
  ///
  /// In tr, this message translates to:
  /// **'Yol tarifi sorma'**
  String get coachScenarioDirectionsTitle;

  /// One-line description of the "directions" scenario on its card.
  ///
  /// In tr, this message translates to:
  /// **'Yoldan geçen birinden adres sor.'**
  String get coachScenarioDirectionsBlurb;

  /// Name of the AI partner role in the "directions" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Yoldan geçen'**
  String get coachScenarioDirectionsPartner;

  /// Scripted first line spoken by the partner in the "directions" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba! Bir şey mi arıyorsunuz?'**
  String get coachScenarioDirectionsOpening;

  /// Practice goal for the "directions" scenario, also sent to the coach as context.
  ///
  /// In tr, this message translates to:
  /// **'Gitmek istediğin yeri sor ve tarifi anla'**
  String get coachScenarioDirectionsGoal;

  /// Name of the "presentation" practice scenario.
  ///
  /// In tr, this message translates to:
  /// **'Sunum sonrası sorular'**
  String get coachScenarioPresentationTitle;

  /// One-line description of the "presentation" scenario on its card.
  ///
  /// In tr, this message translates to:
  /// **'Kısa bir sunumdan sonra dinleyicilerin sorularını yanıtla.'**
  String get coachScenarioPresentationBlurb;

  /// Name of the AI partner role in the "presentation" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Dinleyici'**
  String get coachScenarioPresentationPartner;

  /// Scripted first line spoken by the partner in the "presentation" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Sunum için teşekkürler! Birkaç sorum olacak, olur mu?'**
  String get coachScenarioPresentationOpening;

  /// Practice goal for the "presentation" scenario, also sent to the coach as context.
  ///
  /// In tr, this message translates to:
  /// **'Soruları sakin ve net yanıtla'**
  String get coachScenarioPresentationGoal;

  /// Name of the "doctor" practice scenario.
  ///
  /// In tr, this message translates to:
  /// **'Doktor muayenesi'**
  String get coachScenarioDoctorTitle;

  /// One-line description of the "doctor" scenario on its card.
  ///
  /// In tr, this message translates to:
  /// **'Şikâyetini anlat ve doktorun sorularını yanıtla.'**
  String get coachScenarioDoctorBlurb;

  /// Name of the AI partner role in the "doctor" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Doktor'**
  String get coachScenarioDoctorPartner;

  /// Scripted first line spoken by the partner in the "doctor" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba, buyurun oturun. Sizi dinliyorum, şikâyetiniz nedir?'**
  String get coachScenarioDoctorOpening;

  /// Practice goal for the "doctor" scenario, also sent to the coach as context.
  ///
  /// In tr, this message translates to:
  /// **'Şikâyetini anlat ve soruları yanıtla'**
  String get coachScenarioDoctorGoal;

  /// Name of the "smallTalk" practice scenario.
  ///
  /// In tr, this message translates to:
  /// **'Sohbet'**
  String get coachScenarioSmallTalkTitle;

  /// One-line description of the "smallTalk" scenario on its card.
  ///
  /// In tr, this message translates to:
  /// **'Hafta sonu, hobiler ve filmler hakkında rahat bir sohbet.'**
  String get coachScenarioSmallTalkBlurb;

  /// Name of the AI partner role in the "smallTalk" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Tanıdık'**
  String get coachScenarioSmallTalkPartner;

  /// Scripted first line spoken by the partner in the "smallTalk" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Selam! Uzun zaman oldu, nasılsın?'**
  String get coachScenarioSmallTalkOpening;

  /// Practice goal for the "smallTalk" scenario, also sent to the coach as context.
  ///
  /// In tr, this message translates to:
  /// **'Sohbeti birkaç tur sürdür'**
  String get coachScenarioSmallTalkGoal;

  /// Name of the "shopping" practice scenario.
  ///
  /// In tr, this message translates to:
  /// **'Alışveriş'**
  String get coachScenarioShoppingTitle;

  /// One-line description of the "shopping" scenario on its card.
  ///
  /// In tr, this message translates to:
  /// **'Mağazada ürün sor, beden ve renk seç.'**
  String get coachScenarioShoppingBlurb;

  /// Name of the AI partner role in the "shopping" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Satış danışmanı'**
  String get coachScenarioShoppingPartner;

  /// Scripted first line spoken by the partner in the "shopping" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Hoş geldiniz! Yardımcı olabilir miyim?'**
  String get coachScenarioShoppingOpening;

  /// Practice goal for the "shopping" scenario, also sent to the coach as context.
  ///
  /// In tr, this message translates to:
  /// **'Aradığın ürünü sor ve karar ver'**
  String get coachScenarioShoppingGoal;

  /// Name of the "complaint" practice scenario.
  ///
  /// In tr, this message translates to:
  /// **'Şikâyet etme'**
  String get coachScenarioComplaintTitle;

  /// One-line description of the "complaint" scenario on its card.
  ///
  /// In tr, this message translates to:
  /// **'Kusurlu bir ürün için nazikçe değişim ya da iade iste.'**
  String get coachScenarioComplaintBlurb;

  /// Name of the AI partner role in the "complaint" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Müşteri temsilcisi'**
  String get coachScenarioComplaintPartner;

  /// Scripted first line spoken by the partner in the "complaint" scenario.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba, müşteri hizmetleri. Size nasıl yardımcı olabilirim?'**
  String get coachScenarioComplaintOpening;

  /// Practice goal for the "complaint" scenario, also sent to the coach as context.
  ///
  /// In tr, this message translates to:
  /// **'Sorunu açıkla ve değişim ya da iade iste'**
  String get coachScenarioComplaintGoal;

  /// Title of the Coach tab.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma koçu'**
  String get coachTabTitle;

  /// Subtitle under the Coach tab title.
  ///
  /// In tr, this message translates to:
  /// **'Gerçek konuşmalara yapay zekâ destekli bir partnerle hazırlan. Acele yok, sen hazır olunca yaz.'**
  String get coachTabSubtitle;

  /// Section header above the scenario cards.
  ///
  /// In tr, this message translates to:
  /// **'Bir senaryo seç'**
  String get coachPickScenario;

  /// Title of the open conversation card.
  ///
  /// In tr, this message translates to:
  /// **'Serbest sohbet'**
  String get coachFreeChatTitle;

  /// Description of the free chat card.
  ///
  /// In tr, this message translates to:
  /// **'Günün, hobilerin ya da aklına gelen herhangi bir hafif konu hakkında konuş.'**
  String get coachFreeChatBlurb;

  /// Name of the partner in free chat.
  ///
  /// In tr, this message translates to:
  /// **'Koç'**
  String get coachFreeChatPartner;

  /// Scripted first line of free chat.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba! Bugün nasıl geçiyor? İstediğin bir şeyden bahsedebilirsin.'**
  String get coachFreeChatOpening;

  /// Difficulty chip for easy scenarios.
  ///
  /// In tr, this message translates to:
  /// **'Kolay'**
  String get coachDifficultyEasy;

  /// Difficulty chip for medium scenarios.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get coachDifficultyMedium;

  /// Difficulty chip for hard scenarios.
  ///
  /// In tr, this message translates to:
  /// **'Zor'**
  String get coachDifficultyHard;

  /// Accessibility label for a difficulty chip.
  ///
  /// In tr, this message translates to:
  /// **'Zorluk: {level}'**
  String coachDifficultyLabel(String level);

  /// Label stating that partner replies are written by AI.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ tarafından üretildi'**
  String get coachAiLabel;

  /// Badge for a reply written by the Grok model.
  ///
  /// In tr, this message translates to:
  /// **'Grok'**
  String get coachSourceGrok;

  /// Title of the status card when the user allowed AI replies.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ açık'**
  String get coachAiStatusOnTitle;

  /// Body of the status card when AI is on.
  ///
  /// In tr, this message translates to:
  /// **'Mesajların ve sesli mesajların yanıt üretmek için söz. sunucusuna ve xAI\'a (Grok) gönderilir.'**
  String get coachAiStatusOnBody;

  /// Title of the status card when AI is off.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ kapalı'**
  String get coachAiStatusOffTitle;

  /// Body of the status card when AI is off.
  ///
  /// In tr, this message translates to:
  /// **'Koç yanıt verebilmek için yapay zekâya ihtiyaç duyar. Hiçbir şey cihazından çıkmıyor; istersen izin verebilirsin.'**
  String get coachAiStatusOffBody;

  /// Title of the status card before the user decided.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ partneri'**
  String get coachAiStatusUndecidedTitle;

  /// Body of the status card before the user decided.
  ///
  /// In tr, this message translates to:
  /// **'İlk mesajından önce nasıl çalıştığını anlatıp iznini soracağız.'**
  String get coachAiStatusUndecidedBody;

  /// Button that opens the AI consent sheet.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ ayarları'**
  String get coachAiManage;

  /// Tooltip of the back button in the chat room.
  ///
  /// In tr, this message translates to:
  /// **'Senaryolara dön'**
  String get coachBack;

  /// Tooltip of the overflow menu in the chat room.
  ///
  /// In tr, this message translates to:
  /// **'Daha fazla'**
  String get coachMenu;

  /// Speaker label for the user.
  ///
  /// In tr, this message translates to:
  /// **'Sen'**
  String get coachYou;

  /// Accessibility label of a user message.
  ///
  /// In tr, this message translates to:
  /// **'Sen: {text}'**
  String coachBubbleYouSays(String text);

  /// Accessibility label of a partner message.
  ///
  /// In tr, this message translates to:
  /// **'{name}: {text}'**
  String coachBubblePartnerSays(String name, String text);

  /// Typing indicator text.
  ///
  /// In tr, this message translates to:
  /// **'{name} yazıyor…'**
  String coachPartnerTyping(String name);

  /// Label of the message text field.
  ///
  /// In tr, this message translates to:
  /// **'Yanıtın'**
  String get coachInputLabel;

  /// Hint inside the message text field.
  ///
  /// In tr, this message translates to:
  /// **'Yazmadan önce yüksek sesle söyle…'**
  String get coachInputHint;

  /// Tooltip of the send button.
  ///
  /// In tr, this message translates to:
  /// **'Gönder'**
  String get coachSend;

  /// Character counter of the message field.
  ///
  /// In tr, this message translates to:
  /// **'{count}/{max}'**
  String coachCharCount(int count, int max);

  /// Tip shown before the first reply.
  ///
  /// In tr, this message translates to:
  /// **'İpucu: yanıtını önce sesli söyle, sonra yaz. Asıl pratik konuşmak.'**
  String get coachSpeakAloudTip;

  /// Chip showing the technique the user is practising.
  ///
  /// In tr, this message translates to:
  /// **'Odak: {focus}'**
  String coachFocusChipLabel(String focus);

  /// Chip text when no technique focus is chosen.
  ///
  /// In tr, this message translates to:
  /// **'Odak seç'**
  String get coachFocusChipNone;

  /// Title of the technique focus picker.
  ///
  /// In tr, this message translates to:
  /// **'Hangi tekniğe odaklanmak istersin?'**
  String get coachFocusPickerTitle;

  /// Option to practise without a technique focus.
  ///
  /// In tr, this message translates to:
  /// **'Odak yok'**
  String get coachFocusNone;

  /// Technique focus option.
  ///
  /// In tr, this message translates to:
  /// **'İlk sözcüklerde yumuşak başlangıç'**
  String get coachFocusEasyOnset;

  /// Technique focus option.
  ///
  /// In tr, this message translates to:
  /// **'Yavaş ve rahat tempo'**
  String get coachFocusSlowPace;

  /// Technique focus option.
  ///
  /// In tr, this message translates to:
  /// **'Cümleler arasında duraklama'**
  String get coachFocusPausing;

  /// Technique focus option.
  ///
  /// In tr, this message translates to:
  /// **'Hafif temas'**
  String get coachFocusLightContact;

  /// Menu item that restarts the conversation.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmayı temizle'**
  String get coachClear;

  /// Title of the clear confirmation dialog.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma temizlensin mi?'**
  String get coachClearTitle;

  /// Body of the clear confirmation dialog.
  ///
  /// In tr, this message translates to:
  /// **'Mesajlar silinir ve konuşma baştan başlar.'**
  String get coachClearBody;

  /// Menu item that ends and saves the session.
  ///
  /// In tr, this message translates to:
  /// **'Oturumu bitir'**
  String get coachFinishSession;

  /// Title of the finish dialog.
  ///
  /// In tr, this message translates to:
  /// **'Oturum bitsin mi?'**
  String get coachFinishTitle;

  /// Body of the finish dialog.
  ///
  /// In tr, this message translates to:
  /// **'Pratik süren ilerlemene kaydedilir.'**
  String get coachFinishBody;

  /// Confirm button of the finish dialog.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet ve bitir'**
  String get coachFinishSave;

  /// Discard button of the finish dialog.
  ///
  /// In tr, this message translates to:
  /// **'Kaydetmeden çık'**
  String get coachFinishDiscard;

  /// Button that keeps the session open.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get coachKeepGoing;

  /// Snackbar after saving a session.
  ///
  /// In tr, this message translates to:
  /// **'Oturum kaydedildi. Güzel çalışma!'**
  String get coachSessionSaved;

  /// Snackbar when saving a session failed.
  ///
  /// In tr, this message translates to:
  /// **'Oturum kaydedilemedi. Tekrar dene.'**
  String get coachSessionSaveFailed;

  /// Friendly message for a network failure.
  ///
  /// In tr, this message translates to:
  /// **'Koça ulaşılamadı. Bağlantını kontrol edip tekrar dene.'**
  String get coachErrorNetwork;

  /// Message when the server rate-limited the request.
  ///
  /// In tr, this message translates to:
  /// **'Çok hızlı gidiyoruz. {seconds} sn sonra tekrar dene.'**
  String coachErrorRateLimited(int seconds);

  /// Message when the server rejected the request.
  ///
  /// In tr, this message translates to:
  /// **'Bu mesaj gönderilemedi. Daha kısa yazıp tekrar dene.'**
  String get coachErrorInvalid;

  /// Fixed supportive reply shown when a message suggests self-harm; no AI is involved.
  ///
  /// In tr, this message translates to:
  /// **'Bunu paylaştığın için teşekkürler. Çok zor bir şey yaşıyor olabilirsin ve bununla yalnız kalmak zorunda değilsin. Bu uygulama acil destek veremez. Kendine zarar verme riskin varsa ya da güvende değilsen hemen 112\'yi ara; Türkiye dışındaysan yerel acil numaranı ara. Mümkünse şimdi güvendiğin birine ulaş.'**
  String get coachCrisisReply;

  /// Title of the crisis information card.
  ///
  /// In tr, this message translates to:
  /// **'Destek için'**
  String get coachCrisisCardTitle;

  /// Body of the crisis information card.
  ///
  /// In tr, this message translates to:
  /// **'Acil durumda 112\'yi ara. Türkiye dışındaysan yerel acil numaranı ara.'**
  String get coachCrisisCardBody;

  /// Title of the AI consent sheet.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ partneriyle pratik'**
  String get coachConsentTitle;

  /// Intro of the AI consent sheet.
  ///
  /// In tr, this message translates to:
  /// **'Koç, söylediklerine ve yazdıklarına göre cevap veren gerçek bir yapay zekâ modelidir. Kullanmadan önce bilmen gerekenler:'**
  String get coachConsentIntro;

  /// Consent bullet about the data sent.
  ///
  /// In tr, this message translates to:
  /// **'Neler gönderilir: yazdığın mesajlar ve seçtiğin senaryo. Sesli mesaj gönderirsen ses kaydın yazıya çevrilmek üzere, koçun yanıtını sesli dinlersen yanıt metni de sese çevrilmek üzere gönderilir.'**
  String get coachConsentSent;

  /// Consent bullet about recipients.
  ///
  /// In tr, this message translates to:
  /// **'Kime gönderilir: söz. sunucusu ve yanıtı yazan, sesi yazıya ve yazıyı sese çeviren xAI.'**
  String get coachConsentRecipient;

  /// Consent bullet about storage.
  ///
  /// In tr, this message translates to:
  /// **'söz. yazdıklarını ve ses kayıtlarını saklamaz. Konuşma yalnızca bu ekran açıkken cihazında durur.'**
  String get coachConsentStorage;

  /// Consent bullet about personal data.
  ///
  /// In tr, this message translates to:
  /// **'Kişisel bilgilerini paylaşma: gerçek adını, adresini, telefonunu, kimlik ya da sağlık bilgilerini yazma.'**
  String get coachConsentPersonal;

  /// Consent bullet about AI mistakes.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ yanılabilir ve yanlış ya da garip şeyler söyleyebilir.'**
  String get coachConsentMistakes;

  /// Consent bullet about therapy.
  ///
  /// In tr, this message translates to:
  /// **'Bu bir terapi değildir ve dil ve konuşma terapistinin yerini tutmaz.'**
  String get coachConsentNotTherapy;

  /// Primary button of the consent sheet.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâya izin ver'**
  String get coachConsentAllow;

  /// Secondary button of the consent sheet.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi değil'**
  String get coachConsentDecline;

  /// Button that withdraws AI consent.
  ///
  /// In tr, this message translates to:
  /// **'İznimi geri çek'**
  String get coachConsentWithdraw;

  /// Note about the offline alternative.
  ///
  /// In tr, this message translates to:
  /// **'İzin vermezsen koçla sohbet kapalı kalır; Pratik bölümündeki diğer egzersizler çalışmaya devam eder.'**
  String get coachConsentOfflineNote;

  /// Note shown when consent is already granted.
  ///
  /// In tr, this message translates to:
  /// **'Şu an izin verilmiş durumda. İstediğin zaman geri çekebilirsin.'**
  String get coachConsentGrantedNote;

  /// Error when persisting the consent choice failed.
  ///
  /// In tr, this message translates to:
  /// **'Tercihin kaydedilemedi. Tekrar dene.'**
  String get coachConsentSaveFailed;

  /// Goal line at the top of the role-play exercise.
  ///
  /// In tr, this message translates to:
  /// **'Hedef: {goal}'**
  String coachRoleplayGoal(String goal);

  /// Accessibility label of the turn progress dots.
  ///
  /// In tr, this message translates to:
  /// **'{done}/{total}. tur'**
  String coachRoleplayTurnProgress(int done, int total);

  /// Title of the role-play wrap-up card.
  ///
  /// In tr, this message translates to:
  /// **'Harika iş çıkardın!'**
  String get coachRoleplayWrapTitle;

  /// Summary on the role-play wrap-up card.
  ///
  /// In tr, this message translates to:
  /// **'{count} turluk bir konuşmayı tamamladın.'**
  String coachRoleplayWrapSummary(int count);

  /// Heading of the positives list.
  ///
  /// In tr, this message translates to:
  /// **'İyi giden şeyler'**
  String get coachRoleplayWrapWell;

  /// Positive point 1.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmayı baştan sona sürdürdün.'**
  String get coachRoleplayWrapWell1;

  /// Positive point 2.
  ///
  /// In tr, this message translates to:
  /// **'Gerçek bir durumu güvenli ortamda prova ettin.'**
  String get coachRoleplayWrapWell2;

  /// Positive point 3.
  ///
  /// In tr, this message translates to:
  /// **'Her turda kendi hızında ilerledin.'**
  String get coachRoleplayWrapWell3;

  /// Reminder of the technique after the role-play.
  ///
  /// In tr, this message translates to:
  /// **'Teknik hatırlatması: {focus}'**
  String coachRoleplayWrapReminder(String focus);

  /// Closing encouragement.
  ///
  /// In tr, this message translates to:
  /// **'Bir dahaki sefere bunu gerçek bir konuşmada da dene.'**
  String get coachRoleplayWrapNext;

  /// Button on the wrap-up card.
  ///
  /// In tr, this message translates to:
  /// **'Egzersizi bitir'**
  String get coachRoleplayFinish;

  /// Fallback text when a scene image is missing.
  ///
  /// In tr, this message translates to:
  /// **'Resim yüklenemedi'**
  String get coachPictureImageFallback;

  /// Counter of the prompt carousel.
  ///
  /// In tr, this message translates to:
  /// **'Soru {current}/{total}'**
  String coachPicturePromptCounter(int current, int total);

  /// Carousel previous button tooltip.
  ///
  /// In tr, this message translates to:
  /// **'Önceki soru'**
  String get coachPicturePrev;

  /// Carousel next button tooltip.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki soru'**
  String get coachPictureNext;

  /// Badge on a prompt written by the coach.
  ///
  /// In tr, this message translates to:
  /// **'Koçtan yeni soru'**
  String get coachPictureAiBadge;

  /// Button that requests new picture questions.
  ///
  /// In tr, this message translates to:
  /// **'Koçtan yeni sorular iste'**
  String get coachPictureAsk;

  /// Loading text while questions are generated.
  ///
  /// In tr, this message translates to:
  /// **'Koç sorular hazırlıyor…'**
  String get coachPictureAsking;

  /// Status after questions were added.
  ///
  /// In tr, this message translates to:
  /// **'Yeni sorular eklendi. Kaydırarak bak.'**
  String get coachPictureAsked;

  /// Shown when the extra-question limit is reached.
  ///
  /// In tr, this message translates to:
  /// **'Yeterince soru var. Önce bunları konuş!'**
  String get coachPictureAskLimit;

  /// Accessibility label of the timer.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma süresi {time}'**
  String coachPictureTimerLabel(String time);

  /// Speaking target below the timer.
  ///
  /// In tr, this message translates to:
  /// **'Hedef: {seconds} sn'**
  String coachPictureTarget(int seconds);

  /// Button that starts the timer.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmaya başla'**
  String get coachPictureStart;

  /// Button that pauses the timer.
  ///
  /// In tr, this message translates to:
  /// **'Duraklat'**
  String get coachPicturePause;

  /// Button that resumes the timer.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get coachPictureResume;

  /// Button that resets the timer.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırla'**
  String get coachPictureReset;

  /// Message once the speaking target is reached.
  ///
  /// In tr, this message translates to:
  /// **'Hedefe ulaştın! Hazır olduğunda bitirebilirsin.'**
  String get coachPictureReached;

  /// Button that finishes the picture exercise.
  ///
  /// In tr, this message translates to:
  /// **'Egzersizi bitir'**
  String get coachPictureFinish;

  /// Title of the early-finish dialog.
  ///
  /// In tr, this message translates to:
  /// **'Hedef süreye ulaşmadın'**
  String get coachPictureEarlyTitle;

  /// Body of the early-finish dialog.
  ///
  /// In tr, this message translates to:
  /// **'Biraz daha konuşmak ister misin, yoksa şimdi bitirelim mi?'**
  String get coachPictureEarlyBody;

  /// Confirm button of the early-finish dialog.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi bitir'**
  String get coachPictureEarlyFinish;

  /// Cancel button of the early-finish dialog.
  ///
  /// In tr, this message translates to:
  /// **'Biraz daha konuş'**
  String get coachPictureEarlyContinue;

  /// Instruction above the timer.
  ///
  /// In tr, this message translates to:
  /// **'Resmi dikkatle incele, sonra yüksek sesle anlat. Kaydetmek istersen aşağıdaki kaydı kullan.'**
  String get coachPictureHint;

  /// Message when the AI service could not produce a reply.
  ///
  /// In tr, this message translates to:
  /// **'Yapay zekâ şu an yanıt veremiyor. Biraz sonra tekrar dene.'**
  String get coachErrorUnavailable;

  /// Message when the user has not allowed AI replies.
  ///
  /// In tr, this message translates to:
  /// **'Koçun yanıt verebilmesi için yapay zekâya izin vermen gerekiyor.'**
  String get coachErrorConsentRequired;

  /// Tooltip of the microphone button that records a voice message.
  ///
  /// In tr, this message translates to:
  /// **'Sesli mesaj kaydet'**
  String get coachVoiceStart;

  /// Button that stops recording and sends the voice message.
  ///
  /// In tr, this message translates to:
  /// **'Durdur ve gönder'**
  String get coachVoiceStop;

  /// Status while the browser or device asks for microphone permission.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon izni bekleniyor…'**
  String get coachVoiceRequesting;

  /// Status while recording, with the elapsed time.
  ///
  /// In tr, this message translates to:
  /// **'Dinliyorum… {time}'**
  String coachVoiceRecording(String time);

  /// Status while the recording is converted to text.
  ///
  /// In tr, this message translates to:
  /// **'Sesin yazıya çevriliyor…'**
  String get coachVoiceTranscribing;

  /// Toggle: read the coach's replies aloud after a voice message.
  ///
  /// In tr, this message translates to:
  /// **'Yanıtları sesli oku'**
  String get coachVoiceRepliesAloud;

  /// Button under a reply that reads it aloud.
  ///
  /// In tr, this message translates to:
  /// **'Dinle'**
  String get coachVoiceListen;

  /// Button that stops the spoken reply.
  ///
  /// In tr, this message translates to:
  /// **'Durdur'**
  String get coachVoiceStopListening;

  /// Status while the spoken reply is being prepared.
  ///
  /// In tr, this message translates to:
  /// **'Ses hazırlanıyor…'**
  String get coachVoiceSpeechLoading;

  /// Status while the spoken reply plays.
  ///
  /// In tr, this message translates to:
  /// **'Koç konuşuyor…'**
  String get coachVoiceSpeaking;

  /// Shown when microphone permission was refused.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon izni verilmedi. Sesli mesaj için izin ver ya da yazarak devam et.'**
  String get coachVoiceMicDenied;

  /// Shown when microphone permission is blocked.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon engellenmiş. Tarayıcı ya da cihaz ayarlarından izin verip tekrar dene.'**
  String get coachVoiceMicBlocked;

  /// Shown when this browser or device cannot record.
  ///
  /// In tr, this message translates to:
  /// **'Bu tarayıcıda mikrofon kullanılamıyor. Güvenli (https) bir bağlantı ve mikrofon izni gerekir.'**
  String get coachVoiceMicUnsupported;

  /// Shown when recording failed to start or ended without audio.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt başlatılamadı. Mikrofonunu kontrol edip tekrar dene.'**
  String get coachVoiceMicFailed;

  /// Shown when the recording was too short to send.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt çok kısaydı. Düğmeye basıp biraz daha konuş.'**
  String get coachVoiceTooShort;

  /// Shown when no speech could be recognised in the recording.
  ///
  /// In tr, this message translates to:
  /// **'Seni duyamadım. Mikrofona biraz daha yaklaşıp tekrar dene.'**
  String get coachVoiceNoSpeech;

  /// Shown when the shared coach budget or minute ceiling is used up.
  ///
  /// In tr, this message translates to:
  /// **'Koç şu an meşgul. {seconds} sn sonra tekrar dene.'**
  String coachErrorBusy(int seconds);

  /// Shown when the anonymous session could not be refreshed.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı kısa bir an koptu. Tekrar dene.'**
  String get coachErrorSession;

  /// Title of the structured session-review card on Progress. Distinct from the situation notes.
  ///
  /// In tr, this message translates to:
  /// **'Koç notları'**
  String get coachSessionNotesTitle;

  /// Opens the list of earlier session notes.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş'**
  String get coachSessionNotesHistory;

  /// Label above the next practice steps in a session note.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki adım'**
  String get coachSessionNotesNext;

  /// Title of the latest next-step card on the coach home.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki adım'**
  String get coachNextStepsTitle;

  /// Name of the easy-onset technique.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak başlangıç'**
  String get coachTechniqueEasyOnset;

  /// Name of the light-contact technique.
  ///
  /// In tr, this message translates to:
  /// **'Hafif dokunuş'**
  String get coachTechniqueLightContact;

  /// Name of continuous voicing.
  ///
  /// In tr, this message translates to:
  /// **'Sürekli ses'**
  String get coachTechniqueContinuousVoicing;

  /// Name of prolonged speech.
  ///
  /// In tr, this message translates to:
  /// **'Uzatılmış konuşma'**
  String get coachTechniqueProlongedSpeech;

  /// Name of pausing.
  ///
  /// In tr, this message translates to:
  /// **'Duraklama'**
  String get coachTechniquePausing;

  /// Name of rate control.
  ///
  /// In tr, this message translates to:
  /// **'Hız ayarı'**
  String get coachTechniqueRateControl;

  /// Name of cancellation.
  ///
  /// In tr, this message translates to:
  /// **'Düzeltme'**
  String get coachTechniqueCancellation;

  /// Name of a pull-out.
  ///
  /// In tr, this message translates to:
  /// **'Bloktan sıyrılma'**
  String get coachTechniquePullOut;

  /// Name of a preparatory set.
  ///
  /// In tr, this message translates to:
  /// **'Hazırlık'**
  String get coachTechniquePreparatorySet;

  /// Name of voluntary stuttering.
  ///
  /// In tr, this message translates to:
  /// **'Gönüllü kekeleme'**
  String get coachTechniqueVoluntaryStuttering;

  /// Name of desensitization.
  ///
  /// In tr, this message translates to:
  /// **'Duyarsızlaşma'**
  String get coachTechniqueDesensitization;

  /// Name of self-disclosure.
  ///
  /// In tr, this message translates to:
  /// **'Kendini açma'**
  String get coachTechniqueSelfDisclosure;

  /// Name of cognitive restructuring.
  ///
  /// In tr, this message translates to:
  /// **'Düşünceyi yeniden kurma'**
  String get coachTechniqueCognitiveRestructuring;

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

  /// Status while today's plan is loading.
  ///
  /// In tr, this message translates to:
  /// **'Plan hazırlanıyor.'**
  String get engagementPlanLoading;

  /// Error shown when engagement data cannot be read.
  ///
  /// In tr, this message translates to:
  /// **'Plan okunamadı. Pratiğin duruyor.'**
  String get engagementPlanError;

  /// Button that retries loading the engagement plan.
  ///
  /// In tr, this message translates to:
  /// **'Planı yenile'**
  String get engagementPlanRetry;

  /// Closes today's plan into a corner chip.
  ///
  /// In tr, this message translates to:
  /// **'Planı kapat'**
  String get engagementPlanClose;

  /// Short label on the collapsed daily-plan chip.
  ///
  /// In tr, this message translates to:
  /// **'Plan'**
  String get engagementPlanChip;

  /// Screen reader label when the collapsed plan still needs attention.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün planı kapalı. Günlük pay duruyor.'**
  String get engagementPlanChipWarning;

  /// Heading of the daily plan card on the journey.
  ///
  /// In tr, this message translates to:
  /// **'Bugünün planı'**
  String get engagementTodayTitle;

  /// Short today-versus-daily-share label.
  ///
  /// In tr, this message translates to:
  /// **'{done} / {goal} dk'**
  String engagementDoseLabel(int done, int goal);

  /// Screen reader label for today's practice dose.
  ///
  /// In tr, this message translates to:
  /// **'Bugün {done} dakika, günlük pay {goal} dakika.'**
  String engagementDoseSemantics(int done, int goal);

  /// Shown when today's minutes reach the daily share.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü pay tamam. Bu kadar yeter.'**
  String get engagementDoseMet;

  /// Names the exercise the plan suggests.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki: {title}'**
  String engagementNextExercise(String title);

  /// Shown when the plan suggests replaying a finished level.
  ///
  /// In tr, this message translates to:
  /// **'Açık seviyelerin hepsi tamam. Tekrar etmek beceriyi sıcak tutar.'**
  String get engagementJourneyReplay;

  /// Shown when the catalog has no exercise to suggest.
  ///
  /// In tr, this message translates to:
  /// **'Haritada açık bir egzersiz yok.'**
  String get engagementNoExercise;

  /// Button that opens the suggested exercise.
  ///
  /// In tr, this message translates to:
  /// **'Bu adıma geç'**
  String get engagementOpenPractice;

  /// Button label when the streak has paused and a gentle restart is offered.
  ///
  /// In tr, this message translates to:
  /// **'Kısa bir başlangıç'**
  String get engagementRestartAction;

  /// Supportive line when a streak has ended.
  ///
  /// In tr, this message translates to:
  /// **'Kısa bir seans, yeniden başlamanın nazik yolu.'**
  String get engagementGentleRestart;

  /// How many streak freezes are banked.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 seri koruması hazır} other{{count} seri koruması hazır}}'**
  String engagementFreezeReady(int count);

  /// Shown when a freeze kept the streak across one missed day.
  ///
  /// In tr, this message translates to:
  /// **'Dünkü boşluğu bir koruma kapattı. Serin duruyor.'**
  String get engagementFreezeUsed;

  /// Heading after three or more days away.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar hoş geldin'**
  String get engagementWelcomeTitle;

  /// Welcome-back message with no guilt.
  ///
  /// In tr, this message translates to:
  /// **'Ara vermek bu yolun parçası. Birkaç dakika fazlasıyla yeter.'**
  String get engagementWelcomeBody;

  /// Dismisses the welcome-back note.
  ///
  /// In tr, this message translates to:
  /// **'Tamam, buradayım'**
  String get engagementWelcomeDismiss;

  /// Suggests one coach role-play scenario.
  ///
  /// In tr, this message translates to:
  /// **'Koç fikri: {scenario}'**
  String engagementCoachSuggestion(String scenario);

  /// Screen reader label for the explorer rank.
  ///
  /// In tr, this message translates to:
  /// **'Rütbe: {name}'**
  String engagementRankSemantics(String name);

  /// XP remaining until the next rank.
  ///
  /// In tr, this message translates to:
  /// **'{name} için {xp} XP'**
  String engagementRankNext(String name, int xp);

  /// Shown at the top explorer rank.
  ///
  /// In tr, this message translates to:
  /// **'En yüksek rütbe. Sende kalır.'**
  String get engagementRankMax;

  /// Heading of the rank card on the progress screen.
  ///
  /// In tr, this message translates to:
  /// **'Rütbe'**
  String get engagementRankHeading;

  /// Explorer rank at the start.
  ///
  /// In tr, this message translates to:
  /// **'Yıldız tozu'**
  String get engagementRankStardust;

  /// Explorer rank after the first XP threshold.
  ///
  /// In tr, this message translates to:
  /// **'Gözlemci'**
  String get engagementRankObserver;

  /// Explorer rank.
  ///
  /// In tr, this message translates to:
  /// **'İzci'**
  String get engagementRankScout;

  /// Explorer rank.
  ///
  /// In tr, this message translates to:
  /// **'Yol bulan'**
  String get engagementRankWayfinder;

  /// Explorer rank.
  ///
  /// In tr, this message translates to:
  /// **'Pilot'**
  String get engagementRankPilot;

  /// Explorer rank.
  ///
  /// In tr, this message translates to:
  /// **'Kaptan'**
  String get engagementRankCaptain;

  /// Explorer rank.
  ///
  /// In tr, this message translates to:
  /// **'Kaşif'**
  String get engagementRankExplorer;

  /// Explorer rank.
  ///
  /// In tr, this message translates to:
  /// **'Yolcu'**
  String get engagementRankVoyager;

  /// Explorer rank.
  ///
  /// In tr, this message translates to:
  /// **'Takımyıldız'**
  String get engagementRankConstellation;

  /// Highest explorer rank.
  ///
  /// In tr, this message translates to:
  /// **'Işık yılı'**
  String get engagementRankLightyear;

  /// Heading of the badge collection.
  ///
  /// In tr, this message translates to:
  /// **'Rozetler'**
  String get engagementBadgeHeading;

  /// How many badges are unlocked.
  ///
  /// In tr, this message translates to:
  /// **'{unlocked} / {total}'**
  String engagementBadgeProgress(int unlocked, int total);

  /// Screen reader label for a locked badge.
  ///
  /// In tr, this message translates to:
  /// **'{title}. Henüz değil. {body}'**
  String engagementBadgeLocked(String title, String body);

  /// Screen reader label for an unlocked badge.
  ///
  /// In tr, this message translates to:
  /// **'{title}. Açıldı. {body}'**
  String engagementBadgeUnlocked(String title, String body);

  /// Badge title for the first finished exercise.
  ///
  /// In tr, this message translates to:
  /// **'İlk adım'**
  String get engagementBadgeFirstSessionTitle;

  /// Badge description for the first finished exercise.
  ///
  /// In tr, this message translates to:
  /// **'İlk egzersizi bitirdin. Yolculuk başladı.'**
  String get engagementBadgeFirstSessionBody;

  /// Badge title for the first saved recording.
  ///
  /// In tr, this message translates to:
  /// **'İlk kayıt'**
  String get engagementBadgeFirstRecordingTitle;

  /// Badge description for the first recording.
  ///
  /// In tr, this message translates to:
  /// **'Sesini kaydettin. Dinlemek, yargılamak değil fark etmektir.'**
  String get engagementBadgeFirstRecordingBody;

  /// Badge title for the first completed fear-ladder step.
  ///
  /// In tr, this message translates to:
  /// **'İlk gerçek adım'**
  String get engagementBadgeFirstRealWorldTitle;

  /// Badge description for the first fear-ladder step.
  ///
  /// In tr, this message translates to:
  /// **'Korku merdiveninde gerçek bir adımı işaretledin.'**
  String get engagementBadgeFirstRealWorldBody;

  /// Badge title for a seven-day practice run.
  ///
  /// In tr, this message translates to:
  /// **'Yedi gün'**
  String get engagementBadgeWeekStreakTitle;

  /// Badge description for a seven-day run.
  ///
  /// In tr, this message translates to:
  /// **'Yedi gün pratik. Ara günler de bu yolun parçası.'**
  String get engagementBadgeWeekStreakBody;

  /// Badge title for a thirty-day practice run.
  ///
  /// In tr, this message translates to:
  /// **'Otuz gün'**
  String get engagementBadgeMonthStreakTitle;

  /// Badge description for a thirty-day run.
  ///
  /// In tr, this message translates to:
  /// **'Otuz gün. Bu, hız değil devamlılık.'**
  String get engagementBadgeMonthStreakBody;

  /// Badge title for completing one galaxy.
  ///
  /// In tr, this message translates to:
  /// **'İlk galaksi'**
  String get engagementBadgeFirstGalaxyTitle;

  /// Badge description for the first finished galaxy.
  ///
  /// In tr, this message translates to:
  /// **'Bir galaksinin bütün seviyeleri tamam.'**
  String get engagementBadgeFirstGalaxyBody;

  /// Badge title for completing three galaxies.
  ///
  /// In tr, this message translates to:
  /// **'Üç galaksi'**
  String get engagementBadgeThreeGalaxiesTitle;

  /// Badge description for three finished galaxies.
  ///
  /// In tr, this message translates to:
  /// **'Üç galaksi bitti. Harita genişliyor.'**
  String get engagementBadgeThreeGalaxiesBody;

  /// Badge title for finishing half the levels.
  ///
  /// In tr, this message translates to:
  /// **'Yolun yarısı'**
  String get engagementBadgeHalfwayJourneyTitle;

  /// Badge description for the halfway mark.
  ///
  /// In tr, this message translates to:
  /// **'Seviyelerin yarısı geride. Kalanı da kendi hızında.'**
  String get engagementBadgeHalfwayJourneyBody;

  /// Badge title for the first saved coach session.
  ///
  /// In tr, this message translates to:
  /// **'İlk koç sahnesi'**
  String get engagementBadgeFirstCoachTitle;

  /// Badge description for the first coach session.
  ///
  /// In tr, this message translates to:
  /// **'Koçla ilk sahneyi denedin.'**
  String get engagementBadgeFirstCoachBody;

  /// Badge title for the first thought record.
  ///
  /// In tr, this message translates to:
  /// **'İlk düşünce kaydı'**
  String get engagementBadgeFirstThoughtTitle;

  /// Badge description for the first thought record.
  ///
  /// In tr, this message translates to:
  /// **'Bir düşünce kaydı tuttun. Düşünce, gerçek değil.'**
  String get engagementBadgeFirstThoughtBody;

  /// Badge title for ten voluntary-stuttering reps.
  ///
  /// In tr, this message translates to:
  /// **'On gönüllü tekrar'**
  String get engagementBadgeVoluntaryRepsTitle;

  /// Badge description for voluntary stuttering reps.
  ///
  /// In tr, this message translates to:
  /// **'On gönüllü kekemelik tekrarı. Kontrol sende.'**
  String get engagementBadgeVoluntaryRepsBody;

  /// Badge title for ten finished exercises.
  ///
  /// In tr, this message translates to:
  /// **'On egzersiz'**
  String get engagementBadgeTenSessionsTitle;

  /// Badge description for ten exercises.
  ///
  /// In tr, this message translates to:
  /// **'On egzersiz. Kısa tekrarlar beceriyi yerleştirir.'**
  String get engagementBadgeTenSessionsBody;

  /// Badge title for sixty minutes of practice.
  ///
  /// In tr, this message translates to:
  /// **'Bir saat'**
  String get engagementBadgeHourOfPracticeTitle;

  /// Badge description for one hour of practice.
  ///
  /// In tr, this message translates to:
  /// **'Toplam bir saat. Dakikalar birikti.'**
  String get engagementBadgeHourOfPracticeBody;

  /// Badge title for practising again after a pause.
  ///
  /// In tr, this message translates to:
  /// **'Geri dönüş'**
  String get engagementBadgeComebackTitle;

  /// Badge description for returning after a gap.
  ///
  /// In tr, this message translates to:
  /// **'Ara verdin ve döndün. Dönmek yeter.'**
  String get engagementBadgeComebackBody;

  /// Badge title for earning three stars on a level.
  ///
  /// In tr, this message translates to:
  /// **'Üç yıldız'**
  String get engagementBadgeThreeStarsTitle;

  /// Badge description for three stars.
  ///
  /// In tr, this message translates to:
  /// **'Bir seviyede üç yıldız. Tekrar, pekiştirir.'**
  String get engagementBadgeThreeStarsBody;

  /// Heading of the badge celebration.
  ///
  /// In tr, this message translates to:
  /// **'Yeni bir rozet'**
  String get engagementCelebrateHeading;

  /// Button that dismisses the badge celebration.
  ///
  /// In tr, this message translates to:
  /// **'Bunu saklıyorum'**
  String get engagementCelebrateAction;

  /// Heading of the weekly recap card.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta'**
  String get engagementRecapHeading;

  /// Minutes practised this week.
  ///
  /// In tr, this message translates to:
  /// **'{minutes} dk'**
  String engagementRecapMinutes(int minutes);

  /// Active days in the current week.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 gün pratik} other{{count} gün pratik}}'**
  String engagementRecapDays(int count);

  /// Exercises finished this week.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 egzersiz} other{{count} egzersiz}}'**
  String engagementRecapExercises(int count);

  /// Levels finished for the first time this week.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 seviye bitti} other{{count} seviye bitti}}'**
  String engagementRecapLevels(int count);

  /// Encouragement when this week has no practice yet.
  ///
  /// In tr, this message translates to:
  /// **'Hafta yeni. Kısa bir seans bile bu haftayı başlatır.'**
  String get engagementRecapOpen;

  /// Encouragement when self-ratings moved toward easier.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta konuşman sana daha kolay gelmiş. Güzel bir iz.'**
  String get engagementRecapEasier;

  /// Supportive note when self-ratings moved toward harder.
  ///
  /// In tr, this message translates to:
  /// **'Bu hafta biraz daha zor gelmiş. Zor haftalar olur; kısa ve yumuşak pratik de sayılır.'**
  String get engagementRecapHarder;

  /// Encouragement when the weekly minute target is met.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık süre doldu. Ritmi bozmadan devam etmek yeterli.'**
  String get engagementRecapGoal;

  /// Suggests a coach scene after a couple of active days.
  ///
  /// In tr, this message translates to:
  /// **'İki gündür buradasın. Koçla kısa bir sahne iyi bir sonraki adım olabilir.'**
  String get engagementRecapCoach;

  /// Encouragement for a steady week that has not hit another milestone.
  ///
  /// In tr, this message translates to:
  /// **'Küçük adımlar birikiyor. Aynı tempo yeterli.'**
  String get engagementRecapSteady;

  /// Heading of the reminder setting.
  ///
  /// In tr, this message translates to:
  /// **'Günlük hatırlatma'**
  String get engagementReminderHeading;

  /// Explains the optional daily reminder.
  ///
  /// In tr, this message translates to:
  /// **'İstediğin saatte kısa bir davet. Kapalıyken hiçbir bildirim gitmez.'**
  String get engagementReminderBody;

  /// Label of the reminder switch.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatmayı aç'**
  String get engagementReminderSwitch;

  /// Button that shows and edits the reminder time.
  ///
  /// In tr, this message translates to:
  /// **'Saat {time}'**
  String engagementReminderTime(String time);

  /// Explains the in-app fallback when notifications are unavailable.
  ///
  /// In tr, this message translates to:
  /// **'Sistem bildirimi kapalıysa söz. açıkken, seçtiğin saatten sonra kısa bir not görünür.'**
  String get engagementReminderFallback;

  /// Shown when saving the reminder fails.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatma kaydedilemedi. Tekrar deneyebilirsin.'**
  String get engagementReminderSaveError;

  /// Heading of the in-app reminder banner.
  ///
  /// In tr, this message translates to:
  /// **'Kısa bir pratik için iyi bir an'**
  String get engagementBannerHeading;

  /// Body of the in-app reminder banner.
  ///
  /// In tr, this message translates to:
  /// **'Bugünkü pay henüz duruyor. Birkaç dakika yeter.'**
  String get engagementBannerBody;

  /// Dismisses the in-app reminder banner for today.
  ///
  /// In tr, this message translates to:
  /// **'Sonra'**
  String get engagementBannerDismiss;

  /// Button on the reminder banner that opens today's exercise.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi başla'**
  String get engagementBannerAction;

  /// Title of the scheduled local notification.
  ///
  /// In tr, this message translates to:
  /// **'Kısa bir pratik'**
  String get engagementNotifyTitle;

  /// Body of the scheduled local notification.
  ///
  /// In tr, this message translates to:
  /// **'Birkaç dakika yeterli. Hazır olduğunda söz. burada.'**
  String get engagementNotifyBody;

  /// Title of the optional intake assessment.
  ///
  /// In tr, this message translates to:
  /// **'Tanıma testleri'**
  String get intakeTitle;

  /// Home explanation under the intake title.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmanın senin için nerede kolay, nerede zor olduğunu birlikte görelim. Bu bir tanı değildir; pratik planını sana göre kurmak için kısa bir bakıştır.'**
  String get intakeHomeBody;

  /// How long the intake takes and that it can be skipped.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşık 12–18 dakika. Her bölümü atlayabilirsin ve kaldığın yer kaydedilir.'**
  String get intakeHomeDuration;

  /// Standing disclaimer that the intake is not a diagnosis.
  ///
  /// In tr, this message translates to:
  /// **'Bu sonuç bir tanı, tedavi veya ilaç önerisi değildir. Yetişkinlikte başlayan, ani değişen ya da nörolojik bir olaydan sonra gelen kekemelik için bir doktora veya nöroloğa görün.'**
  String get intakeDisclaimer;

  /// Starts a new intake.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi başla'**
  String get intakeStart;

  /// Resumes a saved intake draft.
  ///
  /// In tr, this message translates to:
  /// **'Kaldığın yerden devam et'**
  String get intakeResume;

  /// Opens the latest intake results.
  ///
  /// In tr, this message translates to:
  /// **'Sonuçları gör'**
  String get intakeViewResults;

  /// Starts another intake after one is finished.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden yap'**
  String get intakeRetake;

  /// Discards an unfinished intake.
  ///
  /// In tr, this message translates to:
  /// **'Taslağı sil'**
  String get intakeDiscardDraft;

  /// Settings row title for the intake.
  ///
  /// In tr, this message translates to:
  /// **'Tanıma testleri'**
  String get intakeSettingsTitle;

  /// Settings row subtitle for the intake.
  ///
  /// In tr, this message translates to:
  /// **'Başla, devam et veya sonuçlarına bak.'**
  String get intakeSettingsBody;

  /// Progress card title for the latest intake.
  ///
  /// In tr, this message translates to:
  /// **'Profilin'**
  String get intakeProgressTitle;

  /// Progress card when no intake is stored.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bir tanıma testin yok. İstersen ayarlardan başlayabilirsin.'**
  String get intakeProgressEmpty;

  /// Camperdown rating on the progress card.
  ///
  /// In tr, this message translates to:
  /// **'Tipik hafta: {score}/8'**
  String intakeProgressSeverity(int score);

  /// Trend copy when only one rated intake exists.
  ///
  /// In tr, this message translates to:
  /// **'Bu ilk puanın. Sonraki testte kıyaslarız.'**
  String get intakeTrendFirst;

  /// Trend copy when severity fell.
  ///
  /// In tr, this message translates to:
  /// **'Bir önceki teste göre tipik haftan daha hafif.'**
  String get intakeTrendEasier;

  /// Trend copy when severity did not change.
  ///
  /// In tr, this message translates to:
  /// **'Tipik haftan bir önceki testle aynı.'**
  String get intakeTrendSame;

  /// Trend copy when severity rose.
  ///
  /// In tr, this message translates to:
  /// **'Bir önceki teste göre tipik haftan daha zor.'**
  String get intakeTrendHarder;

  /// Trend copy when the latest intake has no severity.
  ///
  /// In tr, this message translates to:
  /// **'Bu testte şiddet puanı yok.'**
  String get intakeTrendUnrated;

  /// Optional last onboarding step title.
  ///
  /// In tr, this message translates to:
  /// **'Seni daha iyi tanıyalım'**
  String get intakeOnboardingTitle;

  /// Optional last onboarding step body.
  ///
  /// In tr, this message translates to:
  /// **'İstersen kısa bir tanıma testi yapalım. Konuşmanın nerede zorlandığını görür, pratik planını ona göre kurarız. Bu bir tanı değildir. Şimdi başlamazsan istediğin zaman Ayarlar’dan açabilirsin.'**
  String get intakeOnboardingBody;

  /// Onboarding button that saves and opens the intake.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi başla'**
  String get intakeOnboardingStart;

  /// Onboarding button that saves without opening the intake.
  ///
  /// In tr, this message translates to:
  /// **'Sonra'**
  String get intakeOnboardingLater;

  /// Reminder dialog title before practice or coach.
  ///
  /// In tr, this message translates to:
  /// **'Önce seni tanıyalım mı?'**
  String get intakeReminderTitle;

  /// Reminder dialog body.
  ///
  /// In tr, this message translates to:
  /// **'Tanıma testi, pratik ve koç sahnesini sana göre ayarlar. Yaklaşık 12–18 dakika sürer ve bir tanı değildir. Şimdi yapmak zorunda değilsin.'**
  String get intakeReminderBody;

  /// Reminder button that opens the intake.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi yap'**
  String get intakeReminderNow;

  /// Reminder button that hides the dialog until the app restarts.
  ///
  /// In tr, this message translates to:
  /// **'Sonra'**
  String get intakeReminderLater;

  /// Module position, for example 2 / 8.
  ///
  /// In tr, this message translates to:
  /// **'{current} / {total}'**
  String intakeModuleStep(int current, int total);

  /// Background module title.
  ///
  /// In tr, this message translates to:
  /// **'Öykü'**
  String get intakeModuleBackgroundTitle;

  /// Background module introduction.
  ///
  /// In tr, this message translates to:
  /// **'Kekemeliğin ne zaman başladığını, daha önce destek alıp almadığını ve şu an yanında kim olduğunu soruyoruz.'**
  String get intakeModuleBackgroundBody;

  /// Speech self-report module title.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma davranışları'**
  String get intakeModuleSpeechTitle;

  /// Speech module introduction.
  ///
  /// In tr, this message translates to:
  /// **'Son haftalarda konuşmanda neleri fark ettiğini işaretle. Bilmediğin maddeyi boş bırakabilirsin.'**
  String get intakeModuleSpeechBody;

  /// Camperdown and situations module title.
  ///
  /// In tr, this message translates to:
  /// **'Şiddet ve değişkenlik'**
  String get intakeModuleSeverityTitle;

  /// Severity module introduction.
  ///
  /// In tr, this message translates to:
  /// **'0 hiç kekemelik olmadığı, 8 aşırı şiddetli olduğu bir cetvel. Tipik, en iyi ve en zor haftanı işaretle.'**
  String get intakeModuleSeverityBody;

  /// Avoidance module title.
  ///
  /// In tr, this message translates to:
  /// **'Kaçınma ve güvence'**
  String get intakeModuleAvoidanceTitle;

  /// Avoidance module introduction.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmayı kolaylaştırmak için kullandığın yollar. Sık kullanman bir başarısızlık değildir.'**
  String get intakeModuleAvoidanceBody;

  /// Feelings module title.
  ///
  /// In tr, this message translates to:
  /// **'Duygular ve düşünceler'**
  String get intakeModuleFeelingsTitle;

  /// Feelings module introduction.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmayla ilgili duygular ve iki kısa tarama soru çifti. Bunlar tanı koymaz; nasıl hissettiğini anlamamıza yardım eder.'**
  String get intakeModuleFeelingsBody;

  /// Impact module title.
  ///
  /// In tr, this message translates to:
  /// **'Yaşam, hedefler, hazırlık'**
  String get intakeModuleImpactTitle;

  /// Impact module introduction.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmanın yaşamındaki yerini, neyi değiştirmek istediğini ve ne kadar hazır hissettiğini soruyoruz.'**
  String get intakeModuleImpactBody;

  /// Optional speech sample module title.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma örneği'**
  String get intakeModuleSampleTitle;

  /// Speech sample module introduction.
  ///
  /// In tr, this message translates to:
  /// **'İstersen kısa bir okuma ve bir dakikalık serbest konuşma kaydı al. Kayıt cihazında kalır; izin vermeden gönderilmez.'**
  String get intakeModuleSampleBody;

  /// AI follow-up module title.
  ///
  /// In tr, this message translates to:
  /// **'Ek sorular'**
  String get intakeModuleFollowupTitle;

  /// Follow-up module introduction.
  ///
  /// In tr, this message translates to:
  /// **'Cevaplarına göre üç kısa soru. İstersen boş bırakıp bitirebilirsin.'**
  String get intakeModuleFollowupBody;

  /// Onset question.
  ///
  /// In tr, this message translates to:
  /// **'Kekemelik ne zaman başladı?'**
  String get intakeOnsetLabel;

  /// Onset answer.
  ///
  /// In tr, this message translates to:
  /// **'Çocuklukta'**
  String get intakeOnsetChildhood;

  /// Onset answer.
  ///
  /// In tr, this message translates to:
  /// **'Ergenlikte'**
  String get intakeOnsetAdolescence;

  /// Onset answer.
  ///
  /// In tr, this message translates to:
  /// **'Yetişkinlikte'**
  String get intakeOnsetAdulthood;

  /// Onset answer.
  ///
  /// In tr, this message translates to:
  /// **'Emin değilim'**
  String get intakeOnsetUnsure;

  /// Family history question.
  ///
  /// In tr, this message translates to:
  /// **'Ailende kekemelik var mı?'**
  String get intakeFamilyLabel;

  /// Family history yes.
  ///
  /// In tr, this message translates to:
  /// **'Evet'**
  String get intakeFamilyYes;

  /// Family history no.
  ///
  /// In tr, this message translates to:
  /// **'Hayır'**
  String get intakeFamilyNo;

  /// Family history unsure.
  ///
  /// In tr, this message translates to:
  /// **'Bilmiyorum'**
  String get intakeFamilyUnsure;

  /// Therapy history question.
  ///
  /// In tr, this message translates to:
  /// **'Dil ve konuşma terapisi aldın mı?'**
  String get intakeTherapyLabel;

  /// No therapy.
  ///
  /// In tr, this message translates to:
  /// **'Hayır'**
  String get intakeTherapyNone;

  /// Past therapy.
  ///
  /// In tr, this message translates to:
  /// **'Eskiden aldım'**
  String get intakeTherapyPast;

  /// Current therapy.
  ///
  /// In tr, this message translates to:
  /// **'Şu anda alıyorum'**
  String get intakeTherapyCurrent;

  /// Current therapist question.
  ///
  /// In tr, this message translates to:
  /// **'Şu anda bir dil ve konuşma terapistiyle çalışıyor musun?'**
  String get intakeSlpLabel;

  /// Generic yes.
  ///
  /// In tr, this message translates to:
  /// **'Evet'**
  String get intakeYes;

  /// Generic no.
  ///
  /// In tr, this message translates to:
  /// **'Hayır'**
  String get intakeNo;

  /// Languages question. More than one may be selected.
  ///
  /// In tr, this message translates to:
  /// **'Hangi dillerde konuşuyorsun?'**
  String get intakeLanguagesLabel;

  /// Language option.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe'**
  String get intakeLanguageTr;

  /// Language option.
  ///
  /// In tr, this message translates to:
  /// **'İngilizce'**
  String get intakeLanguageEn;

  /// Language option.
  ///
  /// In tr, this message translates to:
  /// **'Başka bir dil'**
  String get intakeLanguageOther;

  /// Current support question.
  ///
  /// In tr, this message translates to:
  /// **'Şu anda en çok kimden destek alıyorsun?'**
  String get intakeSupportLabel;

  /// No current support.
  ///
  /// In tr, this message translates to:
  /// **'Kimse'**
  String get intakeSupportNone;

  /// Support from family or friends.
  ///
  /// In tr, this message translates to:
  /// **'Aile veya arkadaşlar'**
  String get intakeSupportFamily;

  /// Support from a therapist.
  ///
  /// In tr, this message translates to:
  /// **'Terapistim'**
  String get intakeSupportSlp;

  /// Support from a group.
  ///
  /// In tr, this message translates to:
  /// **'Kendi kendine yardım grubu'**
  String get intakeSupportSelfHelp;

  /// Other support.
  ///
  /// In tr, this message translates to:
  /// **'Başka'**
  String get intakeSupportOther;

  /// Red-flag checklist label. Multiple may be selected.
  ///
  /// In tr, this message translates to:
  /// **'Bunlardan biri seni anlatıyor mu?'**
  String get intakeRedFlagsLabel;

  /// Red flag.
  ///
  /// In tr, this message translates to:
  /// **'Kekemelik yetişkinlikte başladı'**
  String get intakeRedFlagAdult;

  /// Red flag.
  ///
  /// In tr, this message translates to:
  /// **'İnme, kafa travması veya nörolojik bir hastalıktan sonra başladı'**
  String get intakeRedFlagNeurological;

  /// Red flag.
  ///
  /// In tr, this message translates to:
  /// **'Bir ilaç değişikliğinden sonra başladı veya değişti'**
  String get intakeRedFlagMedication;

  /// Red flag for a recent sudden change.
  ///
  /// In tr, this message translates to:
  /// **'Son zamanlarda birden değişti'**
  String get intakeRedFlagSudden;

  /// Gentle referral headline.
  ///
  /// In tr, this message translates to:
  /// **'Bir hekime danışmak iyi olur'**
  String get intakeReferralTitle;

  /// Gentle referral body.
  ///
  /// In tr, this message translates to:
  /// **'Yetişkinlikte başlayan, ani değişen veya nörolojik bir olaydan sonra gelen konuşma farkı için bir doktora veya nöroloğa görünmeni öneririz. Bu bir acil alarm değildir. Pratiğe yine de devam edebilirsin.'**
  String get intakeReferralBody;

  /// Likert prompt for speech items.
  ///
  /// In tr, this message translates to:
  /// **'Son haftalarda bunu ne kadar yaşadın?'**
  String get intakeSpeechPrompt;

  /// Speech behaviour.
  ///
  /// In tr, this message translates to:
  /// **'Ses veya hece tekrarları'**
  String get intakeSpeechRepetitions;

  /// Speech behaviour.
  ///
  /// In tr, this message translates to:
  /// **'Uzatmalar'**
  String get intakeSpeechProlongations;

  /// Speech behaviour.
  ///
  /// In tr, this message translates to:
  /// **'Takılmalar, sesin çıkmaması'**
  String get intakeSpeechBlocks;

  /// Speech behaviour.
  ///
  /// In tr, this message translates to:
  /// **'Yüz, çene veya boyunda gerginlik'**
  String get intakeSpeechTension;

  /// Secondary behaviours.
  ///
  /// In tr, this message translates to:
  /// **'Göz kırpma, baş hareketi gibi ek davranışlar'**
  String get intakeSpeechSecondary;

  /// Cluttering signs section title.
  ///
  /// In tr, this message translates to:
  /// **'Hız ve anlaşılırlık'**
  String get intakeClutterTitle;

  /// Cluttering sign.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmam çok hızlı veya düzensiz olur'**
  String get intakeClutterRate;

  /// Cluttering sign.
  ///
  /// In tr, this message translates to:
  /// **'Heceleri yutar veya kelimeleri birbirine karıştırırım'**
  String get intakeClutterCollapsing;

  /// Cluttering sign.
  ///
  /// In tr, this message translates to:
  /// **'İnsanlar ne dediğimi anlamadığını söyler'**
  String get intakeClutterUnderstanding;

  /// Cluttering sign about low awareness.
  ///
  /// In tr, this message translates to:
  /// **'Hızlandığımı ben fark etmem, başkası söyler'**
  String get intakeClutterAwareness;

  /// Frequency 0 of 3.
  ///
  /// In tr, this message translates to:
  /// **'Hiç'**
  String get intakeFrequency0;

  /// Frequency 1 of 3.
  ///
  /// In tr, this message translates to:
  /// **'Bazen'**
  String get intakeFrequency1;

  /// Frequency 2 of 3.
  ///
  /// In tr, this message translates to:
  /// **'Sık sık'**
  String get intakeFrequency2;

  /// Frequency 3 of 3.
  ///
  /// In tr, this message translates to:
  /// **'Neredeyse her zaman'**
  String get intakeFrequency3;

  /// Endpoints of the 0–8 severity scale.
  ///
  /// In tr, this message translates to:
  /// **'0 hiç kekemelik yok. 8 aşırı şiddetli.'**
  String get intakeCamperdownHelp;

  /// Camperdown typical week.
  ///
  /// In tr, this message translates to:
  /// **'Tipik bir hafta'**
  String get intakeSeverityTypical;

  /// Camperdown best week.
  ///
  /// In tr, this message translates to:
  /// **'En iyi haftan'**
  String get intakeSeverityBest;

  /// Camperdown worst week.
  ///
  /// In tr, this message translates to:
  /// **'En zor haftan'**
  String get intakeSeverityWorst;

  /// Situational rating prompt.
  ///
  /// In tr, this message translates to:
  /// **'Bu durumlarda kekemelik seni ne kadar zorlar? 0 hiç, 8 çok.'**
  String get intakeSituationsLabel;

  /// Situation.
  ///
  /// In tr, this message translates to:
  /// **'Telefon'**
  String get intakeSituationPhone;

  /// Situation.
  ///
  /// In tr, this message translates to:
  /// **'Kendi adını söylemek'**
  String get intakeSituationOwnName;

  /// Situation.
  ///
  /// In tr, this message translates to:
  /// **'Tanışmak'**
  String get intakeSituationIntroductions;

  /// Situation.
  ///
  /// In tr, this message translates to:
  /// **'Sipariş vermek'**
  String get intakeSituationOrdering;

  /// Situation.
  ///
  /// In tr, this message translates to:
  /// **'Alışveriş'**
  String get intakeSituationShopping;

  /// Situation.
  ///
  /// In tr, this message translates to:
  /// **'Toplantılar'**
  String get intakeSituationMeetings;

  /// Situation.
  ///
  /// In tr, this message translates to:
  /// **'Sunumlar'**
  String get intakeSituationPresentations;

  /// Situation.
  ///
  /// In tr, this message translates to:
  /// **'İş görüşmeleri'**
  String get intakeSituationInterviews;

  /// Situation.
  ///
  /// In tr, this message translates to:
  /// **'Tanımadığın kişiler'**
  String get intakeSituationStrangers;

  /// Situation.
  ///
  /// In tr, this message translates to:
  /// **'Yetkili biriyle konuşmak'**
  String get intakeSituationAuthority;

  /// Situation.
  ///
  /// In tr, this message translates to:
  /// **'Aile'**
  String get intakeSituationFamily;

  /// Situation.
  ///
  /// In tr, this message translates to:
  /// **'Arkadaşlar'**
  String get intakeSituationFriends;

  /// Situation.
  ///
  /// In tr, this message translates to:
  /// **'Okul veya ders'**
  String get intakeSituationSchool;

  /// Situation.
  ///
  /// In tr, this message translates to:
  /// **'Sesli okuma'**
  String get intakeSituationReading;

  /// Avoidance item.
  ///
  /// In tr, this message translates to:
  /// **'Zor kelimenin yerine başka kelime koyarım'**
  String get intakeAvoidanceSubstitution;

  /// Avoidance item.
  ///
  /// In tr, this message translates to:
  /// **'Dolaylı anlatırım, asıl kelimeyi söylemem'**
  String get intakeAvoidanceCircumlocution;

  /// Avoidance item.
  ///
  /// In tr, this message translates to:
  /// **'Bazı ortamları baştan hiç seçmem'**
  String get intakeAvoidanceSituations;

  /// Avoidance item.
  ///
  /// In tr, this message translates to:
  /// **'Takıldığımda düşünüyormuş gibi yaparım'**
  String get intakeAvoidancePretending;

  /// Avoidance item.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmayı başkasına bırakırım'**
  String get intakeAvoidanceLettingOthers;

  /// Feeling item.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmadan önce veya konuşurken kaygı'**
  String get intakeFeelingAnxiety;

  /// Feeling item.
  ///
  /// In tr, this message translates to:
  /// **'Kötü değerlendirilme korkusu'**
  String get intakeFeelingEvaluation;

  /// Feeling item.
  ///
  /// In tr, this message translates to:
  /// **'Utanç'**
  String get intakeFeelingShame;

  /// Self-efficacy item. Higher means more confidence.
  ///
  /// In tr, this message translates to:
  /// **'Zor bir anda konuşmayı sürdürebilirim'**
  String get intakeFeelingEfficacy;

  /// Feeling intensity 0.
  ///
  /// In tr, this message translates to:
  /// **'Hiç'**
  String get intakeIntensity0;

  /// Feeling intensity 1.
  ///
  /// In tr, this message translates to:
  /// **'Biraz'**
  String get intakeIntensity1;

  /// Feeling intensity 2.
  ///
  /// In tr, this message translates to:
  /// **'Epey'**
  String get intakeIntensity2;

  /// Feeling intensity 3.
  ///
  /// In tr, this message translates to:
  /// **'Çok'**
  String get intakeIntensity3;

  /// PHQ-2 section title.
  ///
  /// In tr, this message translates to:
  /// **'Son iki hafta'**
  String get intakePhqTitle;

  /// PHQ-2 interest item.
  ///
  /// In tr, this message translates to:
  /// **'Bir şeyleri yapmaya ilgi veya keyif duymamak'**
  String get intakePhqInterest;

  /// PHQ-2 mood item.
  ///
  /// In tr, this message translates to:
  /// **'Kendini çökkün, depresif veya umutsuz hissetmek'**
  String get intakePhqMood;

  /// GAD-2 section title.
  ///
  /// In tr, this message translates to:
  /// **'Kaygı taraması'**
  String get intakeGadTitle;

  /// GAD-2 nervous item.
  ///
  /// In tr, this message translates to:
  /// **'Sinirli, kaygılı veya gerilmiş hissetmek'**
  String get intakeGadNervous;

  /// GAD-2 control item.
  ///
  /// In tr, this message translates to:
  /// **'Kaygıyı durduramamak veya kontrol edememek'**
  String get intakeGadControl;

  /// PHQ/GAD frequency 0.
  ///
  /// In tr, this message translates to:
  /// **'Hiç'**
  String get intakeDays0;

  /// PHQ/GAD frequency 1.
  ///
  /// In tr, this message translates to:
  /// **'Birkaç gün'**
  String get intakeDays1;

  /// PHQ/GAD frequency 2.
  ///
  /// In tr, this message translates to:
  /// **'Günlerin yarısından çoğu'**
  String get intakeDays2;

  /// PHQ/GAD frequency 3.
  ///
  /// In tr, this message translates to:
  /// **'Neredeyse her gün'**
  String get intakeDays3;

  /// Non-diagnostic note under PHQ-2 and GAD-2.
  ///
  /// In tr, this message translates to:
  /// **'Bu iki kısa tarama tanı koymaz. Yüksek bir puan, bir uzmanla konuşmanın faydalı olabileceğini gösterir.'**
  String get intakeWellbeingNote;

  /// Optional free-text label.
  ///
  /// In tr, this message translates to:
  /// **'Eklemek istediğin bir şey var mı?'**
  String get intakeNoteLabel;

  /// Hint for the optional note.
  ///
  /// In tr, this message translates to:
  /// **'İstersen boş bırak.'**
  String get intakeNoteHint;

  /// Crisis resources headline.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi destek almak önemli'**
  String get intakeCrisisTitle;

  /// Crisis resources, including 112 in Türkiye.
  ///
  /// In tr, this message translates to:
  /// **'Yazdıkların zor bir ana işaret ediyor. Türkiye\'deysen 112\'yi ara. Başka bir ülkedeysen yerel acil yardım numarasını kullan. Burada tanı koymuyoruz ve bu metin bir uzmanın yerini tutmaz.'**
  String get intakeCrisisBody;

  /// Life area.
  ///
  /// In tr, this message translates to:
  /// **'İş veya meslek'**
  String get intakeImpactWork;

  /// Life area.
  ///
  /// In tr, this message translates to:
  /// **'Okul veya öğrenim'**
  String get intakeImpactSchool;

  /// Life area.
  ///
  /// In tr, this message translates to:
  /// **'Sosyal hayat'**
  String get intakeImpactSocial;

  /// Life area.
  ///
  /// In tr, this message translates to:
  /// **'Yakın ilişkiler'**
  String get intakeImpactRelationship;

  /// Goals question. Up to four are kept.
  ///
  /// In tr, this message translates to:
  /// **'Bu dönemde neye yaklaşmak istersin?'**
  String get intakeGoalsLabel;

  /// Goal.
  ///
  /// In tr, this message translates to:
  /// **'Telefon konuşmaları'**
  String get intakeGoalPhone;

  /// Goal.
  ///
  /// In tr, this message translates to:
  /// **'İş yerinde konuşmak'**
  String get intakeGoalWork;

  /// Goal.
  ///
  /// In tr, this message translates to:
  /// **'Sosyal sohbet'**
  String get intakeGoalSocial;

  /// Goal.
  ///
  /// In tr, this message translates to:
  /// **'Sipariş vermek'**
  String get intakeGoalOrdering;

  /// Goal.
  ///
  /// In tr, this message translates to:
  /// **'Sunum yapmak'**
  String get intakeGoalPresentations;

  /// Goal.
  ///
  /// In tr, this message translates to:
  /// **'Görüşmeler'**
  String get intakeGoalInterviews;

  /// Goal.
  ///
  /// In tr, this message translates to:
  /// **'Sesli okuma'**
  String get intakeGoalReading;

  /// Goal.
  ///
  /// In tr, this message translates to:
  /// **'Konuşurken daha emin hissetmek'**
  String get intakeGoalConfidence;

  /// Goal.
  ///
  /// In tr, this message translates to:
  /// **'Daha az kaçınmak'**
  String get intakeGoalLessAvoidance;

  /// Goal.
  ///
  /// In tr, this message translates to:
  /// **'Daha az gerginlikle konuşmak'**
  String get intakeGoalLessTension;

  /// Readiness question.
  ///
  /// In tr, this message translates to:
  /// **'Değişime ne kadar yakınsın?'**
  String get intakeReadinessLabel;

  /// Precontemplation.
  ///
  /// In tr, this message translates to:
  /// **'Şu an bir değişiklik düşünmüyorum'**
  String get intakeReadinessPre;

  /// Contemplation.
  ///
  /// In tr, this message translates to:
  /// **'Düşünüyorum, henüz başlamadım'**
  String get intakeReadinessContemplation;

  /// Preparation.
  ///
  /// In tr, this message translates to:
  /// **'Başlamaya hazırlanıyorum'**
  String get intakeReadinessPreparation;

  /// Action.
  ///
  /// In tr, this message translates to:
  /// **'Şimdiden pratik yapıyorum'**
  String get intakeReadinessAction;

  /// Maintenance.
  ///
  /// In tr, this message translates to:
  /// **'Alışkanlığı sürdürüyorum'**
  String get intakeReadinessMaintenance;

  /// Preferred practice time.
  ///
  /// In tr, this message translates to:
  /// **'Pratiği ne zaman yapmak istersin?'**
  String get intakeTimeLabel;

  /// Practice time.
  ///
  /// In tr, this message translates to:
  /// **'Sabah'**
  String get intakeTimeMorning;

  /// Practice time.
  ///
  /// In tr, this message translates to:
  /// **'Öğleden sonra'**
  String get intakeTimeAfternoon;

  /// Practice time.
  ///
  /// In tr, this message translates to:
  /// **'Akşam'**
  String get intakeTimeEvening;

  /// Practice time.
  ///
  /// In tr, this message translates to:
  /// **'Fark etmez'**
  String get intakeTimeFlexible;

  /// Shown when the profile cannot record.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma kaydı yalnızca 18 yaş ve üstü profillerde, ses izniyle açılır. Bu bölümü atlayabilirsin.'**
  String get intakeSampleMinor;

  /// Consent note before transcription.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı yazıya dökmek, sesin cihazdan çıkması demektir. Göndermeden önce izin isteriz. Sunucu sesi saklamaz.'**
  String get intakeSampleConsent;

  /// Reading passage heading.
  ///
  /// In tr, this message translates to:
  /// **'Okuma parçası'**
  String get intakeReadingTitle;

  /// Original reading passage of about 120 words. Not a published passage.
  ///
  /// In tr, this message translates to:
  /// **'Sabah kahvesini mutfak penceresinin önünde içmeyi severdi. Dışarıda çocuklar okula giderken gülüyor, bir satıcı elma kasasını tezgâha çekiyordu. O gün öğleden sonra küçük bir toplantısı vardı. Notlarını sade tutmuştu: selam, adını söylemek, üç kısa cümle ve bir soru. Yolda komşusuyla havadan sudan konuştu. Marketin kasasında sırası gelince bir ekmek ve bir su istedi. Akşam annesini aradı. Telefonun öbür ucundaki ses tanıdıktı, yine de ilk cümleyi biraz yavaş kurdu. Konuşmak bir sınav değildi. Her cümle, bir sonrakine yer açan küçük bir adımdı. Yarın aynı mutfak penceresinden başlayacaktı, çünkü pratik ancak tekrar edince yerine oturuyordu. Akşamüstü kısa bir yürüyüş yaptı ve markette gördüğü komşusuna günün nasıl geçtiğini sordu. Cevabı beklerken acele etmedi.'**
  String get intakeReadingPassage;

  /// Spontaneous prompt heading.
  ///
  /// In tr, this message translates to:
  /// **'Serbest konuşma'**
  String get intakeSpontaneousTitle;

  /// 60-second spontaneous speech prompt.
  ///
  /// In tr, this message translates to:
  /// **'Son haftanda seni gerçekten uğraştıran bir konuşmayı anlat. Nerede olduğunu, kiminle konuştuğunu ve o anda ne istediğini söyle. Doğru cevap yok. Yaklaşık bir dakika yeter.'**
  String get intakeSpontaneousPrompt;

  /// Button that sends a take for speech-to-text.
  ///
  /// In tr, this message translates to:
  /// **'Yazıya dök'**
  String get intakeTranscribe;

  /// Shown while transcription is in progress.
  ///
  /// In tr, this message translates to:
  /// **'Yazıya dökülüyor…'**
  String get intakeTranscribeWorking;

  /// Shown when transcription fails.
  ///
  /// In tr, this message translates to:
  /// **'Yazıya dökülemedi. Kendin 0–8 arası puan verebilirsin.'**
  String get intakeTranscribeFailed;

  /// Syllable rate after transcription.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşık {rate} hece/dk. Bu bir akıcılık puanı değildir; duraklamalar da süreye dahildir.'**
  String intakeRateResult(String rate);

  /// Shown when no rate is available.
  ///
  /// In tr, this message translates to:
  /// **'Hız için önce bir kayıt yazıya dökülmeli.'**
  String get intakeRateEmpty;

  /// Self-rating after the sample.
  ///
  /// In tr, this message translates to:
  /// **'Bu örnekte kendini nasıl değerlendirirsin?'**
  String get intakeSelfRateLabel;

  /// Intro above AI follow-up questions.
  ///
  /// In tr, this message translates to:
  /// **'Bu sorular tanı sormaz. Kısa cevap yeter.'**
  String get intakeFollowupIntro;

  /// Button that requests follow-up questions.
  ///
  /// In tr, this message translates to:
  /// **'Soruları getir'**
  String get intakeFollowupLoad;

  /// Shown when follow-up generation fails.
  ///
  /// In tr, this message translates to:
  /// **'Sorular şu an gelmedi. Yerel sonuçların yine de kaydedilir.'**
  String get intakeFollowupMissing;

  /// Hint under a follow-up answer.
  ///
  /// In tr, this message translates to:
  /// **'İstersen boş bırak.'**
  String get intakeFollowupHint;

  /// Shown when crisis text blocks the model call.
  ///
  /// In tr, this message translates to:
  /// **'Bu metin bir destek anına işaret ediyor. Sorular modele gönderilmedi.'**
  String get intakeFollowupCrisis;

  /// Results screen title.
  ///
  /// In tr, this message translates to:
  /// **'Sonuçların'**
  String get intakeResultsTitle;

  /// Heading for the deterministic scores.
  ///
  /// In tr, this message translates to:
  /// **'Yerel puanlar'**
  String get intakeLocalTitle;

  /// Heading for the model narrative.
  ///
  /// In tr, this message translates to:
  /// **'Yorum'**
  String get intakeAiTitle;

  /// Shown when the model narrative is missing.
  ///
  /// In tr, this message translates to:
  /// **'Yorum gelmedi. Puanların duruyor. İstersen yeniden dene. Uydurma bir metin göstermiyoruz.'**
  String get intakeAiMissing;

  /// Retries analysis without discarding local scores.
  ///
  /// In tr, this message translates to:
  /// **'Yorumu yeniden dene'**
  String get intakeAiRetry;

  /// Domain bar label.
  ///
  /// In tr, this message translates to:
  /// **'Konuşma davranışları'**
  String get intakeDomainSpeech;

  /// Domain bar label.
  ///
  /// In tr, this message translates to:
  /// **'Hız ve anlaşılırlık'**
  String get intakeDomainClutter;

  /// Domain bar label.
  ///
  /// In tr, this message translates to:
  /// **'Kaçınma'**
  String get intakeDomainAvoidance;

  /// Domain bar label.
  ///
  /// In tr, this message translates to:
  /// **'Kaygı ve duygular'**
  String get intakeDomainAnxiety;

  /// Domain bar label.
  ///
  /// In tr, this message translates to:
  /// **'Yaşamdaki yer'**
  String get intakeDomainImpact;

  /// Band label.
  ///
  /// In tr, this message translates to:
  /// **'Düşük'**
  String get intakeBandLow;

  /// Band label.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get intakeBandModerate;

  /// Band label.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek'**
  String get intakeBandHigh;

  /// Shown when a domain was skipped.
  ///
  /// In tr, this message translates to:
  /// **'Puan yok'**
  String get intakeBandUnknown;

  /// Severity line on results.
  ///
  /// In tr, this message translates to:
  /// **'Tipik hafta {score}/8'**
  String intakeSeverityLine(int score);

  /// Shown when severity was skipped.
  ///
  /// In tr, this message translates to:
  /// **'Şiddet puanı yok. İstersen testi yeniden yaparken ekleyebilirsin.'**
  String get intakeSeverityMissing;

  /// Variability line.
  ///
  /// In tr, this message translates to:
  /// **'En zor ve en iyi hafta arasındaki fark: {score}'**
  String intakeVariabilityLine(int score);

  /// Priorities heading.
  ///
  /// In tr, this message translates to:
  /// **'Öncelikler'**
  String get intakePrioritiesTitle;

  /// Priority.
  ///
  /// In tr, this message translates to:
  /// **'Önce bir hekim görüşü'**
  String get intakePriorityReferral;

  /// Priority.
  ///
  /// In tr, this message translates to:
  /// **'Hız ve anlaşılırlık'**
  String get intakePriorityRate;

  /// Priority.
  ///
  /// In tr, this message translates to:
  /// **'Konuşmayı yeniden kurmak'**
  String get intakePriorityRestructuring;

  /// Priority.
  ///
  /// In tr, this message translates to:
  /// **'Kaçınmayı azaltmak'**
  String get intakePriorityAvoidance;

  /// Priority.
  ///
  /// In tr, this message translates to:
  /// **'Kaygı ve duygular'**
  String get intakePriorityFeelings;

  /// Priority.
  ///
  /// In tr, this message translates to:
  /// **'Bir destek ağı'**
  String get intakePrioritySupport;

  /// Priority when nothing else stands out.
  ///
  /// In tr, this message translates to:
  /// **'Temel pratik'**
  String get intakePriorityFoundations;

  /// Techniques heading.
  ///
  /// In tr, this message translates to:
  /// **'Teknik odağı'**
  String get intakeTechniquesTitle;

  /// Technique.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak başlangıç'**
  String get intakeTechniqueEasyOnset;

  /// Technique.
  ///
  /// In tr, this message translates to:
  /// **'Hafif temas'**
  String get intakeTechniqueLightContact;

  /// Technique.
  ///
  /// In tr, this message translates to:
  /// **'Sürekli seslendirme'**
  String get intakeTechniqueContinuousVoicing;

  /// Technique.
  ///
  /// In tr, this message translates to:
  /// **'Uzatmalı konuşma'**
  String get intakeTechniqueProlongedSpeech;

  /// Technique.
  ///
  /// In tr, this message translates to:
  /// **'Duraklama'**
  String get intakeTechniquePausing;

  /// Technique.
  ///
  /// In tr, this message translates to:
  /// **'Hız kontrolü'**
  String get intakeTechniqueRateControl;

  /// Technique.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get intakeTechniqueCancellation;

  /// Technique.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış'**
  String get intakeTechniquePullOut;

  /// Technique.
  ///
  /// In tr, this message translates to:
  /// **'Hazırlık'**
  String get intakeTechniquePreparatorySet;

  /// Technique.
  ///
  /// In tr, this message translates to:
  /// **'İstemli kekemelik'**
  String get intakeTechniqueVoluntaryStuttering;

  /// Technique.
  ///
  /// In tr, this message translates to:
  /// **'Duyarsızlaştırma'**
  String get intakeTechniqueDesensitization;

  /// Technique.
  ///
  /// In tr, this message translates to:
  /// **'Kendini açma'**
  String get intakeTechniqueSelfDisclosure;

  /// Technique.
  ///
  /// In tr, this message translates to:
  /// **'Düşünceyi yeniden çerçeveleme'**
  String get intakeTechniqueCognitiveRestructuring;

  /// Flags heading.
  ///
  /// In tr, this message translates to:
  /// **'Dikkat bayrakları'**
  String get intakeFlagsTitle;

  /// Flag.
  ///
  /// In tr, this message translates to:
  /// **'Yetişkin başlangıcı'**
  String get intakeFlagAdultOnset;

  /// Flag.
  ///
  /// In tr, this message translates to:
  /// **'Nörolojik olay'**
  String get intakeFlagNeurological;

  /// Flag.
  ///
  /// In tr, this message translates to:
  /// **'İlaç değişikliği'**
  String get intakeFlagMedication;

  /// Flag.
  ///
  /// In tr, this message translates to:
  /// **'Hız ve anlaşılırlık işaretleri'**
  String get intakeFlagCluttering;

  /// Flag.
  ///
  /// In tr, this message translates to:
  /// **'Yüksek zorlanma'**
  String get intakeFlagDistress;

  /// Flag.
  ///
  /// In tr, this message translates to:
  /// **'Şu an düzenli destek yok'**
  String get intakeFlagSupport;

  /// Opens the recommended level.
  ///
  /// In tr, this message translates to:
  /// **'{level}. seviyeyi aç'**
  String intakeOpenLevel(int level);

  /// Opens a coach scenario from the results.
  ///
  /// In tr, this message translates to:
  /// **'Koç sahnesini aç'**
  String get intakeOpenCoach;

  /// Snackbar when a recommended level is absent.
  ///
  /// In tr, this message translates to:
  /// **'Bu seviye bu sürümde henüz yok.'**
  String get intakeLevelMissing;

  /// Weekly target suggestion.
  ///
  /// In tr, this message translates to:
  /// **'Önerilen haftalık hedef: {minutes} dakika'**
  String intakeWeeklyLine(int minutes);

  /// Local summary when severity is known. No free text.
  ///
  /// In tr, this message translates to:
  /// **'Tanıma testin kaydedildi. Tipik haftan {score}/8. {level}. seviyeden başlamanı ve haftada {minutes} dakika ayırmanı öneriyoruz.'**
  String intakeSummaryRated(int score, int level, int minutes);

  /// Local summary when severity was skipped.
  ///
  /// In tr, this message translates to:
  /// **'Tanıma testin kaydedildi. Şiddet puanı yok. {level}. seviyeden başlamanı ve haftada {minutes} dakika ayırmanı öneriyoruz.'**
  String intakeSummaryUnrated(int level, int minutes);

  /// Fixed clause appended when a referral flag is set.
  ///
  /// In tr, this message translates to:
  /// **'Bir doktor veya nörolog görüşü de iyi olur.'**
  String get intakeSummaryReferral;

  /// Fixed clause appended when distress is high.
  ///
  /// In tr, this message translates to:
  /// **'Zorlanıyorsan Türkiye\'de 112\'yi, başka yerde yerel acil numarayı ara.'**
  String get intakeSummaryDistress;

  /// Loading state.
  ///
  /// In tr, this message translates to:
  /// **'Tanıma testin yükleniyor…'**
  String get intakeLoading;

  /// Error state when storage fails.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt açılamadı.'**
  String get intakeLoadError;

  /// Percent label on a domain bar.
  ///
  /// In tr, this message translates to:
  /// **'%{value}'**
  String intakePercent(int value);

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

  /// Optional first-run step for a photo, name and age.
  ///
  /// In tr, this message translates to:
  /// **'Seni tanıyalım'**
  String get onboardingPortraitTitle;

  /// Explains that the portrait step is optional and local.
  ///
  /// In tr, this message translates to:
  /// **'İstersen bir fotoğraf, adın ve doğum tarihin kalsın. Bunlar yalnızca bu cihazda durur. Atlayabilirsin.'**
  String get onboardingPortraitBody;

  /// Button that opens the photo picker.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf ekle'**
  String get onboardingPortraitPick;

  /// Removes the chosen portrait.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı kaldır'**
  String get onboardingPortraitClear;

  /// Skips the optional portrait step.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get onboardingPortraitSkip;

  /// Shown when a chosen photo cannot be saved.
  ///
  /// In tr, this message translates to:
  /// **'Bu fotoğraf açılamadı. Başka bir görsel dene.'**
  String get onboardingPortraitError;

  /// Pause button on timed exercise players.
  ///
  /// In tr, this message translates to:
  /// **'Duraklat'**
  String get practicePause;

  /// Resume button on timed exercise players.
  ///
  /// In tr, this message translates to:
  /// **'Devam et'**
  String get practiceResume;

  /// Status text shown while an exercise is paused.
  ///
  /// In tr, this message translates to:
  /// **'Duraklatıldı'**
  String get practicePaused;

  /// Breathing phase: breathe in.
  ///
  /// In tr, this message translates to:
  /// **'Nefes al'**
  String get practiceBreathInhale;

  /// Breathing phase: hold the breath.
  ///
  /// In tr, this message translates to:
  /// **'Tut'**
  String get practiceBreathHold;

  /// Breathing phase: breathe out.
  ///
  /// In tr, this message translates to:
  /// **'Nefes ver'**
  String get practiceBreathExhale;

  /// Breathing phase: rest between breaths.
  ///
  /// In tr, this message translates to:
  /// **'Dinlen'**
  String get practiceBreathRest;

  /// Breathing exercise before it starts.
  ///
  /// In tr, this message translates to:
  /// **'Hazır olduğunda başla'**
  String get practiceBreathReady;

  /// Breathing exercise finished.
  ///
  /// In tr, this message translates to:
  /// **'Harika, tamamladın'**
  String get practiceBreathDone;

  /// Button to repeat the breathing exercise.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar'**
  String get practiceBreathAgain;

  /// Round counter of a breathing exercise.
  ///
  /// In tr, this message translates to:
  /// **'Tur {round} / {rounds}'**
  String practiceBreathRound(int round, int rounds);

  /// Screen-reader text for the sound to voice while breathing out.
  ///
  /// In tr, this message translates to:
  /// **'Sesle söyle: {sound}'**
  String practiceBreathSay(String sound);

  /// Screen-reader label with the current phase and seconds left.
  ///
  /// In tr, this message translates to:
  /// **'{phase}, {seconds} saniye kaldı'**
  String practiceBreathAnnounce(String phase, int seconds);

  /// Pill listing one breathing phase and its length in seconds.
  ///
  /// In tr, this message translates to:
  /// **'{name} {seconds} sn'**
  String practiceBreathPatternItem(String name, int seconds);

  /// Guided exercise finished.
  ///
  /// In tr, this message translates to:
  /// **'Tüm adımlar tamam'**
  String get practiceGuidedDone;

  /// Step counter of a guided exercise.
  ///
  /// In tr, this message translates to:
  /// **'Adım {current} / {total}'**
  String practiceGuidedStep(int current, int total);

  /// Position of a learning card.
  ///
  /// In tr, this message translates to:
  /// **'Kart {position}/{total}'**
  String practiceLearnCardPosition(int position, int total);

  /// Button after the last card when a quiz follows.
  ///
  /// In tr, this message translates to:
  /// **'Sorulara geç'**
  String get practiceLearnToQuiz;

  /// Button after the last card when there is no quiz.
  ///
  /// In tr, this message translates to:
  /// **'Kartları bitir'**
  String get practiceLearnFinishCards;

  /// Button that checks the selected quiz answer.
  ///
  /// In tr, this message translates to:
  /// **'Kontrol et'**
  String get practiceLearnCheck;

  /// Button after the final quiz answer.
  ///
  /// In tr, this message translates to:
  /// **'Sonucu gör'**
  String get practiceLearnSeeResult;

  /// Button to go back and re-read the cards.
  ///
  /// In tr, this message translates to:
  /// **'Kartlara dön'**
  String get practiceLearnReviewCards;

  /// Position of a quiz question.
  ///
  /// In tr, this message translates to:
  /// **'Soru {position}/{total}'**
  String practiceLearnQuestionPosition(int position, int total);

  /// Tag on a quiz question that is asked again.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar'**
  String get practiceLearnRetryTag;

  /// Feedback for a correct quiz answer.
  ///
  /// In tr, this message translates to:
  /// **'Doğru!'**
  String get practiceLearnCorrect;

  /// Feedback for a wrong quiz answer.
  ///
  /// In tr, this message translates to:
  /// **'Tam olarak değil'**
  String get practiceLearnIncorrect;

  /// Note that a missed question comes back later.
  ///
  /// In tr, this message translates to:
  /// **'Bu soru sonda bir kez daha gelecek.'**
  String get practiceLearnWillReturn;

  /// Quiz score on the first attempt.
  ///
  /// In tr, this message translates to:
  /// **'{total} sorudan {correct} tanesini ilk denemede bildin'**
  String practiceLearnSummaryScore(int correct, int total);

  /// Summary when a lesson has cards only.
  ///
  /// In tr, this message translates to:
  /// **'Kartları bitirdin'**
  String get practiceLearnSummaryNoQuiz;

  /// Encouragement after missing some quiz questions.
  ///
  /// In tr, this message translates to:
  /// **'Yanlışları yeniden düşünmek de öğrenmenin parçası.'**
  String get practiceLearnSummaryRetried;

  /// Encouragement at the end of a lesson.
  ///
  /// In tr, this message translates to:
  /// **'Doğru bilgi, yolculuğun ilk adımı. Devam!'**
  String get practiceLearnSummaryKeepGoing;

  /// Camperdown anchor for score 0.
  ///
  /// In tr, this message translates to:
  /// **'Kekemelik yok'**
  String get practiceRating0;

  /// Camperdown anchor for score 1.
  ///
  /// In tr, this message translates to:
  /// **'Son derece hafif'**
  String get practiceRating1;

  /// Camperdown anchor for score 2.
  ///
  /// In tr, this message translates to:
  /// **'Çok hafif'**
  String get practiceRating2;

  /// Camperdown anchor for score 3.
  ///
  /// In tr, this message translates to:
  /// **'Hafif'**
  String get practiceRating3;

  /// Camperdown anchor for score 4.
  ///
  /// In tr, this message translates to:
  /// **'Hafif-orta'**
  String get practiceRating4;

  /// Camperdown anchor for score 5.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get practiceRating5;

  /// Camperdown anchor for score 6.
  ///
  /// In tr, this message translates to:
  /// **'Orta-şiddetli'**
  String get practiceRating6;

  /// Camperdown anchor for score 7.
  ///
  /// In tr, this message translates to:
  /// **'Şiddetli'**
  String get practiceRating7;

  /// Camperdown anchor for score 8.
  ///
  /// In tr, this message translates to:
  /// **'Son derece şiddetli'**
  String get practiceRating8;

  /// Explains the 0-8 self-rating scale.
  ///
  /// In tr, this message translates to:
  /// **'0 = kekemelik yok, 8 = son derece şiddetli. Doğru ya da yanlış yok; bugünkü konuşmana dürüstçe puan ver.'**
  String get practiceRatingScaleHint;

  /// Prompt before a score is chosen.
  ///
  /// In tr, this message translates to:
  /// **'Bir sayı seç'**
  String get practiceRatingChoose;

  /// Chosen score with its anchor label.
  ///
  /// In tr, this message translates to:
  /// **'{score}: {label}'**
  String practiceRatingSelected(int score, String label);

  /// Button that saves the self-rating.
  ///
  /// In tr, this message translates to:
  /// **'Puanımı kaydet'**
  String get practiceRatingSave;

  /// Heading above the optional recording of a self-rating exercise.
  ///
  /// In tr, this message translates to:
  /// **'Önce kısa bir kayıt'**
  String get practiceRatingRecordTitle;

  /// Explains the optional recording before rating.
  ///
  /// In tr, this message translates to:
  /// **'İstersen birkaç cümle konuş, kaydet ve dinle. Puanlamana yardımcı olur.'**
  String get practiceRatingRecordBody;

  /// Pacing tempo in syllables per minute.
  ///
  /// In tr, this message translates to:
  /// **'{count} hece/dk'**
  String practicePacingTempo(int count);

  /// Pacing style: visual metronome.
  ///
  /// In tr, this message translates to:
  /// **'Metronom'**
  String get practicePacingStyleBeat;

  /// Pacing style: stretching bar under each syllable.
  ///
  /// In tr, this message translates to:
  /// **'Uzatma çubuğu'**
  String get practicePacingStyleStretch;

  /// Position of the current pacing item.
  ///
  /// In tr, this message translates to:
  /// **'Örnek {current}/{total}'**
  String practicePacingItemPosition(int current, int total);

  /// Finish button label before every item was practised.
  ///
  /// In tr, this message translates to:
  /// **'Tüm örnekleri çalış ({done}/{total})'**
  String practicePacingProgress(int done, int total);

  /// Pacing status before starting.
  ///
  /// In tr, this message translates to:
  /// **'Hazır olduğunda başlat'**
  String get practicePacingReady;

  /// Pacing status during the count-in.
  ///
  /// In tr, this message translates to:
  /// **'Hazırlan…'**
  String get practicePacingGetReady;

  /// Instruction while a stretch-style item plays.
  ///
  /// In tr, this message translates to:
  /// **'Her heceyi çubuğu dolana kadar uzat'**
  String get practicePacingSpeakWithBar;

  /// Instruction while a beat-style item plays.
  ///
  /// In tr, this message translates to:
  /// **'Her vuruşta bir hece söyle'**
  String get practicePacingSpeakOnBeat;

  /// Status when one pacing item is finished.
  ///
  /// In tr, this message translates to:
  /// **'Güzel! Tekrar et ya da sonrakine geç'**
  String get practicePacingItemDone;

  /// Button to repeat a pacing item.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar'**
  String get practicePacingAgain;

  /// Tooltip of the previous-item button.
  ///
  /// In tr, this message translates to:
  /// **'Önceki örnek'**
  String get practicePacingPreviousItem;

  /// Tooltip of the next-item button.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki örnek'**
  String get practicePacingNextItem;

  /// Screen-reader label for the item to say.
  ///
  /// In tr, this message translates to:
  /// **'Söylenecek: {item}'**
  String practicePacingItemLabel(String item);

  /// Pause length between phrases.
  ///
  /// In tr, this message translates to:
  /// **'Duraklama: {ms} ms'**
  String practicePhrasingPause(int ms);

  /// Phrasing mode: guided pass.
  ///
  /// In tr, this message translates to:
  /// **'Rehberli'**
  String get practicePhrasingModeGuided;

  /// Phrasing mode: free practice.
  ///
  /// In tr, this message translates to:
  /// **'Serbest'**
  String get practicePhrasingModeFree;

  /// Phrasing status before starting.
  ///
  /// In tr, this message translates to:
  /// **'Başlatınca ifadeler sırayla yanar'**
  String get practicePhrasingReady;

  /// Phrasing status while a phrase is active.
  ///
  /// In tr, this message translates to:
  /// **'İfade {current}/{total}: sesli oku'**
  String practicePhrasingReadNow(int current, int total);

  /// Phrasing status during a pause.
  ///
  /// In tr, this message translates to:
  /// **'Duraklama: nefes al, sonraki ifadeye hazırlan'**
  String get practicePhrasingPauseNow;

  /// Phrasing status after the guided pass.
  ///
  /// In tr, this message translates to:
  /// **'Bitti! İstersen serbest çalışabilirsin'**
  String get practicePhrasingComplete;

  /// Instruction in free practice mode.
  ///
  /// In tr, this message translates to:
  /// **'Kendi hızında ilerle ve her ifadeden sonra bilerek dur'**
  String get practicePhrasingFreeHint;

  /// Button to switch to free practice.
  ///
  /// In tr, this message translates to:
  /// **'Serbest çalış'**
  String get practicePhrasingFree;

  /// Button to return to the guided pass.
  ///
  /// In tr, this message translates to:
  /// **'Rehbere dön'**
  String get practicePhrasingBackToGuided;

  /// Button for the next phrase in free practice.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki ifade'**
  String get practicePhrasingNextPhrase;

  /// Tooltip of the previous-phrase button.
  ///
  /// In tr, this message translates to:
  /// **'Önceki ifade'**
  String get practicePhrasingPrevious;

  /// Button to restart the guided pass.
  ///
  /// In tr, this message translates to:
  /// **'Baştan'**
  String get practicePhrasingRestart;

  /// Button to play the guided pass again.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar oku'**
  String get practicePhrasingAgain;

  /// Screen-reader label of the pause progress bar.
  ///
  /// In tr, this message translates to:
  /// **'Duraklama çubuğu'**
  String get practicePhrasingPauseBar;

  /// Heading of the goal card on the exercise intro.
  ///
  /// In tr, this message translates to:
  /// **'Neden önemli?'**
  String get practiceRunnerGoal;

  /// Heading of the numbered instructions on the exercise intro.
  ///
  /// In tr, this message translates to:
  /// **'Nasıl yapılır'**
  String get practiceRunnerHowTo;

  /// Heading of the safety note on the exercise intro.
  ///
  /// In tr, this message translates to:
  /// **'Dikkat'**
  String get practiceRunnerCaution;

  /// Chip that opens the sources of an exercise.
  ///
  /// In tr, this message translates to:
  /// **'Kaynaklar ({count})'**
  String practiceRunnerSourcesCount(int count);

  /// Explains the sources sheet.
  ///
  /// In tr, this message translates to:
  /// **'Bu egzersizin dayandığı kaynaklar. Bağlantıyı kopyalayıp tarayıcında açabilirsin.'**
  String get practiceRunnerSourcesNote;

  /// Runner progress label: intro phase.
  ///
  /// In tr, this message translates to:
  /// **'Giriş'**
  String get practiceRunnerPhaseIntro;

  /// Runner progress label: the exercise itself.
  ///
  /// In tr, this message translates to:
  /// **'Egzersiz'**
  String get practiceRunnerPhasePlay;

  /// Runner progress label: result phase.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç'**
  String get practiceRunnerPhaseDone;

  /// Screen-reader label of the runner phase.
  ///
  /// In tr, this message translates to:
  /// **'Aşama {step}/{total}: {label}'**
  String practiceRunnerPhaseAnnounce(int step, int total, String label);

  /// Headline on the result screen.
  ///
  /// In tr, this message translates to:
  /// **'Egzersiz tamam!'**
  String get practiceRunnerCompleteTitle;

  /// Animated XP counter on the result screen.
  ///
  /// In tr, this message translates to:
  /// **'+{count} XP'**
  String practiceRunnerXpGain(int count);

  /// Screen-reader label for earned XP.
  ///
  /// In tr, this message translates to:
  /// **'{count} XP kazandın'**
  String practiceRunnerXpEarned(int count);

  /// Shown while the result is being saved.
  ///
  /// In tr, this message translates to:
  /// **'Kaydediliyor…'**
  String get practiceRunnerSaving;

  /// Shown when the result is saved.
  ///
  /// In tr, this message translates to:
  /// **'İlerlemen kaydedildi'**
  String get practiceRunnerSaved;

  /// Shown when saving failed; the result is kept.
  ///
  /// In tr, this message translates to:
  /// **'İlerlemen kaydedilemedi. Sonucun burada duruyor, tekrar dene.'**
  String get practiceRunnerSaveFailed;

  /// Button to retry saving.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar kaydet'**
  String get practiceRunnerRetrySave;

  /// Shown when the level is finished.
  ///
  /// In tr, this message translates to:
  /// **'Seviye tamamlandı!'**
  String get practiceRunnerLevelComplete;

  /// Exercises done in the level.
  ///
  /// In tr, this message translates to:
  /// **'Bu seviyede {done}/{total} egzersiz tamam'**
  String practiceRunnerLevelProgress(int done, int total);

  /// Hint on how to earn the level star.
  ///
  /// In tr, this message translates to:
  /// **'Seviyedeki tüm egzersizleri bitirince yıldız kazanırsın'**
  String get practiceRunnerLevelHint;

  /// Self-rating summary on the result screen.
  ///
  /// In tr, this message translates to:
  /// **'Öz değerlendirmen: {score}/{max} ({label})'**
  String practiceRunnerRatingSummary(int score, int max, String label);

  /// Dialog title when leaving a running exercise.
  ///
  /// In tr, this message translates to:
  /// **'Egzersizden çıkılsın mı?'**
  String get practiceRunnerLeaveTitle;

  /// Dialog body when leaving a running exercise.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi çıkarsan bu egzersizdeki ilerlemen kaydedilmez.'**
  String get practiceRunnerLeaveBody;

  /// Dialog title when leaving before the result is saved.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç henüz kaydedilmedi'**
  String get practiceRunnerLeaveUnsavedTitle;

  /// Dialog body when leaving before the result is saved.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi çıkarsan bu egzersizin sonucu kaybolur.'**
  String get practiceRunnerLeaveUnsavedBody;

  /// Dialog button to stay in the exercise.
  ///
  /// In tr, this message translates to:
  /// **'Burada kal'**
  String get practiceRunnerStay;

  /// Dialog button to leave the exercise.
  ///
  /// In tr, this message translates to:
  /// **'Çık'**
  String get practiceRunnerLeave;

  /// Intro of the fear-ladder builder.
  ///
  /// In tr, this message translates to:
  /// **'Zorlandığın konuşma durumlarını en kolaydan en zora doğru sıralayacaksın. Her basamağa 0–100 arası bir SUDS (sıkıntı) puanı ver: 0 hiç sıkıntı yok, 100 dayanılmaz.'**
  String get practiceLadderIntro;

  /// Heading of suggested ladder steps.
  ///
  /// In tr, this message translates to:
  /// **'Önerilerden seç'**
  String get practiceLadderSuggestions;

  /// Heading of the custom step field.
  ///
  /// In tr, this message translates to:
  /// **'Kendi basamağını ekle'**
  String get practiceLadderCustom;

  /// Hint text of the custom step field.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Markette fiyat sormak'**
  String get practiceLadderCustomHint;

  /// Tooltip of the add-step button.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get practiceLadderAdd;

  /// Error when the custom step is empty.
  ///
  /// In tr, this message translates to:
  /// **'Önce bir şeyler yaz.'**
  String get practiceLadderAddEmpty;

  /// Error when the custom step is too long.
  ///
  /// In tr, this message translates to:
  /// **'En fazla {max} karakter.'**
  String practiceLadderAddTooLong(int max);

  /// Error when the step already exists.
  ///
  /// In tr, this message translates to:
  /// **'Bu basamak zaten var.'**
  String get practiceLadderAddDuplicate;

  /// Error when the ladder is full.
  ///
  /// In tr, this message translates to:
  /// **'En fazla {max} basamak ekleyebilirsin.'**
  String practiceLadderAddFull(int max);

  /// Heading of the steps list with the minimum.
  ///
  /// In tr, this message translates to:
  /// **'Basamakların ({count}, en az {min})'**
  String practiceLadderYourSteps(int count, int min);

  /// Button that sorts the steps from easiest to hardest.
  ///
  /// In tr, this message translates to:
  /// **'Kolaydan zora sırala'**
  String get practiceLadderSort;

  /// Empty state of the steps list.
  ///
  /// In tr, this message translates to:
  /// **'Henüz basamak yok. Bir öneri seç ya da kendin yaz.'**
  String get practiceLadderEmpty;

  /// Pill on a step that has no SUDS score yet.
  ///
  /// In tr, this message translates to:
  /// **'Puanla'**
  String get practiceLadderRateMe;

  /// Screen-reader label of a SUDS slider.
  ///
  /// In tr, this message translates to:
  /// **'{step} için SUDS puanı'**
  String practiceLadderRateStep(String step);

  /// SUDS score value.
  ///
  /// In tr, this message translates to:
  /// **'SUDS {value}'**
  String practiceLadderSuds(int value);

  /// Screen-reader label of an unrated step.
  ///
  /// In tr, this message translates to:
  /// **'Puanlanmadı'**
  String get practiceLadderUnrated;

  /// Hint under a SUDS slider.
  ///
  /// In tr, this message translates to:
  /// **'0 rahat · 100 çok zor'**
  String get practiceLadderSudsScale;

  /// Tooltip to move a step up.
  ///
  /// In tr, this message translates to:
  /// **'Yukarı taşı'**
  String get practiceLadderMoveUp;

  /// Tooltip to move a step down.
  ///
  /// In tr, this message translates to:
  /// **'Aşağı taşı'**
  String get practiceLadderMoveDown;

  /// Hint: how many more steps are needed.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 basamak daha ekle} other{{count} basamak daha ekle}}'**
  String practiceLadderNeedMore(int count);

  /// Hint: how many steps still need a SUDS score.
  ///
  /// In tr, this message translates to:
  /// **'{count, plural, =1{1 basamağı daha puanla} other{{count} basamağı daha puanla}}'**
  String practiceLadderNeedRatings(int count);

  /// Button that saves the ladder.
  ///
  /// In tr, this message translates to:
  /// **'Merdiveni kaydet'**
  String get practiceLadderSave;

  /// Error when the ladder could not be saved.
  ///
  /// In tr, this message translates to:
  /// **'Merdiven kaydedilemedi. Tekrar dene.'**
  String get practiceLadderSaveFailed;

  /// Heading of the saved ladder.
  ///
  /// In tr, this message translates to:
  /// **'Korku merdivenin'**
  String get practiceLadderSavedTitle;

  /// Explains how to use the saved ladder.
  ///
  /// In tr, this message translates to:
  /// **'Kolaydan zora sıralı. Sıradaki basamağı gerçek hayatta dene, sonra tamamlandı olarak işaretle.'**
  String get practiceLadderSavedBody;

  /// Shown when every ladder step is done.
  ///
  /// In tr, this message translates to:
  /// **'Tüm basamakları tamamladın. Harika!'**
  String get practiceLadderAllDone;

  /// Number of ladder steps done.
  ///
  /// In tr, this message translates to:
  /// **'{done}/{total} tamam'**
  String practiceLadderDoneCount(int done, int total);

  /// Pill on the next ladder step to try.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki'**
  String get practiceLadderNextStep;

  /// Screen-reader label to mark a step done.
  ///
  /// In tr, this message translates to:
  /// **'{step} basamağını tamamlandı olarak işaretle'**
  String practiceLadderMarkDone(String step);

  /// Tooltip to mark a step done.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı olarak işaretle'**
  String get practiceLadderMarkDoneShort;

  /// Tooltip to undo a done mark.
  ///
  /// In tr, this message translates to:
  /// **'İşareti kaldır'**
  String get practiceLadderMarkUndone;

  /// Error when a done mark could not be saved.
  ///
  /// In tr, this message translates to:
  /// **'İşaret kaydedilemedi. Tekrar dene.'**
  String get practiceLadderDoneFailed;

  /// Button to edit the saved ladder.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get practiceLadderEdit;

  /// Thought record field: situation.
  ///
  /// In tr, this message translates to:
  /// **'Durum'**
  String get practiceThoughtSituation;

  /// Thought record field: automatic thought.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik düşünce'**
  String get practiceThoughtAutomatic;

  /// Thought record field: balanced thought.
  ///
  /// In tr, this message translates to:
  /// **'Dengeli düşünce'**
  String get practiceThoughtBalanced;

  /// Thought record field: evidence for the thought.
  ///
  /// In tr, this message translates to:
  /// **'Düşünceyi destekleyen kanıtlar'**
  String get practiceThoughtEvidenceFor;

  /// Thought record field: evidence against the thought.
  ///
  /// In tr, this message translates to:
  /// **'Düşünceye karşı kanıtlar'**
  String get practiceThoughtEvidenceAgainst;

  /// Heading of the worked example.
  ///
  /// In tr, this message translates to:
  /// **'Örnek bir düşünce kaydı'**
  String get practiceThoughtExampleTitle;

  /// Intro of the worked example.
  ///
  /// In tr, this message translates to:
  /// **'Önce örneğe bak: aynı olay, dengeli bir bakışla nasıl değişiyor?'**
  String get practiceThoughtExampleIntro;

  /// Button that starts a new thought record.
  ///
  /// In tr, this message translates to:
  /// **'Kendi kaydımı başlat'**
  String get practiceThoughtStart;

  /// Button that starts another thought record.
  ///
  /// In tr, this message translates to:
  /// **'Yeni kayıt'**
  String get practiceThoughtNew;

  /// Privacy note under the thought record.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtların yalnızca bu cihazda saklanır.'**
  String get practiceThoughtPrivacy;

  /// Error when earlier records could not be read.
  ///
  /// In tr, this message translates to:
  /// **'Önceki kayıtların okunamadı.'**
  String get practiceThoughtLoadFailed;

  /// Step counter of the thought record form.
  ///
  /// In tr, this message translates to:
  /// **'Adım {step}/{total}'**
  String practiceThoughtStepPosition(int step, int total);

  /// Form step title: situation.
  ///
  /// In tr, this message translates to:
  /// **'Ne oldu?'**
  String get practiceThoughtStepSituation;

  /// Form step title: automatic thought.
  ///
  /// In tr, this message translates to:
  /// **'Aklından ne geçti?'**
  String get practiceThoughtStepThought;

  /// Form step title: feelings.
  ///
  /// In tr, this message translates to:
  /// **'Ne hissettin?'**
  String get practiceThoughtStepFeelings;

  /// Form step title: evidence.
  ///
  /// In tr, this message translates to:
  /// **'Kanıtlara bak'**
  String get practiceThoughtStepEvidence;

  /// Form step title: balanced thought.
  ///
  /// In tr, this message translates to:
  /// **'Daha dengeli bir düşünce'**
  String get practiceThoughtStepBalanced;

  /// Form step title: re-rating.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi nasıl hissediyorsun?'**
  String get practiceThoughtStepRerate;

  /// Form hint: situation.
  ///
  /// In tr, this message translates to:
  /// **'Kısaca anlat: nerede, kiminle, ne yapıyordun?'**
  String get practiceThoughtHintSituation;

  /// Form hint: automatic thought.
  ///
  /// In tr, this message translates to:
  /// **'O anda aklına gelen ilk düşünceyi olduğu gibi yaz.'**
  String get practiceThoughtHintThought;

  /// Form hint: feelings.
  ///
  /// In tr, this message translates to:
  /// **'Bir ya da birkaç duygu seç, sonra ne kadar yoğun olduğunu işaretle.'**
  String get practiceThoughtHintFeelings;

  /// Form hint: evidence.
  ///
  /// In tr, this message translates to:
  /// **'Düşünceyi destekleyen ve ona karşı çıkan gerçekleri yaz. En az birini doldur.'**
  String get practiceThoughtHintEvidence;

  /// Form hint: balanced thought.
  ///
  /// In tr, this message translates to:
  /// **'Kanıtlara bakınca daha gerçekçi ve nazik bir düşünce ne olurdu?'**
  String get practiceThoughtHintBalanced;

  /// Form hint: re-rating.
  ///
  /// In tr, this message translates to:
  /// **'Dengeli düşünceyi okuyup duygunun yoğunluğunu yeniden değerlendir.'**
  String get practiceThoughtHintRerate;

  /// Placeholder: situation.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Kafede sipariş vermem gerekiyordu'**
  String get practiceThoughtPlaceholderSituation;

  /// Placeholder: automatic thought.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Takılırsam herkes bana gülecek'**
  String get practiceThoughtPlaceholderThought;

  /// Placeholder: evidence for.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Bir keresinde biri gülümsedi'**
  String get practiceThoughtPlaceholderEvidenceFor;

  /// Placeholder: evidence against.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Çoğu insan sabırla bekliyor'**
  String get practiceThoughtPlaceholderEvidenceAgainst;

  /// Placeholder: balanced thought.
  ///
  /// In tr, this message translates to:
  /// **'Örn. Takılsam da çoğu kişi beni dinler'**
  String get practiceThoughtPlaceholderBalanced;

  /// Slider label: intensity at the time.
  ///
  /// In tr, this message translates to:
  /// **'Duygu o an ne kadar yoğundu?'**
  String get practiceThoughtIntensityBefore;

  /// Slider label: intensity now.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi ne kadar yoğun?'**
  String get practiceThoughtIntensityAfter;

  /// Screen-reader value of an intensity slider.
  ///
  /// In tr, this message translates to:
  /// **'Yoğunluk {value} / 100'**
  String practiceThoughtIntensityValue(int value);

  /// Reminder of the earlier intensity.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıçtaki yoğunluk: {value}/100'**
  String practiceThoughtWasIntensity(int value);

  /// Feedback when intensity went down.
  ///
  /// In tr, this message translates to:
  /// **'Yoğunluk {count} puan azaldı.'**
  String practiceThoughtLower(int count);

  /// Feedback when intensity went up.
  ///
  /// In tr, this message translates to:
  /// **'Yoğunluk {count} puan arttı. Bu da olabilir; dengeli düşünceyi biraz daha sorgulamayı dene.'**
  String practiceThoughtHigher(int count);

  /// Feedback when intensity stayed the same.
  ///
  /// In tr, this message translates to:
  /// **'Yoğunluk aynı kaldı. Dengeli düşünceyi birkaç kez yinelemek yardımcı olabilir.'**
  String get practiceThoughtSame;

  /// Confirmation after saving a record.
  ///
  /// In tr, this message translates to:
  /// **'Düşünce kaydın kaydedildi.'**
  String get practiceThoughtSaved;

  /// Error when a record could not be saved.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt kaydedilemedi. Tekrar dene.'**
  String get practiceThoughtSaveFailed;

  /// Heading of earlier records.
  ///
  /// In tr, this message translates to:
  /// **'Önceki kayıtlarım'**
  String get practiceThoughtHistoryTitle;

  /// Button that opens earlier records.
  ///
  /// In tr, this message translates to:
  /// **'Önceki kayıtlarım ({count})'**
  String practiceThoughtHistoryButton(int count);

  /// Empty state of earlier records.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kaydın yok.'**
  String get practiceThoughtHistoryEmpty;

  /// Intensity before and after on a record card.
  ///
  /// In tr, this message translates to:
  /// **'{before} → {after}'**
  String practiceThoughtIntensityChange(int before, int after);

  /// Dialog title to delete a record.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt silinsin mi?'**
  String get practiceThoughtDeleteTitle;

  /// Dialog body to delete a record.
  ///
  /// In tr, this message translates to:
  /// **'Bu düşünce kaydı cihazından kalıcı olarak silinir.'**
  String get practiceThoughtDeleteBody;

  /// Error when a record could not be deleted.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt silinemedi. Tekrar dene.'**
  String get practiceThoughtDeleteFailed;

  /// Feeling: anxious.
  ///
  /// In tr, this message translates to:
  /// **'Kaygılı'**
  String get practiceFeelingAnxious;

  /// Feeling: embarrassed.
  ///
  /// In tr, this message translates to:
  /// **'Utanmış'**
  String get practiceFeelingEmbarrassed;

  /// Feeling: frustrated.
  ///
  /// In tr, this message translates to:
  /// **'Hayal kırıklığı'**
  String get practiceFeelingFrustrated;

  /// Feeling: sad.
  ///
  /// In tr, this message translates to:
  /// **'Üzgün'**
  String get practiceFeelingSad;

  /// Feeling: angry.
  ///
  /// In tr, this message translates to:
  /// **'Öfkeli'**
  String get practiceFeelingAngry;

  /// Feeling: tense.
  ///
  /// In tr, this message translates to:
  /// **'Gergin'**
  String get practiceFeelingTense;

  /// Play button of the video lesson.
  ///
  /// In tr, this message translates to:
  /// **'Oynat'**
  String get practiceVideoPlay;

  /// Replay button of the video lesson.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden oynat'**
  String get practiceVideoReplay;

  /// Heading and button of the practice step after the video.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi sen dene'**
  String get practiceVideoNowYouTry;

  /// Button that skips the video.
  ///
  /// In tr, this message translates to:
  /// **'Videoyu atla'**
  String get practiceVideoSkip;

  /// Tooltip: previous video segment.
  ///
  /// In tr, this message translates to:
  /// **'Önceki bölüm'**
  String get practiceVideoPreviousSegment;

  /// Tooltip: next video segment.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki bölüm'**
  String get practiceVideoNextSegment;

  /// Screen-reader label of the video timeline.
  ///
  /// In tr, this message translates to:
  /// **'Video zaman çizelgesi'**
  String get practiceVideoTimeline;

  /// Playback position and total length.
  ///
  /// In tr, this message translates to:
  /// **'{position} / {total}'**
  String practiceVideoTimePosition(String position, String total);

  /// Slow playback speed option.
  ///
  /// In tr, this message translates to:
  /// **'0,75×'**
  String get practiceVideoSpeedSlow;

  /// Normal playback speed option.
  ///
  /// In tr, this message translates to:
  /// **'1×'**
  String get practiceVideoSpeedNormal;

  /// Screen-reader label of the animated speaker.
  ///
  /// In tr, this message translates to:
  /// **'{technique} videosu. Şu an: {action}'**
  String practiceVideoStageLabel(String technique, String action);

  /// Heading of the recap list after the video.
  ///
  /// In tr, this message translates to:
  /// **'Hatırla'**
  String get practiceVideoRecap;

  /// Heading of the try-it items.
  ///
  /// In tr, this message translates to:
  /// **'Dene'**
  String get practiceVideoTryItems;

  /// Instruction when a video lesson has no try-it items.
  ///
  /// In tr, this message translates to:
  /// **'Tekniği kendi cümlelerinle dene: bir cümle seç ve şimdi söyle.'**
  String get practiceVideoTryFree;

  /// Finish button label before all try-it items are done.
  ///
  /// In tr, this message translates to:
  /// **'Hepsini dene ({tried}/{total})'**
  String practiceVideoTriedProgress(int tried, int total);

  /// Button to watch the video again.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar izle'**
  String get practiceVideoWatchAgain;

  /// Name of a video technique: Voice on the breath.
  ///
  /// In tr, this message translates to:
  /// **'Nefesle akan ses'**
  String get practiceVideoTechniqueBreathFlow;

  /// Name of a video technique: Easy onset.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak başlangıç'**
  String get practiceVideoTechniqueEasyOnset;

  /// Name of a video technique: Light contact.
  ///
  /// In tr, this message translates to:
  /// **'Hafif dokunuş'**
  String get practiceVideoTechniqueLightContact;

  /// Name of a video technique: Continuous voicing.
  ///
  /// In tr, this message translates to:
  /// **'Sürekli seslendirme'**
  String get practiceVideoTechniqueContinuousPhonation;

  /// Name of a video technique: Prolonged speech.
  ///
  /// In tr, this message translates to:
  /// **'Uzatılmış konuşma'**
  String get practiceVideoTechniqueProlongedSpeech;

  /// Name of a video technique: Pausing.
  ///
  /// In tr, this message translates to:
  /// **'Duraklama'**
  String get practiceVideoTechniquePausing;

  /// Name of a video technique: Identifying the moment.
  ///
  /// In tr, this message translates to:
  /// **'Takılma anını tanıma'**
  String get practiceVideoTechniqueIdentification;

  /// Name of a video technique: Voluntary stuttering.
  ///
  /// In tr, this message translates to:
  /// **'Gönüllü kekeleme'**
  String get practiceVideoTechniqueVoluntaryStuttering;

  /// Name of a video technique: Cancellation.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get practiceVideoTechniqueCancellation;

  /// Name of a video technique: Pull-out.
  ///
  /// In tr, this message translates to:
  /// **'Bloktan sıyrılma'**
  String get practiceVideoTechniquePullOut;

  /// Name of a video technique: Preparatory set.
  ///
  /// In tr, this message translates to:
  /// **'Hazırlık'**
  String get practiceVideoTechniquePreparatorySet;

  /// Name of a video technique: Eye contact.
  ///
  /// In tr, this message translates to:
  /// **'Göz teması'**
  String get practiceVideoTechniqueEyeContact;

  /// Name of a video technique: Self-disclosure.
  ///
  /// In tr, this message translates to:
  /// **'Kendini açma'**
  String get practiceVideoTechniqueSelfDisclosure;

  /// Name of a video action: Breathe in.
  ///
  /// In tr, this message translates to:
  /// **'Nefes al'**
  String get practiceVideoActionInhale;

  /// Name of a video action: Breathe out.
  ///
  /// In tr, this message translates to:
  /// **'Nefes ver'**
  String get practiceVideoActionExhale;

  /// Name of a video action: Hum.
  ///
  /// In tr, this message translates to:
  /// **'Mırıldan'**
  String get practiceVideoActionHum;

  /// Name of a video action: Voice on.
  ///
  /// In tr, this message translates to:
  /// **'Sesi aç'**
  String get practiceVideoActionVoiceOn;

  /// Name of a video action: Soft start.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak başla'**
  String get practiceVideoActionSoftStart;

  /// Name of a video action: Light touch.
  ///
  /// In tr, this message translates to:
  /// **'Hafif dokun'**
  String get practiceVideoActionLightTouch;

  /// Name of a video action: Stretch.
  ///
  /// In tr, this message translates to:
  /// **'Uzat'**
  String get practiceVideoActionStretch;

  /// Name of a video action: Link.
  ///
  /// In tr, this message translates to:
  /// **'Bağla'**
  String get practiceVideoActionLink;

  /// Name of a video action: Pause.
  ///
  /// In tr, this message translates to:
  /// **'Duraklama'**
  String get practiceVideoActionPause;

  /// Name of a video action: Tension.
  ///
  /// In tr, this message translates to:
  /// **'Gerginlik'**
  String get practiceVideoActionTense;

  /// Name of a video action: Freeze.
  ///
  /// In tr, this message translates to:
  /// **'Dondur'**
  String get practiceVideoActionFreeze;

  /// Name of a video action: Release.
  ///
  /// In tr, this message translates to:
  /// **'Bırak'**
  String get practiceVideoActionRelease;

  /// Name of a video action: Slide out.
  ///
  /// In tr, this message translates to:
  /// **'Kaydır'**
  String get practiceVideoActionSlide;

  /// Name of a video action: Repeat.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar'**
  String get practiceVideoActionRepeat;

  /// Name of a video action: Speak.
  ///
  /// In tr, this message translates to:
  /// **'Konuş'**
  String get practiceVideoActionSpeak;

  /// Name of a video action: Smile.
  ///
  /// In tr, this message translates to:
  /// **'Gülümse'**
  String get practiceVideoActionSmile;

  /// Name of a video action: Look up.
  ///
  /// In tr, this message translates to:
  /// **'Göz teması'**
  String get practiceVideoActionLook;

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

  /// Shows the optional age in years.
  ///
  /// In tr, this message translates to:
  /// **'{age} yaş'**
  String profileAgeYears(int age);

  /// Label for the optional full birth date.
  ///
  /// In tr, this message translates to:
  /// **'Doğum tarihi'**
  String get profileBirthLabel;

  /// Helper under the birth-date field.
  ///
  /// In tr, this message translates to:
  /// **'Takvimden seç veya gün ay yıl yaz. Noktalar kendiliğinden gelir. 13 ile 120 yaş arası.'**
  String get profileBirthHelper;

  /// Shown when the birth date is not a real date in range.
  ///
  /// In tr, this message translates to:
  /// **'Doğum tarihini gün.ay.yıl olarak yaz. 13 ile 120 yaş arasında olmalı.'**
  String get profileBirthInvalid;

  /// Opens the calendar popup.
  ///
  /// In tr, this message translates to:
  /// **'Takvimi aç'**
  String get profileBirthCalendar;

  /// Switches the calendar popup to a year grid.
  ///
  /// In tr, this message translates to:
  /// **'Yılı seç'**
  String get profileBirthChangeYear;

  /// Profile pill with the birth date and the age it implies.
  ///
  /// In tr, this message translates to:
  /// **'{date} · {age} yaş'**
  String profileBirthSummary(String date, int age);

  /// Opens the photo picker from settings.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf ekle'**
  String get profilePortraitPick;

  /// Clears the profile photo and saves that choice.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı kaldır'**
  String get profilePortraitClear;

  /// Stays on screen when a chosen photo cannot be prepared.
  ///
  /// In tr, this message translates to:
  /// **'Bu fotoğraf açılamadı. Başka bir görsel dene.'**
  String get profilePortraitError;

  /// Stays on screen when the prepared photo cannot be stored.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf bu cihaza kaydedilemedi. Yeniden dene.'**
  String get profilePortraitSaveError;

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

  /// Saves the name, optional age and photo together.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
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

  /// Confirmation after saving the name, age or photo.
  ///
  /// In tr, this message translates to:
  /// **'Bilgilerin kaydedildi.'**
  String get profileNameSaved;

  /// Error after the name, age or photo failed to save.
  ///
  /// In tr, this message translates to:
  /// **'Bilgilerin kaydedilemedi. Yeniden deneyebilirsin.'**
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

  /// Section title for practice notes the coach kept from conversations.
  ///
  /// In tr, this message translates to:
  /// **'Koçun notları'**
  String get progressCoachNotesTitle;

  /// Disclaimer under a coach note: not therapy, and the message text is not stored.
  ///
  /// In tr, this message translates to:
  /// **'Bu bir terapi değildir ve tanı koymaz. Not, yazdığın metni saklamaz; yalnızca fark edilen durumu ve bir pratik adımını bu cihazda tutar.'**
  String get progressCoachNoteDisclaimer;

  /// The technique the user had selected when the note was written.
  ///
  /// In tr, this message translates to:
  /// **'Odak: {focus}'**
  String progressCoachNoteFocus(String focus);

  /// Note title when the user asked how to practise or improve fluency.
  ///
  /// In tr, this message translates to:
  /// **'Pratik istiyorsun'**
  String get progressCoachNotePracticeTitle;

  /// Practice step for a general fluency question, based on speech restructuring.
  ///
  /// In tr, this message translates to:
  /// **'Akıcılık tek bir numarayla düzelmez. En güçlü kanıt, konuşmayı yeniden yapılandırmaktır: yumuşak başlangıç, hafif dokunuş, sürekli ses ve duraklama. Bir cümleyi yavaş söyle, ilk sesi yumuşak başlat. Yolculuğun 2. ve 3. galaksileri bunu adım adım çalıştırır.'**
  String get progressCoachNotePracticeBody;

  /// Note title when the user described a block.
  ///
  /// In tr, this message translates to:
  /// **'Takılıp kalma'**
  String get progressCoachNoteBlockTitle;

  /// Practice step for a block: pull-out, then cancellation.
  ///
  /// In tr, this message translates to:
  /// **'Kelime çıkmıyorsa zorlama. Bloğun içindeyken teması yumuşatıp kelimenin içinden çıkmayı dene. Olmazsa dur ve kelimeyi yumuşak başlangıçla yeniden söyle. Galaksi 4 bunu sırayla öğretir; bir terapistle pekiştirmek en iyisidir.'**
  String get progressCoachNoteBlockBody;

  /// Note title when the user described fear or avoidance.
  ///
  /// In tr, this message translates to:
  /// **'Korku ve kaçınma'**
  String get progressCoachNoteFearTitle;

  /// Practice step for fear and avoidance.
  ///
  /// In tr, this message translates to:
  /// **'Korku akıcılığı doğrudan değiştirmez ama konuşmayı küçültür. Korktuğun durumda tek bir kısa cümle seç. Gönüllü kekeleme ve düşünce kaydı bu korkuyu azaltmak için kullanılır. Galaksi 5 bunun yeridir.'**
  String get progressCoachNoteFearBody;

  /// Note title when the user talked about phone calls.
  ///
  /// In tr, this message translates to:
  /// **'Telefon'**
  String get progressCoachNotePhoneTitle;

  /// Practice step for phone calls.
  ///
  /// In tr, this message translates to:
  /// **'Telefonda ilk cümleyi sen aç. \'Merhaba, randevu almak istiyorum\' gibi kısa bir girişi önceden söyle ve öbeklerin arasında dur. Acele etme. Galaksi 6\'daki telefon pratiği bunun içindir.'**
  String get progressCoachNotePhoneBody;

  /// Note title when the user talked about a job interview.
  ///
  /// In tr, this message translates to:
  /// **'İş görüşmesi'**
  String get progressCoachNoteInterviewTitle;

  /// Practice step for job interviews, including optional self-disclosure.
  ///
  /// In tr, this message translates to:
  /// **'Görüşmede hızdan çok netlik işe yarar. Birkaç cümleyi duraklamalarla hazırla. İstersen kendini açabilirsin: \'Kekeliyorum, zamanımı alıyorum.\' Bu bir zorunluluk değil, bir seçenek.'**
  String get progressCoachNoteInterviewBody;

  /// Note title when the user talked about a presentation.
  ///
  /// In tr, this message translates to:
  /// **'Sunum'**
  String get progressCoachNotePresentationTitle;

  /// Practice step for presentations: phrasing and easy onset.
  ///
  /// In tr, this message translates to:
  /// **'Sunumu anlam öbeklerine böl. Her öbeği söyle, dur, sonra devam et. İlk kelimede yumuşak başlangıç yeter. Metni ezberlemek zorunda değilsin.'**
  String get progressCoachNotePresentationBody;

  /// Note title when the user described rushing.
  ///
  /// In tr, this message translates to:
  /// **'Acele'**
  String get progressCoachNoteRushTitle;

  /// Practice step for rushing: a pause between phrases, not a breath ritual.
  ///
  /// In tr, this message translates to:
  /// **'Acele takılmayı büyütür. Hızı bir basamak düşür: cümleyi uzatmadan, öbekler arasında kısa bir duraklama bırak. Nefes sesin taşıyıcısıdır; her kelimeden önce derin nefes almak bir yöntem değildir.'**
  String get progressCoachNoteRushBody;

  /// App bar title of the recordings screen.
  ///
  /// In tr, this message translates to:
  /// **'Ses kayıtları'**
  String get recordingsTitle;

  /// Heading of the recordings screen.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt ve sonuçlar'**
  String get recordingsHeading;

  /// Intro of the recordings screen.
  ///
  /// In tr, this message translates to:
  /// **'Sakladığın kayıt ve sonuçları buradan dinleyebilir, açabilir ve silebilirsin.'**
  String get recordingsIntro;

  /// Notice shown on web.
  ///
  /// In tr, this message translates to:
  /// **'Tarayıcıda kayıtlar yalnızca bu sekme açıkken saklanır; sekmeyi kapatınca silinir.'**
  String get recordingsWebNotice;

  /// Empty state title.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kayıt yok'**
  String get recordingsEmptyTitle;

  /// Empty state body.
  ///
  /// In tr, this message translates to:
  /// **'Alıştırmalarda ya da yeni bir kayıtla aldığın sesler burada görünür.'**
  String get recordingsEmptyBody;

  /// Fallback title of a take.
  ///
  /// In tr, this message translates to:
  /// **'Ses kaydı'**
  String get recordingsGenericTake;

  /// Kind of a stored result.
  ///
  /// In tr, this message translates to:
  /// **'Örnek sonuç'**
  String get recordingsKindExample;

  /// Kind of a stored result.
  ///
  /// In tr, this message translates to:
  /// **'Analiz sonucu'**
  String get recordingsKindAnalysis;

  /// Tooltip of the open-result button.
  ///
  /// In tr, this message translates to:
  /// **'Sonucu aç'**
  String get recordingsOpenResult;

  /// Tooltip of the per-item delete button.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get recordingsDeleteOne;

  /// Dialog title.
  ///
  /// In tr, this message translates to:
  /// **'Bu kayıt silinsin mi?'**
  String get recordingsDeleteTitle;

  /// Dialog body.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt ve varsa sonucu cihazından kalıcı olarak silinir.'**
  String get recordingsDeleteBody;

  /// Button that deletes everything.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü sil'**
  String get recordingsDeleteAll;

  /// Dialog title.
  ///
  /// In tr, this message translates to:
  /// **'Tüm kayıtlar silinsin mi?'**
  String get recordingsDeleteAllTitle;

  /// Dialog body.
  ///
  /// In tr, this message translates to:
  /// **'Tüm ses kayıtları ve değerlendirme sonuçları bu cihazdan kalıcı olarak silinir.'**
  String get recordingsDeleteAllBody;

  /// Snackbar after a failed deletion.
  ///
  /// In tr, this message translates to:
  /// **'Silinemedi. Yeniden dene.'**
  String get recordingsDeleteFailed;

  /// Button that opens the baseline recorder.
  ///
  /// In tr, this message translates to:
  /// **'Yeni başlangıç kaydı'**
  String get recordingsNewBaseline;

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

  /// Settings card title for making the published app public.
  ///
  /// In tr, this message translates to:
  /// **'Herkese aç'**
  String get settingsShareTitle;

  /// Explains that public access is changed on the apps dashboard, not in the app.
  ///
  /// In tr, this message translates to:
  /// **'Bunu uygulama içinden değiştiremiyorum. Açılan sayfada Access bölümüne gir, Who can access altında Public\'i seç. Public görünmüyorsa ekip yöneticisinin Apps panosunda herkese açık uygulamalara izin vermesi gerekir.'**
  String get settingsShareBody;

  /// Button that opens the app's access settings in the browser.
  ///
  /// In tr, this message translates to:
  /// **'Erişim sayfasını aç'**
  String get settingsShareAction;

  /// Snackbar when the access settings page could not be opened.
  ///
  /// In tr, this message translates to:
  /// **'Sayfa açılamadı. Tarayıcıda cursor.com/dashboard/apps adresini aç.'**
  String get settingsShareFailed;

  /// Title of the recording panel used inside exercises.
  ///
  /// In tr, this message translates to:
  /// **'Sesli deneme'**
  String get voiceTitle;

  /// Play button label for a recorded take.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı dinle'**
  String get voicePlay;

  /// Pause button label while a take plays.
  ///
  /// In tr, this message translates to:
  /// **'Duraklat'**
  String get voicePause;

  /// Spoken playback position, for example "0:03 of 0:10".
  ///
  /// In tr, this message translates to:
  /// **'{position} / {total}'**
  String voicePlaybackClock(String position, String total);

  /// Shown when a stored take was removed while the player was open.
  ///
  /// In tr, this message translates to:
  /// **'Bu kayıt artık bulunamıyor.'**
  String get voicePlaybackMissing;

  /// Shown when audio playback fails.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt çalınamadı. Yeniden dene.'**
  String get voicePlaybackFailed;

  /// Button that starts a microphone recording.
  ///
  /// In tr, this message translates to:
  /// **'Kayda başla'**
  String get voiceRecordStart;

  /// Button that stops the running recording.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı durdur'**
  String get voiceRecordStop;

  /// Button that replaces a take with a new recording.
  ///
  /// In tr, this message translates to:
  /// **'Yeniden kaydet'**
  String get voiceRecordAgain;

  /// Button that deletes a take.
  ///
  /// In tr, this message translates to:
  /// **'Kaydı sil'**
  String get voiceDelete;

  /// Title of the delete-take confirmation dialog.
  ///
  /// In tr, this message translates to:
  /// **'Bu kayıt silinsin mi?'**
  String get voiceDeleteTitle;

  /// Body of the delete-take confirmation dialog.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt bu cihazdan kalıcı olarak silinir.'**
  String get voiceDeleteBody;

  /// Error after a failed deletion.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt silinemedi. Yeniden dene.'**
  String get voiceDeleteFailed;

  /// Error after a failed save of a take.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt saklanamadı. Yeniden kaydetmeyi dene.'**
  String get voiceSaveFailed;

  /// Hint above the record button. maxLength is a clock like 3:00.
  ///
  /// In tr, this message translates to:
  /// **'Hazır olduğunda kaydet, sonra kendi sesini dinle. En fazla {maxLength} kayıt alınır.'**
  String voiceIdleHint(String maxLength);

  /// Shown while the microphone permission prompt is open.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon izni bekleniyor…'**
  String get voiceRequesting;

  /// Shown briefly after stopping a recording.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt saklanıyor…'**
  String get voiceSaving;

  /// Spoken status while recording; seconds is the elapsed time.
  ///
  /// In tr, this message translates to:
  /// **'{seconds, plural, =1{Kayıt alınıyor, 1 saniye} other{Kayıt alınıyor, {seconds} saniye}}'**
  String voiceRecordingStatus(int seconds);

  /// Spoken label of the live microphone level meter.
  ///
  /// In tr, this message translates to:
  /// **'Ses seviyesi'**
  String get voiceMeterLabel;

  /// Heading above the player once a take exists.
  ///
  /// In tr, this message translates to:
  /// **'Kaydın hazır'**
  String get voiceReadyTitle;

  /// Privacy note under the recording panel on phones.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlar yalnızca bu cihazda saklanır.'**
  String get voiceStoredOnDevice;

  /// Privacy note on web, where takes live in memory.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtlar bu sekme kapanana kadar saklanır; sonra silinir.'**
  String get voiceStoredInTab;

  /// Heading when local audio storage is not allowed yet.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt için izin gerekli'**
  String get voiceConsentTitle;

  /// Explains local audio consent before recording.
  ///
  /// In tr, this message translates to:
  /// **'Kayıtların yalnızca bu cihazda tutulur ve hiçbir yere gönderilmez. İzni istediğin zaman Ayarlar’dan kapatabilirsin.'**
  String get voiceConsentBody;

  /// Button that turns on local audio storage.
  ///
  /// In tr, this message translates to:
  /// **'Cihazda kaydetmeye izin ver'**
  String get voiceConsentEnable;

  /// Error after failing to turn on local audio storage.
  ///
  /// In tr, this message translates to:
  /// **'İzin kaydedilemedi. Yeniden dene.'**
  String get voiceConsentFailed;

  /// Heading shown to profiles under 18.
  ///
  /// In tr, this message translates to:
  /// **'Ses kaydı kapalı'**
  String get voiceMinorTitle;

  /// Explains why recording is disabled for minors.
  ///
  /// In tr, this message translates to:
  /// **'18 yaş altında ses kaydı kullanılamaz. Alıştırmayı yine de yapabilirsin; sesini kendi kulağınla takip et.'**
  String get voiceMinorBody;

  /// Button that opens system settings to allow the microphone.
  ///
  /// In tr, this message translates to:
  /// **'Ayarları aç'**
  String get voiceOpenSettings;

  /// Shown after the user declines the microphone prompt.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon izni verilmedi. Hazır olduğunda yeniden deneyebilirsin.'**
  String get voiceIssueDenied;

  /// Shown when permission is permanently denied.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon erişimi kapalı. Kayıt almak için tarayıcı ya da cihaz ayarlarından mikrofona izin ver.'**
  String get voiceIssueBlocked;

  /// Shown when no microphone API is available.
  ///
  /// In tr, this message translates to:
  /// **'Bu cihazda ya da tarayıcıda mikrofon kullanılamıyor. Web’de mikrofon için güvenli (https) bağlantı gerekir.'**
  String get voiceIssueUnsupported;

  /// Shown when starting a recording failed.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon açılamadı. Başka bir uygulama kullanıyor olabilir; kontrol edip yeniden dene.'**
  String get voiceIssueStartFailed;

  /// Shown when stopping a recording failed.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt tamamlanamadı. Mikrofonu kontrol edip yeniden kaydet.'**
  String get voiceIssueCaptureFailed;

  /// Shown when a take is under the minimum length.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt çok kısaydı. Biraz daha uzun kaydet.'**
  String get voiceIssueTooShort;

  /// Label of the vowel-onset exercise mode.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak başlangıç'**
  String get voiceOnsetModeVowel;

  /// Label of the consonant light-contact exercise mode.
  ///
  /// In tr, this message translates to:
  /// **'Hafif dokunuş'**
  String get voiceOnsetModeContact;

  /// Progress through the words of an onset exercise.
  ///
  /// In tr, this message translates to:
  /// **'{current} / {total}'**
  String voiceOnsetStep(int current, int total);

  /// Repetition counter for the current word.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar {current}/{total}'**
  String voiceOnsetRepetition(int current, int total);

  /// Instruction for the easy-onset mode.
  ///
  /// In tr, this message translates to:
  /// **'Önce nefesi hafifçe ver, sonra sesini yavaş yavaş aç. Sesli harfi uzatarak başla.'**
  String get voiceOnsetHowVowel;

  /// Instruction for the light-contact mode.
  ///
  /// In tr, this message translates to:
  /// **'Dudaklarını ya da dilini sertçe bastırma; hafifçe değdir ve sesi yumuşakça başlat.'**
  String get voiceOnsetHowContact;

  /// Privacy note for live onset feedback.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon yalnızca ses seviyesini ölçer; ses kaydedilmez.'**
  String get voiceOnsetMicNote;

  /// Hint before an attempt starts.
  ///
  /// In tr, this message translates to:
  /// **'Hazır olduğunda “Dene”ye bas, sonra sözcüğü söyle.'**
  String get voiceOnsetReadyHint;

  /// Shown while the room noise level is measured.
  ///
  /// In tr, this message translates to:
  /// **'Bir an sessiz kal…'**
  String get voiceOnsetCalibrating;

  /// Shown when the microphone is ready for the word.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi söyle!'**
  String get voiceOnsetSpeakNow;

  /// Shown while a voice is being measured.
  ///
  /// In tr, this message translates to:
  /// **'Dinliyorum…'**
  String get voiceOnsetListening;

  /// Button that starts a measured attempt.
  ///
  /// In tr, this message translates to:
  /// **'Dene'**
  String get voiceOnsetTry;

  /// Button that repeats the attempt for the same word.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar dene'**
  String get voiceOnsetTryAgain;

  /// Button that moves to the next word.
  ///
  /// In tr, this message translates to:
  /// **'Sıradaki'**
  String get voiceOnsetNext;

  /// Button to mark a word as practised without the microphone.
  ///
  /// In tr, this message translates to:
  /// **'Yaptım'**
  String get voiceOnsetManual;

  /// Confirmation after marking a word as practised by hand.
  ///
  /// In tr, this message translates to:
  /// **'Harika, bu sözcüğü çalıştın.'**
  String get voiceOnsetManualDone;

  /// Button that returns to measured practice after a microphone problem.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofonla dene'**
  String get voiceOnsetUseMic;

  /// Shown when the microphone cannot be used.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon kullanılamıyor. Alıştırmayı yine de yapabilirsin: sözcüğü söyle, sonra aşağıdan işaretle.'**
  String get voiceOnsetNoMic;

  /// Shown to minors, who cannot use the microphone.
  ///
  /// In tr, this message translates to:
  /// **'18 yaş altında mikrofon kapalıdır. Sözcüğü söyle, sonra aşağıdan işaretle.'**
  String get voiceOnsetNoMicMinor;

  /// Heading of the list of attempts.
  ///
  /// In tr, this message translates to:
  /// **'Denemelerin'**
  String get voiceOnsetHistory;

  /// Attempt chip: a soft onset.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak'**
  String get voiceOnsetHistorySoft;

  /// Attempt chip: an abrupt onset.
  ///
  /// In tr, this message translates to:
  /// **'Sert'**
  String get voiceOnsetHistoryHard;

  /// Attempt chip: no usable measurement.
  ///
  /// In tr, this message translates to:
  /// **'Ölçülemedi'**
  String get voiceOnsetHistoryUnmeasured;

  /// Attempt chip: marked as practised by hand.
  ///
  /// In tr, this message translates to:
  /// **'İşaretledim'**
  String get voiceOnsetHistoryManual;

  /// Feedback for a gradual onset.
  ///
  /// In tr, this message translates to:
  /// **'Yumuşak başlangıç, harika!'**
  String get voiceOnsetSoftTitle;

  /// Feedback for an abrupt onset.
  ///
  /// In tr, this message translates to:
  /// **'Biraz ani başladı'**
  String get voiceOnsetHardTitle;

  /// Measured rise time and target in milliseconds.
  ///
  /// In tr, this message translates to:
  /// **'Sesin {ms} ms’de yükseldi (hedef en az {target} ms).'**
  String voiceOnsetRise(int ms, int target);

  /// Tip after an abrupt vowel onset.
  ///
  /// In tr, this message translates to:
  /// **'Önce nefesi ver, sonra sesi yavaşça aç.'**
  String get voiceOnsetHardTipVowel;

  /// Tip after an abrupt light-contact onset.
  ///
  /// In tr, this message translates to:
  /// **'Dudağını ya da dilini daha hafif değdir, sesi yumuşakça başlat.'**
  String get voiceOnsetHardTipContact;

  /// Feedback when no voice was detected.
  ///
  /// In tr, this message translates to:
  /// **'Ses duyulmadı'**
  String get voiceOnsetNoVoiceTitle;

  /// Advice when no voice was detected.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofona biraz yaklaşıp sözcüğü tekrar söyle.'**
  String get voiceOnsetNoVoiceBody;

  /// Feedback when the voice was too faint.
  ///
  /// In tr, this message translates to:
  /// **'Ses çok hafifti'**
  String get voiceOnsetTooQuietTitle;

  /// Advice when the voice was too faint.
  ///
  /// In tr, this message translates to:
  /// **'Biraz daha yüksek sesle ve mikrofona yakın dene.'**
  String get voiceOnsetTooQuietBody;

  /// Feedback when background noise is too high.
  ///
  /// In tr, this message translates to:
  /// **'Ortam çok gürültülü'**
  String get voiceOnsetNoisyTitle;

  /// Advice when background noise is too high.
  ///
  /// In tr, this message translates to:
  /// **'Daha sessiz bir yere geçip yeniden dene.'**
  String get voiceOnsetNoisyBody;

  /// Feedback when the signal clipped.
  ///
  /// In tr, this message translates to:
  /// **'Ses mikrofonu zorladı'**
  String get voiceOnsetClippedTitle;

  /// Advice when the signal clipped.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofondan biraz uzaklaşıp yeniden dene.'**
  String get voiceOnsetClippedBody;

  /// Chip naming the technique to use while reading.
  ///
  /// In tr, this message translates to:
  /// **'Odak: {focus}'**
  String voiceReadingFocus(String focus);

  /// Button that decreases the reading text size.
  ///
  /// In tr, this message translates to:
  /// **'Yazıyı küçült'**
  String get voiceReadingSmaller;

  /// Button that increases the reading text size.
  ///
  /// In tr, this message translates to:
  /// **'Yazıyı büyüt'**
  String get voiceReadingLarger;

  /// Chip that turns on line-by-line highlighting.
  ///
  /// In tr, this message translates to:
  /// **'Satır satır'**
  String get voiceReadingLineMode;

  /// Button to highlight the previous line.
  ///
  /// In tr, this message translates to:
  /// **'Önceki'**
  String get voiceReadingPreviousLine;

  /// Button to highlight the next line.
  ///
  /// In tr, this message translates to:
  /// **'Sonraki'**
  String get voiceReadingNextLine;

  /// Position of the highlighted line.
  ///
  /// In tr, this message translates to:
  /// **'Satır {current} / {total}'**
  String voiceReadingLineCounter(int current, int total);

  /// Heading above the numbered technique steps.
  ///
  /// In tr, this message translates to:
  /// **'Adımlar'**
  String get voiceTechniqueSteps;

  /// Heading above the practice items.
  ///
  /// In tr, this message translates to:
  /// **'Şimdi çalış'**
  String get voiceTechniquePractise;

  /// Number of practice items ticked off.
  ///
  /// In tr, this message translates to:
  /// **'{done} / {total} çalışıldı'**
  String voiceTechniqueProgress(int done, int total);

  /// Hint under each practice item.
  ///
  /// In tr, this message translates to:
  /// **'Çalıştığında işaretle'**
  String get voiceTechniqueMark;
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
