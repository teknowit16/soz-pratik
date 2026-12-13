import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import '../domain/level_meter.dart';
import '../domain/voice_recorder.dart';
import '../domain/wav.dart';
import 'platform_audio.dart';

/// Records through the `record` plugin's PCM stream on every platform
/// (record_web's AudioWorklet in browsers) and builds the WAV in Dart.
///
/// Levels come from the PCM samples themselves rather than the plugin's
/// polled `onAmplitudeChanged`, which reports a peak on some platforms and an
/// average on others at timer resolution. Measuring here gives the same
/// 10 ms RMS frames everywhere, which the onset analyser depends on.
///
/// Automatic gain, echo cancellation and noise suppression stay off: each one
/// reshapes the loudness envelope that easy-onset feedback measures.
final class RecordVoiceRecorder implements VoiceRecorder {
  RecordVoiceRecorder({AudioRecorder Function()? createRecorder})
    : _createRecorder = createRecorder ?? AudioRecorder.new;

  static const config = RecordConfig(
    encoder: AudioEncoder.pcm16bits,
    sampleRate: voiceSampleRate,
    numChannels: 1,
  );

  final AudioRecorder Function() _createRecorder;
  AudioRecorder? _recorder;
  StreamSubscription<Uint8List>? _audio;
  StreamSubscription<RecordState>? _state;
  Completer<void>? _ended;
  BytesBuilder? _pcm;
  int _sampleRate = voiceSampleRate;
  int _channels = 1;
  bool _stopping = false;

  @override
  Future<MicAccess> requestAccess() async {
    if (!await microphoneApiAvailable()) return MicAccess.unsupported;
    try {
      final status = await Permission.microphone.request();
      if (status.isGranted || status.isLimited) return MicAccess.granted;
      if (status.isPermanentlyDenied || status.isRestricted) {
        return MicAccess.blocked;
      }
      return MicAccess.denied;
    } on MissingPluginException {
      return MicAccess.unsupported;
    }
  }

  @override
  Future<bool> openSettings() async {
    try {
      return await openAppSettings();
    } on MissingPluginException {
      return false;
    }
  }

  @override
  Future<void> start({
    required bool keepAudio,
    required void Function(LevelFrame frame) onLevel,
    required void Function() onInterrupted,
  }) async {
    await _release();
    final recorder = _recorder ??= _createRecorder();
    _sampleRate = voiceSampleRate;
    _channels = 1;
    _stopping = false;
    await recorder.setOnConfigChanged((effective) {
      _sampleRate = effective.sampleRate;
      _channels = effective.numChannels;
    });
    final stream = await recorder.startStream(config);
    final meter = PcmLevelMeter(sampleRate: _sampleRate, channels: _channels);
    final pcm = _pcm = keepAudio ? BytesBuilder(copy: false) : null;
    final ended = _ended = Completer<void>();
    void interrupted() {
      if (!_stopping) onInterrupted();
    }

    _state = recorder.onStateChanged().listen((state) {
      if (state != RecordState.record) interrupted();
    });
    _audio = stream.listen(
      (chunk) {
        if (pcm != null) pcm.add(_mono(chunk));
        meter.add(chunk).forEach(onLevel);
      },
      onError: (Object _) => interrupted(),
      onDone: () {
        if (!ended.isCompleted) ended.complete();
        interrupted();
      },
    );
  }

  @override
  Future<RecordedTake?> stop() async {
    final recorder = _recorder;
    if (recorder == null) return null;
    _stopping = true;
    await recorder.stop();
    // The stream delivers its last buffers before it closes.
    await _ended?.future.timeout(const Duration(seconds: 2), onTimeout: () {});
    final pcm = _pcm?.takeBytes();
    final rate = _sampleRate;
    await _release();
    if (pcm == null || pcm.length < 2) return null;
    if (!supportedSampleRates.contains(rate)) {
      throw StateError('Unsupported microphone sample rate $rate');
    }
    final wav = encodeWav(pcm, sampleRate: rate);
    return RecordedTake(wav: wav, duration: parseWav(wav).duration);
  }

  @override
  Future<void> cancel() async {
    _stopping = true;
    try {
      await _recorder?.cancel();
    } finally {
      await _release();
    }
  }

  @override
  Future<void> dispose() async {
    _stopping = true;
    final recorder = _recorder;
    _recorder = null;
    await _release();
    await recorder?.dispose();
  }

  Uint8List _mono(Uint8List chunk) {
    if (_channels != 2) return Uint8List.fromList(chunk);
    final input = ByteData.sublistView(chunk);
    final frames = chunk.length ~/ 4;
    final output = Uint8List(frames * 2);
    final view = ByteData.sublistView(output);
    for (var i = 0; i < frames; i++) {
      final left = input.getInt16(i * 4, Endian.little);
      final right = input.getInt16(i * 4 + 2, Endian.little);
      view.setInt16(i * 2, (left + right) ~/ 2, Endian.little);
    }
    return output;
  }

  Future<void> _release() async {
    final audio = _audio;
    final state = _state;
    _audio = null;
    _state = null;
    _pcm = null;
    _ended = null;
    await audio?.cancel();
    await state?.cancel();
  }
}
