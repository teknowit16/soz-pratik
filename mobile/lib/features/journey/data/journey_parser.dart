import 'dart:convert';

import 'package:soz_pratik/core/l10n/localized_text.dart';

import '../domain/exercise_spec.dart';
import '../domain/journey_models.dart';

/// Parses and validates the bundled curriculum. Any schema violation throws a
/// [ContentFormatException] naming the offending JSON path, so broken content
/// fails tests instead of reaching users.
final class JourneyParser {
  static const schemaVersion = 1;
  static final _idPattern = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$');
  static const _paletteNames = {
    'sky',
    'mint',
    'sun',
    'orange',
    'coral',
    'pink',
    'violet',
    'teal',
    'lime',
  };

  /// [index] is `journey.json`; [files] maps each listed file name to its
  /// JSON text (galaxies plus the sources file).
  static JourneyCatalog parse({
    required String index,
    required Map<String, String> files,
  }) {
    final root = _Json.decode(index, 'journey.json');
    root.allowOnly(const {'schemaVersion', 'sources', 'galaxies'});
    if (root.integer('schemaVersion', min: 1, max: 99) != schemaVersion) {
      throw ContentFormatException(
        'journey.json.schemaVersion',
        'expected $schemaVersion',
      );
    }

    String fileText(String name, String path) {
      final text = files[name];
      if (text == null) throw ContentFormatException(path, 'missing $name');
      return text;
    }

    final sourcesName = root.string('sources');
    final sources = _sources(
      _Json.decode(fileText(sourcesName, 'journey.json.sources'), sourcesName),
    );

    final ids = <String>{};
    var nextLevel = 1;
    final galaxies = <JourneyGalaxy>[];
    for (final (index, name) in root.strings('galaxies', min: 1).indexed) {
      final json = _Json.decode(
        fileText(name, 'journey.json.galaxies[$index]'),
        name,
      );
      final galaxy = _galaxy(json, index + 1, nextLevel, ids, sources);
      nextLevel += galaxy.levels.length;
      galaxies.add(galaxy);
    }
    return JourneyCatalog(galaxies: galaxies, sources: sources);
  }

  static Map<String, SourceRef> _sources(_Json root) {
    root.allowOnly(const {'sources'});
    final result = <String, SourceRef>{};
    for (final json in root.objects('sources', min: 1)) {
      json.allowOnly(const {
        'id',
        'title',
        'publisher',
        'url',
        'language',
        'type',
      });
      final id = json.id('id');
      if (result.containsKey(id)) json.fail('id', 'duplicate source "$id"');
      final url = Uri.tryParse(json.string('url'));
      if (url == null || url.scheme != 'https' || url.host.isEmpty) {
        json.fail('url', 'expected an https URL');
      }
      final language = json.string('language');
      if (language != 'tr' && language != 'en') {
        json.fail('language', 'expected "tr" or "en"');
      }
      result[id] = SourceRef(
        id: id,
        title: json.string('title'),
        publisher: json.string('publisher'),
        url: url,
        language: language,
        type: json.enumValue('type', SourceType.values),
      );
    }
    return result;
  }

  static JourneyGalaxy _galaxy(
    _Json json,
    int expectedNumber,
    int firstLevel,
    Set<String> ids,
    Map<String, SourceRef> sources,
  ) {
    json.allowOnly(const {
      'id',
      'number',
      'palette',
      'title',
      'subtitle',
      'goal',
      'levels',
    });
    final id = json.uniqueId('id', ids);
    if (json.integer('number', min: 1, max: 99) != expectedNumber) {
      json.fail('number', 'expected $expectedNumber (file order)');
    }
    final levels = <JourneyLevel>[];
    for (final (index, level)
        in json.objects('levels', min: 1, max: 8).indexed) {
      levels.add(_level(level, id, firstLevel + index, ids, sources));
    }
    return JourneyGalaxy(
      id: id,
      number: expectedNumber,
      palette: json.palette('palette'),
      title: json.text('title'),
      subtitle: json.text('subtitle'),
      goal: json.text('goal'),
      levels: levels,
    );
  }

