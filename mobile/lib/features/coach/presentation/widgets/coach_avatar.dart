import 'package:material_ui/material_ui.dart';

import '../../domain/coach_scenarios.dart';

/// Round, colourful tile showing a scenario's icon; also the partner avatar.
class CoachAvatar extends StatelessWidget {
  const CoachAvatar({super.key, required this.style, this.size = 48});

  final CoachScenarioStyle style;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [style.palette.base, style.palette.dark],
        ),
      ),
      child: SizedBox.square(
        dimension: size,
        child: Icon(style.icon, color: Colors.white, size: size * 0.52),
      ),
    ),
  );
}
