import 'dart:typed_data';

/// Sample rate requested from the microphone for every take.
const voiceSampleRate = 16000;

/// Sample rates a stored take may use. The platform can adjust the requested
/// [voiceSampleRate] to match its hardware.
const supportedSampleRates = {
  8000,
  11025,
  16000,
  22050,
  24000,
  32000,
  44100,
  48000,
};

const _headerBytes = 44;

/// Header facts of a validated 16-bit PCM mono WAV file.
final class WavInfo {
  const WavInfo({required this.sampleRate, required this.dataBytes});

  final int sampleRate;
  final int dataBytes;

  Duration get duration => Duration(
    microseconds:
        dataBytes * Duration.microsecondsPerSecond ~/ (sampleRate * 2),
  );
}

/// Wraps little-endian 16-bit mono [pcm] samples in a canonical WAV header.
Uint8List encodeWav(Uint8List pcm, {int sampleRate = voiceSampleRate}) {
  if (!supportedSampleRates.contains(sampleRate)) {
    throw ArgumentError.value(sampleRate, 'sampleRate', 'unsupported');
  }
  final payload = pcm.length - pcm.length % 2;
  final bytes = Uint8List(_headerBytes + payload);
  final data = ByteData.sublistView(bytes);
  void tag(int offset, String value) =>
      bytes.setRange(offset, offset + 4, value.codeUnits);
  tag(0, 'RIFF');
  data.setUint32(4, bytes.length - 8, Endian.little);
  tag(8, 'WAVE');
  tag(12, 'fmt ');
  data
    ..setUint32(16, 16, Endian.little)
    ..setUint16(20, 1, Endian.little)
    ..setUint16(22, 1, Endian.little)
    ..setUint32(24, sampleRate, Endian.little)
    ..setUint32(28, sampleRate * 2, Endian.little)
    ..setUint16(32, 2, Endian.little)
    ..setUint16(34, 16, Endian.little);
  tag(36, 'data');
  data.setUint32(40, payload, Endian.little);
  bytes.setRange(_headerBytes, bytes.length, pcm);
  return bytes;
}

/// Validates a complete WAV file and returns its format.
///
/// Throws [FormatException] unless [bytes] is exactly one well-formed RIFF
/// file holding 16-bit PCM mono audio at a [supportedSampleRates] rate.
WavInfo parseWav(Uint8List bytes) =>
    parseWavHeader(bytes, totalLength: bytes.length);

/// Validates the chunk layout using only the leading [head] bytes of a file
/// that is [totalLength] bytes long, so large takes can be listed without
/// reading their samples.
WavInfo parseWavHeader(Uint8List head, {required int totalLength}) {
  Never invalid() => throw const FormatException('Invalid WAV data');
  if (head.length < 12 || totalLength < _headerBytes) invalid();
  final data = ByteData.sublistView(head);
  int word(int offset) => data.getUint32(offset, Endian.little);
  int half(int offset) => data.getUint16(offset, Endian.little);
  String tag(int offset) =>
      String.fromCharCodes(head.getRange(offset, offset + 4));

  if (tag(0) != 'RIFF' || tag(8) != 'WAVE' || word(4) + 8 != totalLength) {
    invalid();
  }
  int? sampleRate;
  int? dataBytes;
  var offset = 12;
  while (offset + 8 <= totalLength) {
    if (offset + 8 > head.length) invalid();
    final size = word(offset + 4);
    final start = offset + 8;
    final next = start + size + size % 2;
    if (next > totalLength) invalid();
    switch (tag(offset)) {
      case 'fmt ':
        if (sampleRate != null || size < 16 || start + 16 > head.length) {
          invalid();
        }
        final rate = word(start + 4);
        if (half(start) != 1 ||
            half(start + 2) != 1 ||
            !supportedSampleRates.contains(rate) ||
            word(start + 8) != rate * 2 ||
            half(start + 12) != 2 ||
            half(start + 14) != 16) {
          invalid();
        }
        sampleRate = rate;
      case 'data':
        if (dataBytes != null || size == 0 || size.isOdd) invalid();
        dataBytes = size;
    }
    offset = next;
  }
  if (sampleRate == null || dataBytes == null || offset != totalLength) {
    invalid();
  }
  return WavInfo(sampleRate: sampleRate, dataBytes: dataBytes);
}