  static JourneyLevel _level(
    _Json json,
    String galaxyId,
    int expectedNumber,
    Set<String> ids,
    Map<String, SourceRef> sources,
  ) {
    json.allowOnly(const {
      'id',
      'number',
      'title',
      'summary',
      'planet',
      'exercises',
    });
    final id = json.uniqueId('id', ids);
    if (json.integer('number', min: 1, max: 999) != expectedNumber) {
      json.fail('number', 'expected $expectedNumber (levels are consecutive)');
    }
    final planet = json.object('planet')..allowOnly(const {'palette', 'style'});
    return JourneyLevel(
      id: id,
      galaxyId: galaxyId,
      number: expectedNumber,
      title: json.text('title'),
      summary: json.text('summary'),
      planet: PlanetLook(
        palette: planet.palette('palette'),
        style: planet.enumValue('style', PlanetStyle.values),
      ),
      exercises: [
        for (final exercise in json.objects('exercises', min: 2, max: 6))
          _exercise(exercise, id, ids, sources),
      ],
    );
  }

  static JourneyExercise _exercise(
    _Json json,
    String levelId,
    Set<String> ids,
    Map<String, SourceRef> sources,
  ) {
    json.allowOnly(const {
      'id',
      'kind',
      'title',
      'goal',
      'minutes',
      'xp',
      'instructions',
      'sources',
      'caution',
      'params',
    });
    final id = json.uniqueId('id', ids);
    final sourceIds = json.strings('sources', min: 1, max: 6);
    for (final (index, sourceId) in sourceIds.indexed) {
      if (!sources.containsKey(sourceId)) {
        json.fail('sources[$index]', 'unknown source "$sourceId"');
      }
    }
    final kind = json.enumValue('kind', ExerciseKind.values);
    return JourneyExercise(
      id: id,
      levelId: levelId,
      title: json.text('title'),
      goal: json.text('goal'),
      minutes: json.integer('minutes', min: 1, max: 20),
      xp: json.integer('xp', min: 5, max: 50),
      instructions: json.texts('instructions', min: 1, max: 8),
      sourceIds: sourceIds,
      caution: json.optionalText('caution'),
      spec: _spec(kind, json.object('params')),
    );
  }

