# söz. müfredatı: 8 galaksi, 40 seviye

Bu belge, uygulamadaki egzersizlerin sırasını ve gerekçesini tanımlar. İçerik
`assets/journey/` altındaki JSON dosyalarında iki dilli (TR/EN) olarak
tutulur. Şema `lib/features/journey/data/journey_parser.dart` içinde katı
biçimde doğrulanır.

## Dayanak ve ilkeler

- **Hedef kitle 18+.** Çocuklara yönelik kaynaklardaki (Çocukla Akademi,
  DİLGEM) oyunlar yetişkine uyarlandı: kelime merdiveni, duraklama treni, resimli
  kısa cümle ve rol oyunu. Ebeveyn odaklı yöntemler (bekleme saniyesi, Palin
  PCI) ise kapsam dışında bırakıldı.
- **En güçlü kanıt, konuşmayı yeniden yapılandırmaktır.** Yumuşak başlangıç,
  hafif dokunuş, sürekli seslendirme, uzatılmış konuşma, hız kontrolü ve
  duraklama bu gruptadır (ASHA Practice Portal; Connery ve ark. 2020; Camperdown).
  Uygulamanın omurgasını bu oluşturur (Galaksi 2–3).
- **Kekemeliği değiştirme (Van Riper)** dört adımla ilerler: tanıma,
  duyarsızlaşma, değiştirme (iptal → bloktan sıyrılma → hazırlık) ve
  genelleme (ASHA; Stuttering Foundation). Bu teknikler, terapist
  rehberliği önerisiyle birlikte Galaksi 4'te yer alır.
- **Bilişsel-davranışçı çalışma** kaygıyı ve kaçınmayı azaltır, ama akıcılığı
  doğrudan değiştirmez (Menzies ve ark. 2008). Bu yüzden konuşma
  teknikleriyle birlikte Galaksi 5'te verilir.
- **Nefes tek başına bir tedavi değildir.** Yalnızca nefese ve gevşemeye
  dayanan yaklaşımların kanıtı zayıftır (Bothe ve ark. 2006; Çocukla Akademi).
  Bu yüzden nefes, sesin taşıyıcısı olarak öğretilir ve 1. galakside sınırlı
  tutulur. "Her kelimeden önce derin nefes al" gibi bir ritüel öğretilmez.
- **Kapsam dışı bırakılanlar:** Pipetle içme, çene ve dil jimnastiği gibi
  oral-motor egzersizler yetişkin kekemeliğinde kanıt taşımaz. Mucize tedavi
  vaatleri ve elektronik cihaz önerileri de kapsam dışıdır (NIDCD, Stuttering
  Foundation).
- **Ölçme:** Camperdown 0–8 şiddet ölçeğiyle öz değerlendirme yapılır. Başlangıç
  kaydı alınır, galaksilerin sonunda tekrar puanlanır. 30. ve 35. seviyeler ara
  kontroldür. Yolculuğun kapanış karşılaştırması 40. seviyededir.
- **Doz:** Günde 10–15 dakika, kısa ve düzenli çalışma (psikologasimeren.com,
  Çocukla Akademi). Her seviye 3–5 egzersizden oluşur, küçük bir gerçek hayat adımıyla kapanır ve yaklaşık 10–15
  dakika sürer.
- **Yıldızlar tekrarı ödüllendirir.** Bir seviyedeki tüm egzersizler tamamlanınca
  1 yıldız verilir. Seviye baştan sona yeniden oynandıkça 3 yıldıza kadar çıkar.
  Akıcılık becerileri tekrarla pekişir.
- **Güvenlik:** Uygulama terapinin yerini tutmaz. Baş dönmesi, ağrı ya da
  belirgin sıkıntıda egzersiz bırakılmalıdır. Kriz anında yapay zekâ koçu
  112'ye yönlendirir.

## Egzersiz türleri

