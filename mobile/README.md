# söz. · Flutter

Türkçe konuşma pratiği için Android ve iOS uygulaması. Misafir olarak açılır; hesap veya arka uç gerektirmez.

## Çalıştır

Flutter 3.50 ve Dart 3.14 ile test edilir. Android için Android SDK 36; iOS için macOS, Xcode ve Flutter’ın Swift Package Manager desteği gerekir.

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
