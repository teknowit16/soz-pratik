# söz.

Kekemeliği olan yetişkinler (18+) için Türkçe/İngilizce akıcılık pratiği uygulaması. Pratik, altı galaksiye yayılmış 30 seviyelik bir gezegen yolculuğu olarak ilerler. Konuşmayı yeniden yapılandırma, Van Riper takılma yönetimi, bilişsel davranışçı yaklaşım ve Camperdown 0–8 öz değerlendirme ölçeği temel alınır. Seviyelerin içeriği ve kaynakları [`mobile/docs/curriculum.md`](mobile/docs/curriculum.md) dosyasındadır.

söz. bir tedavi değildir ve tanı koymaz; dil ve konuşma terapistinin yerini tutmaz.

Uygulamanın kendisi [`mobile/`](mobile/README.md) altındaki Flutter projesidir. Bu kök klasördeki Next.js sunucusu üç iş yapar: Flutter web derlemesini `/app` adresinde sunar, yapay zekâ koçu için `/api/coach` uç noktasını barındırır ve ilk tasarım prototipini `/prototip` adresinde saklar.

## Neler var

- **Yolculuk:** 30 seviye ve 94 egzersiz. Nefes ve gevşeme, yumuşak başlangıç, hafif dokunuş, uzatılmış konuşma, hız basamakları ve duraklamalar ile başlar. Ardından iptal, bloktan sıyrılma, hazırlık ve gönüllü kekeleme gibi takılma yönetimi teknikleri gelir. Kaçınma merdiveni ve düşünce kaydı çalışmalarından sonra kafe, telefon, iş görüşmesi ve sunum provalarıyla devam eder ve bakım planıyla biter.
- **Egzersiz türleri:** Bilgi kartları ve kısa sorular, öz değerlendirme, nefes, rehberli çalışma, hece temposu, öbekleme, animasyonlu konuşmacı modeli ("video model"), kaçınma merdiveni, düşünce kaydı, ses başlangıcı geri bildirimi, sesli okuma, teknik kayıtları, rol canlandırma ve resim anlatma.
- **Koç:** On senaryo ve serbest sohbet. İlk mesajdan önce açık onay istenir. Onay yoksa koç cihazdaki hazır yanıtlarla çalışır. Kriz ifadelerinde model çağrılmaz ve 112 bilgisi gösterilir.
- **İlerleme ve ayarlar:** Seri, XP, haftalık hedef (30–105 dk), Camperdown puan eğilimi, kaynakça, dil seçimi ve tüm yerel verileri silme.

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

`POST /api/coach`, anahtarı sunucuda tutan bir proxy olarak xAI Grok'a bağlanır (Responses API, varsayılan model `grok-4.7`). İstekler zod ile doğrulanır. Başka bir siteden gelen istekler (`Sec-Fetch-Site` değeri `same-origin` ya da `none` değilse) reddedilir. İstemci başına hız sınırı uygulanır. Mesaj içerikleri loglanmaz ve modelin yanıtı temizlenip kısaltılır.

| Değişken | Açıklama |
| --- | --- |
| `XAI_API_KEY` | Gizli, yalnızca sunucuda. Tanımlı değilse ya da model hata verirse deterministik demo yanıtları döner; uygulama bunları "Demo" rozetiyle gösterir. |
| `XAI_MODEL` | İsteğe bağlı, varsayılan `grok-4.7`. |

Web uygulaması uç noktayı aynı adresten çağırır. Mobil derlemeler `mobile/assets/config.json` içindeki `coachBaseUrl` (HTTPS) değerini kullanır; değer boşsa koç çevrimdışı hazır yanıtlarla çalışır.