  static ExerciseSpec _spec(ExerciseKind kind, _Json p) {
    switch (kind) {
      case ExerciseKind.learn:
        p.allowOnly(const {'cards', 'quiz'});
        return LearnSpec(
          cards: [
            for (final card in p.objects('cards', min: 1, max: 8))
              (card..allowOnly(const {'title', 'body'})).let(
                (c) => LearnCard(title: c.text('title'), body: c.text('body')),
              ),
          ],
          quiz: [
            for (final q in p.objects('quiz', min: 0, max: 5, optional: true))
              _quiz(q),
          ],
        );
      case ExerciseKind.selfRating:
        p.allowOnly(const {'prompt', 'record'});
        return SelfRatingSpec(
          prompt: p.text('prompt'),
          record: p.flag('record'),
        );
      case ExerciseKind.breathing:
        p.allowOnly(const {
          'inhale',
          'hold',
          'exhale',
          'rest',
          'rounds',
          'voicing',
        });
        return BreathingSpec(
          inhaleSeconds: p.integer('inhale', min: 2, max: 8),
          holdSeconds: p.integer('hold', min: 0, max: 7),
          exhaleSeconds: p.integer('exhale', min: 2, max: 10),
          restSeconds: p.integer('rest', min: 0, max: 6),
          rounds: p.integer('rounds', min: 2, max: 12),
          voicing: p.optionalText('voicing'),
        );
      case ExerciseKind.guided:
        p.allowOnly(const {'steps'});
        return GuidedSpec(
          steps: [
            for (final step in p.objects('steps', min: 2, max: 12))
              (step..allowOnly(const {'text', 'seconds'})).let(
                (s) => GuidedStep(
                  text: s.text('text'),
                  seconds: s.integer('seconds', min: 3, max: 120),
                ),
              ),
          ],
        );
      case ExerciseKind.onset:
        p.allowOnly(const {'mode', 'items', 'repetitions'});
        return OnsetSpec(
          mode: p.enumValue('mode', OnsetMode.values),
          items: p.texts('items', min: 4, max: 16),
          repetitions: p.integer('repetitions', min: 1, max: 3),
        );
      case ExerciseKind.pacing:
        p.allowOnly(const {'style', 'syllablesPerMinute', 'items'});
        final items = p.texts('items', min: 3, max: 12);
        for (final lang in const ['tr', 'en']) {
          final marked = items.any(
            (item) => (lang == 'tr' ? item.tr : item.en).contains(
              PacingSpec.syllableSeparator,
            ),
          );
          if (!marked) {
            p.fail('items', 'mark syllables with "·" in the $lang items');
          }
        }
        return PacingSpec(
          style: p.enumValue('style', PacingStyle.values),
          syllablesPerMinute: p.integer(
            'syllablesPerMinute',
            min: 30,
            max: 200,
          ),
          items: items,
        );
      case ExerciseKind.phrasing:
        p.allowOnly(const {'text', 'pauseMs'});
        final text = p.text('text');
        if (PhrasingSpec.phrases(text.tr).length < 2 ||
            PhrasingSpec.phrases(text.en).length < 2) {
          p.fail('text', 'mark at least one pause with "|" in both languages');
        }
        return PhrasingSpec(
          text: text,
          pauseMs: p.integer('pauseMs', min: 300, max: 2500),
        );
      case ExerciseKind.reading:
        p.allowOnly(const {'text', 'record', 'focus'});
        return ReadingSpec(
          text: p.text('text'),
          record: p.flag('record'),
          focus: p.optionalText('focus'),
        );
      case ExerciseKind.picture:
        p.allowOnly(const {
          'image',
          'alt',
          'prompts',
          'minSeconds',
          'aiFeedback',
        });
        final image = p.string('image');
        if (!image.startsWith(PictureSpec.assetPrefix) ||
            !RegExp(r'^[a-z0-9-]+\.(webp|png|jpg)$')
                .hasMatch(image.substring(PictureSpec.assetPrefix.length))) {
          p.fail('image', 'expected ${PictureSpec.assetPrefix}<name>.webp');
        }
        return PictureSpec(
          image: image,
          alt: p.text('alt'),
          prompts: p.texts('prompts', min: 2, max: 6),
          minSeconds: p.integer('minSeconds', min: 15, max: 180),
          aiFeedback: p.flag('aiFeedback'),
        );
      case ExerciseKind.video:
        p.allowOnly(const {'technique', 'segments', 'tryItems'});
        return VideoSpec(
          technique: p.enumValue('technique', VideoTechnique.values),
          segments: [
            for (final s in p.objects('segments', min: 3, max: 14))
              (s..allowOnly(const {'caption', 'action', 'ms'})).let(
                (s) => VideoSegment(
                  caption: s.text('caption'),
                  action: s.enumValue('action', VideoAction.values),
                  ms: s.integer('ms', min: 600, max: 9000),
                ),
              ),
          ],
          tryItems: p.texts('tryItems', min: 0, max: 8, optional: true),
        );
      case ExerciseKind.technique:
        p.allowOnly(const {'steps', 'items', 'record'});
        return TechniqueSpec(
          steps: p.texts('steps', min: 2, max: 8),
          items: p.texts('items', min: 2, max: 12),
          record: p.flag('record'),
        );
      case ExerciseKind.ladder:
        p.allowOnly(const {'suggestions', 'minSteps'});
        final suggestions = p.texts('suggestions', min: 4, max: 12);
        final minSteps = p.integer('minSteps', min: 3, max: 10);
        if (minSteps > suggestions.length) {
          p.fail('minSteps', 'cannot exceed the number of suggestions');
        }
        return LadderSpec(suggestions: suggestions, minSteps: minSteps);
      case ExerciseKind.thoughtRecord:
        p.allowOnly(const {'example'});
        final example = p.object('example')
          ..allowOnly(const {'situation', 'thought', 'balanced'});
        return ThoughtRecordSpec(
          example: ThoughtExample(
            situation: example.text('situation'),
            thought: example.text('thought'),
            balanced: example.text('balanced'),
          ),
        );
      case ExerciseKind.roleplay:
        p.allowOnly(const {'scenario', 'goal', 'opening', 'turns', 'focus'});
        return RoleplaySpec(
          scenario: p.enumValue('scenario', RoleplayScenario.values),
          goal: p.text('goal'),
          opening: p.text('opening'),
          turns: p.integer('turns', min: 3, max: 10),
          focus: p.text('focus'),
        );
    }
  }

