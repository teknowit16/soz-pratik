/// Orthographic syllable estimates for a speech-rate figure.
///
/// Turkish counts every vowel letter (hiatus splits: "saat" is two).
/// English counts vowel-letter groups, and treats "y" as a vowel when it is
/// not the first letter. Both are estimates for syllables per minute, not a
/// fluency score and not a clinical instrument.
int turkishSyllables(String text) => _count(text, turkish: true);

int englishSyllables(String text) => _count(text, turkish: false);

int syllablesForLocale(String text, {required String locale}) =>
    locale == 'tr' ? turkishSyllables(text) : englishSyllables(text);

/// Syllables per minute of the whole recording, pauses included.
/// One decimal place. Null when there is nothing to divide.
double? syllablesPerMinute({
  required int syllables,
  required Duration duration,
}) {
  if (syllables <= 0 || duration <= Duration.zero) return null;
  final minutes = duration.inMicroseconds / Duration.microsecondsPerMinute;
  if (minutes <= 0) return null;
  final rate = syllables / minutes;
  if (!rate.isFinite || rate <= 0) return null;
  return (rate * 10).round() / 10;
}

final _turkishWord = RegExp('[a-zçğıöşü]+');
final _englishWord = RegExp('[a-z]+');
const _turkishVowels = 'aeıioöuü';
const _englishVowels = 'aeiou';

String _lowerTurkish(String text) =>
    text.replaceAll('İ', 'i').replaceAll('I', 'ı').toLowerCase();

int _count(String text, {required bool turkish}) {
  final lower = turkish ? _lowerTurkish(text) : text.toLowerCase();
  final pattern = turkish ? _turkishWord : _englishWord;
  var total = 0;
  for (final match in pattern.allMatches(lower)) {
    total += turkish
        ? _turkishVowelLetters(match.group(0)!)
        : _englishVowelGroups(match.group(0)!);
  }
  return total;
}

int _turkishVowelLetters(String word) {
  var count = 0;
  for (final rune in word.runes) {
    if (_turkishVowels.contains(String.fromCharCode(rune))) count++;
  }
  return count;
}

int _englishVowelGroups(String word) {
  var groups = 0;
  var inGroup = false;
  for (var i = 0; i < word.length; i++) {
    final char = word[i];
    final vowel = _englishVowels.contains(char) || (char == 'y' && i > 0);
    if (vowel && !inGroup) groups++;
    inGroup = vowel;
  }
  if (groups == 0) return 1;
  return groups;
}