| Tür (`kind`) | Ne yapar | Örnek |
| --- | --- | --- |
| `learn` | Bilgi kartları ve kısa quiz | Kekemelik nedir, kaçınma buzdağı |
| `selfRating` | Camperdown 0–8 öz değerlendirme (isteğe bağlı kayıt) | Başlangıç puanı |
| `breathing` | Tempolu nefes animasyonu (isteğe bağlı ses: "sss") | Diyafram nefesi |
| `guided` | Süreli, anlatımlı adımlar | Progresif kas gevşetme |
| `onset` | Mikrofonla yumuşak başlangıç ve hafif dokunuş geri bildirimi | "anne", "elma" |
| `pacing` | Hece hece tempo (uzatma çubuğu ya da metronom) | `a·ra·ba` 40→120 hece/dk |
| `phrasing` | Duraklama işaretli okuma (`|`) | "Sabah | erkenden | yola çıktık" |
| `reading` | Sesli okuma, kayıt ve geri dinleme | Başlangıç metni |
| `picture` | Görseli sesli anlatma, isteğe bağlı yapay zekâ geri bildirimi | Park, kafe |
| `video` | Animasyonlu, altyazılı teknik modeli ("izle, sonra dene") | Uzatılmış konuşma modeli |
| `technique` | Adım adım teknik ve uygulama maddeleri, kayıt | İptal, bloktan sıyrılma |
| `ladder` | SUDS (0–100) puanlı duyarsızlaşma merdiveni | Kişisel korku basamakları |
| `thoughtRecord` | BDT düşünce kaydı | "Herkes bana gülecek" |
| `roleplay` | Yapay zekâ koçuyla rol oyunu | Kafe, telefon, mülakat, muayene, mağaza, sohbet, şikâyet |

## Seviyeler

Kısaltmalar: **K** kaynak kimlikleri (`sources.json`), **XP** kılavuzu:
learn/selfRating/breathing/guided/video 10, onset/pacing/phrasing/reading 15,
picture/technique/ladder/thoughtRecord 20, roleplay 25.

### Galaksi 1 · Keşif Bulutsusu / Discovery Nebula (`sky`)

Amaç: Kekemeliği doğru tanımak, başlangıç ölçümünü almak, beden-nefes-ses
bağlantısını kurmak.

| # | Seviye | Egzersizler (`id` · tür) | K |
| --- | --- | --- | --- |
| 1 | Merhaba konuşmam / Hello, my speech | `l01-what-is-stuttering` learn (kekemelik nedir, uygulama ne yapar/yapmaz, kanıt, günlük doz + 2 soru) · `l01-baseline-reading` reading, kayıt · `l01-first-rating` selfRating · `l01-real-world` technique (gerçek hayat görevi) | asha-fluency, nidcd-stuttering, adult-interventions-review-2020, camperdown-guide, asimeren-home |
| 2 | Nefesin ritmi / Rhythm of breath | `l02-breath-support` learn (nefes destektir, tek başına tedavi değildir) · `l02-belly-breath` breathing 4-2-6 · `l02-sss-exhale` breathing 3-0-8, "sss" · `l02-real-world` technique (gerçek hayat görevi) | florence-home, asimeren-home, dilgem-exercises, cocukla-akademi |
| 3 | Gevşek beden / Relaxed body | `l03-muscle-relaxation` guided (PMR) · `l03-speech-muscle-scan` guided (çene, dudak, dil, boğaz) · `l03-yawn-sigh` guided (esneme-iç çekme ile rahat ses) · `l03-real-world` technique (gerçek hayat görevi) | florence-home, acibadem-stuttering, asha-fluency |
| 4 | Ses nefese biner / Voice rides the breath | `l04-video-breath-flow` video breathFlow · `l04-voiced-exhale` breathing, "hhh-aaa" · `l04-humming` guided ("mmm" → "mmm-aaa") · `l04-real-world` technique (gerçek hayat görevi) | florence-home, acibadem-stuttering, asimeren-home |
| 5 | Konuşmamı tanıyorum / Getting to know my speech | `l05-disfluency-types` learn (tekrar, uzatma, blok, ikincil davranışlar + soru) · `l05-identify-moments` technique, kayıt · `l05-rating` selfRating, kayıt · `l05-real-world` technique (gerçek hayat görevi) | asha-fluency, sfa-self-therapy, camperdown-guide |

### Galaksi 2 · Yumuşak Rüzgâr / Gentle Breeze (`mint`)

Amaç: Konuşmayı yeniden yapılandırmanın temel taşları olan yumuşak başlangıç,
hafif dokunuş ve sürekli seslendirmeyi kurmak.

