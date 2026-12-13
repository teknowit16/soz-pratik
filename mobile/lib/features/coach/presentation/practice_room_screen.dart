import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import 'coach_room.dart';
import 'scenario_picker.dart';

/// The Coach tab: pick a scenario (or free chat), then practise with the AI
/// partner. The partner is always the real AI and needs the learner's consent.
class PracticeRoomScreen extends ConsumerStatefulWidget {
  const PracticeRoomScreen({super.key});

  @override
  ConsumerState<PracticeRoomScreen> createState() => _PracticeRoomScreenState();
}

class _PracticeRoomScreenState extends ConsumerState<PracticeRoomScreen> {
  /// Null shows the picker; otherwise the open room (scenario null = free chat).
  ({RoleplayScenario? scenario})? _room;

  void _open(RoleplayScenario? scenario) =>
      setState(() => _room = (scenario: scenario));

  void _close() => setState(() => _room = null);

  @override
  Widget build(BuildContext context) {
    final room = _room;
    return Material(
      color: Colors.transparent,
      child: room == null
          ? CoachScenarioPicker(
              onOpenScenario: _open,
              onOpenFreeChat: () => _open(null),
            )
          : CoachRoom(
              key: ValueKey(room.scenario),
              scenario: room.scenario,
              onExit: _close,
            ),
    );
  }
}