  static QuizQuestion _quiz(_Json q) {
    q.allowOnly(const {'question', 'options', 'answer', 'explanation'});
    final options = q.texts('options', min: 2, max: 4);
    return QuizQuestion(
      question: q.text('question'),
      options: options,
      answer: q.integer('answer', min: 0, max: options.length - 1),
      explanation: q.text('explanation'),
    );
  }
}

extension<T> on T {
  R let<R>(R Function(T) transform) => transform(this);
}

/// Path-aware, strict accessor over a decoded JSON object.
final class _Json {
  _Json(this._map, this.path);

  factory _Json.decode(String text, String path) {
    final Object? decoded;
    try {
      decoded = jsonDecode(text);
    } on FormatException catch (error) {
      throw ContentFormatException(path, 'invalid JSON: ${error.message}');
    }
    if (decoded is! Map<String, Object?>) {
      throw ContentFormatException(path, 'expected an object');
    }
    return _Json(decoded, path);
  }

  final Map<String, Object?> _map;
  final String path;

  Never fail(String key, String message) =>
      throw ContentFormatException('$path.$key', message);

  void allowOnly(Set<String> keys) {
    for (final key in _map.keys) {
      if (!keys.contains(key)) fail(key, 'unknown key');
    }
  }

  Object? _required(String key) {
    if (!_map.containsKey(key)) fail(key, 'is required');
    return _map[key];
  }

  String string(String key) {
    final value = _required(key);
    if (value is! String || value.trim().isEmpty) {
      fail(key, 'expected non-empty text');
    }
    return value;
  }

  String id(String key) {
    final value = string(key);
    if (!JourneyParser._idPattern.hasMatch(value)) {
      fail(key, 'expected kebab-case id, got "$value"');
    }
    return value;
  }

  String uniqueId(String key, Set<String> seen) {
    final value = id(key);
    if (!seen.add(value)) fail(key, 'duplicate id "$value"');
    return value;
  }

  String palette(String key) {
    final value = string(key);
    if (!JourneyParser._paletteNames.contains(value)) {
      fail(key, 'unknown palette "$value"');
    }
    return value;
  }

  int integer(String key, {required int min, required int max}) {
    final value = _required(key);
    if (value is! int || value < min || value > max) {
      fail(key, 'expected an integer in $min..$max');
    }
    return value;
  }

  bool flag(String key) {
    final value = _required(key);
    if (value is! bool) fail(key, 'expected true or false');
    return value;
  }

  T enumValue<T extends Enum>(String key, List<T> values) {
    final name = string(key);
    for (final value in values) {
      if (value.name == name) return value;
    }
    fail(
      key,
      'unknown value "$name"; expected one of '
      '${values.map((v) => v.name).join(', ')}',
    );
  }

  LocalizedText text(String key) =>
      LocalizedText.fromJson(_required(key), '$path.$key');

  LocalizedText? optionalText(String key) => _map.containsKey(key)
      ? LocalizedText.fromJson(_map[key], '$path.$key')
      : null;

  _Json object(String key) {
    final value = _required(key);
    if (value is! Map<String, Object?>) fail(key, 'expected an object');
    return _Json(value, '$path.$key');
  }

  List<Object?> _list(String key, int min, int max, bool optional) {
    if (optional && !_map.containsKey(key)) return const [];
    final value = _required(key);
    if (value is! List<Object?> || value.length < min || value.length > max) {
      fail(key, 'expected a list of $min..$max items');
    }
    return value;
  }

  List<_Json> objects(
    String key, {
    required int min,
    int max = 1 << 20,
    bool optional = false,
  }) => [
    for (final (index, value) in _list(key, min, max, optional).indexed)
      if (value is Map<String, Object?>)
        _Json(value, '$path.$key[$index]')
      else
        fail('$key[$index]', 'expected an object'),
  ];

  List<String> strings(String key, {required int min, int max = 1 << 20}) => [
    for (final (index, value) in _list(key, min, max, false).indexed)
      if (value is String && value.trim().isNotEmpty)
        value
      else
        fail('$key[$index]', 'expected non-empty text'),
  ];

  List<LocalizedText> texts(
    String key, {
    required int min,
    required int max,
    bool optional = false,
  }) => [
    for (final (index, value) in _list(key, min, max, optional).indexed)
      LocalizedText.fromJson(value, '$path.$key[$index]'),
  ];
}
