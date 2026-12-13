import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';

import '../../application/chat_controller.dart';
import '../../application/coach_providers.dart';
import '../../application/coach_voice_controller.dart';

/// Reads one partner reply aloud; while it loads or plays it becomes a stop
/// button. Hidden when this build has no server for text-to-speech.
class ListenButton extends ConsumerWidget {
  const ListenButton({super.key, required this.config, required this.text});

  final ChatConfig config;
  final String text;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(coachEndpointAvailableProvider) != true) {
      return const SizedBox.shrink();
    }
    final l10n = context.l10n;
    final voice = ref.watch(coachVoiceProvider(config));
    final controller = ref.read(coachVoiceProvider(config).notifier);
    final active =
        voice.speech != CoachSpeechPhase.idle && voice.speechText == text;
    final loading = active && voice.speech == CoachSpeechPhase.loading;
    return TextButton.icon(
      onPressed: voice.isBusy
          ? null
          : active
          ? controller.stopSpeaking
          : () => controller.speak(text),
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 40),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        tapTargetSize: MaterialTapTargetSize.padded,
      ),
      icon: loading
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(
              active ? Icons.stop_circle_outlined : Icons.volume_up_rounded,
              size: 20,
            ),
      label: Text(
        active ? l10n.coachVoiceStopListening : l10n.coachVoiceListen,
      ),
    );
  }
}
