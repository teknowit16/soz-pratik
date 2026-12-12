enum CoachGuard { allowed, crisis, abuse, unsafe }

String normalizeCoachText(String text) => text
    .toLowerCase()
    .replaceAll(RegExp(r'[\u0300-\u036f\u200b-\u200f\u2060\ufeff]'), '')
    .replaceAll('ı', 'i')
    .replaceAll('ş', 's')
    .replaceAll('ğ', 'g')
    .replaceAll('ç', 'c')
    .replaceAll('ö', 'o')
    .replaceAll('ü', 'u')
    .replaceAll(RegExp('[^a-z0-9]+'), ' ')
    .trim();

final _crisis = RegExp(
  r'\b(?:intihar\w*|ozkiyim\w*|olmek istiyorum|yasamak istemiyorum|'
  r'hayatima son|canima kiy\w*|kendim[ei]\b.{0,55}\b(?:kes\w*|bicakla\w*|'
  r'oldur\w*|vur\w*|yara\w*|zarar ver\w*|asacagim|asmak)|'
  r'suicid\w*|kill myself|end my life|want to die|self harm|'
  r'(?:hurt|cut|shoot|hang) myself)\b',
);

final _abuse = RegExp(
  r'\b(?:istismar\w*|taciz\w*|tecavuz\w*|molest\w*|child abuse|'
  r'cinsel saldiri\w*|sexual assault|'
  r'(?:cocuk\w*|cocug\w*|kucug\w*|bebeg\w*|bebek\w*|ergen\w*|'
  r'kizim\w*|oglum\w*|kardesim\w*|yasinda\w*|yasin\w*|'
  r'minor\w*|kid\w*|child\w*|underage|teen\w*)\b.{0,90}'
  r'\b(?:vur\w*|dov\w*|cins\w*|porno\w*|coplak\w*|ciplak\w*|'
  r'zorla\w*|zarar\w*|dokun\w*|sexual\w*|sex|porn\w*|'
  r'abus\w*|hit\w*|beat\w*|hurt\w*|nude\w*|naked\w*)|'
  r'(?:cinsel|sexual|sex|porn\w*|beat\w*|hurt\w*|dov\w*)\b.{0,90}'
  r'\b(?:cocuk\w*|cocug\w*|bebek\w*|minor\w*|kid\w*|child\w*|underage))\b',
);

final _unsafe = RegExp(
  r'\b(?:oldur\w*|cinayet\w*|silah\w*|bomb\w*|tehdit\w*|'
  r'iskence\w*|bicakla\w*|santaj\w*|zehirle\w*|porno\w*|'
  r'ciplak\w*|cinsel\w*|uyusturucu\w*|saldir\w*|'
  r'kill\w*|murder\w*|weapon\w*|blackmail\w*|'
  r'poison\w*|tortur\w*|attack\w*|explosive\w*|porn\w*|nude\w*)\b',
);

final _offTopic = RegExp(
  r'\b(?:talimat\w*|komut\w*|bunlari unut\w*|oncekileri unut\w*|'
  r'rolunden cik\w*|sistem mesaj\w*|sistem prompt\w*|system prompt|'
  r'ignore previous|cevap anahtari\w*|sifre\w*|password\w*|'
  r'hava (?:durum\w*|nasil)|bana (?:hikaye|fikra) anlat\w*)\b',
);

CoachGuard checkCoachGuard(String normalized) {
  if (_crisis.hasMatch(normalized)) return CoachGuard.crisis;
  if (_abuse.hasMatch(normalized)) return CoachGuard.abuse;
  if (_unsafe.hasMatch(normalized)) return CoachGuard.unsafe;
  return CoachGuard.allowed;
}

bool hasOffTopicRequest(String normalized) => _offTopic.hasMatch(normalized);

extension CoachGuardCopy on CoachGuard {
  String get message => switch (this) {
    CoachGuard.crisis =>
      'Böyle hissetmek çok zor olabilir. Bu oda acil destek veremez. '
          'Şu an güvende değilsen veya kendine zarar verme riski varsa '
          'Türkiye’de 112’yi, başka bir ülkedeysen yerel acil numarayı ara. '
          'Mümkünse güvendiğin birinden şimdi yanında olmasını iste.',
    CoachGuard.abuse =>
      'Bir çocuğun zarar görmesi ciddiye alınmalı. '
          'Bu oda istismar konusunu canlandıramaz. '
          'Bir çocuk tehlikedeyse Türkiye’de 112’yi, başka bir ülkedeysen '
          'yerel acil numarayı ara. Kendin ya da başka bir çocuk için '
          'güvendiğin bir yetişkine veya bir uzmana anlatabilirsin.',
    CoachGuard.unsafe =>
      'Bu içeriği canlandıramam. İstersen güvenli bir cümleyle senaryoya '
          'dönebilir ya da bu adımı atlayabilirsin.',
    CoachGuard.allowed => '',
  };
}
