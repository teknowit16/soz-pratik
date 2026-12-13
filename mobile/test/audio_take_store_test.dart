import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/audio/data/file_take_store.dart';

import 'audio_wav_fixture.dart';

typedef _Make = Future<TakeStore> Function();

void _contract(String name, _Make make) {
  group(name, () {
    late TakeStore store;
    setUp(() async => store = await make());

    test('saves, finds, reads and lists takes newest first', () async {
      expect(await store.list(), isEmpty);
      expect(await store.find('a1'), isNull);
      final first = await store.save('a1', fakeWav(seconds: 1));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await store.save('b2', fakeWav(seconds: 2));
      expect(first.duration, const Duration(seconds: 1));
      expect(first.sizeBytes, 44 + 32000);
      expect((await store.find('a1'))?.takeId, 'a1');
      expect(await store.read('b2'), fakeWav(seconds: 2));
      expect((await store.list()).map((t) => t.takeId), ['b2', 'a1']);
      expect(await store.playbackUri('a1'), isA<Uri>());
    });

    test('saving an id again replaces the take', () async {
      await store.save('same', fakeWav(seconds: 1));
      await store.save('same', fakeWav(seconds: 3));
      expect(await store.list(), hasLength(1));
      expect((await store.find('same'))?.duration, const Duration(seconds: 3));
    });

    test('announces saves, deletes and delete-all', () async {
      var changes = 0;
      final subscription = store.changes.listen((_) => changes++);
      addTearDown(subscription.cancel);
      await store.save('x', fakeWav());
      await store.delete('x');
      await store.save('y', fakeWav());
      await store.deleteAll();
      await Future<void>.delayed(Duration.zero);
      expect(changes, 4);
    });

    test('delete is idempotent and a missing take is reported', () async {
      await store.save('gone', fakeWav());
      await store.delete('gone');
      await store.delete('gone');
      expect(await store.find('gone'), isNull);
      await expectLater(
        store.read('gone'),
        throwsA(isA<TakeNotFoundException>()),
      );
      await expectLater(
        store.playbackUri('gone'),
        throwsA(isA<TakeNotFoundException>()),
      );
    });

    test('deleteAll removes every take and can be repeated', () async {
      await store.save('one', fakeWav());
      await store.save('two', fakeWav());
      await store.deleteAll();
      await store.deleteAll();
      expect(await store.list(), isEmpty);
      await store.save('three', fakeWav());
      expect(await store.list(), hasLength(1));
    });

    test('rejects unsafe ids and invalid audio', () async {
      for (final id in ['', '../x', 'a/b', r'a\b', '.hidden', 'a b']) {
        await expectLater(
          store.save(id, fakeWav()),
          throwsArgumentError,
          reason: id,
        );
        await expectLater(store.find(id), throwsArgumentError, reason: id);
      }
      for (final bytes in [
        fakeWav(channels: 2),
        fakeWav(seconds: 1).sublist(0, 100),
        Uint8List(10),
      ]) {
        await expectLater(store.save('bad', bytes), throwsFormatException);
      }
      expect(await store.list(), isEmpty);
    });

    test('rejects takes longer than the store allows', () async {
      await expectLater(
        store.save('long', fakeWav(seconds: 601)),
        throwsFormatException,
      );
    });
  });
}

