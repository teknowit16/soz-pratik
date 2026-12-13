import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/core/l10n/localized_text.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import 'support/journey_fixture.dart';

void main() {
  test('every exercise kind parses into its typed spec', () {
    const kinds = ExerciseKind.values;
    final catalog = fixtureCatalog(
      levels: [
        for (var i = 0; i < kinds.length; i += 2)
          kinds.sublist(i, (i + 2).clamp(0, kinds.length)),
      ],
    );
    expect([for (final e in catalog.exercises) e.kind], kinds);
    for (final level in catalog.levels) {
      for (final exercise in level.exercises) {
        expect(exercise.levelId, level.id);
        expect(catalog.levelOf(exercise), level);
      }
    }
    final pacing = catalog.exercises
        .map((e) => e.spec)
        .whereType<PacingSpec>()
        .single;
    expect(PacingSpec.syllables(pacing.items.last.tr), [
      ['kır', 'mı', 'zı'],
      ['top'],
    ]);
    expect(pacing.syllableDuration, const Duration(seconds: 1));
    final phrasing = catalog.exercises
        .map((e) => e.spec)
        .whereType<PhrasingSpec>()
        .single;
    expect(PhrasingSpec.phrases(phrasing.text.tr), [
      'Sabah',
      'erkenden',
      'çıktık',
    ]);
  });

  test('levels are numbered across galaxies and lookups resolve', () {
    final catalog = fixtureCatalog();
    expect([for (final l in catalog.levels) l.number], [1, 2]);
    expect(catalog.galaxyOf(catalog.levels.last).id, 'test-galaxy');
    expect(
      catalog.sourcesOf(catalog.levels.first.exercises.first).single.id,
      'src',
    );
    expect(catalog.level('lv2')?.minutes, 4);
  });

  group('rejects invalid content with a precise path', () {
    ContentFormatException parseError(
      void Function(Map<String, Object?> galaxy) mutate,
    ) {
      final files = fixtureJourneyFiles();
      final galaxy = jsonDecode(files.files['g.json']!) as Map<String, Object?>;
      mutate(galaxy);
      try {
        JourneyParser.parse(
          index: files.index,
          files: {...files.files, 'g.json': jsonEncode(galaxy)},
        );
      } on ContentFormatException catch (error) {
        return error;
      }
      fail('expected ContentFormatException');
    }

    Map<String, Object?> firstExercise(Map<String, Object?> galaxy) =>
        (((galaxy['levels']! as List).first as Map)['exercises']! as List).first
            as Map<String, Object?>;

    test('unknown keys', () {
      final error = parseError((g) => firstExercise(g)['colour'] = 'red');
      expect(error.path, 'g.json.levels[0].exercises[0].colour');
    });

    test('duplicate ids', () {
      final error = parseError((g) {
        final level = (g['levels']! as List).last as Map;
        ((level['exercises']! as List).first as Map)['id'] = 'lv1-e0';
      });
      expect(error.message, contains('duplicate id'));
    });

    test('unknown source', () {
      final error = parseError((g) => firstExercise(g)['sources'] = ['nope']);
      expect(error.path, endsWith('sources[0]'));
    });

    test('missing translation', () {
      final error = parseError(
        (g) => firstExercise(g)['title'] = {'tr': 'Yalnız Türkçe'},
      );
      expect(error.path, endsWith('title.en'));
    });

    test('non-consecutive level numbers', () {
      final error = parseError(
        (g) => ((g['levels']! as List).last as Map)['number'] = 5,
      );
      expect(error.message, contains('consecutive'));
    });

    test('quiz answer out of range', () {
      final error = parseError((g) {
        final quiz =
            ((firstExercise(g)['params']! as Map)['quiz']! as List).first
                as Map;
        quiz['answer'] = 7;
      });
      expect(error.path, endsWith('quiz[0].answer'));
    });

    test('pacing items without syllable marks', () {
      final files = fixtureJourneyFiles(
        levels: [
          [ExerciseKind.pacing, ExerciseKind.learn],
        ],
      );
      final galaxy = jsonDecode(files.files['g.json']!) as Map<String, Object?>;
      final params = firstExercise(galaxy)['params']! as Map;
      params['items'] = [
        {'tr': 'top', 'en': 'ball'},
        {'tr': 'el', 'en': 'hand'},
        {'tr': 'su', 'en': 'sea'},
      ];
      expect(
        () => JourneyParser.parse(
          index: files.index,
          files: {...files.files, 'g.json': jsonEncode(galaxy)},
        ),
        throwsA(
          isA<ContentFormatException>().having(
            (e) => e.message,
            'message',
            contains('·'),
          ),
        ),
      );
    });

    test('unsafe source URLs', () {
      final files = fixtureJourneyFiles();
      final sources = jsonDecode(jsonEncode(fixtureSources)) as Map;
      ((sources['sources']! as List).first as Map)['url'] =
          'http://example.org';
      expect(
        () => JourneyParser.parse(
          index: files.index,
          files: {...files.files, 'sources.json': jsonEncode(sources)},
        ),
        throwsA(isA<ContentFormatException>()),
      );
    });
  });
}
