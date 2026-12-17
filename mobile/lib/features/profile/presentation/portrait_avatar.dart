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
  });

  final Uint8List? bytes;
  final String? name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final initial = name?.trim().characters.firstOrNull?.toUpperCase();
    final photo = bytes;
    return Semantics(
      image: photo != null,
      child: DecoratedBox(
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
                        ? const Icon(Icons.person_rounded, color: Colors.white)
                        : Text(
                            initial,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(color: Colors.white),
                          ),
                  )
                : Image.memory(photo, fit: BoxFit.cover, gaplessPlayback: true),
          ),
        ),
      ),
    );
  }
}

/// Opens the gallery and returns a small PNG, or null when the person cancels
/// or the file cannot be used.
Future<Uint8List?> pickPortrait() async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: 512,
    imageQuality: 80,
  );
  if (file == null) return null;
  return fitPortrait(await file.readAsBytes());
}
