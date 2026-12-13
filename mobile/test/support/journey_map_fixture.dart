import 'dart:convert';

import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import 'journey_fixture.dart';

const _palettes = ['sky', 'mint', 'sun', 'coral', 'violet', 'teal'];
const _styles = PlanetStyle.values;

/// A multi-galaxy catalog: [galaxies] lists, per galaxy, how many levels it
/// has; every level holds [exercisesPerLevel] learn/guided exercises. Level
/// and exercise ids follow `lv<N>` and `lv<N>-e<i>` across the journey.
JourneyCatalog mapFixtureCatalog({
  List<int> galaxies = const [3, 2],
  int exercisesPerLevel = 2,
  String Function(int number)? title,
}) {
  var number = 1;
  final files = <String, String>{'sources.json': jsonEncode(fixtureSources)};
  final names = <String>[];
  for (final (index, count) in galaxies.indexed) {
    final name = 'g${index + 1}.json';
    names.add(name);
    final levels = <Map<String, Object?>>[];
    for (var i = 0; i < count; i++, number++) {
      levels.add({
        'id': 'lv$number',
        'number': number,
        'title': t(title?.call(number) ?? 'Level $number'),
        'summary': t('Summary $number'),
        'planet': {
          'palette': _palettes[(index + i) % _palettes.length],
          'style': _styles[(number - 1) % _styles.length].name,
        },
        'exercises': [
          for (var e = 0; e < exercisesPerLevel; e++)
            fixtureExerciseJson(
              e.isEven ? ExerciseKind.learn : ExerciseKind.guided,
              id: 'lv$number-e$e',
            ),
        ],
      });
    }
    files[name] = jsonEncode({
      'id': 'galaxy-${index + 1}',
      'number': index + 1,
      'palette': _palettes[index % _palettes.length],
      'title': t('Galaxy ${index + 1}'),
      'subtitle': t('Subtitle ${index + 1}'),
      'goal': t('Goal ${index + 1}'),
      'levels': levels,
    });
  }
  return JourneyParser.parse(
    index: jsonEncode({
      'schemaVersion': 1,
      'sources': 'sources.json',
      'galaxies': names,
    }),
    files: files,
  );
}

/// Exercise counts completing the first [levels] levels [passes] times each.
Map<String, int> countsCompleting(
  JourneyCatalog catalog,
  int levels, {
  int passes = 1,
}) => {
  for (final level in catalog.levels.take(levels))
    for (final exercise in level.exercises) exercise.id: passes,
};

/// In-memory progress store for widget tests.
final class FakeProgressRepository implements ProgressRepository {
  FakeProgressRepository([List<PracticeEntry> entries = const []])
    : _progress = PracticeProgress(entries: entries, weeklyTarget: 70);

  PracticeProgress _progress;
  PracticeProgress get progress => _progress;

  @override
  Future<PracticeProgress> load() async => _progress;

  @override
  Future<PracticeProgress> add(PracticeEntry entry) async =>
      _progress = PracticeProgress(
        entries: [entry, ..._progress.entries],
        weeklyTarget: _progress.weeklyTarget,
      );

  @override
  Future<PracticeProgress> setWeeklyTarget(int minutes) async => _progress =
      PracticeProgress(entries: _progress.entries, weeklyTarget: minutes);
}

/// Entries recording each exercise in [counts] that many times on [day].
List<PracticeEntry> entriesFor(
  JourneyCatalog catalog,
  Map<String, int> counts, {
  required DateTime day,
  int minutes = 3,
}) => [
  for (final MapEntry(key: id, value: times) in counts.entries)
    for (var i = 0; i < times; i++)
      PracticeEntry(
        kind: PracticeKind.exercise,
        activityId: id,
        levelId: catalog.exercise(id)!.levelId,
        minutes: minutes,
        xp: catalog.exercise(id)!.xp,
        completedAt: day,
      ),
];
