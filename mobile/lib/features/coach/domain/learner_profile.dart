import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:soz_pratik/features/journey/domain/journey_progress.dart';
import 'package:soz_pratik/features/profile/domain/user_model.dart';

/// Document key written by intake. The coach only reads it.
const learnerProfileKey = 'intake.coachProfile.v1';

const profileSituations = [
  'phone',
  'ownName',
  'introductions',
  'ordering',
  'shopping',
  'meetings',
  'presentations',
  'interviews',
  'strangers',
  'authority',
  'family',
  'friends',
  'school',
  'reading',
];

const profileGoals = [
  'phone',
  'work',
  'social',
  'ordering',
  'presentations',
  'interviews',
  'reading',
  'confidence',
  'lessAvoidance',
  'lessTension',
];

const profileTechniques = [
  'easyOnset',
  'lightContact',
  'continuousVoicing',
  'prolongedSpeech',
  'pausing',
  'rateControl',
  'cancellation',
  'pullOut',
  'preparatorySet',
  'voluntaryStuttering',
  'desensitization',
  'selfDisclosure',
  'cognitiveRestructuring',
];

const profileFlags = [
  'adultOnset',
  'neurologicalEvent',
  'medicationChange',
  'clutteringSigns',
  'highDistress',
  'noCurrentSupport',
];

const _levels = ['low', 'moderate', 'high'];

const _profileKeys = {
  'version',
  'updatedAt',
  'locale',
  'severity',
  'situations',
  'avoidance',
  'anxiety',
  'goals',
  'techniques',
  'flags',
  'summary',
};

final _updatedAt = RegExp(
  r'^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d{1,3})?(?:Z|[+-]\d{2}:\d{2})$',
);

/// The intake profile the coach may send. A missing or invalid document is
/// [LearnerProfile.tryParse] returning null, never a throw.
@immutable
final class LearnerProfile {
  const LearnerProfile({
    required this.updatedAt,
    required this.locale,
    required this.severity,
    required this.situations,
    required this.avoidance,
    required this.anxiety,
    required this.goals,
    required this.techniques,
    required this.flags,
    required this.summary,
  });

  final DateTime updatedAt;
  final String locale;
  final int? severity;
  final List<String> situations;
  final String? avoidance;
  final String? anxiety;
  final List<String> goals;
  final List<String> techniques;
  final List<String> flags;
  final String summary;

  /// Reads [learnerProfileKey]. Anything that is not the contract is null.
  static LearnerProfile? tryParse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException {
      return null;
    }
    if (json is! Map) return null;
    if (!json.keys.every(
      (key) => key is String && _profileKeys.contains(key),
    )) {
      return null;
    }
    if (json.length != _profileKeys.length) return null;
    if (json['version'] != 1) return null;
    final updatedAt = json['updatedAt'];
    if (updatedAt is! String || !_updatedAt.hasMatch(updatedAt)) return null;
    final parsedTime = DateTime.tryParse(updatedAt);
    if (parsedTime == null) return null;
    final locale = json['locale'];
    if (locale != 'tr' && locale != 'en') return null;
    final severity = json['severity'];
    if (severity != null &&
        (severity is! int || severity < 0 || severity > 8)) {
      return null;
    }
    final situations = _words(json['situations'], profileSituations, 5);
    final goals = _words(json['goals'], profileGoals, 4);
    final techniques = _words(json['techniques'], profileTechniques, 4);
    final flags = _words(json['flags'], profileFlags, 4);
    if (situations == null ||
        goals == null ||
        techniques == null ||
        flags == null) {
      return null;
    }
    final avoidance = json['avoidance'];
    final anxiety = json['anxiety'];
    if (!_level(avoidance) || !_level(anxiety)) return null;
    final summary = json['summary'];
    if (summary is! String || summary.runes.length > 600) return null;
    return LearnerProfile(
      updatedAt: parsedTime.toUtc(),
      locale: locale,
      severity: severity as int?,
      situations: situations,
      avoidance: avoidance as String?,
      anxiety: anxiety as String?,
      goals: goals,
      techniques: techniques,
      flags: flags,
      summary: summary,
    );
  }

  Map<String, Object?> toJson() => {
    'version': 1,
    'updatedAt': _isoUtc(updatedAt),
    'locale': locale,
    'severity': severity,
    'situations': situations,
    'avoidance': avoidance,
    'anxiety': anxiety,
    'goals': goals,
    'techniques': techniques,
    'flags': flags,
    'summary': summary,
  };
}

