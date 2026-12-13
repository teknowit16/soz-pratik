import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../../domain/journey_models.dart';
import 'planet_painter.dart';

/// A rasterised procedural planet. It is decorative: callers provide the
/// semantics of whatever it illustrates.
class PlanetSphere extends StatelessWidget {
  const PlanetSphere({
    super.key,
    required this.look,
    required this.size,
    this.locked = false,
    this.variant = 0,
  });

  final PlanetLook look;
  final double size;
  final bool locked;

  /// Usually the level number; picks one of [planetVariants] surfaces.
  final int variant;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: CustomPaint(
        size: Size.square(size),
        painter: PlanetPainter(
          style: look.style,
          palette: PlanetPalette.byName(look.palette) ?? PlanetPalette.violet,
          locked: locked,
          variant: variant,
        ),
      ),
    ),
  );
}
