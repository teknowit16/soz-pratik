import 'package:flutter/foundation.dart';
import 'package:soz_pratik/core/l10n/localized_text.dart';

/// Every exercise kind the journey can schedule. The JSON `kind` field uses
/// these names verbatim.
enum ExerciseKind {
  learn,
  selfRating,
  breathing,
  guided,
  onset,
  pacing,
  phrasing,
  reading,
  picture,
  video,
  technique,
  ladder,
  thoughtRecord,
  roleplay,
}

/// Kind-specific parameters. Players switch exhaustively over this type.
@immutable
sealed class ExerciseSpec {
  const ExerciseSpec();

  ExerciseKind get kind;
}

/// Short psychoeducation cards followed by an optional comprehension check.
final class LearnSpec extends ExerciseSpec {
  LearnSpec({
    required List<LearnCard> cards,
    List<QuizQuestion> quiz = const [],
  }) : cards = List.unmodifiable(cards),
       quiz = List.unmodifiable(quiz);

  final List<LearnCard> cards;
  final List<QuizQuestion> quiz;

  @override
  ExerciseKind get kind => ExerciseKind.learn;
}

@immutable
final class LearnCard {
  const LearnCard({required this.title, required this.body});

  final LocalizedText title;
  final LocalizedText body;
}

@immutable
final class QuizQuestion {
  QuizQuestion({
    required this.question,
    required List<LocalizedText> options,
    required this.answer,
    required this.explanation,
  }) : options = List.unmodifiable(options);

  final LocalizedText question;
  final List<LocalizedText> options;

  /// Index into [options].
  final int answer;
  final LocalizedText explanation;
}

/// Camperdown-style 0–8 stuttering severity self-rating, optionally after a
/// short recorded speaking sample.
final class SelfRatingSpec extends ExerciseSpec {
  const SelfRatingSpec({required this.prompt, required this.record});

  static const minScore = 0;
  static const maxScore = 8;

  final LocalizedText prompt;
  final bool record;

  @override
  ExerciseKind get kind => ExerciseKind.selfRating;
}

/// Paced breathing; [voicing] is an optional sound produced on the exhale.
final class BreathingSpec extends ExerciseSpec {
  const BreathingSpec({
    required this.inhaleSeconds,
    required this.holdSeconds,
    required this.exhaleSeconds,
    required this.restSeconds,
    required this.rounds,
    this.voicing,
  });

  final int inhaleSeconds;
  final int holdSeconds;
  final int exhaleSeconds;
  final int restSeconds;
  final int rounds;
  final LocalizedText? voicing;

  Duration get roundDuration => Duration(
    seconds: inhaleSeconds + holdSeconds + exhaleSeconds + restSeconds,
  );

  @override
  ExerciseKind get kind => ExerciseKind.breathing;
}

/// Timed, narrated steps (relaxation, body scan, technique walkthroughs).
final class GuidedSpec extends ExerciseSpec {
  GuidedSpec({required List<GuidedStep> steps})
    : steps = List.unmodifiable(steps);

  final List<GuidedStep> steps;

  Duration get totalDuration =>
      Duration(seconds: steps.fold(0, (total, step) => total + step.seconds));

  @override
  ExerciseKind get kind => ExerciseKind.guided;
}

@immutable
final class GuidedStep {
  const GuidedStep({required this.text, required this.seconds});

  final LocalizedText text;
  final int seconds;
}

enum OnsetMode { vowel, contact }

/// Easy-onset (vowel) or light-contact (consonant) practice with live
/// microphone feedback on how gently the voice starts.
final class OnsetSpec extends ExerciseSpec {
  OnsetSpec({
    required this.mode,
    required List<LocalizedText> items,
    required this.repetitions,
  }) : items = List.unmodifiable(items);

  final OnsetMode mode;
  final List<LocalizedText> items;
  final int repetitions;

  @override
  ExerciseKind get kind => ExerciseKind.onset;
}

enum PacingStyle { stretch, beat }

/// Syllable-paced speech. Items separate syllables with `·` and words with a
/// space, e.g. `a·ra·ba geç·ti`.
final class PacingSpec extends ExerciseSpec {
  PacingSpec({
    required this.style,
    required this.syllablesPerMinute,
    required List<LocalizedText> items,
  }) : items = List.unmodifiable(items);

  static const syllableSeparator = '·';

  final PacingStyle style;
  final int syllablesPerMinute;
  final List<LocalizedText> items;

  Duration get syllableDuration => Duration(
    microseconds: Duration.microsecondsPerMinute ~/ syllablesPerMinute,
  );

  /// Words of [item], each split into syllables.
  static List<List<String>> syllables(String item) => [
    for (final word in item.split(' ').where((w) => w.isNotEmpty))
      word.split(syllableSeparator).where((s) => s.isNotEmpty).toList(),
  ];

  @override
  ExerciseKind get kind => ExerciseKind.pacing;
}

/// Reading with planned pauses; `|` marks each pause point in [text].
final class PhrasingSpec extends ExerciseSpec {
  const PhrasingSpec({required this.text, required this.pauseMs});

