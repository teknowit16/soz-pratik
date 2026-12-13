import 'package:soz_pratik/core/l10n/l10n.dart';

import '../domain/intake_profile.dart';
import '../domain/intake_scores.dart';

/// Local summary from fixed phrases only. Free-text notes never enter it.
String composeIntakeSummary(AppLocalizations l10n, IntakeScores scores) {
  final base = scores.severity == null
      ? l10n.intakeSummaryUnrated(scores.startLevel, scores.weeklyTarget)
      : l10n.intakeSummaryRated(
          scores.severity!,
          scores.startLevel,
          scores.weeklyTarget,
        );
  final extra = [
    if (scores.needsReferral) l10n.intakeSummaryReferral,
    if (scores.highDistress) l10n.intakeSummaryDistress,
  ];
  return cleanIntakeSummary([base, ...extra].join(' '));
}
