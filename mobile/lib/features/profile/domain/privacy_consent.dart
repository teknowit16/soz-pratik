enum ConsentKind { localProfile, localAudio, speechAnalysis }

final class ConsentDecision {
  const ConsentDecision({
    required this.kind,
    required this.accepted,
    required this.recordedAt,
    this.noticeVersion = PrivacyConsent.currentNoticeVersion,
  });

  factory ConsentDecision.fromJson(Map<String, Object?> json) =>
      ConsentDecision(
        kind: ConsentKind.values.byName(json['kind'] as String),
        accepted: json['accepted'] as bool,
        recordedAt: DateTime.parse(json['recordedAt'] as String).toUtc(),
        noticeVersion: json['noticeVersion'] as int? ?? 0,
      );

  final ConsentKind kind;
  final bool accepted;
  final DateTime recordedAt;
  final int noticeVersion;

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    'accepted': accepted,
    'recordedAt': recordedAt.toUtc().toIso8601String(),
    'noticeVersion': noticeVersion,
  };
}

/// Kept only in the on-device profile; no telemetry is emitted.
final class PrivacyConsent {
  PrivacyConsent([Iterable<ConsentDecision> decisions = const []])
    : decisions = List.unmodifiable(decisions);

  static const currentNoticeVersion = 1;

  final List<ConsentDecision> decisions;

  bool allows(ConsentKind kind) {
    for (final decision in decisions.reversed) {
      if (decision.kind == kind) {
        return decision.noticeVersion == currentNoticeVersion &&
            decision.accepted;
      }
    }
    return false;
  }

  PrivacyConsent record(Iterable<ConsentDecision> updates) =>
      PrivacyConsent([...decisions, ...updates]);
}
