import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/coach/application/coach_insight_controller.dart';
import 'package:soz_pratik/features/coach/application/session_review_controller.dart';
import 'package:soz_pratik/features/coach/domain/coach_insight.dart';
import 'package:soz_pratik/features/coach/domain/session_review.dart';
import 'package:soz_pratik/features/coach/domain/speaking_situation.dart';
import 'package:soz_pratik/features/engagement/presentation/engagement_progress_section.dart';
import 'package:soz_pratik/features/intake/presentation/intake_progress_card.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../domain/practice_progress.dart';
import 'progress_charts.dart';
import 'progress_dashboard.dart';
import 'progress_notifier.dart';
import 'weekly_target.dart';

/// Progress dashboard: streak, XP, weekly minutes, journey stats, charts and
/// recent activity.
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({
    super.key,
    required this.onOpenDaily,
    required this.describeEntry,
  });

  final VoidCallback onOpenDaily;

  /// Localized title for a journey exercise or legacy entry; the journey
  /// catalog lives outside this feature, so the shell supplies it.
  final String Function(BuildContext context, PracticeEntry entry)
  describeEntry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final progress = ref.watch(progressProvider);
    final now = ref.watch(clockProvider)();
    return ListView(
      padding: EdgeInsets.fromLTRB(
        tokens.space5,
        tokens.space5,
        tokens.space5,
        tokens.space6,
      ),
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.progressTitle,
            style: Theme.of(context).textTheme.displaySmall,
          ),
        ),
        SizedBox(height: tokens.space1),
        Text(
          l10n.progressSubtitle,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: SozPalette.muted),
        ),
        SizedBox(height: tokens.space5),
        const IntakeProgressCard(),
        switch (progress) {
          AsyncValue(:final value?) when value.entries.isEmpty => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CoachNotes(now: now),
              const _SessionNotes(),
              _EmptyState(onOpenDaily: onOpenDaily),
              SizedBox(height: tokens.space4),
              const WeeklyTargetTile(),
              SizedBox(height: tokens.space4),
              const EngagementProgressSection(),
            ],
          ),
          AsyncValue(:final value?) => _Dashboard(
            progress: value,
            now: now,
            describeEntry: describeEntry,
          ),
          AsyncError() => SizedBox(
            height: 320,
            child: ErrorView(
              title: l10n.progressLoadErrorTitle,
              message: l10n.progressLoadErrorBody,
              onRetry: () => ref.invalidate(progressProvider),
            ),
          ),
          _ => const SizedBox(height: 240, child: LoadingView()),
        },
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onOpenDaily});

  final VoidCallback onOpenDaily;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return SozCard(
      key: const ValueKey('progress-empty'),
      gradient: PlanetPalette.violet.gradient,
      padding: EdgeInsets.all(tokens.space5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ExcludeSemantics(
            child: Icon(
              Icons.rocket_launch_rounded,
              size: 48,
              color: Colors.white,
            ),
          ),
          SizedBox(height: tokens.space3),
          Text(
            l10n.progressEmptyTitle,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(color: Colors.white),
          ),
          SizedBox(height: tokens.space2),
          Text(
            l10n.progressEmptyBody,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: Colors.white),
          ),
          SizedBox(height: tokens.space4),
          FilledButton.icon(
            key: const ValueKey('progress-start'),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: SozPalette.violetDark,
            ),
            onPressed: onOpenDaily,
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(l10n.progressEmptyAction),
          ),
        ],
      ),
    );
  }
}

class _Dashboard extends ConsumerWidget {
  const _Dashboard({
    required this.progress,
    required this.now,
    required this.describeEntry,
  });

