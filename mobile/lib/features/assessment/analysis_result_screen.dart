import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/voice/voice.dart';

import 'assessment_layout.dart';
import 'session_repository.dart';

enum AssessmentResultAction { repeat, deleted }

class AnalysisResultScreen extends ConsumerStatefulWidget {
  const AnalysisResultScreen({super.key, required this.record});

  final SessionRecord record;

  @override
  ConsumerState<AnalysisResultScreen> createState() =>
      _AnalysisResultScreenState();
}

class _AnalysisResultScreenState extends ConsumerState<AnalysisResultScreen> {
  bool _deleting = false;
  bool _deleteFailed = false;

  Future<void> _delete() async {
    final l10n = context.l10n;
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.assessmentDeleteTitle),
        content: Text(l10n.assessmentDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (!mounted || approved != true) return;
    setState(() {
      _deleting = true;
      _deleteFailed = false;
    });
    try {
      await ref.read(sessionRepositoryProvider).delete(widget.record.id);
      if (mounted) Navigator.pop(context, AssessmentResultAction.deleted);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _deleteFailed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final record = widget.record;
    final report = record.report;
    final confidence = report.confidence;
    final store = ref.watch(takeStoreProvider);

    return AssessmentLayout(
      title: record.exerciseTitle ?? l10n.assessmentBaselineTitle,
      step: record.exerciseTitle == null ? 4 : null,
      busy: _deleting,
      sections: [
        AssessmentHeading(
          label: report.isExample
              ? l10n.assessmentExampleLabel
              : l10n.assessmentPracticeLabel,
          title: report.isExample
              ? l10n.assessmentExampleTitle
              : l10n.assessmentResultTitle,
          description: report.isExample
              ? l10n.assessmentExampleBody
              : l10n.assessmentResultBody,
        ),
        if (report.isExample)
          AssessmentNote(
            icon: Icons.info_outline_rounded,
            title: l10n.assessmentExampleNoteTitle,
            message: l10n.assessmentExampleNoteBody,
          )
        else if (report.hasLowConfidence)
          AssessmentNote(
            icon: Icons.info_outline_rounded,
            title: l10n.assessmentLowConfidenceTitle,
            message: l10n.assessmentLowConfidenceBody,
          ),
        if (confidence != null) ...[
          SizedBox(height: tokens.space3),
          Text(l10n.assessmentConfidence((confidence * 100).round())),
        ],
        if (!report.hasLowConfidence) ...[
          SizedBox(height: tokens.space4),
          SozCard(
            gradient: const LinearGradient(
              colors: [SozPalette.space, SozPalette.violetDark],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            child: Column(
              children: [
                _RatingRow(
                  label: report.isExample
                      ? l10n.assessmentScoreExample
                      : l10n.assessmentScoreOverall,
                  rating: report.score,
                  prominent: true,
                ),
                const Divider(color: Colors.white24),
                _RatingRow(
                  label: l10n.assessmentFluency,
                  rating: report.fluency,
                ),
                _RatingRow(label: l10n.assessmentPace, rating: report.pace),
                _RatingRow(label: l10n.assessmentPauses, rating: report.pauses),
              ],
            ),
          ),
        ],
        SizedBox(height: tokens.space3),
        Text(
          l10n.assessmentDisclaimer,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: SozPalette.muted),
        ),
        if (record.audio case final audio? when !_deleting) ...[
          SizedBox(height: tokens.space4),
          DecoratedBox(
            decoration: BoxDecoration(
              color: SozPalette.space,
              borderRadius: BorderRadius.circular(tokens.radiusLg),
            ),
            child: Padding(
              padding: EdgeInsets.all(tokens.space4),
              child: TakePlayerBar(
                key: ValueKey(audio.takeId),
                store: store,
                takeId: audio.takeId,
                duration: audio.duration,
                onDark: true,
              ),
            ),
          ),
        ],
        SizedBox(height: tokens.space3),
        Text(
          store.keepsTakesAfterSession
              ? l10n.assessmentStoredNote
              : l10n.assessmentStoredNoteTab,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: SozPalette.muted),
        ),
        if (_deleteFailed) ...[
          SizedBox(height: tokens.space3),
          AssessmentNote(
            icon: Icons.error_outline_rounded,
            title: l10n.assessmentDeleteFailedTitle,
            message: l10n.assessmentDeleteFailedBody,
            isError: true,
          ),
        ],
        SizedBox(height: tokens.space3),
        if (_deleting)
          LinearProgressIndicator(semanticsLabel: l10n.assessmentDeleting)
        else
          OutlinedButton.icon(
            onPressed: _delete,
            style: OutlinedButton.styleFrom(foregroundColor: SozPalette.danger),
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(
              record.audio == null
                  ? l10n.assessmentDeleteResult
                  : l10n.assessmentDeleteRecordingAndResult,
            ),
          ),
      ],
      actions: [
        if (!_deleting) ...[
          if (report.hasLowConfidence)
            FilledButton.icon(
              onPressed: () =>
                  Navigator.pop(context, AssessmentResultAction.repeat),
              icon: const Icon(Icons.replay_rounded),
              label: Text(l10n.voiceRecordAgain),
            )
          else
            FilledButton(
              onPressed: () => Navigator.maybePop(context),
              child: Text(l10n.assessmentCloseResult),
            ),
          if (report.hasLowConfidence)
            OutlinedButton(
              onPressed: () => Navigator.maybePop(context),
              child: Text(l10n.assessmentCloseResult),
            )
          else
            OutlinedButton.icon(
              onPressed: () =>
                  Navigator.pop(context, AssessmentResultAction.repeat),
              icon: const Icon(Icons.replay_rounded),
              label: Text(l10n.voiceRecordAgain),
            ),
        ],
      ],
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({
    required this.label,
    required this.rating,
    this.prominent = false,
  });

  final String label;
  final int rating;
  final bool prominent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: SozPalette.violetSoft,
              fontSize: prominent ? 17 : 15,
              fontWeight: prominent ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
        Text(
          context.l10n.assessmentRatingOutOf(rating),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}
