import 'dart:typed_data';
import 'dart:ui' as ui;

/// Largest PNG kept in the on-device profile.
const maxPortraitBytes = 120000;

/// Largest base64 text accepted when a profile is read back.
const maxPortraitBase64Length = 160000;

/// Shrinks a chosen photo to a small PNG. Returns null when the bytes are
/// empty, larger than 8 MB, or not a picture that can be decoded.
Future<Uint8List?> fitPortrait(Uint8List bytes) async {
  if (bytes.isEmpty || bytes.length > 8 * 1024 * 1024) return null;
  try {
    for (final width in const [320, 256, 192, 128, 96, 64]) {
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: width);
      try {
        final frame = await codec.getNextFrame();
        final image = frame.image;
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        image.dispose();
        if (data == null) continue;
        final png = data.buffer.asUint8List();
        if (png.isNotEmpty && png.length <= maxPortraitBytes) {
          return Uint8List.fromList(png);
        }
      } finally {
        codec.dispose();
      }
    }
  } on Object {
    return null;
  }
  return null;
}
