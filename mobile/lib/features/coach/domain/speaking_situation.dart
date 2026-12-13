/// What a coach conversation is about, read from the user's own words.
///
/// The match drives one practice note on the progress screen. It stores no
/// text: the note is a fixed explanation of the situation, not a transcript.
enum SpeakingSituation {
  /// A word gets stuck.
  block,

  /// Fear, shame or avoidance of speaking.
  fear,

  /// A job interview.
  interview,

  /// A talk or a presentation.
  presentation,

  /// A phone call.
  phone,

  /// Rushing or speaking too fast.
  rush,

  /// Wants to practise or to improve fluency, with no sharper situation.
  practice,
}

/// Folds Turkish characters so a search does not depend on dotted I.
String foldSpeech(String text) => text
    .toLowerCase()
    .replaceAll('i̇', 'i')
    .replaceAll('ı', 'i')
    .replaceAll('ş', 's')
    .replaceAll('ğ', 'g')
    .replaceAll('ü', 'u')
    .replaceAll('ö', 'o')
    .replaceAll('ç', 'c');

/// The sharpest situation in [messages], or null when stuttering never came up.
///
/// A symptom (a block, fear) wins over the setting it happened in, because
/// the practice step follows the symptom.
SpeakingSituation? classifySpeakingSituation(Iterable<String> messages) {
  final text = foldSpeech(messages.join(' '));
  if (text.trim().isEmpty) return null;
  bool has(String stem) => text.contains(stem);
  if (has('blok') || has('takil') || has('stuck') || has('block')) {
    return SpeakingSituation.block;
  }
  if (has('kork') ||
      has('kacin') ||
      has('utan') ||
      has('dalga') ||
      has('laugh') ||
      has('anxi') ||
      has('avoid') ||
      has('ashamed') ||
      has('nervous')) {
    return SpeakingSituation.fear;
  }
  if (has('mulakat') || has('is gorus') || has('interview')) {
    return SpeakingSituation.interview;
  }
  if (has('sunum') || has('presentation')) {
    return SpeakingSituation.presentation;
  }
  if (has('telefon') || has('phone')) {
    return SpeakingSituation.phone;
  }
  if (has('acele') || has('hizli konus') || has('rush') || has('too fast')) {
    return SpeakingSituation.rush;
  }
  if (has('kekem') ||
      has('kekel') ||
      has('stutter') ||
      has('stammer') ||
      has('duzelt') ||
      has('pratik') ||
      has('practi')) {
    return SpeakingSituation.practice;
  }
  return null;
}
