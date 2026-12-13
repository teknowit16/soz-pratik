import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:soz_pratik/features/audio/domain/level_meter.dart';
import 'package:soz_pratik/features/journey/domain/exercise_spec.dart';

/// Thresholds behind the easy-onset / light-contact feedback.
///
/// Easy onset (Webster's gentle onset; Guitar's "easy onset"; the ASHA and
/// Camperdown fluency-shaping programmes) asks speakers to let voicing grow
/// gradually instead of starting at full intensity. Published programmes
/// teach it as a slow amplitude build-up at the start of an utterance rather
/// than quoting a single number, and acoustic studies of "abrupt" vowel
/// onsets measure rises of tens of milliseconds, while deliberate gentle
/// onsets take a few hundred. These defaults are therefore a practice
/// heuristic, not a clinical measurement:
///
/// * [softRise]: a 10 %→90 % rise of the linear amplitude envelope of at
///   least 150 ms counts as soft for vowels. Ordinary unforced speech rises
///   in about 50–120 ms, so 150 ms separates "deliberately gradual" from
///   "ordinary or abrupt" with margin for the 10 ms measurement frames and
///   the 3-frame smoothing (each worth about 30 ms of uncertainty).
/// * [contactSoftRise]: after a consonant the voiced part follows a brief
///   closure, so light contact is judged against a shorter 100 ms rise plus
///   the [burstRatio] test below.
/// * [burstRatio]: a hard consonant release shows as an initial amplitude
///   spike. If the first [burstWindow] after onset is at least 1.5× the
///   steady level, the contact was too hard.
/// * [noisyFloorDb]: with a noise floor above −38 dBFS, onsets cannot be
///   separated from the room.
/// * [quietPeakDb]: a voice peaking below −38 dBFS RMS is too faint to
///   measure reliably; the user is asked to speak up or move closer.
@immutable
final class OnsetThresholds {
  const OnsetThresholds({
    this.frame = const Duration(milliseconds: 10),
    this.calibration = const Duration(milliseconds: 400),
    this.softRise = const Duration(milliseconds: 150),
    this.contactSoftRise = const Duration(milliseconds: 100),
    this.burstWindow = const Duration(milliseconds: 60),
    this.burstRatio = 1.5,
    this.onsetMarginDb = 12,
    this.minOnsetDb = -48,
    this.quietPeakDb = -38,
    this.noisyFloorDb = -38,
    this.plateauWindow = const Duration(milliseconds: 1200),
    this.releaseHold = const Duration(milliseconds: 200),
    this.releaseDropDb = 6,
    this.maxWait = const Duration(seconds: 8),
    this.clippedFrames = 3,
  });

  /// Length of the level frames fed to the analyser.
  final Duration frame;

  /// Silent lead-in used to measure the room's noise floor.
  final Duration calibration;
  final Duration softRise;
  final Duration contactSoftRise;
  final Duration burstWindow;
  final double burstRatio;

  /// Voice onset is the level rising this far above the noise floor...
  final double onsetMarginDb;

  /// ...and above this absolute level.
  final double minOnsetDb;
  final double quietPeakDb;
  final double noisyFloorDb;

  /// How long after onset the steady level is searched for.
  final Duration plateauWindow;

  /// The attempt ends early once the level stays this far below the peak.
  final Duration releaseHold;
  final double releaseDropDb;

  /// Give up after this long without any voice.
  final Duration maxWait;

  /// Frames at full scale before the measurement is rejected as clipped.
  final int clippedFrames;

  Duration riseFor(OnsetMode mode) =>
      mode == OnsetMode.vowel ? softRise : contactSoftRise;
}

enum OnsetVerdict {
  /// Voicing grew gradually: the target.
  soft,

  /// Voicing (or the consonant release) started abruptly.
  hard,

  /// Nothing above the noise floor was heard.
  noVoice,

  /// Voice was heard but too faintly to judge.
  tooQuiet,

  /// The room is too noisy to measure.
  noisy,

  /// The microphone overloaded; the shape is unreliable.
  clipped,
}

/// The outcome of one attempt.
@immutable
final class OnsetResult {
  const OnsetResult({
    required this.verdict,
    this.riseTime,
    this.peakDb,
    this.noiseFloorDb,
    this.onsetAt,
    this.burst = false,
  });

  final OnsetVerdict verdict;

  /// 10 %→90 % rise of the amplitude envelope; null without a voice.
  final Duration? riseTime;
  final double? peakDb;
  final double? noiseFloorDb;

