import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/analysis/analysis.dart';

import 'assessment_controller.dart';

/// The localised sentence for the issue held in [state], or null.
String? assessmentIssueMessage(
  AppLocalizations l10n,
  AssessmentState state,
) => switch (state.issue) {
  null => null,
  AssessmentIssue.permissionDenied => l10n.assessmentIssuePermissionDenied,
  AssessmentIssue.permissionBlocked => l10n.assessmentIssuePermissionBlocked,
  AssessmentIssue.unsupported => l10n.assessmentIssueUnsupported,
  AssessmentIssue.startFailed => l10n.assessmentIssueStartFailed,
  AssessmentIssue.recordingFailed => l10n.assessmentIssueRecordingFailed,
  AssessmentIssue.tooShort => l10n.assessmentIssueTooShort,
  AssessmentIssue.discardFailed => l10n.assessmentIssueDiscardFailed,
  AssessmentIssue.saveFailed => l10n.assessmentIssueSaveFailed,
  AssessmentIssue.draftCleanupFailed => l10n.assessmentIssueDraftCleanupFailed,
  AssessmentIssue.settingsUnavailable =>
    l10n.assessmentIssueSettingsUnavailable,
  AssessmentIssue.analysisFailed => switch (state.analysisFailure) {
    AnalysisFailureReason.notSent => l10n.assessmentAnalysisNotSent,
    AnalysisFailureReason.unreadable => l10n.assessmentAnalysisUnreadable,
    AnalysisFailureReason.consentChanged =>
      l10n.assessmentAnalysisConsentChanged,
    AnalysisFailureReason.timeout => l10n.assessmentAnalysisTimeout,
    AnalysisFailureReason.badResponse => l10n.assessmentAnalysisBadResponse,
    AnalysisFailureReason.unreachable => l10n.assessmentAnalysisUnreachable,
    AnalysisFailureReason.rejected => l10n.assessmentAnalysisRejected,
    null => l10n.assessmentAnalysisUnreachable,
  },
};
