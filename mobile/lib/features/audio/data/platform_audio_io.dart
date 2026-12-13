import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/speech_clips.dart';
import '../domain/take_store.dart';
import 'file_take_store.dart';

/// Takes live in the private app-support directory (kept until deleted);
/// drafts live in the cache directory, which the system may clear.
TakeStore createTakeStore({required bool drafts}) => FileTakeStore(
  () async => Directory(
    p.join(
      (await (drafts
              ? getTemporaryDirectory()
              : getApplicationSupportDirectory()))
          .path,
      drafts ? 'soz-drafts' : 'soz-recordings',
    ),
  ),
  keepsTakesAfterSession: !drafts,
);

Future<bool> microphoneApiAvailable() async => true;

SpeechClips createSpeechClips() => _FileSpeechClips();

/// Writes each clip to the cache directory and deletes it on release.
final class _FileSpeechClips implements SpeechClips {
  int _counter = 0;

  @override
  Future<Uri> create(Uint8List audio, {required String mimeType}) async {
    final directory = Directory(
      p.join((await getTemporaryDirectory()).path, 'soz-speech'),
    );
    await directory.create(recursive: true);
    final extension = mimeType.contains('wav') ? 'wav' : 'mp3';
    final file = File(
      p.join(
        directory.path,
        'clip-${DateTime.now().microsecondsSinceEpoch}-${_counter++}.$extension',
      ),
    );
    await file.writeAsBytes(audio, flush: true);
    return file.uri;
  }

  @override
  Future<void> release(Uri uri) async {
    try {
      await File.fromUri(uri).delete();
    } on FileSystemException {
      // Already gone.
    }
  }
}