  /// When voicing began, measured from the start of the attempt.
  final Duration? onsetAt;

  /// An initial spike was found (light-contact mode).
  final bool burst;

  bool get isMeasured =>
      verdict == OnsetVerdict.soft || verdict == OnsetVerdict.hard;
}

enum OnsetPhase {
  /// Measuring the room's noise floor; the speaker should stay quiet.
  calibrating,

  /// Waiting for the speaker to start.
  listening,

  /// Voice detected; waiting for the level to settle.
  voicing,
  done,
}

/// Measures how gradually a voice starts, from a stream of [LevelFrame]s.
///
/// Deterministic and free of clocks: time is the number of frames fed in,
/// times [OnsetThresholds.frame]. Create one analyser per attempt.
class OnsetAnalyzer {
  OnsetAnalyzer({required this.mode, this.thresholds = const OnsetThresholds()})
    : _calibrationFrames = _frames(thresholds.calibration, thresholds.frame);

  final OnsetMode mode;
  final OnsetThresholds thresholds;
  final int _calibrationFrames;

  final _rms = <double>[];
  final _clipped = <bool>[];
  double _noiseFloor = silenceDb;
  var _phase = OnsetPhase.calibrating;
  int? _onsetIndex;
  int _belowPeakFrames = 0;
  double _peakSoFar = silenceDb;
  OnsetResult? _result;

  OnsetPhase get phase => _phase;
  OnsetResult? get result => _result;

  /// Every RMS level fed in so far, for drawing the live curve.
  List<double> get levels => List.unmodifiable(_rms);

  /// Index into [levels] where voicing was first detected.
  int? get onsetIndex => _onsetIndex;

  Duration get elapsed => thresholds.frame * _rms.length;
  double get noiseFloorDb => _noiseFloor;

  /// Feeds one frame; ignored once the attempt is done.
  void add(LevelFrame frame) {
    if (_phase == OnsetPhase.done) return;
    _rms.add(frame.rmsDb);
    _clipped.add(frame.clipped);
    final index = _rms.length - 1;

    if (_phase == OnsetPhase.calibrating) {
      if (_rms.length < _calibrationFrames) return;
      _noiseFloor = _median(_rms);
      if (_noiseFloor > thresholds.noisyFloorDb) {
        _finish(
          OnsetResult(verdict: OnsetVerdict.noisy, noiseFloorDb: _noiseFloor),
        );
        return;
      }
      _phase = OnsetPhase.listening;
      return;
    }

    final onsetLevel = math.max(
      _noiseFloor + thresholds.onsetMarginDb,
      thresholds.minOnsetDb,
    );
    if (_phase == OnsetPhase.listening) {
      if (_smoothedDb(index) >= onsetLevel) {
        _onsetIndex = _firstAbove(onsetLevel, index);
        _phase = OnsetPhase.voicing;
        _peakSoFar = _smoothedDb(index);
      } else if (elapsed >= thresholds.maxWait) {
        _finish(
          OnsetResult(verdict: OnsetVerdict.noVoice, noiseFloorDb: _noiseFloor),
        );
      }
      return;
    }

    final onset = _onsetIndex!;
    final smoothed = _smoothedDb(index);
    if (smoothed > _peakSoFar) {
      _peakSoFar = smoothed;
      _belowPeakFrames = 0;
    } else if (smoothed < _peakSoFar - thresholds.releaseDropDb) {
      _belowPeakFrames++;
    } else {
      _belowPeakFrames = 0;
    }
    final windowEnd =
        onset + _frames(thresholds.plateauWindow, thresholds.frame);
    final released =
        _belowPeakFrames >= _frames(thresholds.releaseHold, thresholds.frame);
    if (index >= windowEnd || released) {
      _finish(_measure());
    }
  }

  /// Ends the attempt now (for example when the recorder stopped). Returns
  /// the result, judging whatever was heard so far.
  OnsetResult finish() {
    final existing = _result;
    if (existing != null) return existing;
    if (_phase == OnsetPhase.voicing) {
      _finish(_measure());
    } else {
      _finish(
        OnsetResult(
          verdict: OnsetVerdict.noVoice,
          noiseFloorDb: _phase == OnsetPhase.calibrating ? null : _noiseFloor,
        ),
      );
    }
    return _result!;
  }

  void _finish(OnsetResult result) {
    _result = result;
    _phase = OnsetPhase.done;
  }

