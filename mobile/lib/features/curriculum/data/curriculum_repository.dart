import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/curriculum_models.dart';
import '../domain/exercise_model.dart';

final class CurriculumRepository {
  const CurriculumRepository(this.bundle);

  static const assetPath = 'assets/curriculum.json';
  final AssetBundle bundle;

  Future<List<TrackModel>> load() async =>
      parse(await bundle.loadString(assetPath));

  static List<TrackModel> parse(String json) {
    final root = _JsonObject(jsonDecode(json), 'curriculum');
    final lessonIds = <String>{};
    final exerciseIds = <String>{};

    return List.unmodifiable(
      root
          .objects('tracks')
          .map(
            (track) => TrackModel(
              id: track.text('id'),
              title: track.text('title'),
              units: track
                  .objects('units')
                  .map(
                    (unit) => UnitModel(
                      id: unit.text('id'),
                      title: unit.text('title'),
                      lessons: unit
                          .objects('lessons')
                          .map(
                            (lesson) => LessonModel(
                              id: lesson.uniqueId(lessonIds),
                              title: lesson.text('title'),
                              description: lesson.text('description'),
                              focus: lesson.text('focus'),
                              minutes: lesson.positiveInt('minutes'),
                              startsCompleted: lesson.optionalBool(
                                'startsCompleted',
                              ),
                              exercises: lesson
                                  .objects('exercises')
                                  .map(
                                    (exercise) =>
                                        _exercise(exercise, exerciseIds),
                                  )
                                  .toList(),
                            ),
                          )
                          .toList(),
                    ),
                  )
                  .toList(),
            ),
          ),
    );
  }

  static ExerciseModel _exercise(_JsonObject exercise, Set<String> ids) {
    final parameters = exercise.object('parameters');
    return ExerciseModel(
      id: exercise.uniqueId(ids),
      title: exercise.text('title'),
      description: exercise.text('description'),
      parameters: switch (exercise.text('type')) {
        'breathing' => BreathingParameters(
          inhaleSeconds: parameters.positiveInt('inhaleSeconds'),
          holdSeconds: parameters.positiveInt('holdSeconds'),
          exhaleSeconds: parameters.positiveInt('exhaleSeconds'),
          rounds: parameters.positiveInt('rounds'),
        ),
        'reading' => ReadingParameters(text: parameters.text('text')),
        'speech' => SpeechParameters(prompt: parameters.text('prompt')),
        final value => throw FormatException(
          '${exercise.path}: unknown type $value',
        ),
      },
    );
  }
}

final class _JsonObject {
  _JsonObject(Object? value, this.path)
    : _values = switch (value) {
        final Map<String, Object?> values => values,
        _ => throw FormatException('$path must be an object'),
      };

  final String path;
  final Map<String, Object?> _values;

  String text(String key) => switch (_values[key]) {
    final String value when value.trim().isNotEmpty => value,
    _ => throw FormatException('$path.$key must be nonempty text'),
  };

  int positiveInt(String key) => switch (_values[key]) {
    final int value when value > 0 => value,
    _ => throw FormatException('$path.$key must be a positive integer'),
  };

  bool optionalBool(String key) => switch (_values[key]) {
    final bool value => value,
    null => false,
    _ => throw FormatException('$path.$key must be a boolean'),
  };

  String uniqueId(Set<String> ids) {
    final id = text('id');
    if (!ids.add(id)) throw FormatException('$path.id is duplicated: $id');
    return id;
  }

  _JsonObject object(String key) => _JsonObject(_values[key], '$path.$key');

  Iterable<_JsonObject> objects(String key) => switch (_values[key]) {
    final List<Object?> values when values.isNotEmpty => values.indexed.map(
      (entry) => _JsonObject(entry.$2, '$path.$key[${entry.$1}]'),
    ),
    _ => throw FormatException('$path.$key must be a nonempty array'),
  };
}
