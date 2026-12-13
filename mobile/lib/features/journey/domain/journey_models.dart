import 'package:flutter/foundation.dart';
import 'package:soz_pratik/core/l10n/localized_text.dart';

import 'exercise_spec.dart';

enum SourceType { guideline, research, organization, clinic, article }

/// A reference behind one or more exercises. Titles stay in the language the
/// source was published in.
@immutable
final class SourceRef {
  const SourceRef({
    required this.id,
    required this.title,
    required this.publisher,
    required this.url,
    required this.language,
    required this.type,
  });

  final String id;
  final String title;
  final String publisher;
  final Uri url;
  final String language;
  final SourceType type;
}

enum PlanetStyle { rocky, gas, ringed, ice, lava, ocean, crystal }

@immutable
final class PlanetLook {
  const PlanetLook({required this.palette, required this.style});

  /// A `PlanetPalette` name from the theme.
  final String palette;
  final PlanetStyle style;
}

@immutable
final class JourneyExercise {
  JourneyExercise({
    required this.id,
    required this.levelId,
    required this.title,
    required this.goal,
    required this.minutes,
    required this.xp,
    required List<LocalizedText> instructions,
    required List<String> sourceIds,
    required this.spec,
    this.caution,
  }) : instructions = List.unmodifiable(instructions),
       sourceIds = List.unmodifiable(sourceIds);

  final String id;
  final String levelId;
  final LocalizedText title;

  /// Why this exercise matters, in one sentence.
  final LocalizedText goal;
  final int minutes;
  final int xp;
  final List<LocalizedText> instructions;
  final List<String> sourceIds;
  final ExerciseSpec spec;

  /// Safety note shown before starting (e.g. stop if dizzy).
  final LocalizedText? caution;

  ExerciseKind get kind => spec.kind;
}

@immutable
final class JourneyLevel {
  JourneyLevel({
    required this.id,
    required this.galaxyId,
    required this.number,
    required this.title,
    required this.summary,
    required this.planet,
    required List<JourneyExercise> exercises,
  }) : exercises = List.unmodifiable(exercises);

  final String id;
  final String galaxyId;

  /// 1-based position across the whole journey.
  final int number;
  final LocalizedText title;
  final LocalizedText summary;
  final PlanetLook planet;
  final List<JourneyExercise> exercises;

  int get minutes => exercises.fold(0, (sum, e) => sum + e.minutes);
  int get xp => exercises.fold(0, (sum, e) => sum + e.xp);
}

@immutable
final class JourneyGalaxy {
  JourneyGalaxy({
    required this.id,
    required this.number,
    required this.palette,
    required this.title,
    required this.subtitle,
    required this.goal,
    required List<JourneyLevel> levels,
  }) : levels = List.unmodifiable(levels);

  final String id;
  final int number;

  /// A `PlanetPalette` name from the theme.
  final String palette;
  final LocalizedText title;
  final LocalizedText subtitle;
  final LocalizedText goal;
  final List<JourneyLevel> levels;
}

/// The validated, read-only curriculum: galaxies → levels → exercises.
final class JourneyCatalog {
  JourneyCatalog({
    required List<JourneyGalaxy> galaxies,
    required Map<String, SourceRef> sources,
  }) : galaxies = List.unmodifiable(galaxies),
       sources = Map.unmodifiable(sources),
       levels = List.unmodifiable([for (final g in galaxies) ...g.levels]) {
    for (final galaxy in galaxies) {
      _galaxies[galaxy.id] = galaxy;
      for (final level in galaxy.levels) {
        _levels[level.id] = level;
        for (final exercise in level.exercises) {
          _exercises[exercise.id] = exercise;
        }
      }
    }
  }

  final List<JourneyGalaxy> galaxies;
  final Map<String, SourceRef> sources;

  /// All levels in journey order.
  final List<JourneyLevel> levels;

  final _galaxies = <String, JourneyGalaxy>{};
  final _levels = <String, JourneyLevel>{};
  final _exercises = <String, JourneyExercise>{};

  JourneyGalaxy? galaxy(String id) => _galaxies[id];
  JourneyLevel? level(String id) => _levels[id];
  JourneyExercise? exercise(String id) => _exercises[id];

  JourneyGalaxy galaxyOf(JourneyLevel level) => _galaxies[level.galaxyId]!;
  JourneyLevel levelOf(JourneyExercise exercise) => _levels[exercise.levelId]!;

  List<SourceRef> sourcesOf(JourneyExercise exercise) => [
    for (final id in exercise.sourceIds) sources[id]!,
  ];

  Iterable<JourneyExercise> get exercises => _exercises.values;
}