  OnsetResult _measure() {
    final onset = _onsetIndex!;
    final start = math.max(0, onset - 20);
    final end = math.min(
      _rms.length,
      onset + _frames(thresholds.plateauWindow, thresholds.frame),
    );
    final amplitude = [
      for (var i = start; i < end; i++) _amplitude(_smoothedCentered(i)),
    ];
    var peak = 0.0;
    var peakAt = 0;
    for (final (i, value) in amplitude.indexed) {
      if (value > peak) {
        peak = value;
        peakAt = i;
      }
    }
    final peakDb = _toDb(peak);
    final onsetAt = thresholds.frame * onset;

    var clipped = 0;
    for (var i = start; i < end; i++) {
      if (_clipped[i]) clipped++;
    }
    if (clipped >= thresholds.clippedFrames) {
      return OnsetResult(
        verdict: OnsetVerdict.clipped,
        peakDb: peakDb,
        noiseFloorDb: _noiseFloor,
        onsetAt: onsetAt,
      );
    }
    if (peakDb < thresholds.quietPeakDb) {
      return OnsetResult(
        verdict: OnsetVerdict.tooQuiet,
        peakDb: peakDb,
        noiseFloorDb: _noiseFloor,
        onsetAt: onsetAt,
      );
    }

    final floorAmplitude = _amplitude(_noiseFloor);
    final low = math.max(0.1 * peak, 2 * floorAmplitude);
    var lowAt = 0;
    while (lowAt < peakAt && amplitude[lowAt] < low) {
      lowAt++;
    }
    var highAt = lowAt;
    while (highAt < peakAt && amplitude[highAt] < 0.9 * peak) {
      highAt++;
    }
    final rise = thresholds.frame * math.max(1, highAt - lowAt);

    var burst = false;
    if (mode == OnsetMode.contact) {
      final burstFrames = _frames(thresholds.burstWindow, thresholds.frame);
      final steadyFrom =
          lowAt + _frames(const Duration(milliseconds: 150), thresholds.frame);
      final steadyTo = math.min(
        amplitude.length,
        steadyFrom +
            _frames(const Duration(milliseconds: 300), thresholds.frame),
      );
      if (steadyTo - steadyFrom >= 5) {
        final steady = _median(amplitude.sublist(steadyFrom, steadyTo));
        final first = amplitude
            .skip(lowAt)
            .take(burstFrames)
            .fold<double>(0, math.max);
        burst = steady > 0 && first >= thresholds.burstRatio * steady;
      }
    }

    final soft = rise >= thresholds.riseFor(mode) && !burst;
    return OnsetResult(
      verdict: soft ? OnsetVerdict.soft : OnsetVerdict.hard,
      riseTime: rise,
      peakDb: peakDb,
      noiseFloorDb: _noiseFloor,
      onsetAt: onsetAt,
      burst: burst,
    );
  }

  /// First frame (searching back from [index]) of the run that crossed
  /// [level].
  int _firstAbove(double level, int index) {
    var first = index;
    while (first > _calibrationFrames && _smoothedDb(first - 1) >= level) {
      first--;
    }
    return first;
  }

  /// Trailing 3-frame mean, usable while frames are still arriving.
  double _smoothedDb(int index) {
    final from = math.max(0, index - 2);
    return _toDb(
      _mean([for (var i = from; i <= index; i++) _amplitude(_rms[i])]),
    );
  }

  /// Centred 3-frame mean in the linear amplitude domain.
  double _smoothedCentered(int index) {
    final from = math.max(0, index - 1);
    final to = math.min(_rms.length - 1, index + 1);
    return _toDb(_mean([for (var i = from; i <= to; i++) _amplitude(_rms[i])]));
  }

  static int _frames(Duration span, Duration frame) =>
      math.max(1, span.inMicroseconds ~/ frame.inMicroseconds);

  static double _amplitude(double db) =>
      db <= silenceDb ? 0 : math.pow(10, db / 20).toDouble();

  static double _toDb(double amplitude) => amplitude <= 0
      ? silenceDb
      : math.max(silenceDb, 20 * math.log(amplitude) / math.ln10);

  static double _mean(List<double> values) =>
      values.fold<double>(0, (sum, v) => sum + v) / values.length;

  static double _median(List<double> values) {
    final sorted = [...values]..sort();
    final middle = sorted.length ~/ 2;
    return sorted.length.isOdd
        ? sorted[middle]
        : (sorted[middle - 1] + sorted[middle]) / 2;
  }
}
