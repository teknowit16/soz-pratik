# söz.

Türkçe, mobil öncelikli bir konuşma pratiği uygulaması. [Figma prototipinin](https://www.figma.com/proto/Ak2vwoPS4kmn1AaRhclgNG/Untitled?node-id=0-1) ekranları; günlük pratik, öğrenme yolu, zamanlayıcılı nefes egzersizi, başlangıç değerlendirmesi ve yazılı provalar olarak çalışır.

Android ve iOS için Riverpod tabanlı Flutter sürümü [`mobile/`](mobile/README.md) altında ayrı çalışır. Aşağıdaki talimatlar web sürümü içindir.

## Yerelde çalıştır

Node.js 20.9 veya üzeri gereklidir.

```bash
npm ci
npm run dev
```

Tarayıcıdan `http://127.0.0.1:43173` adresini aç. `npm run lint` ve `npm run build` kodu kontrol eder.

- **Pratiğe başla** düğmesiyle sıradaki derse, **Başlangıç kaydı** ile kişisel egzersiz önerisine ulaşabilirsin. Değerlendirmede ses kaydı isteğe bağlıdır.
- Haftalık hedef ve tamamlanan yeni pratikler tarayıcıda saklanır. Prototipteki mevcut 12 dakika ve ilk tamamlanmış ders başlangıç görünümüne dahildir.
- Ses kaydı yalnızca güvenli bir tarayıcı bağlamında (HTTPS veya yerel sunucu) ve izin verildiğinde çalışır. Kayıt bellekte tutulur, silinebilir ve sunucuya gönderilmez. Öneriler seçilen yanıtlara dayanır; ses analizi yapılmaz. API anahtarı veya veritabanı gerekmez.
