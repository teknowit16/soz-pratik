import 'dart:math' as math;
import 'dart:typed_data';

/// Level of silence: digital zero has no finite dBFS value.
const silenceDb = -100.0;

/// Loudness of one short slice of microphone audio, in dBFS.
final class LevelFrame {
  const LevelFrame({required this.rmsDb, required this.peakDb});

  /// A frame whose peak equals its RMS level, for synthetic sequences.
  const LevelFrame.flat(double db) : rmsDb = db, peakDb = db;

  /// Root-mean-square level: 0 dBFS is a full-scale square wave.
  final double rmsDb;

  /// Largest absolute sample in the frame.
  final double peakDb;

  /// Within 0.3 dB of full scale: the microphone is overloaded.
  bool get clipped => peakDb >= -0.3;
}

/// Converts a dBFS level to a 0–1 meter position over [floorDb]…0 dBFS.
double meterFraction(double db, {double floorDb = -60}) =>
    ((db - floorDb) / -floorDb).clamp(0.0, 1.0);

/// Turns little-endian 16-bit PCM chunks into [LevelFrame]s of [frame]
/// length. Chunks may split samples or frames anywhere.
final class PcmLevelMeter {
  PcmLevelMeter({
    required this.sampleRate,
    this.channels = 1,
    this.frame = const Duration(milliseconds: 10),
  }) : assert(channels == 1 || channels == 2),
       _samplesPerFrame = math.max(
         1,
         sampleRate * frame.inMicroseconds ~/ Duration.microsecondsPerSecond,
       );

  final int sampleRate;
  final int channels;
  final Duration frame;
  final int _samplesPerFrame;

  int? _carry;
  int? _left;
  double _sumSquares = 0;
  int _peak = 0;
  int _count = 0;

  /// Processes [chunk] and returns the frames it completed, oldest first.
  List<LevelFrame> add(Uint8List chunk) {
    final frames = <LevelFrame>[];
    var index = 0;
    if (_carry case final low? when chunk.isNotEmpty) {
      _carry = null;
      _sample(_toInt16(low, chunk[0]), frames);
      index = 1;
    }
    for (; index + 1 < chunk.length; index += 2) {
      _sample(_toInt16(chunk[index], chunk[index + 1]), frames);
    }
    if (index < chunk.length) _carry = chunk[index];
    return frames;
  }

  void _sample(int value, List<LevelFrame> frames) {
    if (channels == 2) {
      final left = _left;
      if (left == null) {
        _left = value;
        return;
      }
      _left = null;
      value = (left + value) ~/ 2;
    }
    _sumSquares += value * value;
    final magnitude = value.abs();
    if (magnitude > _peak) _peak = magnitude;
    if (++_count == _samplesPerFrame) {
      frames.add(
        LevelFrame(
          rmsDb: _toDb(math.sqrt(_sumSquares / _count)),
          peakDb: _toDb(_peak.toDouble()),
        ),
      );
      _sumSquares = 0;
      _peak = 0;
      _count = 0;
    }
  }

  static int _toInt16(int low, int high) {
    final value = low | (high << 8);
    return value >= 0x8000 ? value - 0x10000 : value;
  }

  static double _toDb(double magnitude) {
    if (magnitude <= 0) return silenceDb;
    return math.max(silenceDb, 20 * math.log(magnitude / 32768) / math.ln10);
  }
}
