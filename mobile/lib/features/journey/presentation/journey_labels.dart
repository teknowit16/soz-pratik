import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../domain/exercise_spec.dart';
import '../domain/journey_progress.dart';

/// Stars a level can hold.
const int journeyMaxStars = 3;

/// Icon and colour identity of an exercise kind. Colours reuse the planet
/// palettes so lists feel part of the same universe; the icon uses the dark
/// shade for contrast on light surfaces.
@immutable
final class KindStyle {
  const KindStyle(this.icon, this.palette);

  final IconData icon;
  final PlanetPalette palette;

  Color get foreground => palette.dark;
  Color get background => palette.light.withValues(alpha: 0.4);
}

KindStyle kindStyle(ExerciseKind kind) => switch (kind) {
  ExerciseKind.learn => const KindStyle(
    Icons.menu_book_rounded,
    PlanetPalette.sky,
  ),
  ExerciseKind.selfRating => const KindStyle(
    Icons.speed_rounded,
    PlanetPalette.violet,
  ),
  ExerciseKind.breathing => const KindStyle(
    Icons.air_rounded,
    PlanetPalette.teal,
  ),
  ExerciseKind.guided => const KindStyle(
    Icons.self_improvement_rounded,
    PlanetPalette.mint,
  ),
  ExerciseKind.onset => const KindStyle(Icons.mic_rounded, PlanetPalette.coral),
  ExerciseKind.pacing => const KindStyle(
    Icons.graphic_eq_rounded,
    PlanetPalette.orange,
  ),
  ExerciseKind.phrasing => const KindStyle(
    Icons.pause_circle_rounded,
    PlanetPalette.pink,
  ),
  ExerciseKind.reading => const KindStyle(
    Icons.auto_stories_rounded,
    PlanetPalette.violet,
  ),
  ExerciseKind.picture => const KindStyle(
    Icons.image_rounded,
    PlanetPalette.lime,
  ),
  ExerciseKind.video => const KindStyle(
    Icons.play_circle_rounded,
    PlanetPalette.sky,
  ),
  ExerciseKind.technique => const KindStyle(
    Icons.handyman_rounded,
    PlanetPalette.coral,
  ),
  ExerciseKind.ladder => const KindStyle(
    Icons.stairs_rounded,
    PlanetPalette.orange,
  ),
  ExerciseKind.thoughtRecord => const KindStyle(
    Icons.edit_note_rounded,
    PlanetPalette.pink,
  ),
  ExerciseKind.roleplay => const KindStyle(
    Icons.forum_rounded,
    PlanetPalette.teal,
  ),
};

String kindLabel(AppLocalizations l10n, ExerciseKind kind) => switch (kind) {
  ExerciseKind.learn => l10n.journeyKindLearn,
  ExerciseKind.selfRating => l10n.journeyKindSelfRating,
  ExerciseKind.breathing => l10n.journeyKindBreathing,
  ExerciseKind.guided => l10n.journeyKindGuided,
  ExerciseKind.onset => l10n.journeyKindOnset,
  ExerciseKind.pacing => l10n.journeyKindPacing,
  ExerciseKind.phrasing => l10n.journeyKindPhrasing,
  ExerciseKind.reading => l10n.journeyKindReading,
  ExerciseKind.picture => l10n.journeyKindPicture,
  ExerciseKind.video => l10n.journeyKindVideo,
  ExerciseKind.technique => l10n.journeyKindTechnique,
  ExerciseKind.ladder => l10n.journeyKindLadder,
  ExerciseKind.thoughtRecord => l10n.journeyKindThoughtRecord,
  ExerciseKind.roleplay => l10n.journeyKindRoleplay,
};

/// Spoken status of a level, e.g. "completed, 2 of 3 stars".
String levelStatusLabel(AppLocalizations l10n, LevelProgress progress) =>
    switch (progress.status) {
      LevelStatus.locked => l10n.journeyStatusLocked,
      LevelStatus.available => l10n.journeyStatusAvailable,
      LevelStatus.inProgress => l10n.journeyStatusInProgress(
        progress.completedExercises,
        progress.totalExercises,
      ),
      LevelStatus.completed => l10n.journeyStatusCompleted(
        progress.stars,
        journeyMaxStars,
      ),
    };