| # | Seviye | Egzersizler | K |
| --- | --- | --- | --- |
| 6 | Yumuşak başlangıç: sesliler / Easy onset: vowels | `l06-video-easy-onset` video easyOnset · `l06-onset-vowels` onset vowel (a e ı i o ö u ü) · `l06-onset-syllables` onset vowel (ana, ela, ova…) · `l06-real-world` technique (gerçek hayat görevi) | asha-fluency, cocukla-akademi, florence-home |
| 7 | Sesliyle başlayan kelimeler / Vowel-initial words | `l07-onset-words` onset vowel · `l07-onset-phrases` onset vowel · `l07-easy-onset-reading` reading (odak: yumuşak başlangıç) · `l07-real-world` technique (gerçek hayat görevi) | asha-fluency, camperdown-guide |
| 8 | Hafif dokunuş / Light contact | `l08-video-light-contact` video lightContact · `l08-contact-words` onset contact (p b t d k g ç c) · `l08-contact-phrases` onset contact · `l08-real-world` technique (gerçek hayat görevi) | asha-fluency, florence-home |
| 9 | Sürekli ses / Continuous voicing | `l09-video-continuous` video continuousPhonation · `l09-linking` pacing stretch 70 · `l09-linking-phrasing` phrasing · `l09-real-world` technique (gerçek hayat görevi) | asha-fluency, camperdown-guide |
| 10 | Kelimeden cümleye / From words to sentences | `l10-word-ladder` pacing stretch 90 (1→5 kelimelik merdiven) · `l10-picture-kitchen` picture (family-kitchen) · `l10-rating` selfRating · `l10-real-world` technique (gerçek hayat görevi) | cocukla-akademi, asha-fluency, camperdown-guide |

### Galaksi 3 · Akış Halkası / Flow Ring (`sun`)

Amaç: Uzatılmış konuşmayla (Camperdown modeli) başlayıp hızı doğal konuşmaya
kadar basamaklı yükseltmek, duraklamayı bir araç olarak kullanmak.

| # | Seviye | Egzersizler | K |
| --- | --- | --- | --- |
| 11 | Uzatılmış konuşma / Prolonged speech | `l11-prolonged-speech` learn (model, doğallık, neden yavaş başlıyoruz) · `l11-video-prolonged` video prolongedSpeech · `l11-slow-motion` pacing stretch 40 · `l11-real-world` technique (gerçek hayat görevi) | camperdown-guide, asha-fluency, adult-interventions-review-2020 |
| 12 | Hız basamakları / Rate steps | `l12-metronome` pacing beat 60 · `l12-stretch-80` pacing stretch 80 · `l12-stretch-120` pacing stretch 120 · `l12-real-world` technique (gerçek hayat görevi) | asimeren-home, asha-fluency, camperdown-guide |
| 13 | Duraklamalar / Pausing and phrasing | `l13-video-pausing` video pausing · `l13-phrasing-short` phrasing (2–3 kelimede bir) · `l13-phrasing-natural` phrasing (anlam öbekleri) · `l13-real-world` technique (gerçek hayat görevi) | dilgem-exercises, florence-home, asha-fluency |
| 14 | Sesli okuma / Reading aloud | `l14-phrasing-reading` phrasing (paragraf) · `l14-reading-record` reading, kayıt · `l14-rating` selfRating · `l14-real-world` technique (gerçek hayat görevi) | acibadem-stuttering, camperdown-guide |
| 15 | Resimleri anlat / Describe the pictures | `l15-picture-park` picture (park-picnic, yapay zekâ geri bildirimi) · `l15-one-minute-talk` technique, kayıt · `l15-rating` selfRating, kayıt · `l15-real-world` technique (gerçek hayat görevi) | cocukla-akademi, camperdown-guide |

### Galaksi 4 · Değişim Gezegenleri / Modification Planets (`coral`)

Amaç: Kekemelik anını tanımak, ona yaklaşmak ve daha kolay kekelemeyi
öğrenmek (Van Riper: tanıma → duyarsızlaşma → değiştirme).

