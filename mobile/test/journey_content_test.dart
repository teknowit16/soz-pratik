import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/journey/journey.dart';

/// Validates the real bundled curriculum against the schema and against the
/// syllabus in docs/curriculum.md.
void main() {
  final directory = Directory(JourneyRepository.directory);
  late JourneyCatalog catalog;

  setUpAll(() {
    final index = File('${directory.path}/${JourneyRepository.indexFile}')
        .readAsStringSync();
    final decoded = jsonDecode(index) as Map<String, Object?>;
    final names = [
      decoded['sources']! as String,
      ...(decoded['galaxies']! as List).cast<String>(),
    ];
    catalog = JourneyParser.parse(
      index: index,
      files: {
        for (final name in names)
          name: File('${directory.path}/$name').readAsStringSync(),
      },
    );
  });

  test('curriculum parses and galaxies are numbered in order', () {
    expect(catalog.galaxies, isNotEmpty);
    for (final (index, galaxy) in catalog.galaxies.indexed) {
      expect(galaxy.number, index + 1);
    }
  });

  test('every picture exercise points at a bundled image', () {
    for (final exercise in catalog.exercises) {
      final spec = exercise.spec;
      if (spec is PictureSpec) {
        expect(
          File(spec.image).existsSync(),
          isTrue,
          reason: '${exercise.id} uses missing ${spec.image}',
        );
      }
    }
  });

  test('exercise ids match the syllabus for every bundled level', () {
    final syllabus = File('docs/curriculum.md').readAsStringSync();
    final documented = <String, Set<String>>{};
    for (final match in RegExp(
      r'`(l(\d\d)-[a-z0-9-]+)`',
    ).allMatches(syllabus)) {
      documented
          .putIfAbsent('l${match.group(2)}', () => {})
          .add(match.group(1)!);
    }
    for (final level in catalog.levels) {
      expect(
        {for (final e in level.exercises) e.id},
        documented[level.id],
        reason: 'level ${level.id} differs from docs/curriculum.md',
      );
    }
  });

  test('translations differ and sources are used', () {
    final used = <String>{};
    for (final exercise in catalog.exercises) {
      used.addAll(exercise.sourceIds);
      expect(
        exercise.title.tr == exercise.title.en &&
            exercise.title.tr.contains(RegExp('[a-z]{4,}')),
        isFalse,
        reason: '${exercise.id} title looks untranslated',
      );
    }
    expect(used, isNotEmpty);
  });
}
