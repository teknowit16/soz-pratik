import 'package:flutter/foundation.dart';

import '../../domain/journey_models.dart';
import '../../domain/journey_progress.dart';

/// What changed when an exercise run finished a level or earned it a star.
@immutable
final class LevelCelebration {
  const LevelCelebration({
    required this.level,
    required this.starsBefore,
    required this.starsAfter,
    required this.xpGained,
    this.unlockedLevel,
    this.unlockedGalaxy,
    this.journeyCompleted = false,
  }) : assert(starsAfter > starsBefore),
       assert(xpGained >= 0);

  final JourneyLevel level;
  final int starsBefore;
  final int starsAfter;
  final int xpGained;

  /// The next level, when this run opened it.
  final JourneyLevel? unlockedLevel;

  /// The galaxy of [unlockedLevel], when that level is the first of a new
  /// galaxy.
  final JourneyGalaxy? unlockedGalaxy;

  /// Whether this run finished the last open level of the journey.
  final bool journeyCompleted;

  bool get isFirstCompletion => starsBefore == 0;

  /// Where the map should scroll once the celebration is dismissed.
  JourneyLevel get focusLevel => unlockedLevel ?? level;

  /// Compares journey state around one exercise run on [level]. Returns
  /// `null` unless the level became completed or gained a star.
  static LevelCelebration? between(
    JourneyProgress before,
    JourneyProgress after, {
    required JourneyLevel level,
    int xpGained = 0,
  }) {
    final was = before.of(level);
    final now = after.of(level);
    if (now.status != LevelStatus.completed) return null;
    final starsBefore = was.status == LevelStatus.completed ? was.stars : 0;
    if (now.stars <= starsBefore) return null;

    JourneyLevel? unlocked;
    for (final candidate in after.catalog.levels) {
      if (!before.of(candidate).isPlayable && after.of(candidate).isPlayable) {
        unlocked = candidate;
        break;
      }
    }
    final unlockedGalaxy =
        unlocked != null && unlocked.galaxyId != level.galaxyId
        ? after.catalog.galaxyOf(unlocked)
        : null;
    return LevelCelebration(
      level: level,
      starsBefore: starsBefore,
      starsAfter: now.stars,
      xpGained: xpGained < 0 ? 0 : xpGained,
      unlockedLevel: unlocked,
      unlockedGalaxy: unlockedGalaxy,
      journeyCompleted:
          before.currentLevel != null && after.currentLevel == null,
    );
  }
}
