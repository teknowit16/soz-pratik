import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/audio/audio.dart';

import 'audio_wav_fixture.dart';

Uint8List _pcm(Iterable<int> samples) {
  final bytes = ByteData(samples.length * 2);
  var i = 0;
  for (final sample in samples) {
    bytes.setInt16(i, sample, Endian.little);
    i += 2;
  }
  return bytes.buffer.asUint8List();
}

Iterable<int> _sine(int count, {required double amplitude, int rate = 16000}) =>
    List.generate(
      count,
      (n) => (amplitude * math.sin(2 * math.pi * 440 * n / rate)).round(),
    );

void main() {
  group('wav', () {
    test('encodes a canonical header that parses back', () {
      final wav = encodeWav(_pcm(_sine(16000, amplitude: 8000)));
      final info = parseWav(wav);
      expect(info.sampleRate, 16000);
      expect(info.dataBytes, 32000);
      expect(info.duration, const Duration(seconds: 1));
      expect(wav.length, 44 + 32000);
    });

    test('keeps the platform sample rate and rejects unknown ones', () {
      final wav = encodeWav(Uint8List(96000), sampleRate: 48000);
      expect(parseWav(wav).duration, const Duration(seconds: 1));
      expect(
        () => encodeWav(Uint8List(10), sampleRate: 12345),
        throwsArgumentError,
      );
    });

    test('drops a dangling odd byte', () {
      final wav = encodeWav(Uint8List(9));
      expect(parseWav(wav).dataBytes, 8);
    });

    test('rejects stereo, truncated, empty and foreign data', () {
      for (final bytes in [
        fakeWav(channels: 2),
        fakeWav(seconds: 1).sublist(0, 100),
        Uint8List(0),
        Uint8List.fromList(List.filled(100, 7)),
        encodeWav(Uint8List(0)),
      ]) {
        expect(() => parseWav(bytes), throwsFormatException);
      }
    });

    test('lists a take from its header alone', () {
      final wav = fakeWav(seconds: 2);
      final info = parseWavHeader(
        Uint8List.sublistView(wav, 0, 64),
        totalLength: wav.length,
      );
      expect(info.duration, const Duration(seconds: 2));
    });
  });

  group('PcmLevelMeter', () {
    test('reports digital silence as silenceDb', () {
      final meter = PcmLevelMeter(sampleRate: 16000);
      final frames = meter.add(Uint8List(160 * 2 * 3));
      expect(frames, hasLength(3));
      expect(frames.first.rmsDb, silenceDb);
      expect(frames.first.peakDb, silenceDb);
      expect(frames.first.clipped, isFalse);
    });

    test('measures a half-scale sine near -9 dBFS RMS', () {
      final meter = PcmLevelMeter(sampleRate: 16000);
      final frames = meter.add(_pcm(_sine(1600, amplitude: 16384)));
      expect(frames, hasLength(10));
      // RMS of a sine is peak / sqrt(2): -6.02 - 3.01 dBFS.
      expect(frames[5].rmsDb, closeTo(-9.03, 0.3));
      expect(frames[5].peakDb, closeTo(-6.02, 0.1));
    });

    test('flags full-scale clipping', () {
      final meter = PcmLevelMeter(sampleRate: 16000);
      final frames = meter.add(_pcm(List.filled(160, 32767)));
      expect(frames.single.clipped, isTrue);
      expect(frames.single.rmsDb, closeTo(0, 0.01));
    });

    test('handles chunks that split samples and frames anywhere', () {
      final pcm = _pcm(_sine(480, amplitude: 10000));
      final whole = PcmLevelMeter(sampleRate: 16000).add(pcm);
      final split = PcmLevelMeter(sampleRate: 16000);
      final pieces = <LevelFrame>[];
      for (var i = 0; i < pcm.length; i += 7) {
        pieces.addAll(
          split.add(Uint8List.sublistView(pcm, i, math.min(i + 7, pcm.length))),
        );
      }
      expect(pieces, hasLength(whole.length));
      for (final (i, frame) in pieces.indexed) {
        expect(frame.rmsDb, closeTo(whole[i].rmsDb, 1e-9));
      }
    });

    test('downmixes stereo to mono', () {
      final meter = PcmLevelMeter(sampleRate: 16000, channels: 2);
      final frames = meter.add(_pcm(List.generate(320, (n) => 8000)));
      expect(frames, hasLength(1));
      expect(frames.single.rmsDb, closeTo(-12.2, 0.2));
    });

    test('meterFraction maps dBFS to 0..1 and clamps', () {
      expect(meterFraction(0), 1);
      expect(meterFraction(-30), closeTo(0.5, 1e-9));
      expect(meterFraction(-60), 0);
      expect(meterFraction(-90), 0);
      expect(meterFraction(6), 1);
    });
  });
}
