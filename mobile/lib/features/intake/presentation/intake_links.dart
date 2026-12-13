import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/coach/presentation/coach_room.dart';
import 'package:soz_pratik/features/journey/application/journey_providers.dart';
import 'package:soz_pratik/features/journey/domain/exercise_spec.dart';
import 'package:soz_pratik/features/journey/presentation/sheet/level_sheet.dart';

/// Opens a journey level when this build has it. Otherwise a short note.
Future<void> openIntakeLevel(
  BuildContext context,
  WidgetRef ref,
  int level,
) async {
  final catalog = ref.read(journeyCatalogProvider).asData?.value;
  final progress = ref.read(journeyProgressProvider).asData?.value;
  final match = catalog?.levels.where((item) => item.number == level);
  final found = match == null || match.isEmpty ? null : match.first;
  if (found == null || progress == null) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.l10n.intakeLevelMissing)));
    return;
  }
  await showLevelSheet(context, progress: progress.of(found));
}

Future<void> openIntakeCoach(BuildContext context, RoleplayScenario scenario) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (routeContext) => CoachRoom(
        scenario: scenario,
        onExit: () => Navigator.of(routeContext).pop(),
      ),
    ),
  );
}
