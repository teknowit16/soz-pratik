import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/audio/audio.dart';

import 'audio_wav_fixture.dart';

void main() {
  late Directory directory;
  late AudioStore store;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('soz_audio_test_');
    store = AudioStore(() async => directory);
  });
  tearDown(() async => directory.delete(recursive: true));

  test(
    'reads validated relative 16 kHz WAV and deletes idempotently',
    () async {
      final name = store.newFileName();
      final file = File(await store.createPath(name));
      final bytes = fakeWav(seconds: 2);
      await file.writeAsBytes(bytes);

      final audio = await store.inspect(name);
      expect(audio.duration, const Duration(seconds: 2));
      expect(audio.fileName, name);
      expect(await store.playbackPath(audio), file.path);
      expect(await store.readForAnalysis(audio), bytes);
      await store.delete(name);
      await store.delete(name);
      expect(await file.exists(), isFalse);
      await expectLater(store.playbackPath(audio), throwsFormatException);
    },
  );

  test('rejects traversal, wrong format, and oversized WAV data', () async {
    await expectLater(store.createPath('../test.wav'), throwsFormatException);
    final name = store.newFileName();
    final file = File(await store.createPath(name));
    for (final bytes in [
      fakeWav(rate: 8000),
      fakeWav(channels: 2),
      fakeWav(seconds: 32),
      fakeWav(seconds: 1).sublist(0, 100),
    ]) {
      await file.writeAsBytes(bytes);
      await expectLater(store.inspect(name), throwsFormatException);
    }
  });

  test('does not send bytes whose duration no longer matches', () async {
    final name = store.newFileName();
    final file = File(await store.createPath(name));
    await file.writeAsBytes(fakeWav());
    final metadata = await store.inspect(name);
    await file.writeAsBytes(fakeWav(seconds: 2));
    await expectLater(store.readForAnalysis(metadata), throwsFormatException);
  });
}
