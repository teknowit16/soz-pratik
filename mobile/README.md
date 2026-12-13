# söz. · Flutter

Kekemeliği olan yetişkinler için Türkçe/İngilizce akıcılık pratiği uygulaması. Android, iOS ve web'de çalışır. Hesap gerektirmez; profil, ilerleme ve günlükler cihazda saklanır.

## Çalıştır

Flutter 3.50 ve Dart 3.14 ile test edilir. Android derlemesi için Android SDK 37 (API 37.0); iOS için macOS, Xcode ve Flutter'ın Swift Package Manager desteği gerekir.

```sh
flutter pub get
dart run tool/merge_arb.dart && flutter gen-l10n
flutter run
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze --fatal-infos
flutter test
```

Web derlemesi kök klasördeki `npm run build:mobile-web` komutuyla alınır ve Next.js tarafından `/app` adresinde sunulur.

## Akışlar

- **Karşılama:** Dil, yaş grubu (18+ için tüm pratikler; 18 yaş altı için yalnızca yazılı pratikler), hedef, KVKK/GDPR bildirimi ile izinler ve haftalık hedef.
- **Yolculuk:** Sekiz galaksi ve 40 gezegen. Seviyeler sırayla açılır; her seviyede 3–5 egzersiz, yıldız ve XP vardır. Kapanış 40. gezegendedir.
- **Egzersizler:** Giriş ekranı, oynatıcı ve sonuç ekranından oluşan bir akışla çalışır. Kaynaklar ve gerektiğinde uyarı notu gösterilir. Ses kaydı isteyen egzersizler, mikrofon izni olmadığında da kayıtsız olarak yapılabilir.
- **Koç:** Rol canlandırma, serbest sohbet ve resim anlatma için yapay zekâ partneri (bkz. kök `README.md`).
- **İlerleme:** Haftalık dakika grafiği, Camperdown puan eğilimi ve son etkinlikler.
- **Ayarlar:** Dil, profil ve izinler, kayıtlar, kaynakça, "terapi değildir" ve 112 sayfası, tüm yerel verileri silme.

## Yapı ve veri

`lib/features/<özellik>` altındaki barrel dosyası, diğer modüllerin eriştiği arayüzdür. `presentation` ekranları ve Riverpod durumunu, `domain` modelleri ve sözleşmeleri, `data` yerel depolama ve HTTP uygulamalarını barındırır. Ortak Drift bağlantısı (`LocalDatabase`, web'de `sqlite3.wasm` + `drift_worker.js`) `lib/core/data` içindedir.

- **Müfredat:** `assets/journey/journey.json`, `galaxy_1.json`–`galaxy_8.json` ve `sources.json`. `JourneyParser` içeriği sıkı biçimde doğrular. `test/journey_content_test.dart`, seviye kimliklerini `docs/curriculum.md` ile karşılaştırır.
- **Metinler:** Her özelliğin çevirileri `lib/l10n/parts/<alan>_{tr,en}.arb` dosyalarındadır. `tool/merge_arb.dart` bunları `lib/l10n/arb/` altında birleştirir, ardından `flutter gen-l10n` kodu üretir.
- **Sahne görselleri:** `assets/images/scenes/*.webp`, resim anlatma egzersizleri için metinsiz illüstrasyonlardır.
- **Servis adresleri:** `assets/config.json` içindeki adresler varsayılan olarak boştur ve uygulama bu durumda ağa çıkmaz. `coachBaseUrl`, `/api/coach` (sohbet) ile `/api/coach/transcribe` ve `/api/coach/speak` (sesli sohbet) uç noktalarını barındıran HTTPS adresidir (web her zaman aynı adresi kullanır; adres yoksa koç sohbeti kapalıdır). `analysisBaseUrl` ise ses analizi arka ucudur: `POST <adres>/analyze`, `audio/wav` alır ve `{"score":72,"confidence":0.84,"ratings":{"fluency":74,"pace":76,"pauses":66}}` döner. Bu gönderim yalnızca yetişkin profili, analiz izni ve kayıt başına onay varsa yapılır. Servis anahtarları uygulamaya konmaz.