  static const pauseMarker = '|';

  final LocalizedText text;
  final int pauseMs;

  static List<String> phrases(String text) => [
    for (final phrase in text.split(pauseMarker))
      if (phrase.trim().isNotEmpty) phrase.trim(),
  ];

  @override
  ExerciseKind get kind => ExerciseKind.phrasing;
}

final class ReadingSpec extends ExerciseSpec {
  const ReadingSpec({required this.text, required this.record, this.focus});

  final LocalizedText text;
  final bool record;

  /// The technique to apply while reading, shown as a reminder.
  final LocalizedText? focus;

  @override
  ExerciseKind get kind => ExerciseKind.reading;
}

/// Describe a scene aloud; [image] is a bundled asset path.
final class PictureSpec extends ExerciseSpec {
  PictureSpec({
    required this.image,
    required this.alt,
    required List<LocalizedText> prompts,
    required this.minSeconds,
    required this.aiFeedback,
  }) : prompts = List.unmodifiable(prompts);

  static const assetPrefix = 'assets/images/scenes/';

  final String image;
  final LocalizedText alt;
  final List<LocalizedText> prompts;
  final int minSeconds;
  final bool aiFeedback;

  @override
  ExerciseKind get kind => ExerciseKind.picture;
}

enum VideoTechnique {
  breathFlow,
  easyOnset,
  lightContact,
  continuousPhonation,
  prolongedSpeech,
  pausing,
  identification,
  voluntaryStuttering,
  cancellation,
  pullOut,
  preparatorySet,
  eyeContact,
  selfDisclosure,
}

/// What the animated model does during a video segment.
enum VideoAction {
  inhale,
  exhale,
  hum,
  voiceOn,
  softStart,
  lightTouch,
  stretch,
  link,
  pause,
  tense,
  freeze,
  release,
  slide,
  repeat,
  speak,
  smile,
  look,
}

/// An animated, captioned technique demonstration ("watch, then try").
final class VideoSpec extends ExerciseSpec {
  VideoSpec({
    required this.technique,
    required List<VideoSegment> segments,
    List<LocalizedText> tryItems = const [],
  }) : segments = List.unmodifiable(segments),
       tryItems = List.unmodifiable(tryItems);

  final VideoTechnique technique;
  final List<VideoSegment> segments;
  final List<LocalizedText> tryItems;

  Duration get totalDuration => Duration(
    milliseconds: segments.fold(0, (total, segment) => total + segment.ms),
  );

  @override
  ExerciseKind get kind => ExerciseKind.video;
}

@immutable
final class VideoSegment {
  const VideoSegment({
    required this.caption,
    required this.action,
    required this.ms,
  });

  final LocalizedText caption;
  final VideoAction action;
  final int ms;
}

/// Step-by-step stuttering-modification or desensitisation technique practised
/// on [items], optionally recorded for listening back.
final class TechniqueSpec extends ExerciseSpec {
  TechniqueSpec({
    required List<LocalizedText> steps,
    required List<LocalizedText> items,
    required this.record,
  }) : steps = List.unmodifiable(steps),
       items = List.unmodifiable(items);

  final List<LocalizedText> steps;
  final List<LocalizedText> items;
  final bool record;

  @override
  ExerciseKind get kind => ExerciseKind.technique;
}

/// Build a personal desensitisation hierarchy rated in SUDS (0–100).
final class LadderSpec extends ExerciseSpec {
  LadderSpec({required List<LocalizedText> suggestions, required this.minSteps})
    : suggestions = List.unmodifiable(suggestions);

  final List<LocalizedText> suggestions;
  final int minSteps;

  @override
  ExerciseKind get kind => ExerciseKind.ladder;
}

/// CBT thought record: situation, automatic thought, evidence, balanced
/// thought. [example] is shown as a worked example.
final class ThoughtRecordSpec extends ExerciseSpec {
  const ThoughtRecordSpec({required this.example});

  final ThoughtExample example;

  @override
  ExerciseKind get kind => ExerciseKind.thoughtRecord;
}

@immutable
final class ThoughtExample {
  const ThoughtExample({
    required this.situation,
    required this.thought,
    required this.balanced,
  });

  final LocalizedText situation;
  final LocalizedText thought;
  final LocalizedText balanced;
}

enum RoleplayScenario {
  cafe,
  phone,
  interview,
  introduction,
  directions,
  presentation,
  doctor,
  smallTalk,
  shopping,
  complaint,
}

/// A conversation rehearsal with the AI coach playing a role.
final class RoleplaySpec extends ExerciseSpec {
  const RoleplaySpec({
    required this.scenario,
    required this.goal,
    required this.opening,
    required this.turns,
    required this.focus,
  });

  final RoleplayScenario scenario;
  final LocalizedText goal;

  /// The AI partner's first line.
  final LocalizedText opening;

  /// Number of user turns needed to complete the exercise.
  final int turns;

  /// The technique the user is asked to apply during the conversation.
  final LocalizedText focus;

  @override
  ExerciseKind get kind => ExerciseKind.roleplay;
}