/// Journey progress sent beside the profile. [currentLevel] is omitted when
/// the journey has no open level.
@immutable
final class JourneyContext {
  const JourneyContext({required this.highestLevel, this.currentLevel});

  final int highestLevel;
  final int? currentLevel;

  static JourneyContext? fromProgress(JourneyProgress? progress) {
    if (progress == null) return null;
    final highest = progress.completedLevels.clamp(0, 40).toInt();
    final number = progress.currentLevel?.number;
    final current = number != null && number >= 1 && number <= 40
        ? number
        : null;
    return JourneyContext(highestLevel: highest, currentLevel: current);
  }

  Map<String, Object?> toJson() => {
    'highestLevel': highestLevel,
    if (currentLevel != null) 'currentLevel': currentLevel,
  };
}

/// Name, birth date and practice goal the person chose to share with the coach.
/// The photo never leaves the device.
@immutable
final class PersonContext {
  const PersonContext({this.name, this.birthDate, this.ageYears, this.goal});

  final String? name;

  /// `YYYY-MM-DD`.
  final String? birthDate;
  final int? ageYears;

  /// `phone`, `work` or `daily`.
  final String? goal;

  bool get isEmpty =>
      name == null && birthDate == null && ageYears == null && goal == null;

  Map<String, Object?> toJson() => {
    if (name != null) 'name': name,
    if (birthDate != null) 'birthDate': birthDate,
    if (ageYears != null) 'ageYears': ageYears,
    if (goal != null) 'goal': goal,
  };

  /// Drops anything the coach must not see: the photo, an unusable name, or
  /// an age outside 13–120. Null when there is nothing to send.
  static PersonContext? fromUser(UserModel? user) {
    if (user == null) return null;
    final rawName = user.displayName?.trim() ?? '';
    final name =
        rawName.isEmpty || rawName.runes.length > 50 || _control(rawName)
        ? null
        : rawName;
    final born = user.birthDate;
    final age = user.ageYears;
    final safeAge = age != null && age >= minProfileAge && age <= maxProfileAge
        ? age
        : null;
    final goal = switch (user.goal) {
      PracticeGoal.phone => 'phone',
      PracticeGoal.work => 'work',
      PracticeGoal.daily => 'daily',
      null => null,
    };
    final person = PersonContext(
      name: name,
      birthDate: born == null ? null : formatBirthDateIso(born),
      ageYears: safeAge,
      goal: goal,
    );
    return person.isEmpty ? null : person;
  }
}

bool _control(String value) {
  for (final unit in value.codeUnits) {
    if (unit < 32 || unit == 127) return true;
  }
  return false;
}

/// What a coach request may attach. Every side is optional.
@immutable
final class LearnerContext {
  const LearnerContext({this.profile, this.journey, this.person});

  final LearnerProfile? profile;
  final JourneyContext? journey;
  final PersonContext? person;
}

bool _level(Object? value) =>
    value == null || (value is String && _levels.contains(value));

String _isoUtc(DateTime time) {
  final utc = time.toUtc();
  String two(int value) => value.toString().padLeft(2, '0');
  final milliseconds = utc.millisecond.toString().padLeft(3, '0');
  return '${utc.year.toString().padLeft(4, '0')}-${two(utc.month)}-${two(utc.day)}'
      'T${two(utc.hour)}:${two(utc.minute)}:${two(utc.second)}.${milliseconds}Z';
}

List<String>? _words(Object? value, List<String> allowed, int max) {
  if (value is! List || value.length > max) return null;
  final words = <String>[];
  for (final item in value) {
    if (item is! String || !allowed.contains(item)) return null;
    words.add(item);
  }
  return List.unmodifiable(words);
}
