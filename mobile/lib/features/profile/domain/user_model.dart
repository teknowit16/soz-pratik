import 'dart:convert';
import 'dart:typed_data';

import 'privacy_consent.dart';

enum AgeGroup { adult, minor }

enum PracticeGoal { phone, work, daily }

final class UserModel {
  UserModel({
    required this.id,
    this.ageGroup,
    this.goal,
    this.displayName,
    this.ageYears,
    this.portraitPng,
    PrivacyConsent? consent,
  }) : consent = consent ?? PrivacyConsent();

  factory UserModel.fromJson(Map<String, Object?> json) => UserModel(
    id: json['id'] as String,
    ageGroup: AgeGroup.values.asNameMap()[json['ageGroup']],
    goal: PracticeGoal.values.asNameMap()[json['goal']],
    displayName: json['displayName'] as String?,
    ageYears: _ageYears(json['ageYears']),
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

  /// Optional age in years. Not a diagnosis and not required.
  final int? ageYears;

  /// Small PNG chosen by the person. Stays on this device.
  final Uint8List? portraitPng;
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
    int? ageYears,
    bool clearAge = false,
    Uint8List? portraitPng,
    bool clearPortrait = false,
    PrivacyConsent? consent,
  }) => UserModel(
    id: id,
    ageGroup: ageGroup ?? this.ageGroup,
    goal: goal ?? this.goal,
    displayName: clearName ? null : displayName ?? this.displayName,
    ageYears: clearAge ? null : ageYears ?? this.ageYears,
    portraitPng: clearPortrait ? null : portraitPng ?? this.portraitPng,
    consent: consent ?? this.consent,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'ageGroup': ageGroup?.name,
    'goal': goal?.name,
    'displayName': displayName,
    'ageYears': ageYears,
    if (portraitPng != null) 'portraitPng': base64Encode(portraitPng!),
    'consentDecisions': consent.decisions.map((item) => item.toJson()).toList(),
  };
}

int? _ageYears(Object? value) {
  if (value is! int || value < minProfileAge || value > maxProfileAge) {
    return null;
  }
  return value;
}

Uint8List? _portrait(Object? value) {
  if (value is! String || value.isEmpty || value.length > 160000) return null;
  try {
    final bytes = base64Decode(value);
    if (bytes.isEmpty || bytes.length > 120000) return null;
    return bytes;
  } on FormatException {
    return null;
  }
}

const minProfileAge = 13;
const maxProfileAge = 120;
