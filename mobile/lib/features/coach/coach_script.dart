enum CoachScenario { phone, cafe }

class CoachStep {
  const CoachStep({
    required this.prompt,
    required this.example,
    required this.keywords,
    required this.reply,
    required this.alternate,
    this.acceptsTime = false,
  });

  static final _clockTime = RegExp(r'\b(?:[01]?[0-9]|2[0-3]) [0-5][0-9]\b');

  final String prompt;
  final String example;
  final Set<String> keywords;
  final String reply;
  final String alternate;
  final bool acceptsTime;

  bool accepts(String normalized) =>
      normalized.split(' ').any(keywords.contains) ||
      (acceptsTime && _clockTime.hasMatch(normalized));
}

extension CoachScript on CoachScenario {
  String get title => switch (this) {
    CoachScenario.phone => 'Telefon görüşmesi',
    CoachScenario.cafe => 'Kafede sipariş',
  };

  String get partner => switch (this) {
    CoachScenario.phone => 'Telefon görevlisi',
    CoachScenario.cafe => 'Kafe görevlisi',
  };

  List<CoachStep> get steps => switch (this) {
    CoachScenario.phone => _phone,
    CoachScenario.cafe => _cafe,
  };
}

const _phone = [
  CoachStep(
    prompt: 'Alo, iyi günler! Size nasıl yardımcı olabilirim?',
    example: 'Merhaba, bir randevu almak için arıyorum.',
    keywords: {
      'randevu',
      'randevuyu',
      'randevum',
      'randevumu',
      'randevusu',
      'gorusme',
      'rezervasyon',
    },
    reply: 'Tabii, randevu için yardımcı olayım.',
    alternate: 'Elbette, sizin için bir randevu ayarlayabiliriz.',
  ),
  CoachStep(
    prompt: 'Sizin için hangi gün veya saat uygun?',
    example: 'Salı günü öğleden sonra benim için uygun.',
    acceptsTime: true,
    keywords: {
      'bugun',
      'yarin',
      'pazartesi',
      'sali',
      'carsamba',
      'persembe',
      'cuma',
      'cumartesi',
      'pazar',
      'sabah',
      'ogle',
      'ogleden',
      'aksam',
      'saat',
    },
    reply: 'O zaman aralığı için bir randevu ayırabilirim.',
    alternate: 'Belirttiğiniz zaman aralığını not ettim.',
  ),
  CoachStep(
    prompt: 'Randevunuzu kaydettim. Başka bir isteğiniz var mı?',
    example: 'Hayır, teşekkür ederim. İyi günler!',
    keywords: {
      'hayir',
      'yok',
      'tesekkur',
      'tesekkurler',
      'sagolun',
      'gunler',
      'gorusuruz',
      'hoscakal',
      'hoscagel',
    },
    reply: 'Rica ederim, iyi günler!',
    alternate: 'Ben teşekkür ederim. Görüşmek üzere!',
  ),
];

const _cafe = [
  CoachStep(
    prompt: 'Hoş geldiniz! Ne içmek istersiniz?',
    example: 'Merhaba, bir filtre kahve alabilir miyim?',
    keywords: {
      'kahve',
      'kahveyi',
      'kahvesi',
      'kahvesinden',
      'cay',
      'cayi',
      'latte',
      'americano',
      'espresso',
      'cappuccino',
      'su',
      'suyu',
      'limonata',
      'ayran',
      'kakao',
      'mocha',
    },
    reply: 'Tabii, içecek siparişinizi aldım.',
    alternate: 'Elbette, içeceğinizi hazırlayabiliriz.',
  ),
  CoachStep(
    prompt: 'Yanına bir şey yemek ister misiniz?',
    example: 'Evet, bir dilim kek de alayım lütfen.',
    keywords: {
      'kek',
      'keki',
      'kurabiye',
      'pasta',
      'sandvic',
      'tost',
      'kruvasan',
      'simit',
      'borek',
      'hayir',
      'yok',
      'istemiyorum',
      'yeter',
    },
    reply: 'Anladım, siparişinizi buna göre hazırlıyorum.',
    alternate: 'Tamamdır, siparişinizi not ettim.',
  ),
  CoachStep(
    prompt: 'Siparişiniz hazır. Nasıl ödemek istersiniz?',
    example: 'Kartla ödeyebilir miyim?',
    keywords: {
      'kart',
      'kartla',
      'kartiyla',
      'karti',
      'nakit',
      'nakitle',
      'temassiz',
    },
    reply: 'Elbette, ödemenizi alayım. Afiyet olsun!',
    alternate: 'Tabii, ödemenizi alabiliriz. Afiyet olsun!',
  ),
];
