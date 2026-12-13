import 'dart:convert';

import 'package:soz_pratik/features/journey/journey.dart';

Map<String, String> t(String text) => {'tr': '$text (tr)', 'en': '$text (en)'};

/// Valid `params` for every exercise kind, for parser and player tests.
final Map<ExerciseKind, Map<String, Object?>> fixtureParams = {
  ExerciseKind.learn: {
    'cards': [
      {'title': t('Card'), 'body': t('Body')},
      {'title': t('Card 2'), 'body': t('Body 2')},
    ],
    'quiz': [
      {
        'question': t('Question'),
        'options': [t('Wrong'), t('Right')],
        'answer': 1,
        'explanation': t('Because'),
      },
    ],
  },
  ExerciseKind.selfRating: {'prompt': t('Rate'), 'record': false},
  ExerciseKind.breathing: {
    'inhale': 2,
    'hold': 1,
    'exhale': 3,
    'rest': 0,
    'rounds': 2,
    'voicing': {'tr': 'sss', 'en': 'sss'},
  },
  ExerciseKind.guided: {
    'steps': [
      {'text': t('Relax jaw'), 'seconds': 3},
      {'text': t('Relax lips'), 'seconds': 4},
    ],
  },
  ExerciseKind.onset: {
    'mode': 'vowel',
    'items': [t('anne'), t('elma'), t('oda'), t('uçak')],
    'repetitions': 1,
  },
  ExerciseKind.pacing: {
    'style': 'stretch',
    'syllablesPerMinute': 60,
    'items': [
      {'tr': 'a·ra·ba', 'en': 'ba·na·na'},
      {'tr': 'top', 'en': 'ball'},
      {'tr': 'kır·mı·zı top', 'en': 'red ball'},
    ],
  },
  ExerciseKind.phrasing: {
    'text': {
      'tr': 'Sabah | erkenden | çıktık',
      'en': 'In the morning | we left',
    },
    'pauseMs': 800,
  },
  ExerciseKind.reading: {
    'text': t('A short passage.'),
    'record': true,
    'focus': t('Easy onset'),
  },
  ExerciseKind.picture: {
    'image': 'assets/images/scenes/park-picnic.webp',
    'alt': t('A picnic in a park'),
    'prompts': [t('Who is there?'), t('What happens next?')],
    'minSeconds': 30,
    'aiFeedback': true,
  },
  ExerciseKind.video: {
    'technique': 'easyOnset',
    'segments': [
      {'caption': t('Breathe in'), 'action': 'inhale', 'ms': 1200},
      {'caption': t('Start softly'), 'action': 'softStart', 'ms': 1500},
      {'caption': t('Keep going'), 'action': 'voiceOn', 'ms': 1500},
    ],
    'tryItems': [t('anne')],
  },
  ExerciseKind.technique: {
    'steps': [t('Finish the word'), t('Pause'), t('Say it again gently')],
    'items': [t('bardak'), t('kapı')],
    'record': true,
  },
  ExerciseKind.ladder: {
    'suggestions': [
      t('Read alone'),
      t('Call a friend'),
      t('Order coffee'),
      t('Ask directions'),
    ],
    'minSteps': 3,
  },
  ExerciseKind.thoughtRecord: {
    'example': {
      'situation': t('Ordering coffee'),
      'thought': t('They will laugh'),
      'balanced': t('Most people wait patiently'),
    },
  },
  ExerciseKind.roleplay: {
    'scenario': 'cafe',
    'goal': t('Order a drink'),
    'opening': t('Hi! What can I get you?'),
    'turns': 3,
    'focus': t('Easy onset on the first word'),
  },
};

Map<String, Object?> fixtureExerciseJson(ExerciseKind kind, {String? id}) => {
  'id': id ?? 'x-${kind.name.toLowerCase()}',
  'kind': kind.name,
  'title': t(kind.name),
  'goal': t('Goal'),
  'minutes': 2,
  'xp': 10,
  'instructions': [t('Do it')],
  'sources': ['src'],
  'params': fixtureParams[kind],
};

const fixtureSources = {
  'sources': [
    {
      'id': 'src',
      'title': 'Source',
      'publisher': 'Publisher',
      'url': 'https://example.org/source',
      'language': 'en',
      'type': 'guideline',
    },
  ],
};

/// Builds index + files for [levels] levels in one galaxy; each level holds
/// the given exercise kinds (defaults to two learn cards).
({String index, Map<String, String> files}) fixtureJourneyFiles({
  List<List<ExerciseKind>> levels = const [
    [ExerciseKind.learn, ExerciseKind.selfRating],
    [ExerciseKind.breathing, ExerciseKind.guided],
  ],
}) {
  final galaxy = {
    'id': 'test-galaxy',
    'number': 1,
    'palette': 'sky',
    'title': t('Galaxy'),
    'subtitle': t('Subtitle'),
    'goal': t('Goal'),
    'levels': [
      for (final (index, kinds) in levels.indexed)
        {
          'id': 'lv${index + 1}',
          'number': index + 1,
          'title': t('Level ${index + 1}'),
          'summary': t('Summary'),
          'planet': {'palette': 'mint', 'style': 'ringed'},
          'exercises': [
            for (final (n, kind) in kinds.indexed)
              fixtureExerciseJson(kind, id: 'lv${index + 1}-e$n'),
          ],
        },
    ],
  };
  return (
    index: jsonEncode({
      'schemaVersion': 1,
      'sources': 'sources.json',
      'galaxies': ['g.json'],
    }),
    files: {
      'sources.json': jsonEncode(fixtureSources),
      'g.json': jsonEncode(galaxy),
    },
  );
}

JourneyCatalog fixtureCatalog({List<List<ExerciseKind>>? levels}) {
  final files = levels == null
      ? fixtureJourneyFiles()
      : fixtureJourneyFiles(levels: levels);
  return JourneyParser.parse(index: files.index, files: files.files);
}

/// A parsed exercise of [kind] with its level, ready to hand to a player.
({JourneyExercise exercise, JourneyLevel level}) fixtureExercise(
  ExerciseKind kind,
) {
  final catalog = fixtureCatalog(
    levels: [
      [kind, ExerciseKind.learn],
    ],
  );
  final level = catalog.levels.single;
  return (exercise: level.exercises.first, level: level);
}
