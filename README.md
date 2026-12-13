# söz.

Kekemeliği olan yetişkinler (18+) için Türkçe/İngilizce akıcılık pratiği uygulaması. Pratik, altı galaksiye yayılmış 30 seviyelik bir gezegen yolculuğu olarak ilerler. Konuşmayı yeniden yapılandırma, Van Riper takılma yönetimi, bilişsel davranışçı yaklaşım ve Camperdown 0–8 öz değerlendirme ölçeği temel alınır. Seviyelerin içeriği ve kaynakları [`mobile/docs/curriculum.md`](mobile/docs/curriculum.md) dosyasındadır.

söz. bir tedavi değildir ve tanı koymaz; dil ve konuşma terapistinin yerini tutmaz.

Uygulamanın kendisi [`mobile/`](mobile/README.md) altındaki Flutter projesidir. Bu kök klasördeki Next.js sunucusu üç iş yapar: Flutter web derlemesini `/app` adresinde sunar, yapay zekâ koçu için `/api/coach` uç noktasını barındırır ve ilk tasarım prototipini `/prototip` adresinde saklar.

## Neler var

- **Yolculuk:** 30 seviye ve 94 egzersiz. Nefes ve gevşeme, yumuşak başlangıç, hafif dokunuş, uzatılmış konuşma, hız basamakları ve duraklamalar ile başlar. Ardından iptal, bloktan sıyrılma, hazırlık ve gönüllü kekeleme gibi takılma yönetimi teknikleri gelir. Kaçınma merdiveni ve düşünce kaydı çalışmalarından sonra kafe, telefon, iş görüşmesi ve sunum provalarıyla devam eder ve bakım planıyla biter.
- **Egzersiz türleri:** Bilgi kartları ve kısa sorular, öz değerlendirme, nefes, rehberli çalışma, hece temposu, öbekleme, animasyonlu konuşmacı modeli ("video model"), kaçınma merdiveni, düşünce kaydı, ses başlangıcı geri bildirimi, sesli okuma, teknik kayıtları, rol canlandırma ve resim anlatma.
- **Koç:** On senaryo ve serbest sohbet. İlk mesajdan önce açık onay istenir. Onay yoksa koç cihazdaki hazır yanıtlarla çalışır. Kriz ifadelerinde model çağrılmaz ve 112 bilgisi gösterilir.
- **İlerleme ve ayarlar:** Seri, XP, haftalık hedef (30–105 dk), Camperdown puan eğilimi, kaynakça, dil seçimi ve tüm yerel verileri silme.
- **Tanıma testleri:** İsteğe bağlı, yaklaşık 12–18 dakikalık bir ön görüşme. Tanı koymaz ve tedavi önermez. Yerel puanlar her zaman kaydedilir; yapay zekâ anlatısı ancak model yanıt verirse eklenir.

## Yerelde çalıştır

Node.js 20.9 veya üzeri gereklidir.

```bash
npm ci
npm run dev
```

Tarayıcıda `http://127.0.0.1:43173` adresini aç; uygulama `/app` adresine yönlenir. Ses kaydı yalnızca güvenli bağlamda (HTTPS veya yerel sunucu) ve izin verildiğinde çalışır. Web'de kayıtlar yalnızca açık sekmenin belleğinde tutulur.

`public/app` klasöründeki Flutter web derlemesi depoya dahildir. Flutter kodunu değiştirdikten sonra derlemeyi yenile (Flutter 3.50 gerekir):

```bash
npm run build:mobile-web
```

Kontroller:

```bash
npm run lint
npx tsc --noEmit
npm test            # /api/coach ve koç kütüphanesi (vitest)
npm run build
cd mobile && flutter analyze --fatal-infos && flutter test
```

## Yapay zekâ koçu

Koç her zaman gerçek bir yapay zekâdır; hazır ya da demo yanıt yoktur. Kekemelik, korku ve "nasıl pratik yapayım" soruları koçun konusudur: müfredattaki kanıta dayalı adımlardan birini önerir (yumuşak başlangıç, hafif dokunuş, duraklama, bloktan sıyrılma, gönüllü kekeleme). Tanı koymaz, ilaç önermez ve iyileşme vaat etmez. Konuşmanın metni saklanmaz; ilerleme ekranı yalnızca fark edilen durumu ve pratik adımını gösterir. Anahtar tanımlı değilse ya da xAI hata verirse uç noktalar `503 {"error":"ai_unavailable"}` döner ve uygulama bunu açıkça gösterip "Tekrar dene" sunar. Yalnızca kriz ve konu dışı mesajlar için sabit bir güvenlik yanıtı döner (`source: "safety"`); bu mesajlar modele hiç gitmez.

