import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import '../domain/speech_clips.dart';
import '../domain/take_store.dart';

/// Browser takes stay in memory and end with the tab. Voice recordings are
/// sensitive and browsers are often shared or evict site storage on their
/// own schedule, so the web app never writes audio to persistent storage.
TakeStore createTakeStore({required bool drafts}) =>
    MemoryTakeStore(urls: const _BlobPlaybackUrls());

/// `getUserMedia` exists only in secure contexts (HTTPS or localhost).
Future<bool> microphoneApiAvailable() async {
  final secure =
      globalContext.getProperty<JSBoolean?>('isSecureContext'.toJS)?.toDart ??
      false;
  final navigator = globalContext.getProperty<JSObject?>('navigator'.toJS);
  final devices = navigator?.getProperty<JSObject?>('mediaDevices'.toJS);
  return secure && devices != null && devices.has('getUserMedia');
}

final class _BlobPlaybackUrls implements PlaybackUrls {
  const _BlobPlaybackUrls();

  @override
  Uri create(Uint8List wav) => Uri.parse(
    _createObjectUrl(
      _Blob(<JSAny>[wav.toJS].toJS, _BlobOptions(type: 'audio/wav')),
    ).toDart,
  );

  @override
  void revoke(Uri uri) => _revokeObjectUrl(uri.toString().toJS);
}

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSAny> parts, _BlobOptions options);
}

extension type _BlobOptions._(JSObject _) implements JSObject {
  external factory _BlobOptions({String type});
}

@JS('URL.createObjectURL')
external JSString _createObjectUrl(_Blob blob);

@JS('URL.revokeObjectURL')
external void _revokeObjectUrl(JSString url);

SpeechClips createSpeechClips() => const _BlobSpeechClips();

final class _BlobSpeechClips implements SpeechClips {
  const _BlobSpeechClips();

  @override
  Future<Uri> create(Uint8List audio, {required String mimeType}) async =>
      Uri.parse(
        _createObjectUrl(
          _Blob(<JSAny>[audio.toJS].toJS, _BlobOptions(type: mimeType)),
        ).toDart,
      );

  @override
  Future<void> release(Uri uri) async => _revokeObjectUrl(uri.toString().toJS);
}
