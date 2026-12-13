import 'package:flutter/foundation.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import 'timed_controller.dart';

enum PhrasingSegmentKind { phrase, pause }

@immutable
final class PhrasingSegment {
  const PhrasingSegment({
    required this.kind,
    required this.phrase,
    required this.start,
    required this.duration,
  });

  final PhrasingSegmentKind kind;

  /// The phrase being read, or for a pause the phrase that comes next.
  final int phrase;
  final Duration start;
  final Duration duration;

  Duration get end => start + duration;
}

@immutable
final class PhrasingMoment {
  const PhrasingMoment({
    required this.segment,
    required this.progress,
    required this.isComplete,
  });

  final PhrasingSegment segment;
  final double progress;
  final bool isComplete;

  bool get isPause => segment.kind == PhrasingSegmentKind.pause;
}

/// Reading and pause slots for a phrased text. Reading time is estimated
/// from syllables (vowel groups) at a calm, controlled rate so the visual
/// guide never rushes; each `|` becomes a pause of [pauseMs].
final class PhrasingTimeline {
  PhrasingTimeline({
    required List<String> phrases,
    required int pauseMs,
    this.syllableDuration = defaultSyllableDuration,
  }) : phrases = List.unmodifiable(phrases),
       segments = List.unmodifiable(
         _build(phrases, Duration(milliseconds: pauseMs), syllableDuration),
       );

  static const defaultSyllableDuration = Duration(milliseconds: 300);
  static const minimumPhrase = Duration(milliseconds: 900);
  static final _vowelGroups = RegExp('[aeıioöuüâîûyAEIİOÖUÜÂÎÛY]+');

  final List<String> phrases;
  final List<PhrasingSegment> segments;
  final Duration syllableDuration;

  Duration get total => segments.isEmpty ? Duration.zero : segments.last.end;

  static int syllableCount(String phrase) {
    final count = _vowelGroups.allMatches(phrase).length;
    return count == 0 ? 1 : count;
  }

  static Duration readingTime(String phrase, Duration perSyllable) {
    final time = perSyllable * syllableCount(phrase);
    return time < minimumPhrase ? minimumPhrase : time;
  }

  static List<PhrasingSegment> _build(
    List<String> phrases,
    Duration pause,
    Duration perSyllable,
  ) {
    final segments = <PhrasingSegment>[];
    var at = Duration.zero;
    for (final (index, phrase) in phrases.indexed) {
      if (index > 0) {
        segments.add(
          PhrasingSegment(
            kind: PhrasingSegmentKind.pause,
            phrase: index,
            start: at,
            duration: pause,
          ),
        );
        at += pause;
      }
      final reading = readingTime(phrase, perSyllable);
      segments.add(
        PhrasingSegment(
          kind: PhrasingSegmentKind.phrase,
          phrase: index,
          start: at,
          duration: reading,
        ),
      );
      at += reading;
    }
    return segments;
  }

  PhrasingMoment at(Duration elapsed) {
    if (segments.isEmpty) {
      throw StateError('a phrased text needs at least one phrase');
    }
    if (elapsed >= total) {
      return PhrasingMoment(
        segment: segments.last,
        progress: 1,
        isComplete: true,
      );
    }
    for (final segment in segments) {
      if (elapsed < segment.end) {
        return PhrasingMoment(
          segment: segment,
          progress: fractionOf(elapsed - segment.start, segment.duration),
          isComplete: false,
        );
      }
    }
    throw StateError('unreachable: elapsed within the timeline');
  }
}

enum PhrasingMode { guided, free }

enum PhrasingStatus { ready, playing, paused, complete }

/// Guided pass: the current phrase lights up, then a visible pause bar runs
/// before the next one. After one full pass the reader can practise freely,
/// stepping through phrases at their own pace.
final class PhrasingController extends TimedController {
  PhrasingController({required List<String> phrases, required int pauseMs})
    : timeline = PhrasingTimeline(phrases: phrases, pauseMs: pauseMs);

  final PhrasingTimeline timeline;

  Duration _elapsed = Duration.zero;
  PhrasingStatus _status = PhrasingStatus.ready;
  PhrasingMode _mode = PhrasingMode.guided;
  int _guidedPasses = 0;
  int _freePhrase = 0;

  List<String> get phrases => timeline.phrases;
  PhrasingStatus get status => _status;
  PhrasingMode get mode => _mode;
  int get guidedPasses => _guidedPasses;
  bool get canPractiseFreely => _guidedPasses > 0;
  int get freePhrase => _freePhrase;
  PhrasingMoment get moment => timeline.at(_elapsed);
  double get overallProgress => fractionOf(_elapsed, timeline.total);

  /// The highlighted phrase in either mode; `null` before the guided pass
  /// starts.
  int? get activePhrase => switch (_mode) {
    PhrasingMode.free => _freePhrase,
    PhrasingMode.guided =>
      _status == PhrasingStatus.ready ? null : moment.segment.phrase,
  };

  void play() {
    if (_mode != PhrasingMode.guided) return;
    switch (_status) {
      case PhrasingStatus.ready:
      case PhrasingStatus.paused:
        _status = PhrasingStatus.playing;
      case PhrasingStatus.complete:
        _elapsed = Duration.zero;
        _status = PhrasingStatus.playing;
      case PhrasingStatus.playing:
        return;
    }
    playing = true;
    notifyListeners();
  }

  void pause() {
    if (_status != PhrasingStatus.playing) return;
    _status = PhrasingStatus.paused;
    playing = false;
    notifyListeners();
  }

  void togglePlay() => isPlaying ? pause() : play();

  void restart() {
    _mode = PhrasingMode.guided;
    _elapsed = Duration.zero;
    _status = PhrasingStatus.playing;
    playing = true;
    notifyListeners();
  }

  void practiseFreely() {
    if (!canPractiseFreely) return;
    _mode = PhrasingMode.free;
    _freePhrase = 0;
    playing = false;
    if (_status != PhrasingStatus.complete) _status = PhrasingStatus.paused;
    notifyListeners();
  }

  void backToGuided() {
    if (_mode == PhrasingMode.guided) return;
    _mode = PhrasingMode.guided;
    _elapsed = Duration.zero;
    _status = PhrasingStatus.ready;
    notifyListeners();
  }

  void nextPhrase() {
    if (_mode != PhrasingMode.free) return;
    _freePhrase = (_freePhrase + 1) % phrases.length;
    notifyListeners();
  }

  void previousPhrase() {
    if (_mode != PhrasingMode.free || _freePhrase == 0) return;
    _freePhrase--;
    notifyListeners();
  }

  @override
  void onAdvance(Duration delta) {
    _elapsed += delta;
    if (_elapsed >= timeline.total) {
      _elapsed = timeline.total;
      _status = PhrasingStatus.complete;
      _guidedPasses++;
      playing = false;
    }
  }
}

/// Splits [text] into phrases at each [PhrasingSpec.pauseMarker].
List<String> phrasesOf(String text) => PhrasingSpec.phrases(text);
