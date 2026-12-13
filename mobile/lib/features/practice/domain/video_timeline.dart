import 'package:soz_pratik/features/journey/journey.dart';

import 'timed_controller.dart';

/// Segment boundaries of a video lesson.
final class VideoTimeline {
  VideoTimeline(VideoSpec spec)
    : segments = spec.segments,
      _starts = List.unmodifiable(_startsOf(spec.segments)),
      total = spec.totalDuration;

  final List<VideoSegment> segments;
  final List<Duration> _starts;
  final Duration total;

  static List<Duration> _startsOf(List<VideoSegment> segments) {
    final starts = <Duration>[];
    var at = Duration.zero;
    for (final segment in segments) {
      starts.add(at);
      at += Duration(milliseconds: segment.ms);
    }
    return starts;
  }

  int get length => segments.length;

  Duration startOf(int index) => _starts[index];
  Duration durationOf(int index) => Duration(milliseconds: segments[index].ms);

  /// Index of the segment playing at [position]; the last segment at the end.
  int indexAt(Duration position) {
    for (var i = segments.length - 1; i >= 0; i--) {
      if (position >= _starts[i]) return i;
    }
    return 0;
  }

  /// Progress through segment [index] at [position], 0–1.
  double progressIn(int index, Duration position) =>
      fractionOf(position - _starts[index], durationOf(index));

  /// Where each segment starts as a fraction of the whole, for scrubber ticks.
  List<double> get tickFractions => [
    for (final start in _starts.skip(1)) fractionOf(start, total),
  ];
}

enum VideoSpeed {
  slow(0.75),
  normal(1);

  const VideoSpeed(this.factor);

  final double factor;
}

enum VideoStatus { idle, playing, paused, ended }

/// Playback of a [VideoTimeline]: play, pause, seek, replay and speed.
/// [hasWatched] turns true once playback reaches the end, which unlocks the
/// "now you try" step.
final class VideoPlaybackController extends TimedController {
  VideoPlaybackController(this.timeline);

  final VideoTimeline timeline;

  Duration _position = Duration.zero;
  VideoStatus _status = VideoStatus.idle;
  VideoSpeed _speed = VideoSpeed.normal;
  bool _hasWatched = false;

  Duration get position => _position;
  VideoStatus get status => _status;
  VideoSpeed get speed => _speed;
  bool get hasWatched => _hasWatched;
  double get progress => fractionOf(_position, timeline.total);

  int get segmentIndex => timeline.indexAt(_position);
  VideoSegment get segment => timeline.segments[segmentIndex];
  double get segmentProgress => timeline.progressIn(segmentIndex, _position);

  void play() {
    if (_status == VideoStatus.playing) return;
    if (_status == VideoStatus.ended || _position >= timeline.total) {
      _position = Duration.zero;
    }
    _status = VideoStatus.playing;
    playing = true;
    notifyListeners();
  }

  void pause() {
    if (_status != VideoStatus.playing) return;
    _status = VideoStatus.paused;
    playing = false;
    notifyListeners();
  }

  void togglePlay() => isPlaying ? pause() : play();

  void replay() {
    _position = Duration.zero;
    _status = VideoStatus.playing;
    playing = true;
    notifyListeners();
  }

  void seek(Duration position) {
    final clamped = position < Duration.zero
        ? Duration.zero
        : position > timeline.total
        ? timeline.total
        : position;
    _position = clamped;
    if (clamped >= timeline.total) {
      _status = VideoStatus.ended;
      playing = false;
    } else if (_status == VideoStatus.ended) {
      _status = VideoStatus.paused;
    }
    notifyListeners();
  }

  void seekBy(Duration offset) => seek(_position + offset);

  void seekToSegment(int index) {
    if (index < 0 || index >= timeline.length) return;
    seek(timeline.startOf(index));
  }

  void setSpeed(VideoSpeed speed) {
    if (_speed == speed) return;
    _speed = speed;
    notifyListeners();
  }

  @override
  void onAdvance(Duration delta) {
    _position += delta * _speed.factor;
    if (_position >= timeline.total) {
      _position = timeline.total;
      _status = VideoStatus.ended;
      _hasWatched = true;
      playing = false;
    }
  }
}
