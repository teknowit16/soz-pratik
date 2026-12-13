import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/journey/domain/exercise_spec.dart';
import 'package:soz_pratik/features/voice/voice.dart';

double _db(double amplitude) =>
    amplitude <= 0 ? silenceDb : 20 * math.log(amplitude) / math.ln10;

LevelFrame _frame(double amplitude) =>
    LevelFrame(rmsDb: _db(amplitude), peakDb: _db(amplitude * 1.4));

List<LevelFrame> _quiet(int frames, {double db = -70}) => [
  for (var i = 0; i < frames; i++) LevelFrame.flat(db),
];

/// Linear amplitude ramp from silence to [peak] over [rise], then a plateau.
List<LevelFrame> _voice({
  required int riseMs,
  double peak = 0.1,
  int plateauMs = 900,
  double floor = 0.0003,
}) => [
  for (var ms = 0; ms < riseMs; ms += 10)
    _frame(math.max(floor, peak * (ms + 10) / riseMs)),
  for (var ms = 0; ms < plateauMs; ms += 10) _frame(peak),
];

OnsetAnalyzer _run(
  OnsetMode mode,
  List<LevelFrame> frames, {
  OnsetThresholds thresholds = const OnsetThresholds(),
}) {
  final analyzer = OnsetAnalyzer(mode: mode, thresholds: thresholds);
  for (final frame in frames) {
    analyzer.add(frame);
  }
  return analyzer;
}

OnsetResult _measure(OnsetMode mode, List<LevelFrame> frames) {
  final analyzer = _run(mode, frames);
  return analyzer.result ?? analyzer.finish();
}

