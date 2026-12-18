import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../domain/portrait_image.dart';

/// Round photo or initial, matching the violet planet used on profile cards.
class PortraitAvatar extends StatelessWidget {
  const PortraitAvatar({
    super.key,
    required this.bytes,
    required this.name,
    this.size = 72,
    this.busy = false,
  });

  final Uint8List? bytes;
  final String? name;
  final double size;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final initial = name?.trim().characters.firstOrNull?.toUpperCase();
    final photo = bytes;
    return Semantics(
      image: photo != null,
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: photo == null ? PlanetPalette.violet.gradient : null,
                color: photo == null ? null : SozPalette.violetSoft,
              ),
              child: SizedBox.square(
                dimension: size,
                child: ClipOval(
                  child: photo == null
                      ? Center(
                          child: initial == null
                              ? const Icon(
                                  Icons.person_rounded,
                                  color: Colors.white,
                                )
                              : Text(
                                  initial,
                                  style: Theme.of(context).textTheme.titleLarge
                                      ?.copyWith(color: Colors.white),
                                ),
                        )
                      : Image.memory(
                          photo,
                          key: ValueKey(_photoKey(photo)),
                          fit: BoxFit.cover,
                          gaplessPlayback: false,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.broken_image_rounded,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
            if (busy)
              SizedBox.square(
                dimension: size * 0.38,
                child: const CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

int _photoKey(Uint8List bytes) =>
    Object.hash(bytes.length, bytes.first, bytes.last);

/// What happened when the person chose a photo.
sealed class PortraitPick {
  const PortraitPick();
}

final class PortraitCancelled extends PortraitPick {
  const PortraitCancelled();
}

final class PortraitFailed extends PortraitPick {
  const PortraitFailed();
}

final class PortraitReady extends PortraitPick {
  const PortraitReady(this.png);

  final Uint8List png;
}

/// Opens the gallery. Cancel stays [PortraitCancelled]; a file that cannot be
/// prepared is [PortraitFailed], never a silent null.
Future<PortraitPick> pickPortrait() => portraitChooser();

/// Tests replace this. The app uses the gallery.
PortraitChooser portraitChooser = pickPortraitFromGallery;

typedef PortraitChooser = Future<PortraitPick> Function();

Future<PortraitPick> pickPortraitFromGallery() async {
  try {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );
    if (file == null) return const PortraitCancelled();
    final png = await fitPortrait(await file.readAsBytes());
    if (png == null) return const PortraitFailed();
    return PortraitReady(png);
  } on Object {
    return const PortraitFailed();
  }
}
