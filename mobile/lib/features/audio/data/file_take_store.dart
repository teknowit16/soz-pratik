import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:path/path.dart' as p;

import '../domain/take_store.dart';
import '../domain/wav.dart';

/// Takes stored as `<takeId>.wav` files in one private app directory.
///
/// Writes go through a temporary file and a rename, so a crash never leaves
/// a half-written take behind. Each file's modification time is its
/// creation time: replacing a take rewrites the file.
final class FileTakeStore implements TakeStore {
  FileTakeStore(
    this._directory, {
    this.maxDuration = maxStoredTakeDuration,
    this.keepsTakesAfterSession = true,
  });

  final Future<Directory> Function() _directory;
  final Duration maxDuration;
  final _changes = StreamController<void>.broadcast();
  Future<void> _pending = Future.value();

  @override
  final bool keepsTakesAfterSession;

  int get _maxBytes => 4096 + maxDuration.inSeconds * 48000 * 2;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<TakeInfo>> list() => _serialize(() async {
    final directory = await _directory();
    if (!await directory.exists()) return <TakeInfo>[];
    final takes = <TakeInfo>[];
    await for (final entity in directory.list(followLinks: false)) {
      if (entity is! File || p.extension(entity.path) != '.wav') continue;
      final takeId = p.basenameWithoutExtension(entity.path);
      if (!isValidTakeId(takeId)) continue;
      try {
        takes.add(await _inspect(takeId, entity));
      } on FormatException {
        // A damaged or foreign file is not a take; leave it out of the list.
      } on FileSystemException {
        // Deleted while listing.
      }
    }
    return takes..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  });

  @override
  Future<TakeInfo?> find(String takeId) => _serialize(() async {
    final file = await _file(takeId);
    try {
      return await _inspect(takeId, file);
    } on FileSystemException {
      return null;
    } on FormatException {
      // A damaged file is not a playable take; saving again replaces it.
      return null;
    }
  });

  @override
  Future<TakeInfo> save(String takeId, Uint8List wav) => _serialize(() async {
    final file = await _file(takeId);
    validateTake(wav, maxDuration: maxDuration);
    await file.parent.create(recursive: true);
    final temporary = File('${file.path}.${_suffix()}.part');
    try {
      await temporary.writeAsBytes(wav, flush: true);
      await temporary.rename(file.path);
    } catch (_) {
      await _deleteQuietly(temporary);
      rethrow;
    }
    _changes.add(null);
    return _inspect(takeId, file);
  });

  @override
  Future<Uint8List> read(String takeId) => _serialize(() async {
    final file = await _file(takeId);
    final RandomAccessFile handle;
    try {
      handle = await file.open();
    } on FileSystemException {
      throw TakeNotFoundException(takeId);
    }
    try {
      final length = await handle.length();
      if (length > _maxBytes) throw const FormatException('Take too large');
      final bytes = await handle.read(length);
      validateTake(bytes, maxDuration: maxDuration);
      return bytes;
    } finally {
      await handle.close();
    }
  });

  @override
  Future<Uri> playbackUri(String takeId) => _serialize(() async {
    final file = await _file(takeId);
    if (await FileSystemEntity.type(file.path, followLinks: false) !=
        FileSystemEntityType.file) {
      throw TakeNotFoundException(takeId);
    }
    return file.uri;
  });

  @override
  Future<void> delete(String takeId) => _serialize(() async {
    final file = await _file(takeId);
    if (await _deleteQuietly(file)) _changes.add(null);
  });

  @override
  Future<void> deleteAll() => _serialize(() async {
    final directory = await _directory();
    if (!await directory.exists()) return;
    await directory.delete(recursive: true);
    _changes.add(null);
  });

  Future<File> _file(String takeId) async {
    checkTakeId(takeId);
    return File(p.join((await _directory()).path, '$takeId.wav'));
  }

  Future<TakeInfo> _inspect(String takeId, File file) async {
    final stat = await file.stat();
    if (stat.type != FileSystemEntityType.file) {
      throw FileSystemException('Not a take', file.path);
    }
    if (stat.size > _maxBytes) throw const FormatException('Take too large');
    final handle = await file.open();
    final Uint8List head;
    try {
      head = await handle.read(4096);
    } finally {
      await handle.close();
    }
    final format = parseWavHeader(head, totalLength: stat.size);
    if (format.duration > maxDuration) {
      throw const FormatException('Take too long');
    }
    return TakeInfo(
      takeId: takeId,
      createdAt: stat.modified,
      duration: format.duration,
      sizeBytes: stat.size,
    );
  }

  static Future<bool> _deleteQuietly(File file) async {
    try {
      await file.delete();
      return true;
    } on FileSystemException {
      if (await FileSystemEntity.type(file.path, followLinks: false) !=
          FileSystemEntityType.notFound) {
        rethrow;
      }
      return false;
    }
  }

  static String _suffix() {
    final random = Random.secure();
    return List.generate(
      6,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  // One operation at a time keeps a replace from racing a read or delete.
  Future<T> _serialize<T>(Future<T> Function() action) {
    final result = _pending.then((_) => action());
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }
}
