import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:record/record.dart';

import 'recorded_audio.dart';

final audioCaptureFactoryProvider = Provider<AudioCapture Function()>((ref) {
  return DeviceAudioCapture.new;
});

enum MicrophoneAccess { granted, denied, settingsRequired }

abstract interface class AudioCapture {
  Future<MicrophoneAccess> requestMicrophone();
  Future<bool> openMicrophoneSettings();
  Future<void> start(String path);
  Future<bool> stop();
  Future<void> cancel();
  Future<void> dispose();
}

final class DeviceAudioCapture implements AudioCapture {
  AudioRecorder? _recorder;

  @override
  Future<MicrophoneAccess> requestMicrophone() async {
    final permission = await Permission.microphone.request();
    if (permission.isGranted) return MicrophoneAccess.granted;
    if (permission.isPermanentlyDenied || permission.isRestricted) {
      return MicrophoneAccess.settingsRequired;
    }
    return MicrophoneAccess.denied;
  }

  @override
  Future<bool> openMicrophoneSettings() => openAppSettings();

  @override
  Future<void> start(String path) async {
    final recorder = _recorder ??= AudioRecorder();
    await recorder.start(
      const RecordConfig(
        encoder: AudioEncoder.wav,
        sampleRate: sampleRate,
        numChannels: 1,
      ),
      path: path,
    );
  }

  @override
  Future<bool> stop() async => await _recorder?.stop() != null;

  @override
  Future<void> cancel() async {
    await _recorder?.cancel();
  }

  @override
  Future<void> dispose() async {
    final recorder = _recorder;
    _recorder = null;
    await recorder?.dispose();
  }
}