| # | Seviye | Egzersizler | K |
| --- | --- | --- | --- |
| 16 | Takılmayı yakından tanı / Meet your stutter | `l16-core-and-secondary` learn (çekirdek ve ikincil davranışlar, buzdağı, terapist önerisi) · `l16-video-identification` video identification · `l16-mirror-practice` technique (ayna) · `l16-freeze-and-feel` guided · `l16-real-world` technique (gerçek hayat görevi) | asha-fluency, sfa-self-therapy, asimeren-home, vanriper-review, nhs-desensitisation |
| 17 | Gönüllü kekeleme / Voluntary stuttering | `l17-video-voluntary` video voluntaryStuttering · `l17-voluntary-alone` technique, kayıt · `l17-voluntary-reading` reading · `l17-real-world` technique (gerçek hayat görevi) | stamma-self-help, sfa-advice, sfa-self-therapy, nhs-desensitisation |
| 18 | İptal / Cancellation | `l18-video-cancellation` video cancellation · `l18-cancellation` technique, kayıt · `l18-picture-market` picture (city-market) · `l18-real-world` technique (gerçek hayat görevi) | sfa-self-therapy, asha-fluency, nhs-desensitisation, vanriper-review, kekemeler-duyarsizlasma |
| 19 | Bloktan sıyrılma / Pull-out | `l19-video-pull-out` video pullOut · `l19-pull-out` technique, kayıt · `l19-pull-out-sentences` technique · `l19-real-world` technique (gerçek hayat görevi) | sfa-self-therapy, asha-fluency, vanriper-review |
| 20 | Hazırlık / Preparatory set | `l20-video-preparatory-set` video preparatorySet · `l20-feared-words` technique, kayıt · `l20-picture-station` picture (train-station, yapay zekâ) · `l20-rating` selfRating · `l20-real-world` technique (gerçek hayat görevi) | sfa-self-therapy, vanriper-review, asha-fluency, camperdown-guide |

### Galaksi 5 · Cesaret Takımyıldızı / Courage Constellation (`violet`)

Amaç: Kaçınmayı azaltmak, kaygı yaratan düşünceleri sınamak, kekemeliği açıkça
söyleyebilmek ve korku merdiveninde ilk adımları atmak.

| # | Seviye | Egzersizler | K |
| --- | --- | --- | --- |
| 21 | Kaçınma haritası / Map your avoidance | `l21-avoidance` learn (kelime değiştirme, durumdan kaçma, buzdağı) · `l21-fear-ladder` ladder · `l21-real-world` technique (gerçek hayat görevi) · `l21-avoidance-note` technique (kaçınma notu) | kekemeler-duyarsizlasma, nhs-desensitisation, stamma-self-help |
| 22 | Düşünce kaydı / Thought record | `l22-thoughts-and-feelings` learn (BDT, düşünce hataları) · `l22-thought-record` thoughtRecord · `l22-calming-breath` breathing 4-7-8 (en çok 4 tur, uyarı) · `l22-real-world` technique (gerçek hayat görevi) | menzies-cbt-2008, mayo-stuttering, asimeren-home, asha-fluency, stamma-self-help |
| 23 | Kendini açmak / Self-disclosure | `l23-self-disclosure` learn · `l23-video-disclosure` video selfDisclosure · `l23-disclosure-rehearsal` technique, kayıt · `l23-roleplay-introduction` roleplay introduction · `l23-real-world` technique (gerçek hayat görevi) | stamma-self-help, kekemeler-dernegi, asha-fluency |
| 24 | Duraklamaya alan aç / Make room for pauses | `l24-video-eye-contact` video eyeContact · `l24-pause-tolerance` guided · `l24-picture-party` picture (birthday-party) · `l24-real-world` technique (gerçek hayat görevi) | nhs-desensitisation, stamma-self-help, sfa-self-therapy, cocukla-akademi |
| 25 | İlk basamaklar / First steps | `l25-mindful-minute` guided (farkındalık) · `l25-ladder-steps` ladder · `l25-roleplay-directions` roleplay directions · `l25-rating` selfRating · `l25-real-world` technique (gerçek hayat görevi) | florence-home, nhs-desensitisation, kekemeler-duyarsizlasma, camperdown-guide |

### Galaksi 6 · Gerçek Dünya Yörüngesi / Real-World Orbit (`teal`)

