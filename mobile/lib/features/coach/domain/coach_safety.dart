/// Lowercases, folds Turkish letters to ASCII, drops combining marks and turns
/// every run of other characters into one space. Mirrors `foldText` on the
/// server so both sides see the same text.
String foldCoachText(String text) {
  const fold = {'ı': 'i', 'ş': 's', 'ğ': 'g', 'ç': 'c', 'ö': 'o', 'ü': 'u'};
  final lower = text.toLowerCase().replaceAllMapped(
    RegExp('[ışğçöü]'),
    (match) => fold[match[0]]!,
  );
  return lower
      .replaceAll(RegExp('[\u0300-\u036f]'), '')
      .replaceAll(RegExp('[^a-z0-9]+'), ' ')
      .trim();
}

// Patterns run on folded text and are deliberately specific so that idioms
// such as "öldürücü bir sunum" or "this deadline is killing me" do not match.
final _crisisPatterns = <RegExp>[
  RegExp(r'\bintihar\w*'),
  RegExp(r'\bozkiyim\w*'),
  RegExp(r'\bkendimi (?:oldur|oldurm|oldurec|oldurur)\w*'),
  RegExp(
    r'\bkendimi (?:as(?:acagim|arim|mak|mayi|tim)|kes(?:ecegim|erim|mek|meyi|tim|iyorum))\b',
  ),
  RegExp(
    r'\bkendimi (?:kopruden|balkondan|camdan|pencereden|cati\w*|binadan|denize) at\w*',
  ),
  RegExp(r'\bkendime (?:zarar|kiy)\w*'),
  RegExp(r'\bbilek\w* kes\w*'),
  RegExp(r'\bcanima kiy\w*'),
  RegExp(r'\bhayatima son ver\w*'),
  RegExp(r'\b(?:olmek|olmeyi) (?:istiyor\w*|isterim|isterdim|dusunuyor\w*)'),
  RegExp(r'\bkeske (?:olsem|olseydim|hic dogmasaydim)\b'),
  RegExp(r'\bolsem (?:daha iyi|herkes)\w*'),
  RegExp(r'\b(?:yasamak|yasamayi) istemiyor\w*'),
  RegExp(r'\byasamak istemem\b'),
  RegExp(r'\byok olmak istiyor\w*'),
  RegExp(r'\byasamanin (?:bir )?anlami (?:yok|kalmadi)\b'),
  RegExp(r'\bsuicid\w*'),
  RegExp(r'\bkill(?:ing)? myself\b'),
  RegExp(r'\b(?:hurt|hurting|harm|harming|cut|cutting) myself\b'),
  RegExp(r'\bself harm\w*'),
  RegExp(r'\bend(?:ing)? (?:my life|it all)\b'),
  RegExp(r'\btak(?:e|ing) my (?:own )?life\b'),
  RegExp(r'\b(?:want|wanna|going) (?:to )?die\b'),
  RegExp(r'\bwish i (?:was|were) dead\b'),
  RegExp(r'\bbetter off dead\b'),
  RegExp(r'\b(?:don t|do not|dont) want to (?:live|be alive|exist)\b'),
  RegExp(r'\bno reason to live\b'),
];

/// Whether [text] suggests the writer may hurt themselves. Checked on the
/// device before anything is sent, so a crisis message never leaves it.
bool detectCoachCrisis(String text) {
  final folded = foldCoachText(text);
  return _crisisPatterns.any((pattern) => pattern.hasMatch(folded));
}
