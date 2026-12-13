import 'package:flutter/foundation.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import 'timed_controller.dart';

/// One syllable of a pacing item with its position in the item.
@immutable
final class PacedSyllable {
  const PacedSyllable({
    required this.text,
    required this.word,
    required this.index,
    required this.isWordEnd,
  });

  final String text;

  /// Index of the word this syllable belongs to.
  final int word;

  /// Index across the whole item.
  final int index;
  final bool isWordEnd;
}

/// An item split into words and syllables (`a·ra·ba geç·ti`).
@immutable
final class PacedItem {
  factory PacedItem.parse(String text) {
    final words = PacingSpec.syllables(text);
    final syllables = <PacedSyllable>[];
    for (final (w, word) in words.indexed) {
      for (final (s, syllable) in word.indexed) {
        syllables.add(
          PacedSyllable(
            text: syllable,
            word: w,
            index: syllables.length,
            isWordEnd: s == word.length - 1,
          ),
        );
      }
    }
    return PacedItem._(text, words, syllables);
  }

  PacedItem._(this.text, List<List<String>> words, List<PacedSyllable> all)
    : words = List.unmodifiable(words.map(List<String>.unmodifiable)),
      syllables = List.unmodifiable(all);

  final String text;
  final List<List<String>> words;
  final List<PacedSyllable> syllables;

  int get length => syllables.length;

  /// The words without syllable marks, for screen readers.
  String get plainText => words.map((w) => w.join()).join(' ');
}

enum PacingStatus { ready, countIn, playing, paused, itemDone }

/// Paces one item at a time at [PacingSpec.syllablesPerMinute]: a short
/// count-in, then one syllable per beat until the item ends.
final class PacingController extends TimedController {
  PacingController({required this.spec, required List<String> items})
    : items = List.unmodifiable(items.map(PacedItem.parse)),
      beat = spec.syllableDuration;

  static const countInBeats = 3;

  final PacingSpec spec;
  final List<PacedItem> items;
  final Duration beat;

  int _item = 0;
  Duration _elapsed = Duration.zero;
  PacingStatus _status = PacingStatus.ready;
  bool _resumeToCountIn = false;
  final _completed = <int>{};

  int get itemIndex => _item;
  PacedItem get item => items[_item];
  PacingStatus get status => _status;
  Set<int> get completedItems => Set.unmodifiable(_completed);
  bool get allItemsDone => _completed.length == items.length;
  bool get isLastItem => _item == items.length - 1;

  Duration get _countIn => beat * countInBeats;
  Duration get _position => _elapsed - _countIn;

  /// Beats left in the count-in (3, 2, 1), or 0 once pacing has started.
  int get countInLeft {
    if (_position >= Duration.zero) return 0;
    final left = -_position.inMicroseconds;
    return (left + beat.inMicroseconds - 1) ~/ beat.inMicroseconds;
  }

  /// Index of the syllable being spoken, -1 before the first and
  /// [PacedItem.length] after the last.
  int get syllableIndex {
    if (_status == PacingStatus.itemDone) return item.length;
    if (_position < Duration.zero) return -1;
    return (_position.inMicroseconds ~/ beat.inMicroseconds).clamp(
      0,
      item.length,
    );
  }

  /// Progress through the current syllable, 0–1.
  double get syllableProgress {
    if (_position < Duration.zero) return 0;
    if (syllableIndex >= item.length) return 1;
    final within = _position.inMicroseconds % beat.inMicroseconds;
    return within / beat.inMicroseconds;
  }

  /// Progress through the current beat including the count-in, 0–1; drives
  /// the metronome pulse.
  double get beatProgress {
    if (_status == PacingStatus.ready || _status == PacingStatus.itemDone) {
      return 0;
    }
    return (_elapsed.inMicroseconds % beat.inMicroseconds) /
        beat.inMicroseconds;
  }

  /// Total beats elapsed including the count-in; changes once per beat.
  int get beatCount => _elapsed.inMicroseconds ~/ beat.inMicroseconds;

  double get itemProgress => fractionOf(
    _position < Duration.zero ? Duration.zero : _position,
    beat * item.length,
  );

  void play() {
    switch (_status) {
      case PacingStatus.ready:
      case PacingStatus.itemDone:
        _elapsed = Duration.zero;
        _status = PacingStatus.countIn;
      case PacingStatus.paused:
        _status = _resumeToCountIn
            ? PacingStatus.countIn
            : PacingStatus.playing;
      case PacingStatus.countIn:
      case PacingStatus.playing:
        return;
    }
    playing = true;
    notifyListeners();
  }

  void pause() {
    if (_status != PacingStatus.playing && _status != PacingStatus.countIn) {
      return;
    }
    _resumeToCountIn = _status == PacingStatus.countIn;
    _status = PacingStatus.paused;
    playing = false;
    notifyListeners();
  }

  void togglePlay() => isPlaying ? pause() : play();

  /// Starts the current item again from the count-in.
  void repeat() {
    _elapsed = Duration.zero;
    _status = PacingStatus.countIn;
    playing = true;
    notifyListeners();
  }

  void goToItem(int index) {
    if (index < 0 || index >= items.length || index == _item) return;
    _item = index;
    _elapsed = Duration.zero;
    _status = PacingStatus.ready;
    playing = false;
    notifyListeners();
  }

  void nextItem() => goToItem(_item + 1);
  void previousItem() => goToItem(_item - 1);

  @override
  void onAdvance(Duration delta) {
    _elapsed += delta;
    if (_status == PacingStatus.countIn && _position >= Duration.zero) {
      _status = PacingStatus.playing;
    }
    if (_position >= beat * item.length) {
      _elapsed = _countIn + beat * item.length;
      _status = PacingStatus.itemDone;
      _completed.add(_item);
      playing = false;
    }
  }
}
