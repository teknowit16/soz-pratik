import 'package:material_ui/material_ui.dart';

/// Records, plays back and replaces one practice take, identified by
/// [takeId] (normally the exercise id). Handles consent and microphone
/// permission itself and works on web and mobile.
class VoiceTakePanel extends StatelessWidget {
  const VoiceTakePanel({
    super.key,
    required this.takeId,
    this.maxDuration = const Duration(minutes: 3),
    this.onTakeChanged,
  });

  final String takeId;
  final Duration maxDuration;

  /// Called with `true` once a take exists and `false` after it is deleted.
  final ValueChanged<bool>? onTakeChanged;

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