void main() {
  group('vowel onset', () {
    test('a gradual 300 ms ramp is soft', () {
      final result = _measure(OnsetMode.vowel, [
        ..._quiet(60),
        ..._voice(riseMs: 300),
        ..._quiet(60),
      ]);
      expect(result.verdict, OnsetVerdict.soft);
      expect(
        result.riseTime!.inMilliseconds,
        inInclusiveRange(200, 300),
      );
      expect(result.isMeasured, isTrue);
      expect(result.peakDb, closeTo(-20, 3));
      expect(result.noiseFloorDb, closeTo(-70, 0.5));
    });

    test('an abrupt 20 ms attack is hard', () {
      final result = _measure(OnsetMode.vowel, [
        ..._quiet(60),
        ..._voice(riseMs: 20),
        ..._quiet(60),
      ]);
      expect(result.verdict, OnsetVerdict.hard);
      expect(result.riseTime!.inMilliseconds, lessThan(60));
    });

    test('ordinary 100 ms speech rise is still hard for easy onset', () {
      final result = _measure(OnsetMode.vowel, [
        ..._quiet(60),
        ..._voice(riseMs: 100),
        ..._quiet(60),
      ]);
      expect(result.verdict, OnsetVerdict.hard);
    });

    test('the soft boundary sits at the documented 150 ms', () {
      OnsetResult at(int ms) => _measure(OnsetMode.vowel, [
        ..._quiet(60),
        ..._voice(riseMs: ms),
        ..._quiet(60),
      ]);
      expect(at(120).verdict, OnsetVerdict.hard);
      expect(at(400).verdict, OnsetVerdict.soft);
      expect(at(120).riseTime! < at(400).riseTime!, isTrue);
    });

    test('measures onset time after the lead-in', () {
      final result = _measure(OnsetMode.vowel, [
        ..._quiet(100),
        ..._voice(riseMs: 300),
        ..._quiet(60),
      ]);
      expect(result.onsetAt!.inMilliseconds, inInclusiveRange(950, 1100));
    });

    test('a decaying tail does not change the verdict', () {
      final tail = [
        for (var ms = 0; ms < 300; ms += 10) _frame(0.1 * (1 - ms / 300)),
      ];
      final result = _measure(OnsetMode.vowel, [
        ..._quiet(60),
        ..._voice(riseMs: 300, plateauMs: 300),
        ...tail,
        ..._quiet(60),
      ]);
      expect(result.verdict, OnsetVerdict.soft);
    });
  });

  group('contact onset', () {
    test('a gentle contact with a 200 ms ramp is soft', () {
      final result = _measure(OnsetMode.contact, [
        ..._quiet(60),
        ..._voice(riseMs: 200),
        ..._quiet(60),
      ]);
      expect(result.verdict, OnsetVerdict.soft);
      expect(result.burst, isFalse);
    });

    test('contact mode accepts a rise that easy onset would not', () {
      List<LevelFrame> frames() => [
        ..._quiet(60),
        ..._voice(riseMs: 170),
        ..._quiet(60),
      ];
      final vowel = _measure(OnsetMode.vowel, frames());
      final contact = _measure(OnsetMode.contact, frames());
      expect(vowel.riseTime, contact.riseTime);
      expect(vowel.verdict, OnsetVerdict.hard);
      expect(contact.verdict, OnsetVerdict.soft);
    });

    test('a 40 ms attack is hard in contact mode too', () {
      final result = _measure(OnsetMode.contact, [
        ..._quiet(60),
        ..._voice(riseMs: 40),
        ..._quiet(60),
      ]);
      expect(result.verdict, OnsetVerdict.hard);
    });

    test('a release burst makes it hard even with a slow rise', () {
      final burst = [
        for (var i = 0; i < 4; i++) _frame(0.35),
        for (var i = 0; i < 90; i++) _frame(0.1),
      ];
      final result = _measure(OnsetMode.contact, [
        ..._quiet(60),
        ...burst,
        ..._quiet(60),
      ]);
      expect(result.verdict, OnsetVerdict.hard);
    });

    test('a sharp consonant spike over a steady vowel is flagged', () {
      final frames = [
        for (var i = 0; i < 6; i++) _frame(0.02 * (i + 1)),
        for (var i = 0; i < 4; i++) _frame(0.4),
        for (var i = 0; i < 100; i++) _frame(0.1),
      ];
      final result = _measure(OnsetMode.contact, [
        ..._quiet(60),
        ...frames,
        ..._quiet(60),
      ]);
      expect(result.verdict, OnsetVerdict.hard);
      expect(result.burst, isTrue);
    });
  });

  group('rejected attempts', () {
    test('silence ends as noVoice after the maximum wait', () {
      final analyzer = _run(OnsetMode.vowel, _quiet(900));
      expect(analyzer.phase, OnsetPhase.done);
      expect(analyzer.result!.verdict, OnsetVerdict.noVoice);
      expect(analyzer.result!.isMeasured, isFalse);
    });

    test('finishing early without a voice is noVoice', () {
      final analyzer = _run(OnsetMode.vowel, _quiet(100));
      expect(analyzer.phase, OnsetPhase.listening);
      expect(analyzer.finish().verdict, OnsetVerdict.noVoice);
    });

    test('finishing during calibration is noVoice without a floor', () {
      final analyzer = _run(OnsetMode.vowel, _quiet(10));
      expect(analyzer.phase, OnsetPhase.calibrating);
      final result = analyzer.finish();
      expect(result.verdict, OnsetVerdict.noVoice);
      expect(result.noiseFloorDb, isNull);
    });

    test('a loud room is noisy and ends at calibration', () {
      final analyzer = _run(OnsetMode.vowel, [
        ..._quiet(60, db: -30),
        ..._voice(riseMs: 300),
      ]);
      expect(analyzer.result!.verdict, OnsetVerdict.noisy);
      expect(analyzer.result!.noiseFloorDb, closeTo(-30, 0.1));
    });

    test('a very faint voice is tooQuiet', () {
      final result = _measure(OnsetMode.vowel, [
        ..._quiet(60),
        ..._voice(riseMs: 300, peak: _amp(-44)),
        ..._quiet(60),
      ]);
      expect(result.verdict, OnsetVerdict.tooQuiet);
    });

    test('sounds just under the absolute onset level never trigger', () {
      final analyzer = _run(OnsetMode.vowel, [
        ..._quiet(60, db: -75),
        for (var i = 0; i < 200; i++) const LevelFrame.flat(-52),
      ]);
      expect(analyzer.phase, OnsetPhase.listening);
    });

    test('an overloaded microphone is clipped', () {
      final loud = [
        for (var i = 0; i < 6; i++) _frame(0.1 * (i + 1) / 6),
        for (var i = 0; i < 80; i++)
          const LevelFrame(rmsDb: -1, peakDb: 0),
      ];
      final result = _measure(OnsetMode.vowel, [
        ..._quiet(60),
        ...loud,
        ..._quiet(60),
      ]);
      expect(result.verdict, OnsetVerdict.clipped);
      expect(result.riseTime, isNull);
    });

    test('one or two clipped frames are tolerated', () {
      final frames = _voice(riseMs: 300);
      frames[10] = const LevelFrame(rmsDb: -20, peakDb: 0);
      final result = _measure(OnsetMode.vowel, [
        ..._quiet(60),
        ...frames,
        ..._quiet(60),
      ]);
      expect(result.verdict, OnsetVerdict.soft);
    });
  });

  group('state machine', () {
    test('moves calibrating, listening, voicing, done', () {
      final analyzer = OnsetAnalyzer(mode: OnsetMode.vowel);
      expect(analyzer.phase, OnsetPhase.calibrating);
      for (final frame in _quiet(39)) {
        analyzer.add(frame);
      }
      expect(analyzer.phase, OnsetPhase.calibrating);
      analyzer.add(const LevelFrame.flat(-70));
      expect(analyzer.phase, OnsetPhase.listening);
      for (final frame in _voice(riseMs: 300, plateauMs: 200)) {
        analyzer.add(frame);
        if (analyzer.phase == OnsetPhase.voicing) break;
      }
      expect(analyzer.phase, OnsetPhase.voicing);
      expect(analyzer.onsetIndex, isNotNull);
      expect(analyzer.result, isNull);
      analyzer.finish();
      expect(analyzer.phase, OnsetPhase.done);
    });

    test('ends by itself once the voice stops', () {
      final analyzer = _run(OnsetMode.vowel, [
        ..._quiet(60),
        ..._voice(riseMs: 300, plateauMs: 100),
        ..._quiet(60),
      ]);
      expect(analyzer.phase, OnsetPhase.done);
      expect(analyzer.elapsed < const Duration(seconds: 2), isTrue);
    });

    test('frames after the end are ignored and the result is stable', () {
      final analyzer = _run(OnsetMode.vowel, [
        ..._quiet(60),
        ..._voice(riseMs: 300),
        ..._quiet(60),
      ]);
      final result = analyzer.result;
      final count = analyzer.levels.length;
      analyzer.add(const LevelFrame.flat(0));
      expect(analyzer.levels, hasLength(count));
      expect(analyzer.finish(), same(result));
    });

    test('levels are exposed read-only for the live curve', () {
      final analyzer = _run(OnsetMode.vowel, _quiet(5));
      expect(analyzer.levels, hasLength(5));
      expect(() => analyzer.levels.add(0), throwsUnsupportedError);
    });

    test('custom thresholds change the verdict', () {
      const lenient = OnsetThresholds(softRise: Duration(milliseconds: 60));
      final analyzer = _run(OnsetMode.vowel, [
        ..._quiet(60),
        ..._voice(riseMs: 120),
        ..._quiet(60),
      ], thresholds: lenient);
      expect(analyzer.result!.verdict, OnsetVerdict.soft);
    });

    test('riseFor picks the threshold of the mode', () {
      const t = OnsetThresholds();
      expect(t.riseFor(OnsetMode.vowel), t.softRise);
      expect(t.riseFor(OnsetMode.contact), t.contactSoftRise);
    });
  });
}

double _amp(double db) => math.pow(10, db / 20).toDouble();
