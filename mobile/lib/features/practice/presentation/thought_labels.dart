import 'package:soz_pratik/core/l10n/l10n.dart';

import '../domain/thought_record.dart';

String thoughtFeelingLabel(AppLocalizations l10n, ThoughtFeeling feeling) =>
    switch (feeling) {
      ThoughtFeeling.anxious => l10n.practiceFeelingAnxious,
      ThoughtFeeling.embarrassed => l10n.practiceFeelingEmbarrassed,
      ThoughtFeeling.frustrated => l10n.practiceFeelingFrustrated,
      ThoughtFeeling.sad => l10n.practiceFeelingSad,
      ThoughtFeeling.angry => l10n.practiceFeelingAngry,
      ThoughtFeeling.tense => l10n.practiceFeelingTense,
    };
