import 'dart:typed_data';

/// Structurally valid silence, with no voice or personal data.
Uint8List fakeWav({int seconds = 1, int rate = 16000, int channels = 1}) {
  final payload = seconds * rate * channels * 2;
  final result = Uint8List(44 + payload);
  final data = ByteData.sublistView(result);
  void tag(int offset, String value) =>
      result.setRange(offset, offset + 4, value.codeUnits);
  void short(int offset, int value) =>
      data.setUint16(offset, value, Endian.little);
  void long(int offset, int value) =>
      data.setUint32(offset, value, Endian.little);
  tag(0, 'RIFF');
  long(4, result.length - 8);
  tag(8, 'WAVE');
  tag(12, 'fmt ');
  long(16, 16);
  short(20, 1);
  short(22, channels);
  long(24, rate);
  long(28, rate * channels * 2);
  short(32, channels * 2);
  short(34, 16);
  tag(36, 'data');
  long(40, payload);
  return result;
}
