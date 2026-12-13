import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/coach/presentation/consent_sheet.dart';

import '../application/intake_ai.dart';
import '../application/intake_controller.dart';
import '../data/intake_documents.dart';
import '../domain/intake_ids.dart';
import '../domain/intake_profile.dart';
import '../domain/intake_routes.dart';
import '../domain/intake_safety.dart';
import '../domain/intake_trend.dart';
import 'intake_fields.dart';
import 'intake_labels.dart';
import 'intake_links.dart';

class IntakeResults extends ConsumerStatefulWidget {
  const IntakeResults({super.key, required this.onRetake});

  final VoidCallback onRetake;

  @override
  ConsumerState<IntakeResults> createState() => _IntakeResultsState();
}

class _IntakeResultsState extends ConsumerState<IntakeResults> {
  bool _busy = false;

  Future<void> _retry(IntakeResult result) async {
    if (_busy) return;
    final client = ref.read(intakeAiClientProvider);
    if (client == null || intakeAnyRisk(result.answers.riskTexts)) return;
    final allowed = await ensureCoachConsent(context, ref);
    if (!allowed || !mounted) return;
    setState(() => _busy = true);
    try {
      final narrative = await client.analyze(
        locale: result.locale,
        payload: intakeModelPayload(
          scores: result.scores.toJson(),
          note: result.answers.feelingsNote,
          questions: result.answers.followupQuestions,
          answers: result.answers.followupAnswers,
        ),
      );
      if (!mounted) return;
      await ref
          .read(intakeSnapshotProvider.notifier)
          .attachNarrative(result.id, narrative);
    } catch (_) {
      // Local scores stay. The missing-narrative line is already on screen.
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final snapshot = ref.watch(intakeSnapshotProvider).asData?.value;
    final result = snapshot?.latest;
    if (result == null) {
      return Center(child: Text(l10n.intakeLoadError));
    }
    final scores = result.scores;
    final narrative = result.narrative;
    final showModel =
        narrative != null && acceptsModelSummary(narrative.summary);
    final trend = intakeSeverityTrend([
      for (final item in snapshot!.results) item.scores.severity,
    ]);
    final situation = scores.situations.isEmpty
        ? null
        : scores.situations.first;
    final scenario = situation == null ? null : intakeScenarioFor(situation);
    return ListView(
      key: const ValueKey('intake-results'),
      padding: EdgeInsets.fromLTRB(
        tokens.space5,
        tokens.space4,
        tokens.space5,
        tokens.space6,
      ),
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.intakeResultsTitle,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        SizedBox(height: tokens.space2),
        Text(intakeTrendLabel(l10n, trend)),
        SizedBox(height: tokens.space4),
        Text(
          l10n.intakeLocalTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: tokens.space2),
        Text(
          scores.severity == null
              ? l10n.intakeSeverityMissing
              : l10n.intakeSeverityLine(scores.severity!),
        ),
        if (scores.variability != null)
          Text(l10n.intakeVariabilityLine(scores.variability!)),
        SizedBox(height: tokens.space3),
        _Domain(l10n.intakeDomainSpeech, scores.speechPercent),
        _Domain(l10n.intakeDomainClutter, scores.clutteringPercent),
        _Domain(
          '${l10n.intakeDomainAvoidance} · ${intakeBandLabel(l10n, scores.avoidance)}',
          scores.avoidanceMean == null
              ? null
              : (scores.avoidanceMean! / 3 * 100).round(),
        ),
        _Domain(
          '${l10n.intakeDomainAnxiety} · ${intakeBandLabel(l10n, scores.anxiety)}',
          scores.anxietyIndex == null
              ? null
              : (scores.anxietyIndex! * 100).round(),
        ),
        _Domain(l10n.intakeDomainImpact, scores.impactPercent),
        SizedBox(height: tokens.space3),
        Text(result.profile.summary),
        SizedBox(height: tokens.space4),
        Text(
          l10n.intakeAiTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        SizedBox(height: tokens.space2),
        if (showModel) ...[
          Text(narrative.summary),
          for (final line in narrative.strengths) Text('• $line'),
          for (final line in narrative.priorities) Text('• $line'),
        ] else
          Text(l10n.intakeAiMissing),
        SizedBox(height: tokens.space2),
        OutlinedButton(
          key: const ValueKey('intake-ai-retry'),
          style: intakeOutlinedStyle(),
          onPressed: _busy ? null : () => _retry(result),
          child: Text(_busy ? l10n.commonLoading : l10n.intakeAiRetry),
        ),
        SizedBox(height: tokens.space4),
        Text(
          l10n.intakePrioritiesTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        for (final priority in scores.priorities)
          Text('• ${intakePriorityLabel(l10n, priority)}'),
        SizedBox(height: tokens.space3),
        Text(
          l10n.intakeTechniquesTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        for (final technique in scores.techniques)
          Padding(
            padding: EdgeInsets.only(top: tokens.space2),
            child: OutlinedButton(
              key: ValueKey('intake-technique-${technique.name}'),
              style: intakeOutlinedStyle(),
              onPressed: () => openIntakeLevel(
                context,
                ref,
                intakeLevelForTechnique(technique),
              ),
              child: Text(intakeTechniqueLabel(l10n, technique)),
            ),
          ),
        if (scores.flags.isNotEmpty) ...[
          SizedBox(height: tokens.space3),
          Text(
            l10n.intakeFlagsTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          for (final flag in scores.flags)
            Text('• ${intakeFlagLabel(l10n, flag)}'),
        ],
        SizedBox(height: tokens.space3),
        Text(l10n.intakeWeeklyLine(scores.weeklyTarget)),
        SizedBox(height: tokens.space3),
        FilledButton(
          key: const ValueKey('intake-open-level'),
          style: intakeFilledStyle(),
          onPressed: () => openIntakeLevel(context, ref, scores.startLevel),
          child: Text(l10n.intakeOpenLevel(scores.startLevel)),
        ),
        if (scenario != null) ...[
          SizedBox(height: tokens.space2),
          OutlinedButton(
            key: const ValueKey('intake-open-coach'),
            style: intakeOutlinedStyle(),
            onPressed: () => openIntakeCoach(context, scenario),
            child: Text(l10n.intakeOpenCoach),
          ),
        ],
        SizedBox(height: tokens.space4),
        Text(
          key: const ValueKey('intake-disclaimer'),
          l10n.intakeDisclaimer,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: SozPalette.muted),
        ),
        SizedBox(height: tokens.space3),
        FilledButton(
          key: const ValueKey('intake-retake'),
          style: intakeFilledStyle(),
          onPressed: widget.onRetake,
          child: Text(l10n.intakeRetake),
        ),
      ],
    );
  }
}

class _Domain extends StatelessWidget {
  const _Domain(this.label, this.percent);

  final String label;
  final int? percent;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label),
          SizedBox(height: tokens.space1),
          IntakeMeter(percent: percent),
          Text(
            percent == null
                ? l10n.intakeBandUnknown
                : l10n.intakePercent(percent!),
          ),
        ],
      ),
    );
  }
}