Amaç: Becerileri gerçek konuşma durumlarına taşımak ve ilk bakım planını
kurmak. Yolculuğun kapanışı bu galakside değildir; 30. seviyedeki puan bir
ara kontroldür, kapanış 40. seviyededir.

| # | Seviye | Egzersizler | K |
| --- | --- | --- | --- |
| 26 | Kafede / At the café | `l26-picture-cafe` picture (cafe-counter, yapay zekâ) · `l26-order-practice` technique, kayıt · `l26-roleplay-cafe` roleplay cafe · `l26-real-world` technique (gerçek hayat görevi) | cocukla-akademi, kekemeler-duyarsizlasma, stamma-cafes-shops |
| 27 | Telefonda / On the phone | `l27-phone-tips` learn · `l27-phone-openers` technique, kayıt · `l27-roleplay-phone` roleplay phone · `l27-real-world` technique (gerçek hayat görevi) | nidcd-stuttering, stamma-self-help, kekemeler-duyarsizlasma, stamma-phone-calls |
| 28 | İş görüşmesi / Job interview | `l28-interview-thoughts` thoughtRecord · `l28-elevator-pitch` reading, kayıt · `l28-roleplay-interview` roleplay interview · `l28-real-world` technique (gerçek hayat görevi) | menzies-cbt-2008, stamma-self-help, stamma-job-interviews |
| 29 | Sunum / Presentation | `l29-phrasing-presentation` phrasing · `l29-picture-office` picture (office-meeting, yapay zekâ) · `l29-roleplay-presentation` roleplay presentation · `l29-real-world` technique (gerçek hayat görevi) | asha-fluency, kekemeler-duyarsizlasma, stamma-presentations |
| 30 | Bakım planı / Maintenance plan | `l30-maintenance` learn (günlük rutin, dalgalanma normaldir, destek grupları + soru) · `l30-my-plan` technique · `l30-picture-journey` picture (night-sky-camp, yapay zekâ) · `l30-final-rating` selfRating, kayıt (ara puan) · `l30-real-world` technique (gerçek hayat görevi) | kekemeler-oz-yardim, nsa-adults, stamma-self-help, camperdown-guide |

### Galaksi 7 · Yaşam Kuşağı / Living Belt (`pink`)

Amaç: Becerileri muayenehaneye, eczane ve mağazaya, akşam sofrasına, net bir
talebe ve grup içindeki hikâyeye taşımak. 35. seviyedeki puan bir ara
kontroldür; kapanış 40. seviyededir.

| # | Seviye | Egzersizler | K |
| --- | --- | --- | --- |
| 31 | Doktor randevusu / A doctor's appointment | `l31-visit-prep` learn (muayene neden zor, üç maddelik not, odada ne istenir + soru) · `l31-picture-reception` picture (doctor-reception, yapay zekâ) · `l31-describe-symptom` technique, kayıt · `l31-roleplay-doctor` roleplay doctor | stamma-gp-access, stamma-healthcare, camperdown-guide-2024, nidcd-stuttering, asha-fluency, camperdown-guide |
| 32 | Tezgahta / At the counter | `l32-counter-learn` learn (değiştirilemeyen sözcük, işaret etmek, sonuç + soru) · `l32-picture-pharmacy` picture (pharmacy-counter, yapay zekâ) · `l32-counter-lines` technique, kayıt · `l32-roleplay-shopping` roleplay shopping | stamma-cafes-shops, camperdown-guide-2024, kekemeler-duyarsizlasma |
| 33 | Akşam sofrası / At the dinner table | `l33-small-talk` learn (küçük sohbet, üç kapı, sözün kesilmesi + soru) · `l33-picture-dinner` picture (dinner-table, yapay zekâ) · `l33-table-turns` technique, kayıt · `l33-roleplay-smalltalk` roleplay smallTalk | camperdown-guide-2024, sfa-self-therapy, stamma-self-help |
| 34 | Net talep / A clear request | `l34-assertive` learn (üç duruş, dört parça, kötü muamele + soru) · `l34-picture-desk` picture (service-desk, yapay zekâ) · `l34-complaint-script` technique, kayıt · `l34-roleplay-complaint` roleplay complaint | stamma-cafes-shops, stamma-advocacy, menzies-cbt-2008, kekemeler-duyarsizlasma |
| 35 | Grupta hikâye / A story in the group | `l35-hold-the-floor` learn (söz sırası, üç öbek, ara puan + soru) · `l35-video-turn` video pausing · `l35-story-phrases` phrasing · `l35-checkpoint-rating` selfRating, kayıt | sfa-self-therapy, asha-fluency, stamma-self-help, camperdown-guide |

