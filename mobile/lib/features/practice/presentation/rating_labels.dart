import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/journey/journey.dart';

/// Anchor label of one Camperdown 0–8 score.
String ratingLabel(AppLocalizations l10n, int score) =>
    switch (score.clamp(SelfRatingSpec.minScore, SelfRatingSpec.maxScore)) {
      0 => l10n.practiceRating0,
      1 => l10n.practiceRating1,
      2 => l10n.practiceRating2,
      3 => l10n.practiceRating3,
      4 => l10n.practiceRating4,
      5 => l10n.practiceRating5,
      6 => l10n.practiceRating6,
      7 => l10n.practiceRating7,
      _ => l10n.practiceRating8,
    };