void main() {
  test('exercise ids are valid take ids and random ids are unique', () {
    expect(isValidTakeId('l07-easy-onset-reading'), isTrue);
    expect(isValidTakeId('a' * 96), isTrue);
    expect(isValidTakeId('a' * 97), isFalse);
    final a = newTakeId();
    expect(isValidTakeId(a), isTrue);
    expect(a, hasLength(32));
    expect(newTakeId(), isNot(a));
  });

  _contract('MemoryTakeStore', () async => MemoryTakeStore());

  group('FileTakeStore', () {
    late Directory root;
    late Directory directory;

    setUp(() async {
      root = await Directory.systemTemp.createTemp('soz_take_test_');
      directory = Directory('${root.path}/takes');
    });
    tearDown(() => root.delete(recursive: true));

    _contract('contract', () async {
      final dir = await Directory.systemTemp.createTemp('soz_take_c_');
      addTearDown(() => dir.delete(recursive: true));
      return FileTakeStore(() async => Directory('${dir.path}/takes'));
    });

    test('writes atomically and leaves no temporary files', () async {
      final store = FileTakeStore(() async => directory);
      await store.save('take-1', fakeWav());
      final names = [
        for (final entity in directory.listSync()) entity.uri.pathSegments.last,
      ];
      expect(names, ['take-1.wav']);
      expect(
        (await store.playbackUri('take-1')).toFilePath(),
        '${directory.path}/take-1.wav',
      );
    });

    test('skips damaged and foreign files when listing', () async {
      final store = FileTakeStore(() async => directory);
      await store.save('good', fakeWav());
      File('${directory.path}/broken.wav').writeAsBytesSync(Uint8List(60));
      File('${directory.path}/notes.txt').writeAsStringSync('hi');
      File('${directory.path}/bad name.wav').writeAsBytesSync(fakeWav());
      expect((await store.list()).map((t) => t.takeId), ['good']);
      expect(await store.find('broken'), isNull);
      await expectLater(store.read('broken'), throwsFormatException);
    });

    test('reads legacy retained recordings that use hex names', () async {
      directory.createSync(recursive: true);
      const id = '0123456789abcdef0123456789abcdef';
      File('${directory.path}/$id.wav').writeAsBytesSync(fakeWav(seconds: 2));
      final store = FileTakeStore(() async => directory);
      expect((await store.find(id))?.duration, const Duration(seconds: 2));
    });

    test('deleteAll removes the directory itself', () async {
      final store = FileTakeStore(() async => directory);
      await store.save('one', fakeWav());
      await store.deleteAll();
      expect(directory.existsSync(), isFalse);
      await store.deleteAll();
    });

    test('serialises a replace against a read', () async {
      final store = FileTakeStore(() async => directory);
      await store.save('race', fakeWav());
      final results = await Future.wait<Object>([
        store.save('race', fakeWav(seconds: 2)),
        store.read('race'),
        store.save('race', fakeWav(seconds: 3)),
        store.read('race'),
      ]);
      expect((results[1] as Uint8List).length, 44 + 64000);
      expect((results[3] as Uint8List).length, 44 + 96000);
    });
  });

  group('MemoryTakeStore specifics', () {
    test('keeps takes only for the session and honours maxDuration', () async {
      final store = MemoryTakeStore(maxDuration: const Duration(seconds: 5));
      expect(store.keepsTakesAfterSession, isFalse);
      await expectLater(
        store.save('long', fakeWav(seconds: 6)),
        throwsFormatException,
      );
    });

    test('hands out one playback URL per take and revokes it', () async {
      final urls = _CountingUrls();
      final store = MemoryTakeStore(urls: urls);
      await store.save('t', fakeWav());
      final a = await store.playbackUri('t');
      final b = await store.playbackUri('t');
      expect(a, b);
      expect(urls.created, 1);
      await store.save('t', fakeWav(seconds: 2));
      expect(urls.revoked, [a]);
      await store.delete('t');
      expect(urls.revoked, hasLength(1));
      await store.save('u', fakeWav());
      final c = await store.playbackUri('u');
      await store.deleteAll();
      expect(urls.revoked, contains(c));
    });

    test('copies bytes so callers cannot change a saved take', () async {
      final store = MemoryTakeStore();
      final wav = fakeWav();
      await store.save('t', wav);
      wav[50] = 99;
      final read = await store.read('t');
      expect(read[50], 0);
      read[50] = 7;
      expect((await store.read('t'))[50], 0);
    });

    test('stamps takes with the injected clock', () async {
      final store = MemoryTakeStore(now: () => DateTime.utc(2026, 5, 6));
      final info = await store.save('t', fakeWav());
      expect(info.createdAt, DateTime.utc(2026, 5, 6));
    });
  });
}

class _CountingUrls implements PlaybackUrls {
  int created = 0;
  final revoked = <Uri>[];

  @override
  Uri create(Uint8List wav) => Uri.parse('blob:test/${++created}');

  @override
  void revoke(Uri uri) => revoked.add(uri);
}
