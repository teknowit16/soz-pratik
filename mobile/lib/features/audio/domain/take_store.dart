import 'dart:async';

import 'dart:math';

import 'package:flutter/foundation.dart';

import 'wav.dart';

/// Facts about one stored take, without its audio.
@immutable
final class TakeInfo {
  const TakeInfo({
    required this.takeId,
    required this.createdAt,
    required this.duration,
    required this.sizeBytes,
  });

  final String takeId;
  final DateTime createdAt;
  final Duration duration;
  final int sizeBytes;

  @override
  bool operator ==(Object other) =>
      other is TakeInfo &&
      other.takeId == takeId &&
      other.createdAt == createdAt &&
      other.duration == duration &&
      other.sizeBytes == sizeBytes;

  @override
  int get hashCode => Object.hash(takeId, createdAt, duration, sizeBytes);
}

/// Raised when a take was deleted or never existed.
final class TakeNotFoundException implements Exception {
  const TakeNotFoundException(this.takeId);

  final String takeId;

  @override
  String toString() => 'TakeNotFoundException($takeId)';
}

final _takeIdPattern = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_-]{0,95}$');

/// Take ids double as file names, so they are restricted to letters, digits,
/// `-` and `_` (exercise ids such as `l07-easy-onset-reading` qualify).
bool isValidTakeId(String takeId) => _takeIdPattern.hasMatch(takeId);

/// A fresh random id (32 lowercase hex digits) for takes that belong to no
/// exercise, such as assessment recordings.
String newTakeId() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

void checkTakeId(String takeId) {
  if (!isValidTakeId(takeId)) {
    throw ArgumentError.value(takeId, 'takeId', 'invalid take id');
  }
}

/// Keeps at most one WAV take per id on this device. Saving an id again
/// replaces its take. Audio never leaves the device through a store.
abstract interface class TakeStore {
  /// False when takes live only as long as the current browser tab.
  bool get keepsTakesAfterSession;

  /// Emits after every save and deletion.
  Stream<void> get changes;

  /// All takes, newest first.
  Future<List<TakeInfo>> list();

  /// The take saved under [takeId], or null.
  Future<TakeInfo?> find(String takeId);

  /// Validates [wav] and stores it under [takeId], replacing any older take.
  Future<TakeInfo> save(String takeId, Uint8List wav);

  /// The take's WAV bytes. Throws [TakeNotFoundException].
  Future<Uint8List> read(String takeId);

  /// A URI an audio player can open (`file:` on devices, `blob:` on web).
  /// Throws [TakeNotFoundException].
  Future<Uri> playbackUri(String takeId);

  /// Removes the take; deleting a missing take succeeds.
  Future<void> delete(String takeId);

  /// Removes every take in this store.
  Future<void> deleteAll();
}

/// Creates and releases URIs that play in-memory audio.
abstract interface class PlaybackUrls {
  Uri create(Uint8List wav);
  void revoke(Uri uri);
}

/// `data:` URIs need no cleanup and play everywhere, but cost a base64 copy.
final class DataPlaybackUrls implements PlaybackUrls {
  const DataPlaybackUrls();

  @override
  Uri create(Uint8List wav) => Uri.dataFromBytes(wav, mimeType: 'audio/wav');

  @override
  void revoke(Uri uri) {}
}

/// Validates a take's bytes against the store's length limit.
WavInfo validateTake(Uint8List wav, {required Duration maxDuration}) {
  final info = parseWav(wav);
  if (info.duration > maxDuration) {
    throw const FormatException('Take is longer than allowed');
  }
  return info;
}

/// Takes kept in memory for the life of the app (on web: the browser tab).
final class MemoryTakeStore implements TakeStore {
  MemoryTakeStore({
    this.urls = const DataPlaybackUrls(),
    this.maxDuration = maxStoredTakeDuration,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final PlaybackUrls urls;
  final Duration maxDuration;
  final DateTime Function() _now;
  final _takes = <String, _MemoryTake>{};
  final _changes = StreamController<void>.broadcast();

  @override
  bool get keepsTakesAfterSession => false;

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<TakeInfo>> list() async =>
      [for (final take in _takes.values) take.info]
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Future<TakeInfo?> find(String takeId) async {
    checkTakeId(takeId);
    return _takes[takeId]?.info;
  }

  @override
  Future<TakeInfo> save(String takeId, Uint8List wav) async {
    checkTakeId(takeId);
    final format = validateTake(wav, maxDuration: maxDuration);
    final bytes = Uint8List.fromList(wav);
    final info = TakeInfo(
      takeId: takeId,
      createdAt: _now(),
      duration: format.duration,
      sizeBytes: bytes.length,
    );
    _release(_takes[takeId]);
    _takes[takeId] = _MemoryTake(info, bytes);
    _changes.add(null);
    return info;
  }

  @override
  Future<Uint8List> read(String takeId) async {
    checkTakeId(takeId);
    final take = _takes[takeId];
    if (take == null) throw TakeNotFoundException(takeId);
    return Uint8List.fromList(take.bytes);
  }

  @override
  Future<Uri> playbackUri(String takeId) async {
    checkTakeId(takeId);
    final take = _takes[takeId];
    if (take == null) throw TakeNotFoundException(takeId);
    return take.url ??= urls.create(take.bytes);
  }

  @override
  Future<void> delete(String takeId) async {
    checkTakeId(takeId);
    final take = _takes.remove(takeId);
    if (take == null) return;
    _release(take);
    _changes.add(null);
  }

  @override
  Future<void> deleteAll() async {
    if (_takes.isEmpty) return;
    _takes.values.forEach(_release);
    _takes.clear();
    _changes.add(null);
  }

  void _release(_MemoryTake? take) {
    final url = take?.url;
    if (url != null) urls.revoke(url);
  }
}

/// Longest take any store accepts; recorders stop well before this.
const maxStoredTakeDuration = Duration(minutes: 10);

final class _MemoryTake {
  _MemoryTake(this.info, this.bytes);

  final TakeInfo info;
  final Uint8List bytes;
  Uri? url;
}