  final PracticeProgress progress;
  final DateTime now;
  final String Function(BuildContext, PracticeEntry) describeEntry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final journey = ref.watch(journeyProgressProvider).asData?.value;
    final week = WeekChartData.from(progress, now);
    final ratings = RatingTrendData(progress.selfRatings);
    final recent = recentEntries(progress);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Hero(progress: progress, now: now),
        SizedBox(height: tokens.space4),
        _JourneyStats(
          levels: journey?.completedLevels,
          totalLevels: journey?.catalog.levels.length,
          stars: journey?.totalStars,
        ),
        SizedBox(height: tokens.space5),
        SectionHeader(title: l10n.progressWeekTitle),
        SozCard(child: WeeklyBarChart(data: week)),
        SizedBox(height: tokens.space2),
        Text(
          l10n.progressWeekLegend(week.dailyGoal),
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: SozPalette.muted),
        ),
        SizedBox(height: tokens.space5),
        SectionHeader(title: l10n.progressRatingTitle),
        _RatingCard(data: ratings),
        SizedBox(height: tokens.space5),
        _CoachNotes(now: now),
        const _SessionNotes(),
        SectionHeader(title: l10n.progressRecentTitle),
        for (final entry in recent)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.space2),
            child: _EntryTile(
              entry: entry,
              now: now,
              title: switch (entry.kind) {
                PracticeKind.exercise ||
                PracticeKind.legacy => describeEntry(context, entry),
                PracticeKind.coach => l10n.progressEntryCoach,
                PracticeKind.recording => l10n.progressEntryRecording,
              },
            ),
          ),
        SizedBox(height: tokens.space4),
        const WeeklyTargetTile(),
        SizedBox(height: tokens.space5),
        const EngagementProgressSection(),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.progress, required this.now});

  final PracticeProgress progress;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final streak = progress.streakDays(now);
    final minutes = progress.weeklyMinutes(now);
    final ratio = weeklyRatio(progress, now);
    final reached = ratio >= 1;
    return SozCard(
      key: const ValueKey('progress-hero'),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [SozPalette.space, SozPalette.violetDark],
      ),
      padding: EdgeInsets.all(tokens.space5),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  label: l10n.progressStreakDays(streak),
                  child: ExcludeSemantics(
                    child: Row(
                      children: [
                        Icon(
                          Icons.local_fire_department_rounded,
                          size: 36,
                          color: streak > 0
                              ? PlanetPalette.orange.base
                              : Colors.white54,
                        ),
                        SizedBox(width: tokens.space1),
                        Flexible(
                          child: Text(
                            l10n.progressStreakDays(streak),
                            style: text.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: tokens.space2),
                Text(
                  streak > 0
                      ? l10n.progressStreakHint
                      : l10n.progressStreakStart,
                  style: text.bodyMedium?.copyWith(color: Colors.white70),
                ),
                SizedBox(height: tokens.space3),
                SozPill(
                  icon: Icons.bolt_rounded,
                  label: l10n.progressXpTotal(progress.totalXp),
                  color: SozPalette.ink,
                  background: SozPalette.sun,
                ),
              ],
            ),
          ),
          SizedBox(width: tokens.space4),
          Semantics(
            label: l10n.progressWeekRingLabel(minutes, progress.weeklyTarget),
            child: ExcludeSemantics(
              child: ProgressRing(
                size: 104,
                stroke: 11,
                value: ratio,
                color: reached ? SozPalette.mint : SozPalette.sun,
                track: Colors.white24,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      reached ? Icons.check_rounded : Icons.timer_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    Text(
                      '$minutes',
                      style: text.titleLarge?.copyWith(color: Colors.white),
                    ),
                    Text(
                      '/ ${progress.weeklyTarget}',
                      style: text.labelSmall?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _JourneyStats extends StatelessWidget {
  const _JourneyStats({
    required this.levels,
    required this.totalLevels,
    required this.stars,
  });

  final int? levels;
  final int? totalLevels;
  final int? stars;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final levelValue = levels == null || totalLevels == null
        ? '–'
        : '$levels/$totalLevels';
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _StatTile(
              key: const ValueKey('progress-levels'),
              icon: Icons.public_rounded,
              color: SozPalette.sky,
              value: levelValue,
              label: l10n.progressLevelsLabel,
            ),
          ),
          SizedBox(width: tokens.space3),
          Expanded(
            child: _StatTile(
              key: const ValueKey('progress-stars'),
              icon: Icons.star_rounded,
              color: SozPalette.sun,
              value: stars == null ? '–' : '$stars',
              label: l10n.progressStarsLabel,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    super.key,
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return SozCard(
      semanticLabel: '$label: $value',
      padding: EdgeInsets.all(tokens.space4),
      child: ExcludeSemantics(
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Icon(icon, color: color),
              ),
            ),
            SizedBox(width: tokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(value, style: text.headlineSmall),
                  ),
                  Text(
                    label,
                    style: text.bodySmall?.copyWith(color: SozPalette.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingCard extends StatelessWidget {
  const _RatingCard({required this.data});

  final RatingTrendData data;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final trend = ratingTrendText(l10n, data);
    return SozCard(
      key: const ValueKey('progress-rating-card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (data.isEmpty)
            Text(l10n.progressRatingEmpty, style: text.bodyMedium)
          else ...[
            Wrap(
              spacing: tokens.space2,
              runSpacing: tokens.space2,
              children: [
                SozPill(
                  icon: Icons.flag_rounded,
                  label: l10n.progressRatingBaseline(data.baseline!),
                  color: SozPalette.muted,
                ),
                if (data.hasTrend)
                  SozPill(
                    icon: Icons.my_location_rounded,
                    label: l10n.progressRatingLatest(data.latest!),
                    color: SozPalette.violetDark,
                  ),
              ],
            ),
            SizedBox(height: tokens.space3),
            RatingTrendChart(data: data),
            if (trend != null) ...[
              SizedBox(height: tokens.space3),
              Text(
                trend,
                key: const ValueKey('progress-rating-trend'),
                style: text.titleSmall,
              ),
            ],
          ],
          SizedBox(height: tokens.space3),
          Text(
            l10n.progressRatingExplain,
            style: text.bodySmall?.copyWith(color: SozPalette.muted),
          ),
        ],
      ),
    );
  }
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({
    required this.entry,
    required this.now,
    required this.title,
  });

  final PracticeEntry entry;
  final DateTime now;
  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final (icon, color) = switch (entry.kind) {
      PracticeKind.exercise => (Icons.task_alt_rounded, SozPalette.violet),
      PracticeKind.coach => (Icons.forum_rounded, SozPalette.coral),
      PracticeKind.recording => (Icons.mic_rounded, SozPalette.teal),
      PracticeKind.legacy => (Icons.history_rounded, SozPalette.muted),
    };
    final kind = switch (entry.kind) {
      PracticeKind.exercise => l10n.progressKindExercise,
      PracticeKind.coach => l10n.progressKindCoach,
      PracticeKind.recording => l10n.progressKindRecording,
      PracticeKind.legacy => l10n.progressKindLegacy,
    };
    final when = _relativeLabel(context, entry.completedAt, now);
    final detail = [
      kind,
      when,
      l10n.commonMinutes(entry.minutes),
      if (entry.xp > 0) l10n.commonXp(entry.xp),
    ].join(' · ');
    return SozCard(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.space3,
        vertical: tokens.space3,
      ),
      semanticLabel: '$title, $detail',
      child: ExcludeSemantics(
        child: Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Icon(icon, color: color, size: 22),
              ),
            ),
            SizedBox(width: tokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.titleSmall),
                  Text(
                    detail,
                    style: text.bodySmall?.copyWith(color: SozPalette.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _relativeLabel(BuildContext context, DateTime date, DateTime now) {
  final l10n = context.l10n;
  final (:kind, :daysAgo) = relativeDay(date, now);
  return switch (kind) {
    RelativeDayKind.today => l10n.progressToday,
    RelativeDayKind.yesterday => l10n.progressYesterday,
    RelativeDayKind.thisWeek => l10n.progressDaysAgo(daysAgo),
    RelativeDayKind.earlier => DateFormat.yMMMd(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(date.toLocal()),
  };
}

/// Structured session reviews. Hidden until one exists, and separate from
/// the situation notes above.
class _SessionNotes extends ConsumerWidget {
  const _SessionNotes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reviews = ref.watch(sessionReviewsProvider).asData?.value ?? const [];
    if (reviews.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final tokens = context.tokens;
    final latest = reviews.first;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.coachSessionNotesTitle),
        SozCard(
          key: const ValueKey('progress-session-notes'),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(latest.summary),
              if (latest.techniquesNoticed.isNotEmpty) ...[
                SizedBox(height: tokens.space2),
                Text(
                  latest.techniquesNoticed
                      .map((id) => techniqueLabel(l10n, id))
                      .join(', '),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: SozPalette.muted),
                ),
              ],
              if (latest.nextSteps.isNotEmpty) ...[
                SizedBox(height: tokens.space2),
                Text(
                  l10n.coachSessionNotesNext,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                for (final step in latest.nextSteps) Text(step),
              ],
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  key: const ValueKey('progress-session-history'),
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    useSafeArea: true,
                    builder: (context) => _SessionHistory(reviews: reviews),
                  ),
                  child: Text(l10n.coachSessionNotesHistory),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.space5),
      ],
    );
  }
}

class _SessionHistory extends StatelessWidget {
  const _SessionHistory({required this.reviews});

  final List<SessionReview> reviews;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        Text(
          l10n.coachSessionNotesTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        for (final review in reviews) ...[
          Text(review.summary, style: Theme.of(context).textTheme.titleSmall),
          if (review.nextSteps.isNotEmpty) Text(review.nextSteps.join('\n')),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}

String techniqueLabel(AppLocalizations l10n, String id) => switch (id) {
  'easyOnset' => l10n.coachTechniqueEasyOnset,
  'lightContact' => l10n.coachTechniqueLightContact,
  'continuousVoicing' => l10n.coachTechniqueContinuousVoicing,
  'prolongedSpeech' => l10n.coachTechniqueProlongedSpeech,
  'pausing' => l10n.coachTechniquePausing,
  'rateControl' => l10n.coachTechniqueRateControl,
  'cancellation' => l10n.coachTechniqueCancellation,
  'pullOut' => l10n.coachTechniquePullOut,
  'preparatorySet' => l10n.coachTechniquePreparatorySet,
  'voluntaryStuttering' => l10n.coachTechniqueVoluntaryStuttering,
  'desensitization' => l10n.coachTechniqueDesensitization,
  'selfDisclosure' => l10n.coachTechniqueSelfDisclosure,
  'cognitiveRestructuring' => l10n.coachTechniqueCognitiveRestructuring,
  _ => id,
};

/// Practice notes from coach chats. Hidden until a conversation names a
/// speaking situation, and never shows the words the user typed.
class _CoachNotes extends ConsumerWidget {
  const _CoachNotes({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notes = ref.watch(coachInsightsProvider).asData?.value ?? const [];
    if (notes.isEmpty) return const SizedBox.shrink();
    final l10n = context.l10n;
    final tokens = context.tokens;
    final shown = notes.take(3);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.progressCoachNotesTitle),
        for (final note in shown) ...[
          _CoachNoteCard(note: note, now: now),
          SizedBox(height: tokens.space2),
        ],
        Text(
          l10n.progressCoachNoteDisclaimer,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: SozPalette.muted),
        ),
        SizedBox(height: tokens.space5),
      ],
    );
  }
}

class _CoachNoteCard extends StatelessWidget {
  const _CoachNoteCard({required this.note, required this.now});

  final CoachInsight note;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final (:title, :body) = _copy(l10n, note.situation);
    final focus = note.focus;
    return SozCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${_place(l10n, note.place)} · ${_relativeLabel(context, note.at, now)}',
            style: text.labelLarge?.copyWith(color: SozPalette.muted),
          ),
          SizedBox(height: tokens.space1),
          Text(title, style: text.titleMedium),
          SizedBox(height: tokens.space2),
          Text(body, style: text.bodyMedium),
          if (focus != null) ...[
            SizedBox(height: tokens.space2),
            Text(
              l10n.progressCoachNoteFocus(focus),
              style: text.bodySmall?.copyWith(color: SozPalette.muted),
            ),
          ],
        ],
      ),
    );
  }
}

