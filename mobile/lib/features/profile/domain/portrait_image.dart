import 'dart:typed_data';
import 'dart:ui' as ui;

/// Shrinks a chosen photo to a small PNG that can live in the local profile.
Future<Uint8List?> fitPortrait(Uint8List bytes) async {
  if (bytes.isEmpty || bytes.length > 8 * 1024 * 1024) return null;
  try {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 256);
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (data == null) return null;
    final png = data.buffer.asUint8List();
    if (png.isEmpty || png.length > 120000) return null;
    return png;
  } on Exception {
    return null;
  }
}
