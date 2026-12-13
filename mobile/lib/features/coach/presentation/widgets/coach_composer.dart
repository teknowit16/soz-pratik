import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../../application/chat_controller.dart';
import '../../application/coach_providers.dart';
import '../../application/coach_voice_controller.dart';
import '../../domain/coach_models.dart';
import 'chat_input_bar.dart';
import 'coach_failure_text.dart';

/// Everything under the transcript: the text field with a microphone button,
/// the recording and transcribing states, the spoken-reply status and the
/// problems voice can run into.
class CoachComposer extends ConsumerWidget {
  const CoachComposer({
    super.key,
    required this.config,
    required this.enabled,
    required this.onSend,
    required this.ensureConsent,
    this.hint,
  });

  final ChatConfig config;
  final bool enabled;
  final ValueChanged<String> onSend;

  /// Resolves to whether the user allows AI replies, asking when undecided.
  final Future<bool> Function() ensureConsent;
  final String? hint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final available = ref.watch(coachEndpointAvailableProvider) == true;
    if (!available) {
      return ChatInputBar(enabled: enabled, onSend: onSend, hint: hint);
    }
    final voice = ref.watch(coachVoiceProvider(config));
    final controller = ref.read(coachVoiceProvider(config).notifier);

    Future<void> startVoice() async {
      if (!await ensureConsent() || !context.mounted) return;
      await controller.startRecording();
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (voice.hasProblem)
          _Problem(voice: voice, onDismiss: controller.dismissProblem),
        if (voice.speech != CoachSpeechPhase.idle)
          _SpeechStatus(
            loading: voice.speech == CoachSpeechPhase.loading,
            onStop: controller.stopSpeaking,
          ),
        if (voice.isBusy)
          _RecordingPanel(
            voice: voice,
            onStop: controller.stopRecording,
            onCancel: controller.cancelRecording,
          )
        else ...[
          ChatInputBar(
            enabled: enabled,
            onSend: onSend,
            hint: hint,
            onMic: startVoice,
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _RepliesAloudToggle(
              value: ref.watch(coachRepliesAloudProvider),
              onChanged: (value) {
                ref.read(coachRepliesAloudProvider.notifier).set(value: value);
                if (!value) controller.stopSpeaking();
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _RepliesAloudToggle extends StatelessWidget {
  const _RepliesAloudToggle({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FilterChip(
      avatar: Icon(
        value ? Icons.volume_up_rounded : Icons.volume_off_rounded,
        size: 18,
      ),
      label: Text(l10n.coachVoiceRepliesAloud),
      selected: value,
      onSelected: onChanged,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}

class _SpeechStatus extends StatelessWidget {
  const _SpeechStatus({required this.loading, required this.onStop});

  final bool loading;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            Icon(
              loading ? Icons.hourglass_top_rounded : Icons.graphic_eq_rounded,
              color: SozPalette.violet,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                loading
                    ? l10n.coachVoiceSpeechLoading
                    : l10n.coachVoiceSpeaking,
              ),
            ),
            TextButton(
              onPressed: onStop,
              child: Text(l10n.coachVoiceStopListening),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecordingPanel extends StatelessWidget {
  const _RecordingPanel({
    required this.voice,
    required this.onStop,
    required this.onCancel,
  });

  final CoachVoiceState voice;
  final VoidCallback onStop;
  final VoidCallback onCancel;

  static String _time(Duration elapsed) {
    final minutes = elapsed.inMinutes;
    final seconds = elapsed.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final recording = voice.isRecording;
    final label = switch (voice.phase) {
      CoachVoicePhase.requesting => l10n.coachVoiceRequesting,
      CoachVoicePhase.recording => l10n.coachVoiceRecording(
        _time(voice.elapsed),
      ),
      _ => l10n.coachVoiceTranscribing,
    };
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            container: true,
            child: Row(
              children: [
                if (recording)
                  const Icon(
                    Icons.fiber_manual_record_rounded,
                    color: SozPalette.danger,
                    size: 18,
                  )
                else
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ],
            ),
          ),
          if (voice.phase != CoachVoicePhase.transcribing)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Wrap(
                alignment: WrapAlignment.end,
                spacing: 8,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: onCancel,
                    child: Text(l10n.commonCancel),
                  ),
                  if (recording)
                    FilledButton.icon(
                      onPressed: onStop,
                      icon: const Icon(Icons.stop_rounded),
                      label: Text(l10n.coachVoiceStop),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Problem extends StatelessWidget {
  const _Problem({required this.voice, required this.onDismiss});

  final CoachVoiceState voice;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final message = switch (voice.issue) {
      CoachVoiceIssue.micDenied => l10n.coachVoiceMicDenied,
      CoachVoiceIssue.micBlocked => l10n.coachVoiceMicBlocked,
      CoachVoiceIssue.micUnsupported => l10n.coachVoiceMicUnsupported,
      CoachVoiceIssue.micFailed => l10n.coachVoiceMicFailed,
      CoachVoiceIssue.tooShort => l10n.coachVoiceTooShort,
      null => switch (voice.failure) {
        final CoachException failure => l10n.coachFailureMessage(failure),
        null => '',
      },
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: SozPalette.warning),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: SozPalette.ink),
              ),
            ),
            IconButton(
              tooltip: l10n.commonClose,
              onPressed: onDismiss,
              icon: const Icon(Icons.close_rounded),
            ),
          ],
        ),
      ),
    );
  }
}