({String title, String body}) _copy(
  AppLocalizations l10n,
  SpeakingSituation situation,
) => switch (situation) {
  SpeakingSituation.block => (
    title: l10n.progressCoachNoteBlockTitle,
    body: l10n.progressCoachNoteBlockBody,
  ),
  SpeakingSituation.fear => (
    title: l10n.progressCoachNoteFearTitle,
    body: l10n.progressCoachNoteFearBody,
  ),
  SpeakingSituation.interview => (
    title: l10n.progressCoachNoteInterviewTitle,
    body: l10n.progressCoachNoteInterviewBody,
  ),
  SpeakingSituation.presentation => (
    title: l10n.progressCoachNotePresentationTitle,
    body: l10n.progressCoachNotePresentationBody,
  ),
  SpeakingSituation.phone => (
    title: l10n.progressCoachNotePhoneTitle,
    body: l10n.progressCoachNotePhoneBody,
  ),
  SpeakingSituation.rush => (
    title: l10n.progressCoachNoteRushTitle,
    body: l10n.progressCoachNoteRushBody,
  ),
  SpeakingSituation.practice => (
    title: l10n.progressCoachNotePracticeTitle,
    body: l10n.progressCoachNotePracticeBody,
  ),
};

String _place(AppLocalizations l10n, String place) => switch (place) {
  'cafe' => l10n.coachScenarioCafeTitle,
  'phone' => l10n.coachScenarioPhoneTitle,
  'interview' => l10n.coachScenarioInterviewTitle,
  'introduction' => l10n.coachScenarioIntroductionTitle,
  'directions' => l10n.coachScenarioDirectionsTitle,
  'presentation' => l10n.coachScenarioPresentationTitle,
  'doctor' => l10n.coachScenarioDoctorTitle,
  'smallTalk' => l10n.coachScenarioSmallTalkTitle,
  'shopping' => l10n.coachScenarioShoppingTitle,
  'complaint' => l10n.coachScenarioComplaintTitle,
  _ => l10n.coachFreeChatTitle,
};
