import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/analysis/analysis.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/voice/voice.dart';

import 'analysis_result_screen.dart';
import 'assessment_controller.dart';
import 'assessment_layout.dart';
import 'assessment_messages.dart';

class RecorderScreen extends ConsumerStatefulWidget {
  const RecorderScreen({super.key, this.exerciseTitle, this.onCompleted});

  final String? exerciseTitle;
  final VoidCallback? onCompleted;

  @override
  ConsumerState<RecorderScreen> createState() => _RecorderScreenState();
}

class _RecorderScreenState extends ConsumerState<RecorderScreen> {
  final _route = Object();
  bool _completed = false;
  bool _showingResult = false;

  AssessmentController get _controller =>
      ref.read(assessmentProvider(_route).notifier);

  Future<void> _submit({Uri? endpoint}) async {
    if (_showingResult) return;
    _showingResult = true;
    try {
      if (endpoint != null) {
        final l10n = context.l10n;
        final approved = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(l10n.assessmentSendTitle),
            content: Text(l10n.assessmentSendBody(endpoint.host)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(l10n.commonCancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.assessmentSendConfirm),
              ),
            ],
          ),
        );
        if (!mounted || approved != true) return;
      }

      final record = await _controller.submit(
        exerciseTitle: widget.exerciseTitle,
        consentedToSendThisRecording: endpoint != null,
      );
      if (!mounted || record == null) return;
      final result = Navigator.of(context).push<AssessmentResultAction>(
        MaterialPageRoute(
          builder: (context) => AnalysisResultScreen(record: record),
        ),
      );
      if (!_completed && !record.report.hasLowConfidence) {
        _completed = true;
        widget.onCompleted?.call();
      }
      if (await result == AssessmentResultAction.repeat && mounted) {
        unawaited(_controller.start());
      }
    } finally {
      _showingResult = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final state = ref.watch(assessmentProvider(_route));
    final endpoint = ref
        .watch(analysisConfigProvider)
        .asData
        ?.value
        .analyzeEndpoint;
    final canAnalyze =
        endpoint != null && ref.watch(speechAnalysisAllowedProvider);
    final canRetain = ref.watch(localAudioAllowedProvider);
    final isBaseline = widget.exerciseTitle == null;
    final audio = state.audio;
    final isRecording = state.phase == AssessmentPhase.recording;
    final draftStore = ref.watch(draftTakeStoreProvider);
    final error = assessmentIssueMessage(l10n, state);

    return AssessmentLayout(
      title: widget.exerciseTitle ?? l10n.assessmentBaselineTitle,
      step: isBaseline ? 3 : null,
      busy: state.isBusy,
      sections: [
        if (error != null) ...[
          AssessmentNote(
            icon: Icons.error_outline_rounded,
            title: l10n.assessmentErrorTitle,
            message: error,
            isError: true,
          ),
          if (state.settingsRequired)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: _controller.openSettings,
                child: Text(l10n.voiceOpenSettings),
              ),
            ),
          SizedBox(height: tokens.space4),
        ],
        if (state.isBusy) ...[
          AssessmentHeading(
            label: l10n.assessmentBusyLabel,
            title: l10n.assessmentBusyTitle,
            description: l10n.assessmentBusyBody,
          ),
          Semantics(
            liveRegion: true,
            label: l10n.assessmentBusyTitle,
            child: const LinearProgressIndicator(),
          ),
        ] else if (isRecording) ...[
          AssessmentHeading(
            label: l10n.assessmentRecordingLabel,
            title: l10n.assessmentRecordingTitle,
            description: l10n.assessmentRecordingBody(recordingLimit.inSeconds),
          ),
          _PromptCard(isBaseline: isBaseline),
          SizedBox(height: tokens.space4),
          Semantics(
            liveRegion: true,
            label: l10n.voiceRecordingStatus(state.elapsed.inSeconds),
            excludeSemantics: true,
            child: Text(
              formatClock(state.elapsed),
              style: Theme.of(context).textTheme.displaySmall,
            ),
          ),
          SizedBox(height: tokens.space3),
          LevelMeterView(level: _controller.level, label: l10n.voiceMeterLabel),
        ] else if (audio != null) ...[
          AssessmentHeading(
            label: l10n.assessmentPreviewLabel,
            title: l10n.assessmentPreviewTitle,
            description: l10n.assessmentPreviewBody,
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: SozPalette.space,
              borderRadius: BorderRadius.circular(tokens.radiusLg),
            ),
            child: Padding(
              padding: EdgeInsets.all(tokens.space4),
              child: TakePlayerBar(
                key: ValueKey(audio.takeId),
                store: draftStore,
                takeId: audio.takeId,
                duration: audio.duration,
                onDark: true,
              ),
            ),
          ),
          SizedBox(height: tokens.space4),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: SozPalette.danger),
            onPressed: _controller.discard,
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(l10n.assessmentDiscard),
          ),
          SizedBox(height: tokens.space4),
          AssessmentNote(
            icon: Icons.info_outline_rounded,
            title: l10n.assessmentPrivacyTitle,
            message: [
              canAnalyze
                  ? l10n.assessmentPreviewPrivacyAnalysis
                  : l10n.assessmentPreviewPrivacyLocal,
              canRetain ? l10n.assessmentRetainOn : l10n.assessmentRetainOff,
              if (!ref.watch(draftTakeStoreProvider).keepsTakesAfterSession)
                l10n.voiceStoredInTab,
            ].join(' '),
          ),
        ] else ...[
          AssessmentHeading(
            label: isBaseline
                ? l10n.assessmentOptionalLabel
                : l10n.assessmentPracticeLabel,
            title: isBaseline
                ? l10n.assessmentBaselineIntroTitle
                : l10n.assessmentPracticeIntroTitle,
            description: isBaseline
                ? l10n.assessmentBaselineIntroBody
                : l10n.assessmentPracticeIntroBody,
          ),
          _PromptCard(isBaseline: isBaseline),
          SizedBox(height: tokens.space4),
          AssessmentNote(
            icon: Icons.lock_outline_rounded,
            title: l10n.assessmentMicPrivacyTitle,
            message: canAnalyze
                ? l10n.assessmentMicPrivacyAnalysis
                : l10n.assessmentMicPrivacyLocal,
          ),
        ],
      ],
      actions: [
        if (isRecording)
          FilledButton.icon(
            onPressed: _controller.stop,
            icon: const Icon(Icons.stop_circle_outlined),
            label: Text(l10n.voiceRecordStop),
          )
        else if (!state.isBusy && audio != null) ...[
          if (canAnalyze)
            FilledButton.icon(
              onPressed: () => _submit(endpoint: endpoint),
              icon: const Icon(Icons.arrow_forward_rounded),
              label: Text(l10n.assessmentRealAnalysis),
            ),
          FilledButton.tonalIcon(
            onPressed: _submit,
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(l10n.assessmentExampleResult),
          ),
          OutlinedButton.icon(
            onPressed: _controller.start,
            icon: const Icon(Icons.replay_rounded),
            label: Text(l10n.voiceRecordAgain),
          ),
        ] else if (!state.isBusy) ...[
          FilledButton.icon(
            onPressed: _controller.start,
            icon: const Icon(Icons.mic_none_rounded),
            label: Text(l10n.assessmentStart),
          ),
          if (isBaseline)
            OutlinedButton(
              onPressed: _submit,
              child: Text(l10n.assessmentSkip),
            ),
        ],
      ],
    );
  }
}

class _PromptCard extends StatelessWidget {
  const _PromptCard({required this.isBaseline});

  final bool isBaseline;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ClipRRect(
      borderRadius: BorderRadius.circular(context.tokens.radiusLg),
      child: CustomPaint(
        painter: const _PromptRings(),
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 180),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: SozPalette.violet,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(
                    Icons.mic_none_rounded,
                    size: 22,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                (isBaseline
                        ? l10n.assessmentPromptBaselineLabel
                        : l10n.assessmentPromptTipLabel)
                    .toUpperCase(),
                style: const TextStyle(
                  color: SozPalette.mint,
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                isBaseline
                    ? l10n.assessmentPromptBaseline
                    : l10n.assessmentPromptTip,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(color: Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PromptRings extends CustomPainter {
  const _PromptRings();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = SozPalette.space);
    final center = Offset(size.width - 30, 58);
    for (var index = 0; index < 6; index++) {
      final paint = Paint()
        ..color = SozPalette.mint.withValues(alpha: .36 - index * .037)
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(center, 20 + index * 14, paint);
    }
  }

  @override
  bool shouldRepaint(_PromptRings oldDelegate) => false;
}
