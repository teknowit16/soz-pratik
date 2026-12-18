import 'dart:convert';
import 'dart:typed_data';

import 'birth_date.dart';
import 'portrait_image.dart';
import 'privacy_consent.dart';

export 'birth_date.dart';

enum AgeGroup { adult, minor }

enum PracticeGoal { phone, work, daily }

final class UserModel {
  UserModel({
    required this.id,
    this.ageGroup,
    this.goal,
    this.displayName,
    this.birthDate,
    this.legacyAgeYears,
    this.portraitPng,
    PrivacyConsent? consent,
  }) : consent = consent ?? PrivacyConsent();

  factory UserModel.fromJson(Map<String, Object?> json) => UserModel(
    id: json['id'] as String,
    ageGroup: AgeGroup.values.asNameMap()[json['ageGroup']],
    goal: PracticeGoal.values.asNameMap()[json['goal']],
    displayName: json['displayName'] as String?,
    birthDate: _birthDate(json['birthDate']),
    legacyAgeYears: _legacyAge(json['ageYears']),
    portraitPng: _portrait(json['portraitPng']),
    consent: PrivacyConsent(
      ((json['consentDecisions'] as List<Object?>?) ?? const []).map(
        (decision) =>
            ConsentDecision.fromJson(decision as Map<String, Object?>),
      ),
    ),
  );

  /// Random installation-local identifier, not an account or a device ID.
  final String id;
  final AgeGroup? ageGroup;
  final PracticeGoal? goal;
  final String? displayName;

  /// Optional calendar date of birth. Stays on this device.
  final DateTime? birthDate;

  /// Age saved before birth dates existed. Ignored once [birthDate] is set.
  final int? legacyAgeYears;

  /// Small PNG chosen by the person. Stays on this device.
  final Uint8List? portraitPng;

  /// Age in whole years, from the birth date when one is stored.
  int? ageYearsOn(DateTime today) {
    final born = birthDate;
    if (born != null) return ageInYears(born, today);
    return legacyAgeYears;
  }

  int? get ageYears => ageYearsOn(DateTime.now());
  final PrivacyConsent consent;

  bool get onboardingCompleted =>
      ageGroup != null &&
      goal != null &&
      consent.allows(ConsentKind.localProfile);

  bool get localAudioAllowed => _allowsOptional(ConsentKind.localAudio);
  bool get speechAnalysisAllowed => _allowsOptional(ConsentKind.speechAnalysis);

  bool _allowsOptional(ConsentKind kind) =>
      onboardingCompleted && ageGroup == AgeGroup.adult && consent.allows(kind);

  UserModel copyWith({
    AgeGroup? ageGroup,
    PracticeGoal? goal,
    String? displayName,
    bool clearName = false,
    DateTime? birthDate,
    bool clearBirthDate = false,
    Uint8List? portraitPng,
    bool clearPortrait = false,
    PrivacyConsent? consent,
  }) {
    final nextBirth = clearBirthDate ? null : birthDate ?? this.birthDate;
    final birthChanged = clearBirthDate || birthDate != null;
    return UserModel(
      id: id,
      ageGroup: ageGroup ?? this.ageGroup,
      goal: goal ?? this.goal,
      displayName: clearName ? null : displayName ?? this.displayName,
      birthDate: nextBirth,
      legacyAgeYears: birthChanged ? null : legacyAgeYears,
      portraitPng: clearPortrait ? null : portraitPng ?? this.portraitPng,
      consent: consent ?? this.consent,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'ageGroup': ageGroup?.name,
    'goal': goal?.name,
    'displayName': displayName,
    if (birthDate != null) 'birthDate': formatBirthDateIso(birthDate!),
    if (birthDate == null && legacyAgeYears != null) 'ageYears': legacyAgeYears,
    if (portraitPng != null) 'portraitPng': base64Encode(portraitPng!),
    'consentDecisions': consent.decisions.map((item) => item.toJson()).toList(),
  };
}

DateTime? _birthDate(Object? value) {
  if (value is! String) return null;
  final parsed = parseBirthDate(value);
  return parsed.kind == BirthDateKind.ready ? parsed.date : null;
}

int? _legacyAge(Object? value) {
  if (value is! int || value < minProfileAge || value > maxProfileAge) {
    return null;
  }
  return value;
}

Uint8List? _portrait(Object? value) {
  if (value is! String ||
      value.isEmpty ||
      value.length > maxPortraitBase64Length) {
    return null;
  }
  try {
    final bytes = base64Decode(value);
    if (bytes.isEmpty || bytes.length > maxPortraitBytes) return null;
    return bytes;
  } on FormatException {
    return null;
  }
}