| Uç nokta | Ne yapar |
| --- | --- |
| `POST /api/coach` | Anahtarı sunucuda tutan bir proxy olarak xAI Grok'a bağlanır (Responses API, varsayılan model `grok-4.7`). Rol yapma, serbest sohbet ve resim sorusu üretme kipleri vardır. |
| `POST /api/coach/transcribe` | Çok parçalı `audio` (WAV, en fazla 8 MB) ve `locale` alır; xAI konuşmadan yazıya servisiyle (`/v1/stt`) `{"text": "..."}` döner. Konuşma bulunamazsa `422 no_speech`. |
| `POST /api/coach/speak` | `{"text", "locale"}` alır (en fazla 1200 karakter); xAI yazıdan sese servisiyle (`/v1/tts`) MP3 döner. |
| `POST /api/session` | Boş gövdeyle kısa ömürlü anonim bir oturum verir. Tanıma uçları bu jetonu `X-Soz-Session` başlığıyla geri gönderir. |
| `POST /api/intake/followups` | Puanlar ve kısa bir nottan üç soru üretir. Sohbet ağırlığında, maliyet 1. |
| `POST /api/intake/analyze` | Aynı gövdeden yapılandırılmış bir anlatı üretir. Maliyet yine 1. Ses kaydı bu gövdede yoktur. |

Tanıma uçları anahtar yoksa `503 {"error":"ai_unavailable"}` döner ve bu yanıt kotadan düşülmez. Kriz ifadesi modele gitmez; yanıt `200 {"crisis":true}` olur. Bozuk model çıktısı uydurulmaz, `503` döner. Anlatının uyarı cümlesi sabittir.

Tüm uç noktalar zod ile doğrulanır, başka bir siteden gelen istekleri (`Sec-Fetch-Site` değeri `same-origin` ya da `none` değilse) reddeder. Başlık hiç yoksa istek yalnızca gerçek bir `Origin` ile kabul edilir (telefon uygulaması bunu gönderir; `null` ya da boş değer reddedilir). İstemci, ara sunucunun eklediği son `X-Forwarded-For` adresiyle tanınır. Sohbet, yazıya çevirme ve seslendirme aynı kotayı paylaşır: bir kişi dakikada en fazla 10 istek, herkes birlikte en fazla 30. Bir kişi kotanın tamamını dolduramaz. `/api/coach/status` yoktur; anahtarın tanımlı olup olmadığı dışarıya söylenmez. Mesaj metinleri ve ses kayıtları loglanmaz, saklanmaz. Modelin yanıtı temizlenip kısaltılır.

| Değişken | Açıklama |
| --- | --- |
| `XAI_API_KEY` | Gizli, yalnızca sunucuda. Üç uç nokta da bunu kullanır. | 
| `COACH_ACCESS_CODE` | En az 8 karakterlik pratik kodu. Tanımlı değilse ücretli uçlar modeli hiç çağırmaz (`503 coach_locked`). İstek `X-Coach-Code` başlığıyla kodu getirmezse `401` döner. |
| `XAI_MODEL` | İsteğe bağlı, sohbet modeli; varsayılan `grok-4.7`. |
| `XAI_STT_MODEL` | İsteğe bağlı, varsayılan `grok-voice-transcribe-2.0`. |
| `XAI_TTS_VOICE` | İsteğe bağlı, koçun sesi; varsayılan `ara`. |

Web uygulaması uç noktaları aynı adresten çağırır. Mobil derlemeler `mobile/assets/config.json` içindeki `coachBaseUrl` (HTTPS) değerini kullanır; değer boşsa koç sohbeti ve sesli mesaj kullanılamaz (başka egzersizler çalışır).

**Sesli sohbet:** mikrofon düğmesine basıp konuşursun; kayıt `transcribe` ile yazıya çevrilir, mesaj olarak gönderilir, koçun yanıtı da `speak` ile sesli okunur. Sesli yanıt açma/kapama anahtarı ve her yanıtın altındaki "Dinle" düğmesi vardır. Yapay zekâ izni verilmeden ses gönderilmez.
