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
  String get assessmentBaselineTitle => 'Başlangıç değerlendirmesi';

  @override
  String assessmentStepLabel(int current, int total) {
    return '$current. adım, toplam $total';
  }

  @override
  String get assessmentErrorTitle => 'İşlem tamamlanamadı';

  @override
  String get assessmentBusyLabel => 'Bir an bekle';

  @override
  String get assessmentBusyTitle => 'İşlem sürüyor';

  @override
  String get assessmentBusyBody => 'Mikrofon ya da sonuç hazırlanıyor.';

  @override
  String get assessmentRecordingLabel => 'Kayıt alınıyor';

  @override
  String get assessmentRecordingTitle => 'Kendi hızında konuş';

  @override
  String assessmentRecordingBody(int seconds) {
    return 'Hazır olduğunda durdur. Kayıt $seconds saniye sonra kendiliğinden durur.';
  }

  @override
  String get assessmentPreviewLabel => 'Kayıt önizlemesi';

  @override
  String get assessmentPreviewTitle => 'Ses örneğini dinle';

  @override
  String get assessmentPreviewBody =>
      'İstersen kaydını dinle ya da yeniden al. Kaydı saklamak zorunda değilsin.';

  @override
  String get assessmentDiscard => 'Kaydı sil';

  @override
  String get assessmentPrivacyTitle => 'Kayıt ve gizlilik';

  @override
  String get assessmentPreviewPrivacyAnalysis =>
      'Bu kayda özel onay vermedikçe ses cihazından çıkmaz.';

  @override
  String get assessmentPreviewPrivacyLocal =>
      'Ses cihazından çıkmaz; örnek sonuç konuşmanı analiz etmez.';

  @override
  String get assessmentRetainOn => 'Sonucu açtığında kayıt cihazında saklanır.';

  @override
  String get assessmentRetainOff =>
      'Saklama izni kapalı; önizlemedeki ses geçicidir.';

  @override
  String get assessmentOptionalLabel => 'İsteğe bağlı';

  @override
  String get assessmentPracticeLabel => 'Konuşma pratiği';

  @override
  String get assessmentBaselineIntroTitle => 'Kısa bir ses örneği ver';

  @override
  String get assessmentBaselineIntroBody =>
      'İstersen aşağıdaki cümleyi kendi hızında oku. Kayıt vermeden de örnek sonucu görebilirsin.';

  @override
  String get assessmentPracticeIntroTitle => 'Kısa bir kayıt al';

  @override
  String get assessmentPracticeIntroBody =>
      'Kendi hızında oku ya da bir konu hakkında konuş. Hazır hissettiğinde kayda başla.';

  @override
  String get assessmentPromptBaselineLabel => 'Okuma örneği';

  @override
  String get assessmentPromptTipLabel => 'Kayıt ipucu';

  @override
  String get assessmentPromptBaseline =>
      '“Merhaba, yarın için bir randevu almak istiyorum.”';

  @override
  String get assessmentPromptTip =>
      'Bir cümleyle başla. Duraklaman sorun değil.';

  @override
  String get assessmentMicPrivacyTitle => 'Mikrofon ve gizlilik';

  @override
  String get assessmentMicPrivacyAnalysis =>
      'İzin yalnızca kayıt başlatırken istenir. Ses ancak bu kayda özel onayınla analiz için gönderilir.';

  @override
  String get assessmentMicPrivacyLocal =>
      'İzin yalnızca kayıt başlatırken istenir. Ses cihazında kalır; örnek sonuç konuşmanı analiz etmez.';

  @override
  String get assessmentStart => 'Kayda başla';

  @override
  String get assessmentSkip => 'Kayıt olmadan devam et';

  @override
  String get assessmentRealAnalysis => 'Gerçek analizi seç';

  @override
  String get assessmentExampleResult => 'Örnek sonucu gör';

  @override
  String get assessmentSendTitle => 'Bu ses kaydı gönderilsin mi?';

  @override
  String assessmentSendBody(String host) {
    return 'Yalnız bu kayıt, analiz için $host sunucusuna HTTPS üzerinden gönderilir. Örnek sonuç için ses gönderilmez. Sonuç cihazında saklanır. Kaydın kalıcı olarak saklanması, ayrı ses saklama iznine bağlıdır.';
  }

  @override
  String get assessmentSendConfirm => 'Gönder ve analiz et';

  @override
  String get assessmentIssuePermissionDenied =>
      'Mikrofon izni verilmedi. İstersen tekrar dene.';

  @override
  String get assessmentIssuePermissionBlocked =>
      'Mikrofon izni kapalı. Kayıt almak için uygulama ya da tarayıcı ayarlarından izin ver.';

  @override
  String get assessmentIssueUnsupported =>
      'Bu cihazda ya da tarayıcıda mikrofon kullanılamıyor. Web’de mikrofon için güvenli (https) bağlantı gerekir.';

  @override
  String get assessmentIssueStartFailed =>
      'Kayıt başlatılamadı. Mikrofonu kontrol edip tekrar dene.';

  @override
  String get assessmentIssueRecordingFailed =>
      'Kayıt tamamlanamadı. Mikrofonu kontrol edip yeniden kaydet.';

  @override
  String get assessmentIssueTooShort =>
      'Kayıt çok kısaydı. Biraz daha uzun kaydet.';

  @override
  String get assessmentIssueDiscardFailed => 'Kayıt silinemedi. Yeniden dene.';

  @override
  String get assessmentIssueSaveFailed =>
      'Sonuç kaydedilemedi. Kaydın cihazında; tekrar dene.';

  @override
  String get assessmentIssueDraftCleanupFailed =>
      'Geçici ses kaydı silinemedi. Kaydı silmeyi yeniden dene.';

  @override
  String get assessmentIssueSettingsUnavailable =>
      'Ayarlar açılamadı. Mikrofon iznini cihaz ya da tarayıcı ayarlarından açabilirsin.';

  @override
  String get assessmentAnalysisNotSent =>
      'Ses gönderilmedi. Gerçek analiz için geçerli izin ve bir kayıt gerekli.';

  @override
  String get assessmentAnalysisUnreadable =>
      'Ses kaydı okunamadı. Yeni bir kayıt alıp tekrar dene.';

  @override
  String get assessmentAnalysisConsentChanged =>
      'İzin değiştiği için ses gönderilmedi.';

  @override
  String get assessmentAnalysisTimeout =>
      'Analiz zamanında yanıt vermedi. Kaydın cihazında; tekrar deneyebilirsin.';

  @override
  String get assessmentAnalysisBadResponse =>
      'Analiz yanıtı doğrulanamadı. Tekrar deneyebilirsin.';

  @override
  String get assessmentAnalysisUnreachable =>
      'Analiz hizmetine ulaşılamadı. Bağlantını kontrol edip tekrar dene.';

  @override
  String get assessmentAnalysisRejected =>
      'Analiz hizmeti bu kaydı işleyemedi. Tekrar deneyebilirsin.';

  @override
  String get assessmentExampleLabel => 'Örnek geri bildirim';

  @override
  String get assessmentExampleTitle => 'Örnek sonuç';

  @override
  String get assessmentExampleBody =>
      'Örnek puanlar sonucun nasıl görüneceğini gösterir. Performansını ölçmez.';

  @override
  String get assessmentResultTitle => 'Analiz sonucu';

  @override
  String get assessmentResultBody =>
      'Bu geri bildirim yalnızca bu ses örneğine aittir.';

  @override
  String get assessmentExampleNoteTitle =>
      'Örnek sonuç · konuşman analiz edilmedi';

  @override
  String get assessmentExampleNoteBody =>
      'Gösterilen puanlar sabittir; sesin kullanılmadığı için güven düzeyi yoktur.';

  @override
  String get assessmentLowConfidenceTitle => 'Güven düzeyi düşük';

  @override
  String get assessmentLowConfidenceBody =>
      'Puan gösterilmiyor. Daha sessiz bir yerde mikrofonu yaklaştır, birkaç cümle söyle ve yeniden dene.';

  @override
  String assessmentConfidence(int percent) {
    return 'Analizin güven düzeyi: %$percent';
  }

  @override
  String get assessmentScoreExample => 'Örnek puan';

  @override
  String get assessmentScoreOverall => 'Genel puan';

  @override
  String get assessmentFluency => 'Akıcılık';

  @override
  String get assessmentPace => 'Konuşma temposu';

  @override
  String get assessmentPauses => 'Duraklamalar';

  @override
  String assessmentRatingOutOf(int rating) {
    return '$rating / 100';
  }

  @override
  String get assessmentDisclaimer =>
      'Bu bir pratik geri bildirimidir; seviye tespiti veya tıbbi tanı değildir.';

  @override
  String get assessmentStoredNote =>
      'söz. sonucu ve varsa ses kaydını cihazında saklar. İstediğin zaman ikisini de silebilirsin.';

  @override
  String get assessmentStoredNoteTab =>
      'söz. sonucu cihazında saklar; ses kaydı bu sekme kapanana kadar tutulur. İstediğin zaman ikisini de silebilirsin.';

  @override
  String get assessmentDeleteResult => 'Sonucu sil';

  @override
  String get assessmentDeleteRecordingAndResult => 'Kaydı ve sonucu sil';

  @override
  String get assessmentDeleteTitle => 'Bu oturum silinsin mi?';

  @override
  String get assessmentDeleteBody =>
      'Varsa ses kaydı ve bu sonuç cihazından silinir.';

  @override
  String get assessmentDeleting => 'Oturum siliniyor';

  @override
  String get assessmentDeleteFailedTitle => 'Oturum silinemedi';

  @override
  String get assessmentDeleteFailedBody => 'Silme işlemini yeniden dene.';

  @override
  String get assessmentCloseResult => 'Sonucu kapat';

  @override
  String get coachScenarioCafeTitle => 'Kafede sipariş';

  @override
  String get coachScenarioCafeBlurb =>
      'İçecek ve atıştırmalık sipariş et, ödemeni yap.';

  @override
  String get coachScenarioCafePartner => 'Barista';

  @override
  String get coachScenarioCafeOpening => 'Merhaba, hoş geldiniz! Ne alırdınız?';

  @override
  String get coachScenarioCafeGoal =>
      'Bir içecek ve bir atıştırmalık sipariş et';

  @override
  String get coachScenarioPhoneTitle => 'Telefonla randevu';

  @override
  String get coachScenarioPhoneBlurb =>
      'Kliniği ara ve uygun bir gün ile saat belirle.';

  @override
  String get coachScenarioPhonePartner => 'Resepsiyonist';

  @override
  String get coachScenarioPhoneOpening =>
      'Alo, iyi günler! Size nasıl yardımcı olabilirim?';

  @override
  String get coachScenarioPhoneGoal => 'Randevu al ve gün ile saati netleştir';

  @override
  String get coachScenarioInterviewTitle => 'İş görüşmesi';

  @override
  String get coachScenarioInterviewBlurb =>
      'Kendini tanıt ve deneyimlerini anlat.';

  @override
  String get coachScenarioInterviewPartner => 'İK uzmanı';

  @override
  String get coachScenarioInterviewOpening =>
      'Merhaba, hoş geldiniz. Görüşmeye başlayalım mı?';

  @override
  String get coachScenarioInterviewGoal => 'Deneyimini ve motivasyonunu anlat';

  @override
  String get coachScenarioIntroductionTitle => 'Kendini tanıtma';

  @override
  String get coachScenarioIntroductionBlurb => 'Yeni bir iş arkadaşıyla tanış.';

  @override
  String get coachScenarioIntroductionPartner => 'Yeni iş arkadaşı';

  @override
  String get coachScenarioIntroductionOpening =>
      'Merhaba! Ben Deniz, bugün aramıza yeni katıldım. Sen kimsin?';

  @override
  String get coachScenarioIntroductionGoal =>
      'Kendini tanıt ve karşındakini tanı';

  @override
  String get coachScenarioDirectionsTitle => 'Yol tarifi sorma';

  @override
  String get coachScenarioDirectionsBlurb => 'Yoldan geçen birinden adres sor.';

  @override
  String get coachScenarioDirectionsPartner => 'Yoldan geçen';

  @override
  String get coachScenarioDirectionsOpening =>
      'Merhaba! Bir şey mi arıyorsunuz?';

  @override
  String get coachScenarioDirectionsGoal =>
      'Gitmek istediğin yeri sor ve tarifi anla';

  @override
  String get coachScenarioPresentationTitle => 'Sunum sonrası sorular';

  @override
  String get coachScenarioPresentationBlurb =>
      'Kısa bir sunumdan sonra dinleyicilerin sorularını yanıtla.';

  @override
  String get coachScenarioPresentationPartner => 'Dinleyici';

  @override
  String get coachScenarioPresentationOpening =>
      'Sunum için teşekkürler! Birkaç sorum olacak, olur mu?';

  @override
  String get coachScenarioPresentationGoal => 'Soruları sakin ve net yanıtla';

  @override
  String get coachScenarioDoctorTitle => 'Doktor muayenesi';

  @override
  String get coachScenarioDoctorBlurb =>
      'Şikâyetini anlat ve doktorun sorularını yanıtla.';

  @override
  String get coachScenarioDoctorPartner => 'Doktor';

  @override
  String get coachScenarioDoctorOpening =>
      'Merhaba, buyurun oturun. Sizi dinliyorum, şikâyetiniz nedir?';

  @override
  String get coachScenarioDoctorGoal => 'Şikâyetini anlat ve soruları yanıtla';

  @override
  String get coachScenarioSmallTalkTitle => 'Sohbet';

  @override
  String get coachScenarioSmallTalkBlurb =>
      'Hafta sonu, hobiler ve filmler hakkında rahat bir sohbet.';

  @override
  String get coachScenarioSmallTalkPartner => 'Tanıdık';

  @override
  String get coachScenarioSmallTalkOpening =>
      'Selam! Uzun zaman oldu, nasılsın?';

  @override
  String get coachScenarioSmallTalkGoal => 'Sohbeti birkaç tur sürdür';

  @override
  String get coachScenarioShoppingTitle => 'Alışveriş';

  @override
  String get coachScenarioShoppingBlurb =>
      'Mağazada ürün sor, beden ve renk seç.';

  @override
  String get coachScenarioShoppingPartner => 'Satış danışmanı';

  @override
  String get coachScenarioShoppingOpening =>
      'Hoş geldiniz! Yardımcı olabilir miyim?';

  @override
  String get coachScenarioShoppingGoal => 'Aradığın ürünü sor ve karar ver';

  @override
  String get coachScenarioComplaintTitle => 'Şikâyet etme';

  @override
  String get coachScenarioComplaintBlurb =>
      'Kusurlu bir ürün için nazikçe değişim ya da iade iste.';

  @override
  String get coachScenarioComplaintPartner => 'Müşteri temsilcisi';

  @override
  String get coachScenarioComplaintOpening =>
      'Merhaba, müşteri hizmetleri. Size nasıl yardımcı olabilirim?';

  @override
  String get coachScenarioComplaintGoal =>
      'Sorunu açıkla ve değişim ya da iade iste';

  @override
  String get coachTabTitle => 'Konuşma koçu';

  @override
  String get coachTabSubtitle =>
      'Gerçek konuşmalara yapay zekâ destekli bir partnerle hazırlan. Acele yok, sen hazır olunca yaz.';

  @override
  String get coachPickScenario => 'Bir senaryo seç';

  @override
  String get coachFreeChatTitle => 'Serbest sohbet';

  @override
  String get coachFreeChatBlurb =>
      'Günün, hobilerin ya da aklına gelen herhangi bir hafif konu hakkında konuş.';

  @override
  String get coachFreeChatPartner => 'Koç';

  @override
  String get coachFreeChatOpening =>
      'Merhaba! Bugün nasıl geçiyor? İstediğin bir şeyden bahsedebilirsin.';

  @override
  String get coachDifficultyEasy => 'Kolay';

  @override
  String get coachDifficultyMedium => 'Orta';

  @override
  String get coachDifficultyHard => 'Zor';

  @override
  String coachDifficultyLabel(String level) {
    return 'Zorluk: $level';
  }

  @override
  String get coachAiLabel => 'Yapay zekâ tarafından üretildi';

  @override
  String get coachSourceGrok => 'Grok';

  @override
  String get coachAiStatusOnTitle => 'Yapay zekâ açık';

  @override
  String get coachAiStatusOnBody =>
      'Mesajların ve sesli mesajların yanıt üretmek için söz. sunucusuna ve xAI\'a (Grok) gönderilir.';

  @override
  String get coachAiStatusOffTitle => 'Yapay zekâ kapalı';

  @override
  String get coachAiStatusOffBody =>
      'Koç yanıt verebilmek için yapay zekâya ihtiyaç duyar. Hiçbir şey cihazından çıkmıyor; istersen izin verebilirsin.';

  @override
  String get coachAiStatusUndecidedTitle => 'Yapay zekâ partneri';

  @override
  String get coachAiStatusUndecidedBody =>
      'İlk mesajından önce nasıl çalıştığını anlatıp iznini soracağız.';

  @override
  String get coachAiManage => 'Yapay zekâ ayarları';

  @override
  String get coachBack => 'Senaryolara dön';

  @override
  String get coachMenu => 'Daha fazla';

  @override
  String get coachYou => 'Sen';

  @override
  String coachBubbleYouSays(String text) {
    return 'Sen: $text';
  }

  @override
  String coachBubblePartnerSays(String name, String text) {
    return '$name: $text';
  }

  @override
  String coachPartnerTyping(String name) {
    return '$name yazıyor…';
  }

  @override
  String get coachInputLabel => 'Yanıtın';

  @override
  String get coachInputHint => 'Yazmadan önce yüksek sesle söyle…';

  @override
  String get coachSend => 'Gönder';

  @override
  String coachCharCount(int count, int max) {
    return '$count/$max';
  }

  @override
  String get coachSpeakAloudTip =>
      'İpucu: yanıtını önce sesli söyle, sonra yaz. Asıl pratik konuşmak.';

  @override
  String coachFocusChipLabel(String focus) {
    return 'Odak: $focus';
  }

  @override
  String get coachFocusChipNone => 'Odak seç';

  @override
  String get coachFocusPickerTitle => 'Hangi tekniğe odaklanmak istersin?';

  @override
  String get coachFocusNone => 'Odak yok';

  @override
  String get coachFocusEasyOnset => 'İlk sözcüklerde yumuşak başlangıç';

  @override
  String get coachFocusSlowPace => 'Yavaş ve rahat tempo';

  @override
  String get coachFocusPausing => 'Cümleler arasında duraklama';

  @override
  String get coachFocusLightContact => 'Hafif temas';

  @override
  String get coachClear => 'Konuşmayı temizle';

  @override
  String get coachClearTitle => 'Konuşma temizlensin mi?';

  @override
  String get coachClearBody => 'Mesajlar silinir ve konuşma baştan başlar.';

  @override
  String get coachFinishSession => 'Oturumu bitir';

  @override
  String get coachFinishTitle => 'Oturum bitsin mi?';

  @override
  String get coachFinishBody => 'Pratik süren ilerlemene kaydedilir.';

  @override
  String get coachFinishSave => 'Kaydet ve bitir';

  @override
  String get coachFinishDiscard => 'Kaydetmeden çık';

  @override
  String get coachKeepGoing => 'Devam et';

  @override
  String get coachSessionSaved => 'Oturum kaydedildi. Güzel çalışma!';

  @override
  String get coachSessionSaveFailed => 'Oturum kaydedilemedi. Tekrar dene.';

  @override
  String get coachErrorNetwork =>
      'Koça ulaşılamadı. Bağlantını kontrol edip tekrar dene.';

  @override
  String coachErrorRateLimited(int seconds) {
    return 'Çok hızlı gidiyoruz. $seconds sn sonra tekrar dene.';
  }

  @override
  String get coachErrorInvalid =>
      'Bu mesaj gönderilemedi. Daha kısa yazıp tekrar dene.';

  @override
  String get coachCrisisReply =>
      'Bunu paylaştığın için teşekkürler. Çok zor bir şey yaşıyor olabilirsin ve bununla yalnız kalmak zorunda değilsin. Bu uygulama acil destek veremez. Kendine zarar verme riskin varsa ya da güvende değilsen hemen 112\'yi ara; Türkiye dışındaysan yerel acil numaranı ara. Mümkünse şimdi güvendiğin birine ulaş.';

  @override
  String get coachCrisisCardTitle => 'Destek için';

  @override
  String get coachCrisisCardBody =>
      'Acil durumda 112\'yi ara. Türkiye dışındaysan yerel acil numaranı ara.';

  @override
  String get coachConsentTitle => 'Yapay zekâ partneriyle pratik';

  @override
  String get coachConsentIntro =>
      'Koç, söylediklerine ve yazdıklarına göre cevap veren gerçek bir yapay zekâ modelidir. Kullanmadan önce bilmen gerekenler:';

  @override
  String get coachConsentSent =>
      'Neler gönderilir: yazdığın mesajlar ve seçtiğin senaryo. Sesli mesaj gönderirsen ses kaydın yazıya çevrilmek üzere, koçun yanıtını sesli dinlersen yanıt metni de sese çevrilmek üzere gönderilir.';

  @override
  String get coachConsentRecipient =>
      'Kime gönderilir: söz. sunucusu ve yanıtı yazan, sesi yazıya ve yazıyı sese çeviren xAI.';

  @override
  String get coachConsentStorage =>
      'söz. yazdıklarını ve ses kayıtlarını saklamaz. Konuşma yalnızca bu ekran açıkken cihazında durur.';

  @override
  String get coachConsentPersonal =>
      'Kişisel bilgilerini paylaşma: gerçek adını, adresini, telefonunu, kimlik ya da sağlık bilgilerini yazma.';

  @override
  String get coachConsentMistakes =>
      'Yapay zekâ yanılabilir ve yanlış ya da garip şeyler söyleyebilir.';

  @override
  String get coachConsentNotTherapy =>
      'Bu bir terapi değildir ve dil ve konuşma terapistinin yerini tutmaz.';

  @override
  String get coachConsentAllow => 'Yapay zekâya izin ver';

  @override
  String get coachConsentDecline => 'Şimdi değil';

  @override
  String get coachConsentWithdraw => 'İznimi geri çek';

  @override
  String get coachConsentOfflineNote =>
      'İzin vermezsen koçla sohbet kapalı kalır; Pratik bölümündeki diğer egzersizler çalışmaya devam eder.';

  @override
  String get coachConsentGrantedNote =>
      'Şu an izin verilmiş durumda. İstediğin zaman geri çekebilirsin.';

  @override
  String get coachConsentSaveFailed => 'Tercihin kaydedilemedi. Tekrar dene.';

  @override
  String coachRoleplayGoal(String goal) {
    return 'Hedef: $goal';
  }

  @override
  String coachRoleplayTurnProgress(int done, int total) {
    return '$done/$total. tur';
  }

  @override
  String get coachRoleplayWrapTitle => 'Harika iş çıkardın!';

  @override
  String coachRoleplayWrapSummary(int count) {
    return '$count turluk bir konuşmayı tamamladın.';
  }

  @override
  String get coachRoleplayWrapWell => 'İyi giden şeyler';

  @override
  String get coachRoleplayWrapWell1 => 'Konuşmayı baştan sona sürdürdün.';

  @override
  String get coachRoleplayWrapWell2 =>
      'Gerçek bir durumu güvenli ortamda prova ettin.';

  @override
  String get coachRoleplayWrapWell3 => 'Her turda kendi hızında ilerledin.';

  @override
  String coachRoleplayWrapReminder(String focus) {
    return 'Teknik hatırlatması: $focus';
  }

  @override
  String get coachRoleplayWrapNext =>
      'Bir dahaki sefere bunu gerçek bir konuşmada da dene.';

  @override
  String get coachRoleplayFinish => 'Egzersizi bitir';

  @override
  String get coachPictureImageFallback => 'Resim yüklenemedi';

  @override
  String coachPicturePromptCounter(int current, int total) {
    return 'Soru $current/$total';
  }

  @override
  String get coachPicturePrev => 'Önceki soru';

  @override
  String get coachPictureNext => 'Sonraki soru';

  @override
  String get coachPictureAiBadge => 'Koçtan yeni soru';

  @override
  String get coachPictureAsk => 'Koçtan yeni sorular iste';

  @override
  String get coachPictureAsking => 'Koç sorular hazırlıyor…';

  @override
  String get coachPictureAsked => 'Yeni sorular eklendi. Kaydırarak bak.';

  @override
  String get coachPictureAskLimit => 'Yeterince soru var. Önce bunları konuş!';

  @override
  String coachPictureTimerLabel(String time) {
    return 'Konuşma süresi $time';
  }

  @override
  String coachPictureTarget(int seconds) {
    return 'Hedef: $seconds sn';
  }

  @override
  String get coachPictureStart => 'Konuşmaya başla';

  @override
  String get coachPicturePause => 'Duraklat';

  @override
  String get coachPictureResume => 'Devam et';

  @override
  String get coachPictureReset => 'Sıfırla';

  @override
  String get coachPictureReached =>
      'Hedefe ulaştın! Hazır olduğunda bitirebilirsin.';

  @override
  String get coachPictureFinish => 'Egzersizi bitir';

  @override
  String get coachPictureEarlyTitle => 'Hedef süreye ulaşmadın';

  @override
  String get coachPictureEarlyBody =>
      'Biraz daha konuşmak ister misin, yoksa şimdi bitirelim mi?';

  @override
  String get coachPictureEarlyFinish => 'Şimdi bitir';

  @override
  String get coachPictureEarlyContinue => 'Biraz daha konuş';

  @override
  String get coachPictureHint =>
      'Resmi dikkatle incele, sonra yüksek sesle anlat. Kaydetmek istersen aşağıdaki kaydı kullan.';

  @override
  String get coachErrorUnavailable =>
      'Yapay zekâ şu an yanıt veremiyor. Biraz sonra tekrar dene.';

  @override
  String get coachErrorConsentRequired =>
      'Koçun yanıt verebilmesi için yapay zekâya izin vermen gerekiyor.';

  @override
  String get coachVoiceStart => 'Sesli mesaj kaydet';

  @override
  String get coachVoiceStop => 'Durdur ve gönder';

  @override
  String get coachVoiceRequesting => 'Mikrofon izni bekleniyor…';

  @override
  String coachVoiceRecording(String time) {
    return 'Dinliyorum… $time';
  }

  @override
  String get coachVoiceTranscribing => 'Sesin yazıya çevriliyor…';

  @override
  String get coachVoiceRepliesAloud => 'Yanıtları sesli oku';

  @override
  String get coachVoiceListen => 'Dinle';

  @override
  String get coachVoiceStopListening => 'Durdur';

  @override
  String get coachVoiceSpeechLoading => 'Ses hazırlanıyor…';

  @override
  String get coachVoiceSpeaking => 'Koç konuşuyor…';

  @override
  String get coachVoiceMicDenied =>
      'Mikrofon izni verilmedi. Sesli mesaj için izin ver ya da yazarak devam et.';

  @override
  String get coachVoiceMicBlocked =>
      'Mikrofon engellenmiş. Tarayıcı ya da cihaz ayarlarından izin verip tekrar dene.';

  @override
  String get coachVoiceMicUnsupported =>
      'Bu tarayıcıda mikrofon kullanılamıyor. Güvenli (https) bir bağlantı ve mikrofon izni gerekir.';

  @override
  String get coachVoiceMicFailed =>
      'Kayıt başlatılamadı. Mikrofonunu kontrol edip tekrar dene.';

  @override
  String get coachVoiceTooShort =>
      'Kayıt çok kısaydı. Düğmeye basıp biraz daha konuş.';

  @override
  String get coachVoiceNoSpeech =>
      'Seni duyamadım. Mikrofona biraz daha yaklaşıp tekrar dene.';

  @override
  String coachErrorBusy(int seconds) {
    return 'Koç şu an meşgul. $seconds sn sonra tekrar dene.';
  }

  @override
  String get coachErrorSession => 'Bağlantı kısa bir an koptu. Tekrar dene.';

  @override
  String get coachSessionNotesTitle => 'Koç notları';

  @override
  String get coachSessionNotesHistory => 'Geçmiş';

  @override
  String get coachSessionNotesNext => 'Sıradaki adım';

  @override
  String get coachNextStepsTitle => 'Sıradaki adım';

  @override
  String get coachTechniqueEasyOnset => 'Yumuşak başlangıç';

  @override
  String get coachTechniqueLightContact => 'Hafif dokunuş';

  @override
  String get coachTechniqueContinuousVoicing => 'Sürekli ses';

  @override
  String get coachTechniqueProlongedSpeech => 'Uzatılmış konuşma';

  @override
  String get coachTechniquePausing => 'Duraklama';

  @override
  String get coachTechniqueRateControl => 'Hız ayarı';

  @override
  String get coachTechniqueCancellation => 'Düzeltme';

  @override
  String get coachTechniquePullOut => 'Bloktan sıyrılma';

  @override
  String get coachTechniquePreparatorySet => 'Hazırlık';

  @override
  String get coachTechniqueVoluntaryStuttering => 'Gönüllü kekeleme';

  @override
  String get coachTechniqueDesensitization => 'Duyarsızlaşma';

  @override
  String get coachTechniqueSelfDisclosure => 'Kendini açma';

  @override
  String get coachTechniqueCognitiveRestructuring => 'Düşünceyi yeniden kurma';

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

  @override
  String get engagementPlanLoading => 'Plan hazırlanıyor.';

  @override
  String get engagementPlanError => 'Plan okunamadı. Pratiğin duruyor.';

  @override
  String get engagementPlanRetry => 'Planı yenile';

  @override
  String get engagementPlanClose => 'Planı kapat';

  @override
  String get engagementPlanChip => 'Plan';

  @override
  String get engagementPlanChipWarning =>
      'Bugünün planı kapalı. Günlük pay duruyor.';

  @override
  String get engagementTodayTitle => 'Bugünün planı';

  @override
  String engagementDoseLabel(int done, int goal) {
    return '$done / $goal dk';
  }

  @override
  String engagementDoseSemantics(int done, int goal) {
    return 'Bugün $done dakika, günlük pay $goal dakika.';
  }

  @override
  String get engagementDoseMet => 'Bugünkü pay tamam. Bu kadar yeter.';

  @override
  String engagementNextExercise(String title) {
    return 'Sıradaki: $title';
  }

  @override
  String get engagementJourneyReplay =>
      'Açık seviyelerin hepsi tamam. Tekrar etmek beceriyi sıcak tutar.';

  @override
  String get engagementNoExercise => 'Haritada açık bir egzersiz yok.';

  @override
  String get engagementOpenPractice => 'Bu adıma geç';

  @override
  String get engagementRestartAction => 'Kısa bir başlangıç';

  @override
  String get engagementGentleRestart =>
      'Kısa bir seans, yeniden başlamanın nazik yolu.';

  @override
  String engagementFreezeReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seri koruması hazır',
      one: '1 seri koruması hazır',
    );
    return '$_temp0';
  }

  @override
  String get engagementFreezeUsed =>
      'Dünkü boşluğu bir koruma kapattı. Serin duruyor.';

  @override
  String get engagementWelcomeTitle => 'Tekrar hoş geldin';

  @override
  String get engagementWelcomeBody =>
      'Ara vermek bu yolun parçası. Birkaç dakika fazlasıyla yeter.';

  @override
  String get engagementWelcomeDismiss => 'Tamam, buradayım';

  @override
  String engagementCoachSuggestion(String scenario) {
    return 'Koç fikri: $scenario';
  }

  @override
  String engagementRankSemantics(String name) {
    return 'Rütbe: $name';
  }

  @override
  String engagementRankNext(String name, int xp) {
    return '$name için $xp XP';
  }

  @override
  String get engagementRankMax => 'En yüksek rütbe. Sende kalır.';

  @override
  String get engagementRankHeading => 'Rütbe';

  @override
  String get engagementRankStardust => 'Yıldız tozu';

  @override
  String get engagementRankObserver => 'Gözlemci';

  @override
  String get engagementRankScout => 'İzci';

  @override
  String get engagementRankWayfinder => 'Yol bulan';

  @override
  String get engagementRankPilot => 'Pilot';

  @override
  String get engagementRankCaptain => 'Kaptan';

  @override
  String get engagementRankExplorer => 'Kaşif';

  @override
  String get engagementRankVoyager => 'Yolcu';

  @override
  String get engagementRankConstellation => 'Takımyıldız';

  @override
  String get engagementRankLightyear => 'Işık yılı';

  @override
  String get engagementBadgeHeading => 'Rozetler';

  @override
  String engagementBadgeProgress(int unlocked, int total) {
    return '$unlocked / $total';
  }

  @override
  String engagementBadgeLocked(String title, String body) {
    return '$title. Henüz değil. $body';
  }

  @override
  String engagementBadgeUnlocked(String title, String body) {
    return '$title. Açıldı. $body';
  }

  @override
  String get engagementBadgeFirstSessionTitle => 'İlk adım';

  @override
  String get engagementBadgeFirstSessionBody =>
      'İlk egzersizi bitirdin. Yolculuk başladı.';

  @override
  String get engagementBadgeFirstRecordingTitle => 'İlk kayıt';

  @override
  String get engagementBadgeFirstRecordingBody =>
      'Sesini kaydettin. Dinlemek, yargılamak değil fark etmektir.';

  @override
  String get engagementBadgeFirstRealWorldTitle => 'İlk gerçek adım';

  @override
  String get engagementBadgeFirstRealWorldBody =>
      'Korku merdiveninde gerçek bir adımı işaretledin.';

  @override
  String get engagementBadgeWeekStreakTitle => 'Yedi gün';

  @override
  String get engagementBadgeWeekStreakBody =>
      'Yedi gün pratik. Ara günler de bu yolun parçası.';

  @override
  String get engagementBadgeMonthStreakTitle => 'Otuz gün';

  @override
  String get engagementBadgeMonthStreakBody =>
      'Otuz gün. Bu, hız değil devamlılık.';

  @override
  String get engagementBadgeFirstGalaxyTitle => 'İlk galaksi';

  @override
  String get engagementBadgeFirstGalaxyBody =>
      'Bir galaksinin bütün seviyeleri tamam.';

  @override
  String get engagementBadgeThreeGalaxiesTitle => 'Üç galaksi';

  @override
  String get engagementBadgeThreeGalaxiesBody =>
      'Üç galaksi bitti. Harita genişliyor.';

  @override
  String get engagementBadgeHalfwayJourneyTitle => 'Yolun yarısı';

  @override
  String get engagementBadgeHalfwayJourneyBody =>
      'Seviyelerin yarısı geride. Kalanı da kendi hızında.';

  @override
  String get engagementBadgeFirstCoachTitle => 'İlk koç sahnesi';

  @override
  String get engagementBadgeFirstCoachBody => 'Koçla ilk sahneyi denedin.';

  @override
  String get engagementBadgeFirstThoughtTitle => 'İlk düşünce kaydı';

  @override
  String get engagementBadgeFirstThoughtBody =>
      'Bir düşünce kaydı tuttun. Düşünce, gerçek değil.';

  @override
  String get engagementBadgeVoluntaryRepsTitle => 'On gönüllü tekrar';

  @override
  String get engagementBadgeVoluntaryRepsBody =>
      'On gönüllü kekemelik tekrarı. Kontrol sende.';

  @override
  String get engagementBadgeTenSessionsTitle => 'On egzersiz';

  @override
  String get engagementBadgeTenSessionsBody =>
      'On egzersiz. Kısa tekrarlar beceriyi yerleştirir.';

  @override
  String get engagementBadgeHourOfPracticeTitle => 'Bir saat';

  @override
  String get engagementBadgeHourOfPracticeBody =>
      'Toplam bir saat. Dakikalar birikti.';

  @override
  String get engagementBadgeComebackTitle => 'Geri dönüş';

  @override
  String get engagementBadgeComebackBody =>
      'Ara verdin ve döndün. Dönmek yeter.';

  @override
  String get engagementBadgeThreeStarsTitle => 'Üç yıldız';

  @override
  String get engagementBadgeThreeStarsBody =>
      'Bir seviyede üç yıldız. Tekrar, pekiştirir.';

  @override
  String get engagementCelebrateHeading => 'Yeni bir rozet';

  @override
  String get engagementCelebrateAction => 'Bunu saklıyorum';

  @override
  String get engagementRecapHeading => 'Bu hafta';

  @override
  String engagementRecapMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String engagementRecapDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gün pratik',
      one: '1 gün pratik',
    );
    return '$_temp0';
  }

  @override
  String engagementRecapExercises(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count egzersiz',
      one: '1 egzersiz',
    );
    return '$_temp0';
  }

  @override
  String engagementRecapLevels(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seviye bitti',
      one: '1 seviye bitti',
    );
    return '$_temp0';
  }

  @override
  String get engagementRecapOpen =>
      'Hafta yeni. Kısa bir seans bile bu haftayı başlatır.';

  @override
  String get engagementRecapEasier =>
      'Bu hafta konuşman sana daha kolay gelmiş. Güzel bir iz.';

  @override
  String get engagementRecapHarder =>
      'Bu hafta biraz daha zor gelmiş. Zor haftalar olur; kısa ve yumuşak pratik de sayılır.';

  @override
  String get engagementRecapGoal =>
      'Haftalık süre doldu. Ritmi bozmadan devam etmek yeterli.';

  @override
  String get engagementRecapCoach =>
      'İki gündür buradasın. Koçla kısa bir sahne iyi bir sonraki adım olabilir.';

  @override
  String get engagementRecapSteady =>
      'Küçük adımlar birikiyor. Aynı tempo yeterli.';

  @override
  String get engagementReminderHeading => 'Günlük hatırlatma';

  @override
  String get engagementReminderBody =>
      'İstediğin saatte kısa bir davet. Kapalıyken hiçbir bildirim gitmez.';

  @override
  String get engagementReminderSwitch => 'Hatırlatmayı aç';

  @override
  String engagementReminderTime(String time) {
    return 'Saat $time';
  }

  @override
  String get engagementReminderFallback =>
      'Sistem bildirimi kapalıysa söz. açıkken, seçtiğin saatten sonra kısa bir not görünür.';

  @override
  String get engagementReminderSaveError =>
      'Hatırlatma kaydedilemedi. Tekrar deneyebilirsin.';

  @override
  String get engagementBannerHeading => 'Kısa bir pratik için iyi bir an';

  @override
  String get engagementBannerBody =>
      'Bugünkü pay henüz duruyor. Birkaç dakika yeter.';

  @override
  String get engagementBannerDismiss => 'Sonra';

  @override
  String get engagementBannerAction => 'Şimdi başla';

  @override
  String get engagementNotifyTitle => 'Kısa bir pratik';

  @override
  String get engagementNotifyBody =>
      'Birkaç dakika yeterli. Hazır olduğunda söz. burada.';

  @override
  String get intakeTitle => 'Tanıma testleri';

  @override
  String get intakeHomeBody =>
      'Konuşmanın senin için nerede kolay, nerede zor olduğunu birlikte görelim. Bu bir tanı değildir; pratik planını sana göre kurmak için kısa bir bakıştır.';

  @override
  String get intakeHomeDuration =>
      'Yaklaşık 12–18 dakika. Her bölümü atlayabilirsin ve kaldığın yer kaydedilir.';

  @override
  String get intakeDisclaimer =>
      'Bu sonuç bir tanı, tedavi veya ilaç önerisi değildir. Yetişkinlikte başlayan, ani değişen ya da nörolojik bir olaydan sonra gelen kekemelik için bir doktora veya nöroloğa görün.';

  @override
  String get intakeStart => 'Şimdi başla';

  @override
  String get intakeResume => 'Kaldığın yerden devam et';

  @override
  String get intakeViewResults => 'Sonuçları gör';

  @override
  String get intakeRetake => 'Yeniden yap';

  @override
  String get intakeDiscardDraft => 'Taslağı sil';

  @override
  String get intakeSettingsTitle => 'Tanıma testleri';

  @override
  String get intakeSettingsBody => 'Başla, devam et veya sonuçlarına bak.';

  @override
  String get intakeProgressTitle => 'Profilin';

  @override
  String get intakeProgressEmpty =>
      'Henüz bir tanıma testin yok. İstersen ayarlardan başlayabilirsin.';

  @override
  String intakeProgressSeverity(int score) {
    return 'Tipik hafta: $score/8';
  }

  @override
  String get intakeTrendFirst => 'Bu ilk puanın. Sonraki testte kıyaslarız.';

  @override
  String get intakeTrendEasier =>
      'Bir önceki teste göre tipik haftan daha hafif.';

  @override
  String get intakeTrendSame => 'Tipik haftan bir önceki testle aynı.';

  @override
  String get intakeTrendHarder =>
      'Bir önceki teste göre tipik haftan daha zor.';

  @override
  String get intakeTrendUnrated => 'Bu testte şiddet puanı yok.';

  @override
  String get intakeOnboardingTitle => 'Seni daha iyi tanıyalım';

  @override
  String get intakeOnboardingBody =>
      'İstersen kısa bir tanıma testi yapalım. Konuşmanın nerede zorlandığını görür, pratik planını ona göre kurarız. Bu bir tanı değildir. Şimdi başlamazsan istediğin zaman Ayarlar’dan açabilirsin.';

  @override
  String get intakeOnboardingStart => 'Şimdi başla';

  @override
  String get intakeOnboardingLater => 'Sonra';

  @override
  String get intakeReminderTitle => 'Önce seni tanıyalım mı?';

  @override
  String get intakeReminderBody =>
      'Tanıma testi, pratik ve koç sahnesini sana göre ayarlar. Yaklaşık 12–18 dakika sürer ve bir tanı değildir. Şimdi yapmak zorunda değilsin.';

  @override
  String get intakeReminderNow => 'Şimdi yap';

  @override
  String get intakeReminderLater => 'Sonra';

  @override
  String intakeModuleStep(int current, int total) {
    return '$current / $total';
  }

  @override
  String get intakeModuleBackgroundTitle => 'Öykü';

  @override
  String get intakeModuleBackgroundBody =>
      'Kekemeliğin ne zaman başladığını, daha önce destek alıp almadığını ve şu an yanında kim olduğunu soruyoruz.';

  @override
  String get intakeModuleSpeechTitle => 'Konuşma davranışları';

  @override
  String get intakeModuleSpeechBody =>
      'Son haftalarda konuşmanda neleri fark ettiğini işaretle. Bilmediğin maddeyi boş bırakabilirsin.';

  @override
  String get intakeModuleSeverityTitle => 'Şiddet ve değişkenlik';

  @override
  String get intakeModuleSeverityBody =>
      '0 hiç kekemelik olmadığı, 8 aşırı şiddetli olduğu bir cetvel. Tipik, en iyi ve en zor haftanı işaretle.';

  @override
  String get intakeModuleAvoidanceTitle => 'Kaçınma ve güvence';

  @override
  String get intakeModuleAvoidanceBody =>
      'Konuşmayı kolaylaştırmak için kullandığın yollar. Sık kullanman bir başarısızlık değildir.';

  @override
  String get intakeModuleFeelingsTitle => 'Duygular ve düşünceler';

  @override
  String get intakeModuleFeelingsBody =>
      'Konuşmayla ilgili duygular ve iki kısa tarama soru çifti. Bunlar tanı koymaz; nasıl hissettiğini anlamamıza yardım eder.';

  @override
  String get intakeModuleImpactTitle => 'Yaşam, hedefler, hazırlık';

  @override
  String get intakeModuleImpactBody =>
      'Konuşmanın yaşamındaki yerini, neyi değiştirmek istediğini ve ne kadar hazır hissettiğini soruyoruz.';

  @override
  String get intakeModuleSampleTitle => 'Konuşma örneği';

  @override
  String get intakeModuleSampleBody =>
      'İstersen kısa bir okuma ve bir dakikalık serbest konuşma kaydı al. Kayıt cihazında kalır; izin vermeden gönderilmez.';

  @override
  String get intakeModuleFollowupTitle => 'Ek sorular';

  @override
  String get intakeModuleFollowupBody =>
      'Cevaplarına göre üç kısa soru. İstersen boş bırakıp bitirebilirsin.';

  @override
  String get intakeOnsetLabel => 'Kekemelik ne zaman başladı?';

  @override
  String get intakeOnsetChildhood => 'Çocuklukta';

  @override
  String get intakeOnsetAdolescence => 'Ergenlikte';

  @override
  String get intakeOnsetAdulthood => 'Yetişkinlikte';

  @override
  String get intakeOnsetUnsure => 'Emin değilim';

  @override
  String get intakeFamilyLabel => 'Ailende kekemelik var mı?';

  @override
  String get intakeFamilyYes => 'Evet';

  @override
  String get intakeFamilyNo => 'Hayır';

  @override
  String get intakeFamilyUnsure => 'Bilmiyorum';

  @override
  String get intakeTherapyLabel => 'Dil ve konuşma terapisi aldın mı?';

  @override
  String get intakeTherapyNone => 'Hayır';

  @override
  String get intakeTherapyPast => 'Eskiden aldım';

  @override
  String get intakeTherapyCurrent => 'Şu anda alıyorum';

  @override
  String get intakeSlpLabel =>
      'Şu anda bir dil ve konuşma terapistiyle çalışıyor musun?';

  @override
  String get intakeYes => 'Evet';

  @override
  String get intakeNo => 'Hayır';

  @override
  String get intakeLanguagesLabel => 'Hangi dillerde konuşuyorsun?';

  @override
  String get intakeLanguageTr => 'Türkçe';

  @override
  String get intakeLanguageEn => 'İngilizce';

  @override
  String get intakeLanguageOther => 'Başka bir dil';

  @override
  String get intakeSupportLabel => 'Şu anda en çok kimden destek alıyorsun?';

  @override
  String get intakeSupportNone => 'Kimse';

  @override
  String get intakeSupportFamily => 'Aile veya arkadaşlar';

  @override
  String get intakeSupportSlp => 'Terapistim';

  @override
  String get intakeSupportSelfHelp => 'Kendi kendine yardım grubu';

  @override
  String get intakeSupportOther => 'Başka';

  @override
  String get intakeRedFlagsLabel => 'Bunlardan biri seni anlatıyor mu?';

  @override
  String get intakeRedFlagAdult => 'Kekemelik yetişkinlikte başladı';

  @override
  String get intakeRedFlagNeurological =>
      'İnme, kafa travması veya nörolojik bir hastalıktan sonra başladı';

  @override
  String get intakeRedFlagMedication =>
      'Bir ilaç değişikliğinden sonra başladı veya değişti';

  @override
  String get intakeRedFlagSudden => 'Son zamanlarda birden değişti';

  @override
  String get intakeReferralTitle => 'Bir hekime danışmak iyi olur';

  @override
  String get intakeReferralBody =>
      'Yetişkinlikte başlayan, ani değişen veya nörolojik bir olaydan sonra gelen konuşma farkı için bir doktora veya nöroloğa görünmeni öneririz. Bu bir acil alarm değildir. Pratiğe yine de devam edebilirsin.';

  @override
  String get intakeSpeechPrompt => 'Son haftalarda bunu ne kadar yaşadın?';

  @override
  String get intakeSpeechRepetitions => 'Ses veya hece tekrarları';

  @override
  String get intakeSpeechProlongations => 'Uzatmalar';

  @override
  String get intakeSpeechBlocks => 'Takılmalar, sesin çıkmaması';

  @override
  String get intakeSpeechTension => 'Yüz, çene veya boyunda gerginlik';

  @override
  String get intakeSpeechSecondary =>
      'Göz kırpma, baş hareketi gibi ek davranışlar';

  @override
  String get intakeClutterTitle => 'Hız ve anlaşılırlık';

  @override
  String get intakeClutterRate => 'Konuşmam çok hızlı veya düzensiz olur';

  @override
  String get intakeClutterCollapsing =>
      'Heceleri yutar veya kelimeleri birbirine karıştırırım';

  @override
  String get intakeClutterUnderstanding =>
      'İnsanlar ne dediğimi anlamadığını söyler';

  @override
  String get intakeClutterAwareness =>
      'Hızlandığımı ben fark etmem, başkası söyler';

  @override
  String get intakeFrequency0 => 'Hiç';

  @override
  String get intakeFrequency1 => 'Bazen';

  @override
  String get intakeFrequency2 => 'Sık sık';

  @override
  String get intakeFrequency3 => 'Neredeyse her zaman';

  @override
  String get intakeCamperdownHelp => '0 hiç kekemelik yok. 8 aşırı şiddetli.';

  @override
  String get intakeSeverityTypical => 'Tipik bir hafta';

  @override
  String get intakeSeverityBest => 'En iyi haftan';

  @override
  String get intakeSeverityWorst => 'En zor haftan';

  @override
  String get intakeSituationsLabel =>
      'Bu durumlarda kekemelik seni ne kadar zorlar? 0 hiç, 8 çok.';

  @override
  String get intakeSituationPhone => 'Telefon';

  @override
  String get intakeSituationOwnName => 'Kendi adını söylemek';

  @override
  String get intakeSituationIntroductions => 'Tanışmak';

  @override
  String get intakeSituationOrdering => 'Sipariş vermek';

  @override
  String get intakeSituationShopping => 'Alışveriş';

  @override
  String get intakeSituationMeetings => 'Toplantılar';

  @override
  String get intakeSituationPresentations => 'Sunumlar';

  @override
  String get intakeSituationInterviews => 'İş görüşmeleri';

  @override
  String get intakeSituationStrangers => 'Tanımadığın kişiler';

  @override
  String get intakeSituationAuthority => 'Yetkili biriyle konuşmak';

  @override
  String get intakeSituationFamily => 'Aile';

  @override
  String get intakeSituationFriends => 'Arkadaşlar';

  @override
  String get intakeSituationSchool => 'Okul veya ders';

  @override
  String get intakeSituationReading => 'Sesli okuma';

  @override
  String get intakeAvoidanceSubstitution =>
      'Zor kelimenin yerine başka kelime koyarım';

  @override
  String get intakeAvoidanceCircumlocution =>
      'Dolaylı anlatırım, asıl kelimeyi söylemem';

  @override
  String get intakeAvoidanceSituations => 'Bazı ortamları baştan hiç seçmem';

  @override
  String get intakeAvoidancePretending =>
      'Takıldığımda düşünüyormuş gibi yaparım';

  @override
  String get intakeAvoidanceLettingOthers => 'Konuşmayı başkasına bırakırım';

  @override
  String get intakeFeelingAnxiety => 'Konuşmadan önce veya konuşurken kaygı';

  @override
  String get intakeFeelingEvaluation => 'Kötü değerlendirilme korkusu';

  @override
  String get intakeFeelingShame => 'Utanç';

  @override
  String get intakeFeelingEfficacy => 'Zor bir anda konuşmayı sürdürebilirim';

  @override
  String get intakeIntensity0 => 'Hiç';

  @override
  String get intakeIntensity1 => 'Biraz';

  @override
  String get intakeIntensity2 => 'Epey';

  @override
  String get intakeIntensity3 => 'Çok';

  @override
  String get intakePhqTitle => 'Son iki hafta';

  @override
  String get intakePhqInterest =>
      'Bir şeyleri yapmaya ilgi veya keyif duymamak';

  @override
  String get intakePhqMood => 'Kendini çökkün, depresif veya umutsuz hissetmek';

  @override
  String get intakeGadTitle => 'Kaygı taraması';

  @override
  String get intakeGadNervous => 'Sinirli, kaygılı veya gerilmiş hissetmek';

  @override
  String get intakeGadControl => 'Kaygıyı durduramamak veya kontrol edememek';

  @override
  String get intakeDays0 => 'Hiç';

  @override
  String get intakeDays1 => 'Birkaç gün';

  @override
  String get intakeDays2 => 'Günlerin yarısından çoğu';

  @override
  String get intakeDays3 => 'Neredeyse her gün';

  @override
  String get intakeWellbeingNote =>
      'Bu iki kısa tarama tanı koymaz. Yüksek bir puan, bir uzmanla konuşmanın faydalı olabileceğini gösterir.';

  @override
  String get intakeNoteLabel => 'Eklemek istediğin bir şey var mı?';

  @override
  String get intakeNoteHint => 'İstersen boş bırak.';

  @override
  String get intakeCrisisTitle => 'Şimdi destek almak önemli';

  @override
  String get intakeCrisisBody =>
      'Yazdıkların zor bir ana işaret ediyor. Türkiye\'deysen 112\'yi ara. Başka bir ülkedeysen yerel acil yardım numarasını kullan. Burada tanı koymuyoruz ve bu metin bir uzmanın yerini tutmaz.';

  @override
  String get intakeImpactWork => 'İş veya meslek';

  @override
  String get intakeImpactSchool => 'Okul veya öğrenim';

  @override
  String get intakeImpactSocial => 'Sosyal hayat';

  @override
  String get intakeImpactRelationship => 'Yakın ilişkiler';

  @override
  String get intakeGoalsLabel => 'Bu dönemde neye yaklaşmak istersin?';

  @override
  String get intakeGoalPhone => 'Telefon konuşmaları';

  @override
  String get intakeGoalWork => 'İş yerinde konuşmak';

  @override
  String get intakeGoalSocial => 'Sosyal sohbet';

  @override
  String get intakeGoalOrdering => 'Sipariş vermek';

  @override
  String get intakeGoalPresentations => 'Sunum yapmak';

  @override
  String get intakeGoalInterviews => 'Görüşmeler';

  @override
  String get intakeGoalReading => 'Sesli okuma';

  @override
  String get intakeGoalConfidence => 'Konuşurken daha emin hissetmek';

  @override
  String get intakeGoalLessAvoidance => 'Daha az kaçınmak';

  @override
  String get intakeGoalLessTension => 'Daha az gerginlikle konuşmak';

  @override
  String get intakeReadinessLabel => 'Değişime ne kadar yakınsın?';

  @override
  String get intakeReadinessPre => 'Şu an bir değişiklik düşünmüyorum';

  @override
  String get intakeReadinessContemplation => 'Düşünüyorum, henüz başlamadım';

  @override
  String get intakeReadinessPreparation => 'Başlamaya hazırlanıyorum';

  @override
  String get intakeReadinessAction => 'Şimdiden pratik yapıyorum';

  @override
  String get intakeReadinessMaintenance => 'Alışkanlığı sürdürüyorum';

  @override
  String get intakeTimeLabel => 'Pratiği ne zaman yapmak istersin?';

  @override
  String get intakeTimeMorning => 'Sabah';

  @override
  String get intakeTimeAfternoon => 'Öğleden sonra';

  @override
  String get intakeTimeEvening => 'Akşam';

  @override
  String get intakeTimeFlexible => 'Fark etmez';

  @override
  String get intakeSampleMinor =>
      'Konuşma kaydı yalnızca 18 yaş ve üstü profillerde, ses izniyle açılır. Bu bölümü atlayabilirsin.';

  @override
  String get intakeSampleConsent =>
      'Kaydı yazıya dökmek, sesin cihazdan çıkması demektir. Göndermeden önce izin isteriz. Sunucu sesi saklamaz.';

  @override
  String get intakeReadingTitle => 'Okuma parçası';

  @override
  String get intakeReadingPassage =>
      'Sabah kahvesini mutfak penceresinin önünde içmeyi severdi. Dışarıda çocuklar okula giderken gülüyor, bir satıcı elma kasasını tezgâha çekiyordu. O gün öğleden sonra küçük bir toplantısı vardı. Notlarını sade tutmuştu: selam, adını söylemek, üç kısa cümle ve bir soru. Yolda komşusuyla havadan sudan konuştu. Marketin kasasında sırası gelince bir ekmek ve bir su istedi. Akşam annesini aradı. Telefonun öbür ucundaki ses tanıdıktı, yine de ilk cümleyi biraz yavaş kurdu. Konuşmak bir sınav değildi. Her cümle, bir sonrakine yer açan küçük bir adımdı. Yarın aynı mutfak penceresinden başlayacaktı, çünkü pratik ancak tekrar edince yerine oturuyordu. Akşamüstü kısa bir yürüyüş yaptı ve markette gördüğü komşusuna günün nasıl geçtiğini sordu. Cevabı beklerken acele etmedi.';

  @override
  String get intakeSpontaneousTitle => 'Serbest konuşma';

  @override
  String get intakeSpontaneousPrompt =>
      'Son haftanda seni gerçekten uğraştıran bir konuşmayı anlat. Nerede olduğunu, kiminle konuştuğunu ve o anda ne istediğini söyle. Doğru cevap yok. Yaklaşık bir dakika yeter.';

  @override
  String get intakeTranscribe => 'Yazıya dök';

  @override
  String get intakeTranscribeWorking => 'Yazıya dökülüyor…';

  @override
  String get intakeTranscribeFailed =>
      'Yazıya dökülemedi. Kendin 0–8 arası puan verebilirsin.';

  @override
  String intakeRateResult(String rate) {
    return 'Yaklaşık $rate hece/dk. Bu bir akıcılık puanı değildir; duraklamalar da süreye dahildir.';
  }

  @override
  String get intakeRateEmpty => 'Hız için önce bir kayıt yazıya dökülmeli.';

  @override
  String get intakeSelfRateLabel =>
      'Bu örnekte kendini nasıl değerlendirirsin?';

  @override
  String get intakeFollowupIntro => 'Bu sorular tanı sormaz. Kısa cevap yeter.';

  @override
  String get intakeFollowupLoad => 'Soruları getir';

  @override
  String get intakeFollowupMissing =>
      'Sorular şu an gelmedi. Yerel sonuçların yine de kaydedilir.';

  @override
  String get intakeFollowupHint => 'İstersen boş bırak.';

  @override
  String get intakeFollowupCrisis =>
      'Bu metin bir destek anına işaret ediyor. Sorular modele gönderilmedi.';

  @override
  String get intakeResultsTitle => 'Sonuçların';

  @override
  String get intakeLocalTitle => 'Yerel puanlar';

  @override
  String get intakeAiTitle => 'Yorum';

  @override
  String get intakeAiMissing =>
      'Yorum gelmedi. Puanların duruyor. İstersen yeniden dene. Uydurma bir metin göstermiyoruz.';

  @override
  String get intakeAiRetry => 'Yorumu yeniden dene';

  @override
  String get intakeDomainSpeech => 'Konuşma davranışları';

  @override
  String get intakeDomainClutter => 'Hız ve anlaşılırlık';

  @override
  String get intakeDomainAvoidance => 'Kaçınma';

  @override
  String get intakeDomainAnxiety => 'Kaygı ve duygular';

  @override
  String get intakeDomainImpact => 'Yaşamdaki yer';

  @override
  String get intakeBandLow => 'Düşük';

  @override
  String get intakeBandModerate => 'Orta';

  @override
  String get intakeBandHigh => 'Yüksek';

  @override
  String get intakeBandUnknown => 'Puan yok';

  @override
  String intakeSeverityLine(int score) {
    return 'Tipik hafta $score/8';
  }

  @override
  String get intakeSeverityMissing =>
      'Şiddet puanı yok. İstersen testi yeniden yaparken ekleyebilirsin.';

  @override
  String intakeVariabilityLine(int score) {
    return 'En zor ve en iyi hafta arasındaki fark: $score';
  }

  @override
  String get intakePrioritiesTitle => 'Öncelikler';

  @override
  String get intakePriorityReferral => 'Önce bir hekim görüşü';

  @override
  String get intakePriorityRate => 'Hız ve anlaşılırlık';

  @override
  String get intakePriorityRestructuring => 'Konuşmayı yeniden kurmak';

  @override
  String get intakePriorityAvoidance => 'Kaçınmayı azaltmak';

  @override
  String get intakePriorityFeelings => 'Kaygı ve duygular';

  @override
  String get intakePrioritySupport => 'Bir destek ağı';

  @override
  String get intakePriorityFoundations => 'Temel pratik';

  @override
  String get intakeTechniquesTitle => 'Teknik odağı';

  @override
  String get intakeTechniqueEasyOnset => 'Yumuşak başlangıç';

  @override
  String get intakeTechniqueLightContact => 'Hafif temas';

  @override
  String get intakeTechniqueContinuousVoicing => 'Sürekli seslendirme';

  @override
  String get intakeTechniqueProlongedSpeech => 'Uzatmalı konuşma';

  @override
  String get intakeTechniquePausing => 'Duraklama';

  @override
  String get intakeTechniqueRateControl => 'Hız kontrolü';

  @override
  String get intakeTechniqueCancellation => 'İptal';

  @override
  String get intakeTechniquePullOut => 'Çıkış';

  @override
  String get intakeTechniquePreparatorySet => 'Hazırlık';

  @override
  String get intakeTechniqueVoluntaryStuttering => 'İstemli kekemelik';

  @override
  String get intakeTechniqueDesensitization => 'Duyarsızlaştırma';

  @override
  String get intakeTechniqueSelfDisclosure => 'Kendini açma';

  @override
  String get intakeTechniqueCognitiveRestructuring =>
      'Düşünceyi yeniden çerçeveleme';

  @override
  String get intakeFlagsTitle => 'Dikkat bayrakları';

  @override
  String get intakeFlagAdultOnset => 'Yetişkin başlangıcı';

  @override
  String get intakeFlagNeurological => 'Nörolojik olay';

  @override
  String get intakeFlagMedication => 'İlaç değişikliği';

  @override
  String get intakeFlagCluttering => 'Hız ve anlaşılırlık işaretleri';

  @override
  String get intakeFlagDistress => 'Yüksek zorlanma';

  @override
  String get intakeFlagSupport => 'Şu an düzenli destek yok';

  @override
  String intakeOpenLevel(int level) {
    return '$level. seviyeyi aç';
  }

  @override
  String get intakeOpenCoach => 'Koç sahnesini aç';

  @override
  String get intakeLevelMissing => 'Bu seviye bu sürümde henüz yok.';

  @override
  String intakeWeeklyLine(int minutes) {
    return 'Önerilen haftalık hedef: $minutes dakika';
  }

  @override
  String intakeSummaryRated(int score, int level, int minutes) {
    return 'Tanıma testin kaydedildi. Tipik haftan $score/8. $level. seviyeden başlamanı ve haftada $minutes dakika ayırmanı öneriyoruz.';
  }

  @override
  String intakeSummaryUnrated(int level, int minutes) {
    return 'Tanıma testin kaydedildi. Şiddet puanı yok. $level. seviyeden başlamanı ve haftada $minutes dakika ayırmanı öneriyoruz.';
  }

  @override
  String get intakeSummaryReferral =>
      'Bir doktor veya nörolog görüşü de iyi olur.';

  @override
  String get intakeSummaryDistress =>
      'Zorlanıyorsan Türkiye\'de 112\'yi, başka yerde yerel acil numarayı ara.';

  @override
  String get intakeLoading => 'Tanıma testin yükleniyor…';

  @override
  String get intakeLoadError => 'Kayıt açılamadı.';

  @override
  String intakePercent(int value) {
    return '%$value';
  }

  @override
  String get journeyMapLabel => 'Galaksi haritası';

  @override
  String get journeyLoading => 'Galaksi haritan hazırlanıyor…';

  @override
  String get journeyErrorTitle => 'Harita yüklenemedi';

  @override
  String get journeyErrorBody =>
      'Yolculuk içeriği okunurken bir sorun oldu. Yeniden denemek çoğu zaman işe yarar.';

  @override
  String get journeyEmptyTitle => 'Henüz gezegen yok';

  @override
  String get journeyEmptyBody =>
      'Yolculuk içeriği şu an boş görünüyor. Uygulamayı güncelleyip yeniden dene.';

  @override
  String journeyGalaxyPlanets(int count) {
    return '$count gezegen';
  }

  @override
  String journeyGalaxyProgress(int done, int total) {
    return '$done/$total';
  }

  @override
  String journeyGalaxyProgressSemantics(int done, int total) {
    return '$total gezegenden $done tanesi tamamlandı';
  }

  @override
  String get journeyGalaxyGoal => 'Hedef';

  @override
  String journeyGalaxyLocked(int number) {
    return 'Seviye $number tamamlanınca açılır';
  }

  @override
  String get journeyGalaxyCompleted => 'Galaksi tamamlandı';

  @override
  String get journeyBubbleStart => 'Başla';

  @override
  String get journeyBubbleContinue => 'Devam';

  @override
  String get journeyMarkerHere => 'Buradasın';

  @override
  String journeyLevelSemantics(int number, String title, String status) {
    return 'Seviye $number, $title, $status';
  }

  @override
  String get journeyStatusLocked => 'kilitli';

  @override
  String get journeyStatusAvailable => 'başlamaya hazır';

  @override
  String journeyStatusInProgress(int done, int total) {
    return 'devam ediyor, $total egzersizden $done tanesi tamamlandı';
  }

  @override
  String journeyStatusCompleted(int stars, int max) {
    return 'tamamlandı, $max yıldızdan $stars tanesi kazanıldı';
  }

  @override
  String get journeyJumpToCurrent => 'Kaldığın yere git';

  @override
  String get journeyFinishPending => 'Son durak: tüm gezegenleri tamamla';

  @override
  String get journeyFinishDone => 'Yolculuğu tamamladın!';

  @override
  String journeyHeaderStreak(int count) {
    return '$count günlük seri';
  }

  @override
  String get journeyHeaderStreakLabel => 'Seri';

  @override
  String journeyHeaderXp(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString XP';
  }

  @override
  String journeyHeaderXpSemantics(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return 'Toplam $countString XP';
  }

  @override
  String get journeyHeaderXpLabel => 'Toplam';

  @override
  String journeyHeaderWeek(int minutes, int target) {
    return '$minutes/$target dk';
  }

  @override
  String journeyHeaderWeekSemantics(int minutes, int target) {
    return 'Haftalık hedef: $target dakikanın $minutes dakikası tamamlandı';
  }

  @override
  String get journeyHeaderWeekLabel => 'Bu hafta';

  @override
  String get journeySheetExercises => 'Egzersizler';

  @override
  String journeySheetProgress(int done, int total) {
    return '$done/$total tamamlandı';
  }

  @override
  String get journeySheetStartLevel => 'Seviyeye başla';

  @override
  String get journeySheetStartNext => 'Sıradaki egzersize başla';

  @override
  String get journeySheetReplay => 'Seviyeyi yeniden oyna';

  @override
  String journeySheetNextUp(String title) {
    return 'Sıradaki: $title';
  }

  @override
  String journeySheetReplayHint(int max) {
    return 'Seviyeyi baştan sona her tekrarlayışın bir yıldız daha kazandırır (en fazla $max).';
  }

  @override
  String get journeySheetAllStars =>
      'Tüm yıldızları topladın. Tekrar etmek becerilerini taze tutar.';

  @override
  String journeySheetDoneCount(int count) {
    return '$count kez';
  }

  @override
  String get journeySheetLockedTitle => 'Bu gezegen henüz kilitli';

  @override
  String journeySheetLockedBody(int number) {
    return 'Seviye $number tamamlanınca burası açılır. Seviyeler sırayla açılır, böylece her beceri bir öncekinin üzerine kurulur.';
  }

  @override
  String journeyExerciseSemantics(
    String title,
    String kind,
    int minutes,
    int xp,
    String status,
  ) {
    return '$title, $kind, $minutes dakika, $xp XP, $status';
  }

  @override
  String journeyExerciseDone(int count) {
    return '$count kez tamamlandı';
  }

  @override
  String get journeyExerciseTodo => 'henüz yapılmadı';

  @override
  String get journeyKindLearn => 'Bilgi';

  @override
  String get journeyKindSelfRating => 'Öz değerlendirme';

  @override
  String get journeyKindBreathing => 'Nefes';

  @override
  String get journeyKindGuided => 'Rehberli çalışma';

  @override
  String get journeyKindOnset => 'Ses başlangıcı';

  @override
  String get journeyKindPacing => 'Tempo';

  @override
  String get journeyKindPhrasing => 'Duraklama';

  @override
  String get journeyKindReading => 'Sesli okuma';

  @override
  String get journeyKindPicture => 'Resim anlatma';

  @override
  String get journeyKindVideo => 'Video model';

  @override
  String get journeyKindTechnique => 'Teknik';

  @override
  String get journeyKindLadder => 'Korku merdiveni';

  @override
  String get journeyKindThoughtRecord => 'Düşünce kaydı';

  @override
  String get journeyKindRoleplay => 'Rol oyunu';

  @override
  String get journeyCelebrateComplete => 'Gezegen tamamlandı!';

  @override
  String get journeyCelebrateNewStar => 'Yeni bir yıldız kazandın!';

  @override
  String get journeyCelebrateAllStars => 'Üç yıldızın hepsi senin!';

  @override
  String journeyCelebrateXp(int count) {
    return '+$count XP';
  }

  @override
  String journeyCelebrateStars(int stars, int max) {
    return '$max yıldızdan $stars tanesi';
  }

  @override
  String get journeyCelebrateUnlockedPlanet => 'Yeni gezegen açıldı';

  @override
  String journeyCelebrateUnlockedGalaxy(String title) {
    return 'Yeni galaksi açıldı: $title';
  }

  @override
  String get journeyCelebrateJourneyDone =>
      'Yolculuğun tamamını bitirdin! Becerilerini taze tutmak için istediğin gezegene geri dönebilirsin.';

  @override
  String get journeyCelebrateFlyNext => 'Sıradaki gezegene uç';

  @override
  String onboardingStepLabel(int current, int total) {
    return 'Adım $current / $total';
  }

  @override
  String onboardingStepSemantics(int current, int total) {
    return '$total adımdan $current. adım';
  }

  @override
  String get onboardingWelcomeTitle => 'söz.\'e hoş geldin';

  @override
  String get onboardingWelcomeBody =>
      'Akıcı konuşma pratiği için kanıta dayalı, adım adım bir yolculuk.';

  @override
  String get onboardingWelcomeEvidenceTitle => 'Kanıta dayalı';

  @override
  String get onboardingWelcomeEvidenceBody =>
      'Egzersizler, kekemelik alanındaki kılavuz ve araştırmalara dayanır. Kaynakları Ayarlar\'da görebilirsin.';

  @override
  String get onboardingWelcomeNotTherapyTitle => 'Terapi ya da tanı değil';

  @override
  String get onboardingWelcomeNotTherapyBody =>
      'söz. bir tedavi değildir ve tanı koymaz. Bir dil ve konuşma terapistinin yerini tutmaz.';

  @override
  String get onboardingWelcomeSlpTitle => 'Terapistinle birlikte';

  @override
  String get onboardingWelcomeSlpBody =>
      'Bir terapistle çalışıyorsan, söz. pratiklerini onun önerileriyle birlikte kullanabilirsin.';

  @override
  String get onboardingWelcomePaceTitle => 'Kendi hızında';

  @override
  String get onboardingWelcomePaceBody =>
      'Günde 10–15 dakika yeterli. Hesap açman gerekmez.';

  @override
  String get onboardingWelcomeAction => 'Başlayalım';

  @override
  String get onboardingLanguageTitle => 'Hangi dilde devam edelim?';

  @override
  String get onboardingLanguageBody =>
      'Seçimin hemen uygulanır. Ayarlar\'dan istediğin zaman değiştirebilirsin.';

  @override
  String get onboardingAgeTitle => 'Hangi yaş grubundasın?';

  @override
  String get onboardingAgeBody =>
      'söz. 18 yaş ve üzeri yetişkinler için tasarlandı. Doğum tarihini sormuyoruz; yalnızca yaş grubunu seç.';

  @override
  String get onboardingAgeAdultHint =>
      'Tüm pratikler; izin verirsen sesli olanlar da';

  @override
  String get onboardingAgeMinorHint => 'Yalnızca yazılı pratikler';

  @override
  String get onboardingAgeMinorNotice =>
      '18 yaş altı seçersen yine devam edebilirsin: ses saklama ve konuşma analizi kapalı kalır. Mümkünse güvendiğin bir yetişkinle ve terapistinle birlikte kullan.';

  @override
  String get onboardingGoalTitle => 'Önce neyi prova etmek istersin?';

  @override
  String get onboardingGoalBody =>
      'Günlük hayatından bir durum seç. İlk önerilerin buna göre şekillenir; sonra değiştirebilirsin.';

  @override
  String get onboardingPrivacyTitle => 'Verilerin, senin kararın';

  @override
  String get onboardingPrivacyBody =>
      'Önce kısa özet. Ayrıntılar gizlilik bildiriminde.';

  @override
  String get onboardingConsentTitle =>
      'Profilimin bu cihazda saklanmasını kabul ediyorum';

  @override
  String get onboardingConsentBody =>
      'Devam etmek için gerekli. Ses izinlerini kapsamaz.';

  @override
  String get onboardingConsentRequired =>
      'Devam etmek için onay kutusunu işaretle.';

  @override
  String get onboardingOptionalTitle => 'İsteğe bağlı izinler';

  @override
  String get onboardingOptionalBody =>
      'Bunları şimdi açmak zorunda değilsin. Ayarlar\'dan istediğin zaman değiştirebilirsin.';

  @override
  String get onboardingTargetTitle => 'Haftalık hedefin';

  @override
  String get onboardingTargetBody =>
      'Kısa ve düzenli pratik en iyisidir. Hedefi sonra değiştirebilirsin.';

  @override
  String get onboardingFinishAction => 'Yolculuğa başla';

  @override
  String get onboardingSaveAction => 'Tercihleri kaydet';

  @override
  String get onboardingSaving => 'Kaydediliyor…';

  @override
  String get onboardingSaveError =>
      'Tercihlerin kaydedilemedi. Hiçbir şey kaybolmadı; yeniden deneyebilirsin.';

  @override
  String get onboardingLoadErrorTitle => 'Profilin açılamadı';

  @override
  String get onboardingLoadErrorBody =>
      'Bu cihazdaki profil okunamadı. Tekrar deneyebilirsin.';

  @override
  String get onboardingPortraitTitle => 'Seni tanıyalım';

  @override
  String get onboardingPortraitBody =>
      'İstersen bir fotoğraf, adın ve doğum tarihin kalsın. Bunlar yalnızca bu cihazda durur. Atlayabilirsin.';

  @override
  String get onboardingPortraitPick => 'Fotoğraf ekle';

  @override
  String get onboardingPortraitClear => 'Fotoğrafı kaldır';

  @override
  String get onboardingPortraitSkip => 'Atla';

  @override
  String get onboardingPortraitError =>
      'Bu fotoğraf açılamadı. Başka bir görsel dene.';

  @override
  String get practicePause => 'Duraklat';

  @override
  String get practiceResume => 'Devam et';

  @override
  String get practicePaused => 'Duraklatıldı';

  @override
  String get practiceBreathInhale => 'Nefes al';

  @override
  String get practiceBreathHold => 'Tut';

  @override
  String get practiceBreathExhale => 'Nefes ver';

  @override
  String get practiceBreathRest => 'Dinlen';

  @override
  String get practiceBreathReady => 'Hazır olduğunda başla';

  @override
  String get practiceBreathDone => 'Harika, tamamladın';

  @override
  String get practiceBreathAgain => 'Tekrar';

  @override
  String practiceBreathRound(int round, int rounds) {
    return 'Tur $round / $rounds';
  }

  @override
  String practiceBreathSay(String sound) {
    return 'Sesle söyle: $sound';
  }

  @override
  String practiceBreathAnnounce(String phase, int seconds) {
    return '$phase, $seconds saniye kaldı';
  }

  @override
  String practiceBreathPatternItem(String name, int seconds) {
    return '$name $seconds sn';
  }

  @override
  String get practiceGuidedDone => 'Tüm adımlar tamam';

  @override
  String practiceGuidedStep(int current, int total) {
    return 'Adım $current / $total';
  }

  @override
  String practiceLearnCardPosition(int position, int total) {
    return 'Kart $position/$total';
  }

  @override
  String get practiceLearnToQuiz => 'Sorulara geç';

  @override
  String get practiceLearnFinishCards => 'Kartları bitir';

  @override
  String get practiceLearnCheck => 'Kontrol et';

  @override
  String get practiceLearnSeeResult => 'Sonucu gör';

  @override
  String get practiceLearnReviewCards => 'Kartlara dön';

  @override
  String practiceLearnQuestionPosition(int position, int total) {
    return 'Soru $position/$total';
  }

  @override
  String get practiceLearnRetryTag => 'Tekrar';

  @override
  String get practiceLearnCorrect => 'Doğru!';

  @override
  String get practiceLearnIncorrect => 'Tam olarak değil';

  @override
  String get practiceLearnWillReturn => 'Bu soru sonda bir kez daha gelecek.';

  @override
  String practiceLearnSummaryScore(int correct, int total) {
    return '$total sorudan $correct tanesini ilk denemede bildin';
  }

  @override
  String get practiceLearnSummaryNoQuiz => 'Kartları bitirdin';

  @override
  String get practiceLearnSummaryRetried =>
      'Yanlışları yeniden düşünmek de öğrenmenin parçası.';

  @override
  String get practiceLearnSummaryKeepGoing =>
      'Doğru bilgi, yolculuğun ilk adımı. Devam!';

  @override
  String get practiceRating0 => 'Kekemelik yok';

  @override
  String get practiceRating1 => 'Son derece hafif';

  @override
  String get practiceRating2 => 'Çok hafif';

  @override
  String get practiceRating3 => 'Hafif';

  @override
  String get practiceRating4 => 'Hafif-orta';

  @override
  String get practiceRating5 => 'Orta';

  @override
  String get practiceRating6 => 'Orta-şiddetli';

  @override
  String get practiceRating7 => 'Şiddetli';

  @override
  String get practiceRating8 => 'Son derece şiddetli';

  @override
  String get practiceRatingScaleHint =>
      '0 = kekemelik yok, 8 = son derece şiddetli. Doğru ya da yanlış yok; bugünkü konuşmana dürüstçe puan ver.';

  @override
  String get practiceRatingChoose => 'Bir sayı seç';

  @override
  String practiceRatingSelected(int score, String label) {
    return '$score: $label';
  }

  @override
  String get practiceRatingSave => 'Puanımı kaydet';

  @override
  String get practiceRatingRecordTitle => 'Önce kısa bir kayıt';

  @override
  String get practiceRatingRecordBody =>
      'İstersen birkaç cümle konuş, kaydet ve dinle. Puanlamana yardımcı olur.';

  @override
  String practicePacingTempo(int count) {
    return '$count hece/dk';
  }

  @override
  String get practicePacingStyleBeat => 'Metronom';

  @override
  String get practicePacingStyleStretch => 'Uzatma çubuğu';

  @override
  String practicePacingItemPosition(int current, int total) {
    return 'Örnek $current/$total';
  }

  @override
  String practicePacingProgress(int done, int total) {
    return 'Tüm örnekleri çalış ($done/$total)';
  }

  @override
  String get practicePacingReady => 'Hazır olduğunda başlat';

  @override
  String get practicePacingGetReady => 'Hazırlan…';

  @override
  String get practicePacingSpeakWithBar =>
      'Her heceyi çubuğu dolana kadar uzat';

  @override
  String get practicePacingSpeakOnBeat => 'Her vuruşta bir hece söyle';

  @override
  String get practicePacingItemDone => 'Güzel! Tekrar et ya da sonrakine geç';

  @override
  String get practicePacingAgain => 'Tekrar';

  @override
  String get practicePacingPreviousItem => 'Önceki örnek';

  @override
  String get practicePacingNextItem => 'Sonraki örnek';

  @override
  String practicePacingItemLabel(String item) {
    return 'Söylenecek: $item';
  }

  @override
  String practicePhrasingPause(int ms) {
    return 'Duraklama: $ms ms';
  }

  @override
  String get practicePhrasingModeGuided => 'Rehberli';

  @override
  String get practicePhrasingModeFree => 'Serbest';

  @override
  String get practicePhrasingReady => 'Başlatınca ifadeler sırayla yanar';

  @override
  String practicePhrasingReadNow(int current, int total) {
    return 'İfade $current/$total: sesli oku';
  }

  @override
  String get practicePhrasingPauseNow =>
      'Duraklama: nefes al, sonraki ifadeye hazırlan';

  @override
  String get practicePhrasingComplete =>
      'Bitti! İstersen serbest çalışabilirsin';

  @override
  String get practicePhrasingFreeHint =>
      'Kendi hızında ilerle ve her ifadeden sonra bilerek dur';

  @override
  String get practicePhrasingFree => 'Serbest çalış';

  @override
  String get practicePhrasingBackToGuided => 'Rehbere dön';

  @override
  String get practicePhrasingNextPhrase => 'Sonraki ifade';

  @override
  String get practicePhrasingPrevious => 'Önceki ifade';

  @override
  String get practicePhrasingRestart => 'Baştan';

  @override
  String get practicePhrasingAgain => 'Tekrar oku';

  @override
  String get practicePhrasingPauseBar => 'Duraklama çubuğu';

  @override
  String get practiceRunnerGoal => 'Neden önemli?';

  @override
  String get practiceRunnerHowTo => 'Nasıl yapılır';

  @override
  String get practiceRunnerCaution => 'Dikkat';

  @override
  String practiceRunnerSourcesCount(int count) {
    return 'Kaynaklar ($count)';
  }

  @override
  String get practiceRunnerSourcesNote =>
      'Bu egzersizin dayandığı kaynaklar. Bağlantıyı kopyalayıp tarayıcında açabilirsin.';

  @override
  String get practiceRunnerPhaseIntro => 'Giriş';

  @override
  String get practiceRunnerPhasePlay => 'Egzersiz';

  @override
  String get practiceRunnerPhaseDone => 'Sonuç';

  @override
  String practiceRunnerPhaseAnnounce(int step, int total, String label) {
    return 'Aşama $step/$total: $label';
  }

  @override
  String get practiceRunnerCompleteTitle => 'Egzersiz tamam!';

  @override
  String practiceRunnerXpGain(int count) {
    return '+$count XP';
  }

  @override
  String practiceRunnerXpEarned(int count) {
    return '$count XP kazandın';
  }

  @override
  String get practiceRunnerSaving => 'Kaydediliyor…';

  @override
  String get practiceRunnerSaved => 'İlerlemen kaydedildi';

  @override
  String get practiceRunnerSaveFailed =>
      'İlerlemen kaydedilemedi. Sonucun burada duruyor, tekrar dene.';

  @override
  String get practiceRunnerRetrySave => 'Tekrar kaydet';

  @override
  String get practiceRunnerLevelComplete => 'Seviye tamamlandı!';

  @override
  String practiceRunnerLevelProgress(int done, int total) {
    return 'Bu seviyede $done/$total egzersiz tamam';
  }

  @override
  String get practiceRunnerLevelHint =>
      'Seviyedeki tüm egzersizleri bitirince yıldız kazanırsın';

  @override
  String practiceRunnerRatingSummary(int score, int max, String label) {
    return 'Öz değerlendirmen: $score/$max ($label)';
  }

  @override
  String get practiceRunnerLeaveTitle => 'Egzersizden çıkılsın mı?';

  @override
  String get practiceRunnerLeaveBody =>
      'Şimdi çıkarsan bu egzersizdeki ilerlemen kaydedilmez.';

  @override
  String get practiceRunnerLeaveUnsavedTitle => 'Sonuç henüz kaydedilmedi';

  @override
  String get practiceRunnerLeaveUnsavedBody =>
      'Şimdi çıkarsan bu egzersizin sonucu kaybolur.';

  @override
  String get practiceRunnerStay => 'Burada kal';

  @override
  String get practiceRunnerLeave => 'Çık';

  @override
  String get practiceLadderIntro =>
      'Zorlandığın konuşma durumlarını en kolaydan en zora doğru sıralayacaksın. Her basamağa 0–100 arası bir SUDS (sıkıntı) puanı ver: 0 hiç sıkıntı yok, 100 dayanılmaz.';

  @override
  String get practiceLadderSuggestions => 'Önerilerden seç';

  @override
  String get practiceLadderCustom => 'Kendi basamağını ekle';

  @override
  String get practiceLadderCustomHint => 'Örn. Markette fiyat sormak';

  @override
  String get practiceLadderAdd => 'Ekle';

  @override
  String get practiceLadderAddEmpty => 'Önce bir şeyler yaz.';

  @override
  String practiceLadderAddTooLong(int max) {
    return 'En fazla $max karakter.';
  }

  @override
  String get practiceLadderAddDuplicate => 'Bu basamak zaten var.';

  @override
  String practiceLadderAddFull(int max) {
    return 'En fazla $max basamak ekleyebilirsin.';
  }

  @override
  String practiceLadderYourSteps(int count, int min) {
    return 'Basamakların ($count, en az $min)';
  }

  @override
  String get practiceLadderSort => 'Kolaydan zora sırala';

  @override
  String get practiceLadderEmpty =>
      'Henüz basamak yok. Bir öneri seç ya da kendin yaz.';

  @override
  String get practiceLadderRateMe => 'Puanla';

  @override
  String practiceLadderRateStep(String step) {
    return '$step için SUDS puanı';
  }

  @override
  String practiceLadderSuds(int value) {
    return 'SUDS $value';
  }

  @override
  String get practiceLadderUnrated => 'Puanlanmadı';

  @override
  String get practiceLadderSudsScale => '0 rahat · 100 çok zor';

  @override
  String get practiceLadderMoveUp => 'Yukarı taşı';

  @override
  String get practiceLadderMoveDown => 'Aşağı taşı';

  @override
  String practiceLadderNeedMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count basamak daha ekle',
      one: '1 basamak daha ekle',
    );
    return '$_temp0';
  }

  @override
  String practiceLadderNeedRatings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count basamağı daha puanla',
      one: '1 basamağı daha puanla',
    );
    return '$_temp0';
  }

  @override
  String get practiceLadderSave => 'Merdiveni kaydet';

  @override
  String get practiceLadderSaveFailed => 'Merdiven kaydedilemedi. Tekrar dene.';

  @override
  String get practiceLadderSavedTitle => 'Korku merdivenin';

  @override
  String get practiceLadderSavedBody =>
      'Kolaydan zora sıralı. Sıradaki basamağı gerçek hayatta dene, sonra tamamlandı olarak işaretle.';

  @override
  String get practiceLadderAllDone => 'Tüm basamakları tamamladın. Harika!';

  @override
  String practiceLadderDoneCount(int done, int total) {
    return '$done/$total tamam';
  }

  @override
  String get practiceLadderNextStep => 'Sıradaki';

  @override
  String practiceLadderMarkDone(String step) {
    return '$step basamağını tamamlandı olarak işaretle';
  }

  @override
  String get practiceLadderMarkDoneShort => 'Tamamlandı olarak işaretle';

  @override
  String get practiceLadderMarkUndone => 'İşareti kaldır';

  @override
  String get practiceLadderDoneFailed => 'İşaret kaydedilemedi. Tekrar dene.';

  @override
  String get practiceLadderEdit => 'Düzenle';

  @override
  String get practiceThoughtSituation => 'Durum';

  @override
  String get practiceThoughtAutomatic => 'Otomatik düşünce';

  @override
  String get practiceThoughtBalanced => 'Dengeli düşünce';

  @override
  String get practiceThoughtEvidenceFor => 'Düşünceyi destekleyen kanıtlar';

  @override
  String get practiceThoughtEvidenceAgainst => 'Düşünceye karşı kanıtlar';

  @override
  String get practiceThoughtExampleTitle => 'Örnek bir düşünce kaydı';

  @override
  String get practiceThoughtExampleIntro =>
      'Önce örneğe bak: aynı olay, dengeli bir bakışla nasıl değişiyor?';

  @override
  String get practiceThoughtStart => 'Kendi kaydımı başlat';

  @override
  String get practiceThoughtNew => 'Yeni kayıt';

  @override
  String get practiceThoughtPrivacy =>
      'Kayıtların yalnızca bu cihazda saklanır.';

  @override
  String get practiceThoughtLoadFailed => 'Önceki kayıtların okunamadı.';

  @override
  String practiceThoughtStepPosition(int step, int total) {
    return 'Adım $step/$total';
  }

  @override
  String get practiceThoughtStepSituation => 'Ne oldu?';

  @override
  String get practiceThoughtStepThought => 'Aklından ne geçti?';

  @override
  String get practiceThoughtStepFeelings => 'Ne hissettin?';

  @override
  String get practiceThoughtStepEvidence => 'Kanıtlara bak';

  @override
  String get practiceThoughtStepBalanced => 'Daha dengeli bir düşünce';

  @override
  String get practiceThoughtStepRerate => 'Şimdi nasıl hissediyorsun?';

  @override
  String get practiceThoughtHintSituation =>
      'Kısaca anlat: nerede, kiminle, ne yapıyordun?';

  @override
  String get practiceThoughtHintThought =>
      'O anda aklına gelen ilk düşünceyi olduğu gibi yaz.';

  @override
  String get practiceThoughtHintFeelings =>
      'Bir ya da birkaç duygu seç, sonra ne kadar yoğun olduğunu işaretle.';

  @override
  String get practiceThoughtHintEvidence =>
      'Düşünceyi destekleyen ve ona karşı çıkan gerçekleri yaz. En az birini doldur.';

  @override
  String get practiceThoughtHintBalanced =>
      'Kanıtlara bakınca daha gerçekçi ve nazik bir düşünce ne olurdu?';

  @override
  String get practiceThoughtHintRerate =>
      'Dengeli düşünceyi okuyup duygunun yoğunluğunu yeniden değerlendir.';

  @override
  String get practiceThoughtPlaceholderSituation =>
      'Örn. Kafede sipariş vermem gerekiyordu';

  @override
  String get practiceThoughtPlaceholderThought =>
      'Örn. Takılırsam herkes bana gülecek';

  @override
  String get practiceThoughtPlaceholderEvidenceFor =>
      'Örn. Bir keresinde biri gülümsedi';

  @override
  String get practiceThoughtPlaceholderEvidenceAgainst =>
      'Örn. Çoğu insan sabırla bekliyor';

  @override
  String get practiceThoughtPlaceholderBalanced =>
      'Örn. Takılsam da çoğu kişi beni dinler';

  @override
  String get practiceThoughtIntensityBefore => 'Duygu o an ne kadar yoğundu?';

  @override
  String get practiceThoughtIntensityAfter => 'Şimdi ne kadar yoğun?';

  @override
  String practiceThoughtIntensityValue(int value) {
    return 'Yoğunluk $value / 100';
  }

  @override
  String practiceThoughtWasIntensity(int value) {
    return 'Başlangıçtaki yoğunluk: $value/100';
  }

  @override
  String practiceThoughtLower(int count) {
    return 'Yoğunluk $count puan azaldı.';
  }

  @override
  String practiceThoughtHigher(int count) {
    return 'Yoğunluk $count puan arttı. Bu da olabilir; dengeli düşünceyi biraz daha sorgulamayı dene.';
  }

  @override
  String get practiceThoughtSame =>
      'Yoğunluk aynı kaldı. Dengeli düşünceyi birkaç kez yinelemek yardımcı olabilir.';

  @override
  String get practiceThoughtSaved => 'Düşünce kaydın kaydedildi.';

  @override
  String get practiceThoughtSaveFailed => 'Kayıt kaydedilemedi. Tekrar dene.';

  @override
  String get practiceThoughtHistoryTitle => 'Önceki kayıtlarım';

  @override
  String practiceThoughtHistoryButton(int count) {
    return 'Önceki kayıtlarım ($count)';
  }

  @override
  String get practiceThoughtHistoryEmpty => 'Henüz kaydın yok.';

  @override
  String practiceThoughtIntensityChange(int before, int after) {
    return '$before → $after';
  }

  @override
  String get practiceThoughtDeleteTitle => 'Kayıt silinsin mi?';

  @override
  String get practiceThoughtDeleteBody =>
      'Bu düşünce kaydı cihazından kalıcı olarak silinir.';

  @override
  String get practiceThoughtDeleteFailed => 'Kayıt silinemedi. Tekrar dene.';

  @override
  String get practiceFeelingAnxious => 'Kaygılı';

  @override
  String get practiceFeelingEmbarrassed => 'Utanmış';

  @override
  String get practiceFeelingFrustrated => 'Hayal kırıklığı';

  @override
  String get practiceFeelingSad => 'Üzgün';

  @override
  String get practiceFeelingAngry => 'Öfkeli';

  @override
  String get practiceFeelingTense => 'Gergin';

  @override
  String get practiceVideoPlay => 'Oynat';

  @override
  String get practiceVideoReplay => 'Yeniden oynat';

  @override
  String get practiceVideoNowYouTry => 'Şimdi sen dene';

  @override
  String get practiceVideoSkip => 'Videoyu atla';

  @override
  String get practiceVideoPreviousSegment => 'Önceki bölüm';

  @override
  String get practiceVideoNextSegment => 'Sonraki bölüm';

  @override
  String get practiceVideoTimeline => 'Video zaman çizelgesi';

  @override
  String practiceVideoTimePosition(String position, String total) {
    return '$position / $total';
  }

  @override
  String get practiceVideoSpeedSlow => '0,75×';

  @override
  String get practiceVideoSpeedNormal => '1×';

  @override
  String practiceVideoStageLabel(String technique, String action) {
    return '$technique videosu. Şu an: $action';
  }

  @override
  String get practiceVideoRecap => 'Hatırla';

  @override
  String get practiceVideoTryItems => 'Dene';

  @override
  String get practiceVideoTryFree =>
      'Tekniği kendi cümlelerinle dene: bir cümle seç ve şimdi söyle.';

  @override
  String practiceVideoTriedProgress(int tried, int total) {
    return 'Hepsini dene ($tried/$total)';
  }

  @override
  String get practiceVideoWatchAgain => 'Tekrar izle';

  @override
  String get practiceVideoTechniqueBreathFlow => 'Nefesle akan ses';

  @override
  String get practiceVideoTechniqueEasyOnset => 'Yumuşak başlangıç';

  @override
  String get practiceVideoTechniqueLightContact => 'Hafif dokunuş';

  @override
  String get practiceVideoTechniqueContinuousPhonation => 'Sürekli seslendirme';

  @override
  String get practiceVideoTechniqueProlongedSpeech => 'Uzatılmış konuşma';

  @override
  String get practiceVideoTechniquePausing => 'Duraklama';

  @override
  String get practiceVideoTechniqueIdentification => 'Takılma anını tanıma';

  @override
  String get practiceVideoTechniqueVoluntaryStuttering => 'Gönüllü kekeleme';

  @override
  String get practiceVideoTechniqueCancellation => 'İptal';

  @override
  String get practiceVideoTechniquePullOut => 'Bloktan sıyrılma';

  @override
  String get practiceVideoTechniquePreparatorySet => 'Hazırlık';

  @override
  String get practiceVideoTechniqueEyeContact => 'Göz teması';

  @override
  String get practiceVideoTechniqueSelfDisclosure => 'Kendini açma';

  @override
  String get practiceVideoActionInhale => 'Nefes al';

  @override
  String get practiceVideoActionExhale => 'Nefes ver';

  @override
  String get practiceVideoActionHum => 'Mırıldan';

  @override
  String get practiceVideoActionVoiceOn => 'Sesi aç';

  @override
  String get practiceVideoActionSoftStart => 'Yumuşak başla';

  @override
  String get practiceVideoActionLightTouch => 'Hafif dokun';

  @override
  String get practiceVideoActionStretch => 'Uzat';

  @override
  String get practiceVideoActionLink => 'Bağla';

  @override
  String get practiceVideoActionPause => 'Duraklama';

  @override
  String get practiceVideoActionTense => 'Gerginlik';

  @override
  String get practiceVideoActionFreeze => 'Dondur';

  @override
  String get practiceVideoActionRelease => 'Bırak';

  @override
  String get practiceVideoActionSlide => 'Kaydır';

  @override
  String get practiceVideoActionRepeat => 'Tekrar';

  @override
  String get practiceVideoActionSpeak => 'Konuş';

  @override
  String get practiceVideoActionSmile => 'Gülümse';

  @override
  String get practiceVideoActionLook => 'Göz teması';

  @override
  String get profileTitle => 'Profil ve gizlilik';

  @override
  String get profileSubtitle =>
      'Misafir profilini ve izinlerini buradan yönet.';

  @override
  String get profileGuestName => 'Misafir';

  @override
  String get profileLoadError => 'Profilin bu cihazdan okunamadı.';

  @override
  String get profileAgeAdult => '18 yaş ve üzeri';

  @override
  String get profileAgeMinor => '18 yaş altı';

  @override
  String profileAgeYears(int age) {
    return '$age yaş';
  }

  @override
  String get profileBirthLabel => 'Doğum tarihi';

  @override
  String get profileBirthHelper =>
      'Takvimden seç veya gün ay yıl yaz. Noktalar kendiliğinden gelir. 13 ile 120 yaş arası.';

  @override
  String get profileBirthInvalid =>
      'Doğum tarihini gün.ay.yıl olarak yaz. 13 ile 120 yaş arasında olmalı.';

  @override
  String get profileBirthCalendar => 'Takvimi aç';

  @override
  String get profileBirthChangeYear => 'Yılı seç';

  @override
  String profileBirthSummary(String date, int age) {
    return '$date · $age yaş';
  }

  @override
  String get profilePortraitPick => 'Fotoğraf ekle';

  @override
  String get profilePortraitClear => 'Fotoğrafı kaldır';

  @override
  String get profilePortraitError =>
      'Bu fotoğraf açılamadı. Başka bir görsel dene.';

  @override
  String get profilePortraitSaveError =>
      'Fotoğraf bu cihaza kaydedilemedi. Yeniden dene.';

  @override
  String get profileGoalPhone => 'Telefon görüşmeleri';

  @override
  String get profileGoalPhoneHint => 'Aramak ya da gelen çağrıyı yanıtlamak';

  @override
  String get profileGoalWork => 'İş yerinde konuşmak';

  @override
  String get profileGoalWorkHint => 'Toplantıda söz almak, fikrini paylaşmak';

  @override
  String get profileGoalDaily => 'Günlük sohbetler';

  @override
  String get profileGoalDailyHint =>
      'Tanışmak, sipariş vermek, sohbet başlatmak';

  @override
  String get profileNameLabel => 'Ad ya da takma ad';

  @override
  String get profileNameHelper => 'İsteğe bağlı. Yalnızca bu cihazda saklanır.';

  @override
  String get profileNameSave => 'Kaydet';

  @override
  String get profileNameEmpty => 'Bir ad ya da takma ad yaz.';

  @override
  String profileNameTooLong(int max) {
    return 'En fazla $max karakter yazabilirsin.';
  }

  @override
  String get profileNameSaved => 'Bilgilerin kaydedildi.';

  @override
  String get profileNameSaveError =>
      'Bilgilerin kaydedilemedi. Yeniden deneyebilirsin.';

  @override
  String get profilePrivacyTitle => 'Gizlilik tercihleri';

  @override
  String get profilePrivacyBody =>
      'İsteğe bağlı izinleri istediğin zaman açıp kapatabilirsin.';

  @override
  String get profileMinorNotice =>
      '18 yaş altında ses saklama ve konuşma analizi kapalıdır. Yazılı pratikleri kullanabilirsin.';

  @override
  String get profileLocalAudioTitle => 'Ses kayıtlarını cihazda sakla';

  @override
  String get profileLocalAudioBody =>
      'Kayıtlarını sonra dinleyebilirsin. Hiçbiri buluta yüklenmez.';

  @override
  String get profileLocalAudioSaved => 'Ses saklama tercihin güncellendi.';

  @override
  String get profileLocalAudioError =>
      'Ses saklama tercihin güncellenemedi. Yeniden dene.';

  @override
  String get profileAnalysisTitle => 'Konuşma analizine izin ver';

  @override
  String get profileAnalysisBody =>
      'Her kayıt için ayrıca onay istenir; yalnızca onayladığın kayıt analiz servisine gönderilir.';

  @override
  String get profileAnalysisSaved => 'Konuşma analizi tercihin güncellendi.';

  @override
  String get profileAnalysisError =>
      'Konuşma analizi tercihin güncellenemedi. Yeniden dene.';

  @override
  String get profileCloudTitle => 'Bulutta ses sakla';

  @override
  String get profileCloudBody =>
      'Kullanılamaz · Bu sürümde bulut depolama yok.';

  @override
  String get profileUsageLogsTitle => 'Kullanım günlükleri';

  @override
  String get profileUsageLogsBody =>
      'Bu sürüm kullanım günlüğü ya da analitik toplamaz.';

  @override
  String profileConsentRecorded(String date, int version) {
    return 'Profil onayı: $date · Bildirim sürümü $version';
  }

  @override
  String get profileReadNotice => 'Gizlilik bildiriminin tamamını oku';

  @override
  String get profileSetupMissingTitle => 'Kurulum tamamlanmadı';

  @override
  String get profileSetupMissingBody =>
      'Profilini ve izinlerini yönetmek için kısa kurulumu tamamla. Şu an ses saklama ve analiz kapalı.';

  @override
  String get profileOpenSetup => 'Kurulumu aç';

  @override
  String get profileWithdrawSectionTitle => 'Profil onayı';

  @override
  String get profileWithdrawSectionBody =>
      'Onayını geri alırsan profil bilgilerin silinir ve kurulum ekranına dönersin.';

  @override
  String get profileWithdrawAction => 'Profil onayını geri al';

  @override
  String get profileWithdrawTitle => 'Profil onayı geri alınsın mı?';

  @override
  String get profileWithdrawBody =>
      'Adın, yaş grubun ve pratik hedefin silinir; ses saklama ve analiz izinlerin kapanır. Ardından kurulum ekranına dönersin. Pratik geçmişin ve ses kayıtların bu cihazda kalır; onları \"Tüm yerel verileri sil\" ile kaldırabilirsin.';

  @override
  String get profileWithdrawConfirm => 'Onayı geri al';

  @override
  String get profileWithdrawDone => 'Profil onayın geri alındı.';

  @override
  String get profileWithdrawError =>
      'Profil onayın geri alınamadı. Yeniden deneyebilirsin.';

  @override
  String get profileDeleteAllTitle => 'Tüm yerel verileri sil';

  @override
  String get profileDeleteAllBody =>
      'Profilin, izin kararların, pratik geçmişin, ses kayıtların ve dil tercihin bu cihazdan kalıcı olarak silinir.';

  @override
  String get profileDeleteAllAction => 'Tüm verileri sil';

  @override
  String get profileDeleteAllConfirmTitle => 'Her şey silinsin mi?';

  @override
  String get profileDeleteAllConfirmBody =>
      'Profilin, izin kararların, pratik geçmişin, öz değerlendirme puanların, ses kayıtların ve dil tercihin kalıcı olarak silinecek. Bu işlem geri alınamaz. Ardından söz. ilk açılıştaki gibi başlar.';

  @override
  String get profileDeleteAllConfirmAction => 'Evet, hepsini sil';

  @override
  String get profileDeleteAllDone => 'Tüm yerel veriler silindi.';

  @override
  String get profileDeleteAllError =>
      'Veriler silinemedi. Hiçbir şey kaybolmadı; yeniden deneyebilirsin.';

  @override
  String get profileSummaryDeviceTitle => 'Verilerin cihazında kalır';

  @override
  String get profileSummaryDeviceBody =>
      'Yaş grubun, hedefin, ilerlemen ve izin kararların yalnızca bu cihazda saklanır. Hesap, e-posta ya da doğum tarihi istemeyiz.';

  @override
  String get profileSummaryAudioTitle => 'Ses kayıtları senin iznine bağlı';

  @override
  String get profileSummaryAudioBody =>
      'Kayıtlar yalnızca izin verirsen cihazında saklanır, buluta yüklenmez. Konuşma analizi ayrı bir izindir.';

  @override
  String get profileSummaryCoachTitle => 'Yapay zekâ koçu';

  @override
  String get profileSummaryCoachBody =>
      'Koça yazdığın metin, yalnızca koç ekranında ayrıca onay verirsen koç servisine gönderilir.';

  @override
  String get profileSummaryTrackingTitle => 'İzleme yok';

  @override
  String get profileSummaryTrackingBody =>
      'Reklam, analitik ya da kullanım günlüğü yok.';

  @override
  String get profileSummaryControlTitle => 'Kontrol her zaman sende';

  @override
  String get profileSummaryControlBody =>
      'İzinlerini Ayarlar\'dan geri alabilir, tüm yerel verilerini istediğin an silebilirsin.';

  @override
  String get profileNoticeTitle => 'Gizlilik bildirimi (KVKK ve GDPR)';

  @override
  String get profileNoticeIntro =>
      'söz. verilerini olabildiğince az ve yalnızca cihazında işler. Bu bildirim, 6698 sayılı Kişisel Verilerin Korunması Kanunu (KVKK) ve AB Genel Veri Koruma Tüzüğü (GDPR) ilkelerine göre hazırlandı.';

  @override
  String get profileNoticeDataTitle => 'Hangi verileri saklıyoruz?';

  @override
  String get profileNoticeDataBody =>
      'Rastgele oluşturulan bir misafir kimliği, yaş grubun (doğum tarihin değil), pratik hedefin, haftalık hedefin, pratik geçmişin ve öz değerlendirme puanların, izin kararların ve istersen eklediğin bir takma ad. Hesap, e-posta ya da telefon numarası istenmez.';

  @override
  String get profileNoticePurposeTitle => 'Neden?';

  @override
  String get profileNoticePurposeBody =>
      'Yolculuğunu, ilerlemeni ve tercihlerini sana gösterebilmek için. Hukuki dayanak, kurulumda verdiğin açık rızadır. Veriler reklam, profilleme ya da satış için kullanılmaz; bu sürüm kullanım günlüğü veya analitik toplamaz.';

  @override
  String get profileNoticeWhereTitle => 'Nerede ve ne kadar süre?';

  @override
  String get profileNoticeWhereBody =>
      'Yalnızca bu cihazda (web\'de bu tarayıcıda) ve sen silene kadar. Ayarlar\'dan tüm yerel verileri silmek ya da uygulamayı kaldırmak hepsini kaldırır.';

  @override
  String get profileNoticeAudioTitle => 'Ses kayıtları ve konuşma analizi';

  @override
  String get profileNoticeAudioBody =>
      'Ses kayıtları yalnızca \"Ses kayıtlarını cihazda sakla\" iznini verirsen saklanır ve buluta yüklenmez. Konuşma analizi ayrı bir izindir: açarsan her kayıt için yeniden onay istenir ve yalnızca onayladığın kayıt analiz servisine gönderilir. Analiz servisi yapılandırılmamışsa hiçbir şey gönderilmez.';

  @override
  String get profileNoticeCoachTitle => 'Yapay zekâ koçu';

  @override
  String get profileNoticeCoachBody =>
      'Koça yazdığın metin, yalnızca koç ekranında ayrıca onay verdiğinde ve yalnızca yanıt üretmek için koç servisine gönderilir. Onay vermezsen yazdıkların cihazından çıkmaz. Koça adını, adresini ya da sağlık bilgilerini yazmamanı öneririz.';

  @override
  String get profileNoticeMinorsTitle => '18 yaş altı';

  @override
  String get profileNoticeMinorsBody =>
      'söz. yetişkinler için tasarlandı. 18 yaş altını seçersen ses saklama ve konuşma analizi kapalı kalır; yazılı pratikleri kullanabilirsin.';

  @override
  String get profileNoticeRightsTitle => 'Hakların';

  @override
  String get profileNoticeRightsBody =>
      'KVKK\'nın 11. maddesi ve GDPR kapsamında verilerine erişme, onları düzeltme, silme ve rızanı geri çekme hakkın var. Veriler cihazında olduğu için bunları doğrudan uygulamadan yaparsın: Ayarlar › Profil ve gizlilik bölümünden izinleri kapatabilir, profil onayını geri alabilir ya da tüm yerel verileri silebilirsin.';

  @override
  String profileNoticeVersion(int version) {
    return 'Bildirim sürümü $version';
  }

  @override
  String get progressTitle => 'İlerleme';

  @override
  String get progressSubtitle => 'Kendi hızında attığın adımlar.';

  @override
  String get progressLoadErrorTitle => 'İlerlemen okunamadı';

  @override
  String get progressLoadErrorBody =>
      'Hiçbir şey silinmedi. Tekrar deneyebilirsin.';

  @override
  String get progressEmptyTitle => 'İlk adımı atmaya hazır mısın?';

  @override
  String get progressEmptyBody =>
      'Seviye 1\'i tamamladığında serin, XP\'in ve haftalık dakikaların burada görünür. Kısa ve düzenli pratik, uzun ve nadir pratikten daha etkilidir.';

  @override
  String get progressEmptyAction => 'Seviye 1\'e başla';

  @override
  String progressStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count günlük seri',
      one: '1 günlük seri',
      zero: 'Seri yok',
    );
    return '$_temp0';
  }

  @override
  String get progressStreakHint =>
      'Böyle devam et. Bir gün ara vermek de normal.';

  @override
  String get progressStreakStart =>
      'Bugün kısa bir pratikle yeni bir seri başlat.';

  @override
  String progressXpTotal(int count) {
    return '$count XP';
  }

  @override
  String progressWeekRingLabel(int minutes, int target) {
    return 'Bu hafta $minutes dakika, hedef $target dakika';
  }

  @override
  String get progressLevelsLabel => 'Tamamlanan seviye';

  @override
  String get progressStarsLabel => 'Toplam yıldız';

  @override
  String get progressWeekTitle => 'Son 7 gün';

  @override
  String progressWeekLegend(int minutes) {
    return 'Kesikli çizgi: günlük payın (yaklaşık $minutes dk)';
  }

  @override
  String get progressWeekChartEmpty => 'Son yedi günde pratik yok.';

  @override
  String progressWeekChartSummary(int total, int days) {
    return 'Son yedi günde toplam $total dakika, $days günde pratik.';
  }

  @override
  String progressWeekChartBest(String day, int minutes) {
    return 'En çok pratik: $day, $minutes dakika.';
  }

  @override
  String progressDayMinutes(String day, int minutes) {
    return '$day: $minutes dakika.';
  }

  @override
  String get progressRatingTitle => 'Konuşma öz değerlendirmen';

  @override
  String get progressRatingEmpty =>
      'Henüz öz değerlendirme yok. Yolculukta bir değerlendirme egzersizini tamamlayınca burada görünür.';

  @override
  String progressRatingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count değerlendirme',
      one: '1 değerlendirme',
    );
    return '$_temp0';
  }

  @override
  String progressRatingBaseline(int rating) {
    return 'İlk puan: $rating';
  }

  @override
  String progressRatingLatest(int rating) {
    return 'Son puan: $rating';
  }

  @override
  String progressRatingEasier(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points puan',
      one: '1 puan',
    );
    return 'İlk puanına göre $_temp0 daha düşük: konuşman sana daha kolay geliyor.';
  }

  @override
  String get progressRatingSame =>
      'İlk puanınla aynı. Dalgalanmalar normaldir.';

  @override
  String progressRatingHarder(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points puan',
      one: '1 puan',
    );
    return 'İlk puanına göre $_temp0 daha yüksek. Zor dönemler olur; sorun değil, yavaş ve kendi hızında devam et.';
  }

  @override
  String get progressRatingExplain =>
      'Camperdown ölçeği 0 ile 8 arasındadır: düşük puan konuşmanın sana daha kolay geldiği anlamına gelir. Bu bir tıbbi puan ya da tanı değil; yalnızca kendi gözlemin.';

  @override
  String get progressRecentTitle => 'Son etkinlikler';

  @override
  String get progressEntryCoach => 'Yapay zekâ koçuyla sohbet';

  @override
  String get progressEntryRecording => 'Ses kaydı';

  @override
  String get progressKindExercise => 'Egzersiz';

  @override
  String get progressKindCoach => 'Koç';

  @override
  String get progressKindRecording => 'Kayıt';

  @override
  String get progressKindLegacy => 'Önceki pratik';

  @override
  String get progressToday => 'Bugün';

  @override
  String get progressYesterday => 'Dün';

  @override
  String progressDaysAgo(int count) {
    return '$count gün önce';
  }

  @override
  String get progressTargetTitle => 'Haftalık hedef';

  @override
  String progressTargetValue(int minutes) {
    return '$minutes dakika';
  }

  @override
  String progressTargetPerDay(int minutes) {
    return 'haftada · günde yaklaşık $minutes dk';
  }

  @override
  String progressTargetSummary(int minutes, int perDay) {
    return 'Haftada $minutes dakika · günde yaklaşık $perDay dk';
  }

  @override
  String get progressTargetRecommended => 'Önerilen';

  @override
  String get progressTargetPickerTitle => 'Haftalık hedefini seç';

  @override
  String get progressTargetPickerBody =>
      'Günde 10–15 dakikalık kısa ve düzenli pratik çoğu insan için yeterlidir. Hedefi istediğin zaman değiştirebilirsin.';

  @override
  String get progressTargetSaveError => 'Hedef kaydedilemedi. Tekrar dene.';

  @override
  String get progressTargetLoadError =>
      'Hedef okunamadı. Dokunarak tekrar dene.';

  @override
  String get progressCoachNotesTitle => 'Koçun notları';

  @override
  String get progressCoachNoteDisclaimer =>
      'Bu bir terapi değildir ve tanı koymaz. Not, yazdığın metni saklamaz; yalnızca fark edilen durumu ve bir pratik adımını bu cihazda tutar.';

  @override
  String progressCoachNoteFocus(String focus) {
    return 'Odak: $focus';
  }

  @override
  String get progressCoachNotePracticeTitle => 'Pratik istiyorsun';

  @override
  String get progressCoachNotePracticeBody =>
      'Akıcılık tek bir numarayla düzelmez. En güçlü kanıt, konuşmayı yeniden yapılandırmaktır: yumuşak başlangıç, hafif dokunuş, sürekli ses ve duraklama. Bir cümleyi yavaş söyle, ilk sesi yumuşak başlat. Yolculuğun 2. ve 3. galaksileri bunu adım adım çalıştırır.';

  @override
  String get progressCoachNoteBlockTitle => 'Takılıp kalma';

  @override
  String get progressCoachNoteBlockBody =>
      'Kelime çıkmıyorsa zorlama. Bloğun içindeyken teması yumuşatıp kelimenin içinden çıkmayı dene. Olmazsa dur ve kelimeyi yumuşak başlangıçla yeniden söyle. Galaksi 4 bunu sırayla öğretir; bir terapistle pekiştirmek en iyisidir.';

  @override
  String get progressCoachNoteFearTitle => 'Korku ve kaçınma';

  @override
  String get progressCoachNoteFearBody =>
      'Korku akıcılığı doğrudan değiştirmez ama konuşmayı küçültür. Korktuğun durumda tek bir kısa cümle seç. Gönüllü kekeleme ve düşünce kaydı bu korkuyu azaltmak için kullanılır. Galaksi 5 bunun yeridir.';

  @override
  String get progressCoachNotePhoneTitle => 'Telefon';

  @override
  String get progressCoachNotePhoneBody =>
      'Telefonda ilk cümleyi sen aç. \'Merhaba, randevu almak istiyorum\' gibi kısa bir girişi önceden söyle ve öbeklerin arasında dur. Acele etme. Galaksi 6\'daki telefon pratiği bunun içindir.';

  @override
  String get progressCoachNoteInterviewTitle => 'İş görüşmesi';

  @override
  String get progressCoachNoteInterviewBody =>
      'Görüşmede hızdan çok netlik işe yarar. Birkaç cümleyi duraklamalarla hazırla. İstersen kendini açabilirsin: \'Kekeliyorum, zamanımı alıyorum.\' Bu bir zorunluluk değil, bir seçenek.';

  @override
  String get progressCoachNotePresentationTitle => 'Sunum';

  @override
  String get progressCoachNotePresentationBody =>
      'Sunumu anlam öbeklerine böl. Her öbeği söyle, dur, sonra devam et. İlk kelimede yumuşak başlangıç yeter. Metni ezberlemek zorunda değilsin.';

  @override
  String get progressCoachNoteRushTitle => 'Acele';

  @override
  String get progressCoachNoteRushBody =>
      'Acele takılmayı büyütür. Hızı bir basamak düşür: cümleyi uzatmadan, öbekler arasında kısa bir duraklama bırak. Nefes sesin taşıyıcısıdır; her kelimeden önce derin nefes almak bir yöntem değildir.';

  @override
  String get recordingsTitle => 'Ses kayıtları';

  @override
  String get recordingsHeading => 'Kayıt ve sonuçlar';

  @override
  String get recordingsIntro =>
      'Sakladığın kayıt ve sonuçları buradan dinleyebilir, açabilir ve silebilirsin.';

  @override
  String get recordingsWebNotice =>
      'Tarayıcıda kayıtlar yalnızca bu sekme açıkken saklanır; sekmeyi kapatınca silinir.';

  @override
  String get recordingsEmptyTitle => 'Henüz kayıt yok';

  @override
  String get recordingsEmptyBody =>
      'Alıştırmalarda ya da yeni bir kayıtla aldığın sesler burada görünür.';

  @override
  String get recordingsGenericTake => 'Ses kaydı';

  @override
  String get recordingsKindExample => 'Örnek sonuç';

  @override
  String get recordingsKindAnalysis => 'Analiz sonucu';

  @override
  String get recordingsOpenResult => 'Sonucu aç';

  @override
  String get recordingsDeleteOne => 'Sil';

  @override
  String get recordingsDeleteTitle => 'Bu kayıt silinsin mi?';

  @override
  String get recordingsDeleteBody =>
      'Kayıt ve varsa sonucu cihazından kalıcı olarak silinir.';

  @override
  String get recordingsDeleteAll => 'Tümünü sil';

  @override
  String get recordingsDeleteAllTitle => 'Tüm kayıtlar silinsin mi?';

  @override
  String get recordingsDeleteAllBody =>
      'Tüm ses kayıtları ve değerlendirme sonuçları bu cihazdan kalıcı olarak silinir.';

  @override
  String get recordingsDeleteFailed => 'Silinemedi. Yeniden dene.';

  @override
  String get recordingsNewBaseline => 'Yeni başlangıç kaydı';

  @override
  String get settingsTitle => 'Ayarlar';

  @override
  String get settingsSubtitle => 'Dil, hedef, gizlilik ve kaynaklar.';

  @override
  String get settingsLanguageTitle => 'Uygulama dili';

  @override
  String get settingsLanguageHint =>
      'Arayüz ve egzersiz metinleri seçtiğin dilde gösterilir.';

  @override
  String get settingsProfileTitle => 'Profil ve gizlilik';

  @override
  String get settingsProfileBody =>
      'İzinler, onay geri alma ve verilerini silme';

  @override
  String get settingsRecordingsTitle => 'Ses kayıtları';

  @override
  String get settingsRecordingsBody =>
      'Kayıtlarını dinle, sonuçları aç ya da sil';

  @override
  String get settingsRedoTitle => 'Kurulumu yeniden yap';

  @override
  String get settingsRedoBody => 'Yaş grubunu, hedefini ve izinlerini güncelle';

  @override
  String get settingsSourcesTitle => 'Kaynaklar ve yöntem';

  @override
  String get settingsSourcesBody =>
      'Egzersizlerin dayandığı kılavuzlar ve makaleler';

  @override
  String get settingsSafetyTitle => 'Güvenlik ve terapi değil';

  @override
  String get settingsSafetyBody => 'Ne zaman uzmana başvurmalı, acil durumlar';

  @override
  String get settingsAboutTitle => 'Hakkında';

  @override
  String settingsAboutVersion(String version) {
    return 'Sürüm $version';
  }

  @override
  String get settingsAboutLicenses => 'Açık kaynak lisansları';

  @override
  String get settingsAboutLicensesBody =>
      'Kullandığımız yazı tipi ve yazılım paketleri';

  @override
  String get settingsAboutLegalese =>
      'Verilerin bu cihazda kalır. Reklam, analitik ya da izleme yok.';

  @override
  String get settingsSourcesIntroTitle => 'Yöntemimiz';

  @override
  String get settingsSourcesIntroLead =>
      'söz. yalnızca kanıtı olan ya da klinik olarak yaygın kabul gören çalışmaları içerir. Aşağıdaki kaynaklar egzersizlerin dayanağıdır.';

  @override
  String get settingsMethodRestructuringTitle =>
      'Konuşmayı yeniden yapılandırma';

  @override
  String get settingsMethodRestructuringBody =>
      'Yumuşak başlangıç, hafif dokunuş, sürekli seslendirme, uzatılmış konuşma, hız kontrolü ve duraklama. Yetişkinlerde en güçlü kanıta sahip yaklaşımdır; yolculuğun omurgasını oluşturur.';

  @override
  String get settingsMethodModificationTitle => 'Kekemeliği değiştirme';

  @override
  String get settingsMethodModificationBody =>
      'Takılmayı tanıma, duyarsızlaşma ve daha kolay kekeleme (iptal, bloktan sıyrılma, hazırlık). Bu teknikleri bir terapistle birlikte çalışman önerilir.';

  @override
  String get settingsMethodCbtTitle => 'Bilişsel-davranışçı çalışma';

  @override
  String get settingsMethodCbtBody =>
      'Kaygıyı ve kaçınmayı azaltmaya yardım eder. Akıcılığı doğrudan değiştirmez; bu yüzden konuşma teknikleriyle birlikte verilir.';

  @override
  String get settingsMethodExcludedTitle => 'Neden dudak-dil egzersizi yok?';

  @override
  String get settingsMethodExcludedBody =>
      'Pipetle üfleme, çene ve dil jimnastiği gibi oral-motor egzersizlerin yetişkin kekemeliğinde kanıtı yoktur. Nefes tek başına bir tedavi değildir; yalnızca sesin taşıyıcısı olarak sınırlı kullanılır. Mucize tedavi vaatleri ve elektronik cihaz önerileri kapsam dışıdır.';

  @override
  String get settingsMethodMeasureTitle => 'İlerlemeyi ölçme';

  @override
  String get settingsMethodMeasureBody =>
      'Camperdown 0–8 ölçeğiyle kendi kendini değerlendirirsin. Bu bir tanı ya da tıbbi puan değil, yalnızca senin gözlemin.';

  @override
  String settingsSourcesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kaynak',
      one: '1 kaynak',
    );
    return '$_temp0';
  }

  @override
  String get settingsSourceTypeGuideline => 'Kılavuzlar';

  @override
  String get settingsSourceTypeResearch => 'Araştırmalar';

  @override
  String get settingsSourceTypeOrganization => 'Dernekler ve kuruluşlar';

  @override
  String get settingsSourceTypeClinic => 'Klinikler ve hastaneler';

  @override
  String get settingsSourceTypeArticle => 'Makaleler';

  @override
  String get settingsSourceOpen => 'Aç';

  @override
  String settingsSourceOpenLabel(String title) {
    return '$title kaynağını tarayıcıda aç';
  }

  @override
  String get settingsSourceOpenError =>
      'Bağlantı açılamadı. Daha sonra tekrar dene.';

  @override
  String get settingsSourcesLoadErrorTitle => 'Kaynaklar yüklenemedi';

  @override
  String get settingsSourcesEmpty => 'Henüz kaynak yok.';

  @override
  String get settingsSafetyLead =>
      'söz. bir tedavi değildir ve tanı koymaz; dil ve konuşma terapistinin (DKT) yerini tutmaz. Konuşma pratiğini destekleyen bir araçtır.';

  @override
  String get settingsSafetySlpTitle => 'Ne zaman bir terapiste başvurmalı?';

  @override
  String get settingsSafetySlpBody1 =>
      'Kekemelik yetişkinlikte yeni başladıysa ya da birden değiştiyse.';

  @override
  String get settingsSafetySlpBody2 =>
      'Konuşman iş, okul ya da ilişkilerini belirgin biçimde etkiliyorsa ya da konuşmaktan kaçınıyorsan.';

  @override
  String get settingsSafetySlpBody3 =>
      'Kişisel bir plan, teknikleri doğru uygulama ya da düzenli geri bildirim istiyorsan.';

  @override
  String get settingsSafetyMedicalTitle =>
      'Bu belirtilerde hemen tıbbi yardım al';

  @override
  String get settingsSafetyMedicalBody =>
      'Konuşma bozulması yüz, kol ya da bacakta güçsüzlük, uyuşma, ani baş ağrısı, görme sorunu ya da baş travması ile birlikte ortaya çıktıysa acil yardım iste.';

  @override
  String get settingsSafetyStopTitle => 'Egzersiz sırasında';

  @override
  String get settingsSafetyStopBody =>
      'Baş dönmesi, ağrı, nefes darlığı ya da belirgin sıkıntı hissedersen egzersizi bırak ve dinlen. Hiçbir egzersiz tamamlanmak zorunda değil.';

  @override
  String get settingsSafetyCrisisTitle => 'Acil durum ve kriz';

  @override
  String get settingsSafetyCrisisBody =>
      'Kendine zarar verme düşüncelerin varsa ya da güvende değilsen: Türkiye\'de 112\'yi ara. Başka bir ülkedeysen yerel acil numarayı ara. Mümkünse güvendiğin birinden şimdi yanında olmasını iste. Yapay zekâ koçu acil destek veremez.';

  @override
  String get settingsShareTitle => 'Herkese aç';

  @override
  String get settingsShareBody =>
      'Bunu uygulama içinden değiştiremiyorum. Açılan sayfada Access bölümüne gir, Who can access altında Public\'i seç. Public görünmüyorsa ekip yöneticisinin Apps panosunda herkese açık uygulamalara izin vermesi gerekir.';

  @override
  String get settingsShareAction => 'Erişim sayfasını aç';

  @override
  String get settingsShareFailed =>
      'Sayfa açılamadı. Tarayıcıda cursor.com/dashboard/apps adresini aç.';

  @override
  String get voiceTitle => 'Sesli deneme';

  @override
  String get voicePlay => 'Kaydı dinle';

  @override
  String get voicePause => 'Duraklat';

  @override
  String voicePlaybackClock(String position, String total) {
    return '$position / $total';
  }

  @override
  String get voicePlaybackMissing => 'Bu kayıt artık bulunamıyor.';

  @override
  String get voicePlaybackFailed => 'Kayıt çalınamadı. Yeniden dene.';

  @override
  String get voiceRecordStart => 'Kayda başla';

  @override
  String get voiceRecordStop => 'Kaydı durdur';

  @override
  String get voiceRecordAgain => 'Yeniden kaydet';

  @override
  String get voiceDelete => 'Kaydı sil';

  @override
  String get voiceDeleteTitle => 'Bu kayıt silinsin mi?';

  @override
  String get voiceDeleteBody => 'Kayıt bu cihazdan kalıcı olarak silinir.';

  @override
  String get voiceDeleteFailed => 'Kayıt silinemedi. Yeniden dene.';

  @override
  String get voiceSaveFailed => 'Kayıt saklanamadı. Yeniden kaydetmeyi dene.';

  @override
  String voiceIdleHint(String maxLength) {
    return 'Hazır olduğunda kaydet, sonra kendi sesini dinle. En fazla $maxLength kayıt alınır.';
  }

  @override
  String get voiceRequesting => 'Mikrofon izni bekleniyor…';

  @override
  String get voiceSaving => 'Kayıt saklanıyor…';

  @override
  String voiceRecordingStatus(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Kayıt alınıyor, $seconds saniye',
      one: 'Kayıt alınıyor, 1 saniye',
    );
    return '$_temp0';
  }

  @override
  String get voiceMeterLabel => 'Ses seviyesi';

  @override
  String get voiceReadyTitle => 'Kaydın hazır';

  @override
  String get voiceStoredOnDevice => 'Kayıtlar yalnızca bu cihazda saklanır.';

  @override
  String get voiceStoredInTab =>
      'Kayıtlar bu sekme kapanana kadar saklanır; sonra silinir.';

  @override
  String get voiceConsentTitle => 'Kayıt için izin gerekli';

  @override
  String get voiceConsentBody =>
      'Kayıtların yalnızca bu cihazda tutulur ve hiçbir yere gönderilmez. İzni istediğin zaman Ayarlar’dan kapatabilirsin.';

  @override
  String get voiceConsentEnable => 'Cihazda kaydetmeye izin ver';

  @override
  String get voiceConsentFailed => 'İzin kaydedilemedi. Yeniden dene.';

  @override
  String get voiceMinorTitle => 'Ses kaydı kapalı';

  @override
  String get voiceMinorBody =>
      '18 yaş altında ses kaydı kullanılamaz. Alıştırmayı yine de yapabilirsin; sesini kendi kulağınla takip et.';

  @override
  String get voiceOpenSettings => 'Ayarları aç';

  @override
  String get voiceIssueDenied =>
      'Mikrofon izni verilmedi. Hazır olduğunda yeniden deneyebilirsin.';

  @override
  String get voiceIssueBlocked =>
      'Mikrofon erişimi kapalı. Kayıt almak için tarayıcı ya da cihaz ayarlarından mikrofona izin ver.';

  @override
  String get voiceIssueUnsupported =>
      'Bu cihazda ya da tarayıcıda mikrofon kullanılamıyor. Web’de mikrofon için güvenli (https) bağlantı gerekir.';

  @override
  String get voiceIssueStartFailed =>
      'Mikrofon açılamadı. Başka bir uygulama kullanıyor olabilir; kontrol edip yeniden dene.';

  @override
  String get voiceIssueCaptureFailed =>
      'Kayıt tamamlanamadı. Mikrofonu kontrol edip yeniden kaydet.';

  @override
  String get voiceIssueTooShort => 'Kayıt çok kısaydı. Biraz daha uzun kaydet.';

  @override
  String get voiceOnsetModeVowel => 'Yumuşak başlangıç';

  @override
  String get voiceOnsetModeContact => 'Hafif dokunuş';

  @override
  String voiceOnsetStep(int current, int total) {
    return '$current / $total';
  }

  @override
  String voiceOnsetRepetition(int current, int total) {
    return 'Tekrar $current/$total';
  }

  @override
  String get voiceOnsetHowVowel =>
      'Önce nefesi hafifçe ver, sonra sesini yavaş yavaş aç. Sesli harfi uzatarak başla.';

  @override
  String get voiceOnsetHowContact =>
      'Dudaklarını ya da dilini sertçe bastırma; hafifçe değdir ve sesi yumuşakça başlat.';

  @override
  String get voiceOnsetMicNote =>
      'Mikrofon yalnızca ses seviyesini ölçer; ses kaydedilmez.';

  @override
  String get voiceOnsetReadyHint =>
      'Hazır olduğunda “Dene”ye bas, sonra sözcüğü söyle.';

  @override
  String get voiceOnsetCalibrating => 'Bir an sessiz kal…';

  @override
  String get voiceOnsetSpeakNow => 'Şimdi söyle!';

  @override
  String get voiceOnsetListening => 'Dinliyorum…';

  @override
  String get voiceOnsetTry => 'Dene';

  @override
  String get voiceOnsetTryAgain => 'Tekrar dene';

  @override
  String get voiceOnsetNext => 'Sıradaki';

  @override
  String get voiceOnsetManual => 'Yaptım';

  @override
  String get voiceOnsetManualDone => 'Harika, bu sözcüğü çalıştın.';

  @override
  String get voiceOnsetUseMic => 'Mikrofonla dene';

  @override
  String get voiceOnsetNoMic =>
      'Mikrofon kullanılamıyor. Alıştırmayı yine de yapabilirsin: sözcüğü söyle, sonra aşağıdan işaretle.';

  @override
  String get voiceOnsetNoMicMinor =>
      '18 yaş altında mikrofon kapalıdır. Sözcüğü söyle, sonra aşağıdan işaretle.';

  @override
  String get voiceOnsetHistory => 'Denemelerin';

  @override
  String get voiceOnsetHistorySoft => 'Yumuşak';

  @override
  String get voiceOnsetHistoryHard => 'Sert';

  @override
  String get voiceOnsetHistoryUnmeasured => 'Ölçülemedi';

  @override
  String get voiceOnsetHistoryManual => 'İşaretledim';

  @override
  String get voiceOnsetSoftTitle => 'Yumuşak başlangıç, harika!';

  @override
  String get voiceOnsetHardTitle => 'Biraz ani başladı';

  @override
  String voiceOnsetRise(int ms, int target) {
    return 'Sesin $ms ms’de yükseldi (hedef en az $target ms).';
  }

  @override
  String get voiceOnsetHardTipVowel =>
      'Önce nefesi ver, sonra sesi yavaşça aç.';

  @override
  String get voiceOnsetHardTipContact =>
      'Dudağını ya da dilini daha hafif değdir, sesi yumuşakça başlat.';

  @override
  String get voiceOnsetNoVoiceTitle => 'Ses duyulmadı';

  @override
  String get voiceOnsetNoVoiceBody =>
      'Mikrofona biraz yaklaşıp sözcüğü tekrar söyle.';

  @override
  String get voiceOnsetTooQuietTitle => 'Ses çok hafifti';

  @override
  String get voiceOnsetTooQuietBody =>
      'Biraz daha yüksek sesle ve mikrofona yakın dene.';

  @override
  String get voiceOnsetNoisyTitle => 'Ortam çok gürültülü';

  @override
  String get voiceOnsetNoisyBody => 'Daha sessiz bir yere geçip yeniden dene.';

  @override
  String get voiceOnsetClippedTitle => 'Ses mikrofonu zorladı';

  @override
  String get voiceOnsetClippedBody =>
      'Mikrofondan biraz uzaklaşıp yeniden dene.';

  @override
  String voiceReadingFocus(String focus) {
    return 'Odak: $focus';
  }

  @override
  String get voiceReadingSmaller => 'Yazıyı küçült';

  @override
  String get voiceReadingLarger => 'Yazıyı büyüt';

  @override
  String get voiceReadingLineMode => 'Satır satır';

  @override
  String get voiceReadingPreviousLine => 'Önceki';

  @override
  String get voiceReadingNextLine => 'Sonraki';

  @override
  String voiceReadingLineCounter(int current, int total) {
    return 'Satır $current / $total';
  }

  @override
  String get voiceTechniqueSteps => 'Adımlar';

  @override
  String get voiceTechniquePractise => 'Şimdi çalış';

  @override
  String voiceTechniqueProgress(int done, int total) {
    return '$done / $total çalışıldı';
  }

  @override
  String get voiceTechniqueMark => 'Çalıştığında işaretle';
}
