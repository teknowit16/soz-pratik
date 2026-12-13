import 'dart:typed_data';

/// Turns synthesised speech into a URI a [TakePlayer] can open and releases
/// it afterwards. Clips are short-lived and never listed or saved as takes.
abstract interface class SpeechClips {
  Future<Uri> create(Uint8List audio, {required String mimeType});
  Future<void> release(Uri uri);
}

/// `data:` URIs need no cleanup and work everywhere that has no better option.
final class DataSpeechClips implements SpeechClips {
  const DataSpeechClips();

  @override
  Future<Uri> create(Uint8List audio, {required String mimeType}) async =>
      Uri.dataFromBytes(audio, mimeType: mimeType);

  @override
  Future<void> release(Uri uri) async {}
}
