# söz. · Flutter

Türkçe konuşma pratiği için Android ve iOS uygulaması. Misafir olarak açılır; hesap veya arka uç gerektirmez.

## Çalıştır

Flutter 3.50 ve Dart 3.14 ile test edilir. Android derlemesi için Android SDK 37 (API 37.0); iOS için macOS, Xcode ve Flutter’ın Swift Package Manager desteği gerekir.

```sh
flutter pub get
flutter run
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
```

### Akışlar

- **Günlük:** Sıradaki ders, haftalık hedef ve yerel pratik serisi. **Öğrenme Yolu** dersleri sırayla açar.
- **Başlangıç kaydı:** İzin verilirse mikrofonla örnek alır; nefes egzersizi ve yazılı prova mikrofon gerektirmez.
- **Pratik odası:** Hesap, ses kaydı veya ağ gerektirmeyen yazılı koçluk demosu.
- **Ayarlar:** Profil, yaş grubu, hedef, analiz onayı ve gizlilik açıklaması. Başlangıç adımları zorunlu değildir.

### Yapı ve veri

`lib/features/<özellik>` altındaki public barrel, diğer modüllerin eriştiği arayüzdür. `presentation` Riverpod ve ekranları, `domain` modelleri ve sözleşmeleri, `data` yerel depolama/HTTP uygulamalarını barındırır. Ortak Drift bağlantısı `lib/core/data` içindedir.

Müfredat `assets/curriculum.json` dosyasından okunur. `assets/config.json` içindeki servis URL’leri varsayılan olarak boştur. Bu durumda ağ aktarımı yapılmaz ve ses için üretilen örnek sonuç bir analiz veya tanı olarak sunulmaz. Yapılandırılan HTTPS adresleri yalnızca uygulamanın bağlı olduğu arka uç olmalı; servis anahtarları uygulamaya konmaz.

- **Ses analizi:** `analysisBaseUrl` bir HTTPS taban adresidir. Arka uç, `POST <analysisBaseUrl>/analyze` üzerinde `audio/wav` gövdesi alır ve `{"score":72,"confidence":0.84,"ratings":{"fluency":74,"pace":76,"pauses":66}}` biçiminde JSON döner. Puanlar 0–100, güven 0–1 aralığındadır. Yalnızca yetişkin profili, açık analiz izni ve kayıt başına onay varsa gönderim yapılır. Gecikme sınırı 10 saniyedir.
- **Yazılı koç:** `coachBaseUrl` HTTPS servis adresidir. Açık ağ onayından sonra yalnızca `{"scenario":"phone","step":1}` biçiminde senaryo ve adım iletilir. Kullanıcının metni, sesi veya profili iletilmez. Servis `{"replyId":"standard"}` veya `{"replyId":"alternate"}` döner; uygulama yalnızca önceden yazılmış senaryo yanıtlarını gösterebilir.
