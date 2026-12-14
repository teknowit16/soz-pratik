# söz.

Kekemeliği olan yetişkinler (18+) için Türkçe/İngilizce akıcılık pratiği uygulaması. Pratik, sekiz galaksiye yayılmış 40 seviyelik bir gezegen yolculuğu olarak ilerler. Konuşmayı yeniden yapılandırma, Van Riper takılma yönetimi, bilişsel davranışçı yaklaşım ve Camperdown 0–8 öz değerlendirme ölçeği temel alınır. Seviyelerin içeriği ve kaynakları [`mobile/docs/curriculum.md`](mobile/docs/curriculum.md) dosyasındadır.

söz. bir tedavi değildir ve tanı koymaz; dil ve konuşma terapistinin yerini tutmaz.

Uygulamanın kendisi [`mobile/`](mobile/README.md) altındaki Flutter projesidir. Bu kök klasördeki Next.js sunucusu üç iş yapar: Flutter web derlemesini `/app` adresinde sunar, yapay zekâ koçu için `/api/coach` uç noktasını barındırır ve ilk tasarım prototipini `/prototip` adresinde saklar.

## Neler var

- **Yolculuk:** 40 seviye ve 133 egzersiz. Nefes ve gevşeme, yumuşak başlangıç, hafif dokunuş, uzatılmış konuşma, hız basamakları ve duraklamalar ile başlar. Ardından iptal, bloktan sıyrılma, hazırlık ve gönüllü kekeleme gibi takılma yönetimi teknikleri gelir. Kaçınma merdiveni ve düşünce kaydı çalışmalarından sonra kafe, telefon, iş görüşmesi ve sunum provaları gelir. İlk bakım planı bir ara kontroldür. Yolculuk muayene, tezgâh, sofra, şikâyet ve grup hikâyesiyle devam eder ve uzun vadeli öz terapi planıyla biter.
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
| `GET /api/coach/status` | Anahtarın tanımlı olup olmadığını ve kullanılacak modeli söyler. Anahtarın kendisini göstermez ve xAI'yi çağırmaz. |
| `POST /api/coach` | Anahtarı sunucuda tutan bir proxy olarak xAI Grok'a bağlanır (Responses API, varsayılan model `grok-4.3`, akıl yürütme kapalı). Rol yapma, serbest sohbet ve resim sorusu üretme kipleri vardır. |
| `POST /api/coach/transcribe` | Çok parçalı `audio` (WAV, en fazla 8 MB) ve `locale` alır; xAI konuşmadan yazıya servisiyle (`/v1/stt`) `{"text": "..."}` döner. Konuşma bulunamazsa `422 no_speech`. |
| `POST /api/coach/speak` | `{"text", "locale"}` alır (en fazla 1200 karakter); xAI yazıdan sese servisiyle (`/v1/tts`) MP3 döner. |
| `POST /api/session` | Boş gövdeyle kısa ömürlü anonim bir oturum verir. Tanıma uçları bu jetonu `X-Soz-Session` başlığıyla geri gönderir. |
| `POST /api/intake/followups` | Puanlar ve kısa bir nottan üç soru üretir. Sohbet ağırlığında, maliyet 1. |
| `POST /api/intake/analyze` | Aynı gövdeden yapılandırılmış bir anlatı üretir. Maliyet yine 1. Ses kaydı bu gövdede yoktur. |

Tanıma uçları anahtar yoksa `503 {"error":"ai_unavailable"}` döner ve bu yanıt kotadan düşülmez. Kriz ifadesi modele gitmez; yanıt `200 {"crisis":true}` olur. Bozuk model çıktısı uydurulmaz, `503` döner. Anlatının uyarı cümlesi sabittir.

Uygulama önce `POST /api/session` ile yaklaşık iki saatlik imzalı bir oturum jetonu alır ve her ücretli istekte `X-Soz-Session` başlığıyla gönderir. Jeton yoksa, sahteyse ya da süresi dolduysa yanıt `401 {"error":"session_invalid"}` olur; kota harcanmaz. `Sec-Fetch-Site` başlığı `same-origin` ya da `none` değilse, ya da başlık hiç yoksa, istek `403` ile reddedilir. Yalnızca `Origin` göndermek yetmez. Telefon uygulaması `Sec-Fetch-Site: none` gönderir. `Origin` sunucu adresiyle karşılaştırılmaz; ara sunucu onu değiştirir. İstemci, ara sunucunun eklediği son `X-Forwarded-For` adresiyle tanınır.

Kota, gövde doğrulandıktan sonra işler; geçersiz ya da oturumsuz istek ortak kotayı tüketmez. Sıra: oturumda dakikada 12 ve günde 150, istemcide dakikada 30, sonra herkes için dakikada 120 ve günlük bütçe. Kişisel sınır `429 rate_limited`, ortak tavan ya da bütçe `503 coach_busy` döner (`Retry-After` ile). Bir ziyaretçi diğerlerini kilitleyemez. Maliyet: sohbet 1, yazıya çevirme 2, seslendirme başlayan her 400 karakter için 1. Ses kaydı en fazla 60 saniye ve 8 MB (16 bit PCM mono), seslendirilen metin en fazla 1200 karakterdir. Kabul edilen vuruşlar `quota_stamps` tablosuna yazılır ve süreç yeniden başlayınca geri yüklenir; `DATABASE_URL` yoksa sayaç yalnızca o sürecin belleğinde kalır. Mesaj metinleri ve ses kayıtları loglanmaz, saklanmaz. Modelin yanıtı temizlenip kısaltılır.

| Değişken | Açıklama |
| --- | --- |
| `XAI_API_KEY` | Gizli, yalnızca sunucuda. Üç uç nokta da bunu kullanır. Tanımlı değilse `503 {"error":"ai_unavailable"}` döner ve bütçe harcanmaz. |
| `SESSION_SECRET` | Oturum jetonunun HMAC anahtarı, 16–512 karakter. Tanımlı değilse süreç başında rastgele bir anahtar üretilir; sabit bir yedek yoktur ve süreç yeniden başlayınca eski jetonlar düşer. |
| `COACH_DAILY_BUDGET` | Günlük maliyet tavanı (yuvarlanan 24 saat). Pozitif bir tamsayı, en fazla 1000000; boş ya da geçersizse 2000. |
| `XAI_MODEL` | İsteğe bağlı, sohbet modeli; varsayılan `grok-4.3` (akıl yürütme kapalı, kısa yanıt). |
| `XAI_STT_MODEL` | İsteğe bağlı, varsayılan `grok-voice-transcribe-2.0`. |
| `XAI_TTS_VOICE` | İsteğe bağlı, koçun sesi; varsayılan `ara`. |

Web uygulaması uç noktaları aynı adresten çağırır. Mobil derlemeler `mobile/assets/config.json` içindeki `coachBaseUrl` (HTTPS) değerini kullanır; değer boşsa koç sohbeti ve sesli mesaj kullanılamaz (başka egzersizler çalışır).

**Sesli sohbet:** mikrofon düğmesine basıp konuşursun; kayıt `transcribe` ile yazıya çevrilir, mesaj olarak gönderilir, koçun yanıtı da `speak` ile sesli okunur. Sesli yanıt açma/kapama anahtarı ve her yanıtın altındaki "Dinle" düğmesi vardır. Yapay zekâ izni verilmeden ses gönderilmez.
