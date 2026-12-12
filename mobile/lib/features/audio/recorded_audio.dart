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
  return AudioStore(
    getApplicationSupportDirectory,
    draftDirectory: getTemporaryDirectory,
  );
});

final class RecordedAudio {
  RecordedAudio({
    required this.fileName,
    required this.duration,
    this.isDraft = false,
  }) {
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
  final bool isDraft;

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
  const AudioStore(this._supportDirectory, {this.draftDirectory});

  final Future<Directory> Function() _supportDirectory;
  final Future<Directory> Function()? draftDirectory;

  String newFileName() {
    final random = Random.secure();
    return '${List.generate(16, (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0')).join()}.wav';
  }

  Future<String> createPath(String fileName, {bool draft = false}) async {
    final file = await _file(fileName, draft: draft);
    await file.parent.create(recursive: true);
    return file.path;
  }

  Future<String> playbackPath(RecordedAudio audio) async =>
      (await _existingFile(audio.fileName, draft: audio.isDraft)).path;

  Future<RecordedAudio> inspect(String fileName, {bool draft = false}) async {
    final bytes = await _boundedRead(fileName, draft: draft);
    return RecordedAudio(
      fileName: fileName,
      duration: _wavDuration(bytes),
      isDraft: draft,
    );
  }

  Future<Uint8List> readForAnalysis(RecordedAudio audio) async {
    final bytes = await _boundedRead(audio.fileName, draft: audio.isDraft);
    if (_wavDuration(bytes) != audio.duration) {
      throw const FormatException('Ses kaydı değişmiş.');
    }
    return bytes;
  }

  Future<RecordedAudio> retain(RecordedAudio audio) async {
    if (!audio.isDraft) return audio;
    final bytes = await readForAnalysis(audio);
    final destination = File(await createPath(audio.fileName));
    await destination.writeAsBytes(bytes, flush: true);
    return RecordedAudio(fileName: audio.fileName, duration: audio.duration);
  }

  Future<void> delete(String fileName, {bool draft = false}) async {
    final file = await _file(fileName, draft: draft);
    try {
      await file.delete();
    } on FileSystemException {
      if (await FileSystemEntity.type(file.path, followLinks: false) !=
          FileSystemEntityType.notFound) {
        rethrow;
      }
    }
  }

  Future<File> _file(String fileName, {required bool draft}) async {
    if (!RecordedAudio.isValidName(fileName)) {
      throw const FormatException('Geçersiz kayıt adı.');
    }
    final directory = await (draft
        ? draftDirectory ?? _supportDirectory
        : _supportDirectory)();
    return File(
      path.join(
        directory.path,
        draft ? 'soz-drafts' : 'soz-recordings',
        fileName,
      ),
    );
  }

  Future<File> _existingFile(String fileName, {required bool draft}) async {
    final file = await _file(fileName, draft: draft);
    if (await FileSystemEntity.type(file.path, followLinks: false) !=
        FileSystemEntityType.file) {
      throw const FormatException('Ses kaydı bulunamadı.');
    }
    return file;
  }

  Future<Uint8List> _boundedRead(String fileName, {required bool draft}) async {
    final file = await _existingFile(fileName, draft: draft);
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
