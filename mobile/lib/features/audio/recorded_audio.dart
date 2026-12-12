import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

const sampleRate = 16000;
const recordingLimit = Duration(seconds: 30);
// Allow a little time for the platform to finalize the recording at the limit.
const _fileDurationLimit = Duration(seconds: 31);
const maxRecordingBytes = sampleRate * 2 * 31 + 4096;

final audioStoreProvider = Provider<AudioStore>((ref) {
  return AudioStore(getApplicationSupportDirectory);
});

final class RecordedAudio {
  RecordedAudio({required this.fileName, required this.duration}) {
    if (!isValidName(fileName) ||
        duration <= Duration.zero ||
        duration > _fileDurationLimit) {
      throw const FormatException('Geçersiz ses kaydı.');
    }
  }

  static final _fileNamePattern = RegExp(r'^[a-f0-9]{32}\.wav$');

  static bool isValidName(String name) =>
      name.length == 36 && _fileNamePattern.hasMatch(name);

  final String fileName;
  final Duration duration;

  Map<String, Object> toJson() => {
    'fileName': fileName,
    'durationUs': duration.inMicroseconds,
  };

  factory RecordedAudio.fromJson(Map<String, Object?> json) => RecordedAudio(
    fileName: json['fileName'] as String,
    duration: Duration(microseconds: json['durationUs'] as int),
  );
}

class AudioStore {
  const AudioStore(this._documentsDirectory);

  final Future<Directory> Function() _documentsDirectory;

  String newFileName() {
    final random = Random.secure();
    return '${List.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join()}.wav';
  }

  Future<String> createPath(String fileName) async {
    final file = await _file(fileName);
    await file.parent.create(recursive: true);
    return file.path;
  }

  Future<String> playbackPath(RecordedAudio audio) async =>
      (await _existingFile(audio.fileName)).path;

  Future<RecordedAudio> inspect(String fileName) async {
    final bytes = await _boundedRead(fileName);
    return RecordedAudio(fileName: fileName, duration: _wavDuration(bytes));
  }

  Future<Uint8List> readForAnalysis(RecordedAudio audio) async {
    final bytes = await _boundedRead(audio.fileName);
    if (_wavDuration(bytes) != audio.duration) {
      throw const FormatException('Ses kaydı değişmiş.');
    }
    return bytes;
  }

  Future<void> delete(String fileName) async {
    final file = await _file(fileName);
    try {
      await file.delete();
    } on FileSystemException {
      if (await FileSystemEntity.type(file.path, followLinks: false) !=
          FileSystemEntityType.notFound) {
        rethrow;
      }
    }
  }

  Future<File> _file(String fileName) async {
    if (!RecordedAudio.isValidName(fileName)) {
      throw const FormatException('Geçersiz kayıt adı.');
    }
    final documents = await _documentsDirectory();
    return File(path.join(documents.path, 'soz-recordings', fileName));
  }

  Future<File> _existingFile(String fileName) async {
    final file = await _file(fileName);
    if (await FileSystemEntity.type(file.path, followLinks: false) !=
        FileSystemEntityType.file) {
      throw const FormatException('Ses kaydı bulunamadı.');
    }
    return file;
  }

  Future<Uint8List> _boundedRead(String fileName) async {
    final file = await _existingFile(fileName);
    final handle = await file.open();
    try {
      if (await handle.length() > maxRecordingBytes) {
        throw const FormatException('Ses kaydı çok uzun.');
      }
      final bytes = await handle.read(maxRecordingBytes + 1);
      if (bytes.length > maxRecordingBytes) {
        throw const FormatException('Ses kaydı çok uzun.');
      }
      return bytes;
    } finally {
      await handle.close();
    }
  }
}

Duration _wavDuration(Uint8List bytes) {
  Never invalid() => throw const FormatException('Geçersiz WAV kaydı.');
  if (bytes.length < 44) invalid();
  final data = ByteData.sublistView(bytes);
  int word(int offset) => data.getUint32(offset, Endian.little);
  int half(int offset) => data.getUint16(offset, Endian.little);
  String tag(int offset) =>
      String.fromCharCodes(bytes.getRange(offset, offset + 4));

  if (tag(0) != 'RIFF' || tag(8) != 'WAVE' || word(4) + 8 != bytes.length) {
    invalid();
  }
  var formatSeen = false;
  int? sampleBytes;
  var offset = 12;
  while (offset + 8 <= bytes.length) {
    final size = word(offset + 4);
    final start = offset + 8;
    final next = start + size + size % 2;
    if (next > bytes.length) invalid();
    switch (tag(offset)) {
      case 'fmt ':
        if (formatSeen ||
            size < 16 ||
            half(start) != 1 ||
            half(start + 2) != 1 ||
            word(start + 4) != sampleRate ||
            word(start + 8) != sampleRate * 2 ||
            half(start + 12) != 2 ||
            half(start + 14) != 16) {
          invalid();
        }
        formatSeen = true;
      case 'data':
        if (sampleBytes != null || size == 0 || size.isOdd) invalid();
        sampleBytes = size;
    }
    offset = next;
  }
  if (!formatSeen || sampleBytes == null || offset != bytes.length) invalid();
  final duration = Duration(
    microseconds:
        sampleBytes * Duration.microsecondsPerSecond ~/ (sampleRate * 2),
  );
  if (duration > _fileDurationLimit) invalid();
  return duration;
}