### Galaksi 8 · Ustalık Yörüngesi / Mastery Orbit (`lime`)

Amaç: Konuşmayı Camperdown 0–8 puanıyla izlemek, dalgalanmayı ve zor günü
küçültmek, işte kendini açmak, bir tekniği bir başkasına anlatmak ve altı
aylık bir planla kursu kapatmak. 2018 Camperdown rehberinde bu iş aşama III
(genelleme) ve aşama IV'tür (kazanımları koruma). 2024 rehberi aynı işi
6. aşama (gerçek dünyada konuşma) ve 7. aşama (uzun vadeli koruma) olarak
numaralar. Uygulama bu klinisyen programının yerine geçmez.

| # | Seviye | Egzersizler | K |
| --- | --- | --- | --- |
| 36 | Kendi puanın / Your own rating | `l36-rating-learn` learn (0–8 ölçek, 2018 aşama III–IV ve 2024 aşama 6–7, plan-yap-bak + soru) · `l36-cycle` technique, kayıt · `l36-reflect` guided · `l36-one-rating` selfRating, kayıt | camperdown-guide, camperdown-guide-2024, asha-fluency |
| 37 | Dönüş / Coming back | `l37-relapse-learn` learn (dalgalanma, Andrews ve Craig 1988, erken işaret + soru) · `l37-slip-ladder` ladder · `l37-relapse-thought` thoughtRecord | andrews-craig-1988, camperdown-guide-2024, camperdown-guide, sfa-self-therapy, menzies-cbt-2008, nhs-desensitisation |
| 38 | Zor gün / A hard day | `l38-bad-day-learn` learn (küçülen hedef, nefes ritüel değildir + soru) · `l38-settle` breathing 4-2-6, "mmm" · `l38-shrink-goal` guided · `l38-bad-day-card` technique | camperdown-guide-2024, camperdown-guide, menzies-cbt-2008, asha-fluency, sfa-self-therapy, stamma-self-help |
| 39 | İşte ve öğretirken / At work, and teaching it | `l39-work-learn` learn (söylemek bir tercih, Birleşik Krallık örnekleri hukuk tavsiyesi değildir, öğretmek pekiştirir + soru) · `l39-teach-back` technique, kayıt · `l39-work-thought` thoughtRecord · `l39-roleplay-work` roleplay introduction | stamma-work, kekemeler-dernegi, sfa-self-therapy, nsa-adults, asha-fluency, stamma-self-help, menzies-cbt-2008 |
| 40 | Uzun plan / The long plan | `l40-keep-going` learn (kurs biter, pratik kalır, altı aylık plan, son puan + soru) · `l40-six-month` technique · `l40-letter` reading, kayıt · `l40-final-rating` selfRating, kayıt | camperdown-guide-2024, camperdown-guide, kekemeler-oz-yardim, nsa-adults, andrews-craig-1988, sfa-self-therapy, stamma-self-help |

## Görseller

`assets/images/scenes/` altındaki sahneler yapay zekâyla üretilmiş, metinsiz
illüstrasyonlardır: `family-kitchen`, `park-picnic`, `city-market`,
`train-station`, `birthday-party`, `cafe-counter`, `office-meeting`,
`night-sky-camp`, `doctor-reception`, `pharmacy-counter`, `dinner-table`,
`service-desk` (`.webp`).

## Video modelleri

`video` türü, animasyonlu bir konuşmacı modeli ve altyazılarla tekniği
gösterir. Her bölüm bir `action` (ör. `softStart`, `stretch`, `freeze`,
`slide`) ve süre (ms) taşır. Oynatıcı bölümleri sırayla canlandırır; ardından
`tryItems` ile kullanıcıdan aynı tekniği denemesini ister.
