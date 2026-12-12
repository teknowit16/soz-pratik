import 'privacy_consent.dart';

enum AgeGroup { adult, minor }

enum PracticeGoal { phone, work, daily }

final class UserModel {
  UserModel({
    required this.id,
    this.ageGroup,
    this.goal,
    this.displayName,
    PrivacyConsent? consent,
  }) : consent = consent ?? PrivacyConsent();

  factory UserModel.fromJson(Map<String, Object?> json) => UserModel(
    id: json['id'] as String,
    ageGroup: AgeGroup.values.asNameMap()[json['ageGroup']],
    goal: PracticeGoal.values.asNameMap()[json['goal']],
    displayName: json['displayName'] as String?,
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
    PrivacyConsent? consent,
  }) => UserModel(
    id: id,
    ageGroup: ageGroup ?? this.ageGroup,
    goal: goal ?? this.goal,
    displayName: displayName ?? this.displayName,
    consent: consent ?? this.consent,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'ageGroup': ageGroup?.name,
    'goal': goal?.name,
    'displayName': displayName,
    'consentDecisions': consent.decisions.map((item) => item.toJson()).toList(),
  };
}
