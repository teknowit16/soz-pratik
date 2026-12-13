import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/intake/presentation/intake_reminder.dart';

import '../application/journey_providers.dart';
import '../domain/journey_models.dart';
import '../domain/journey_progress.dart';

import 'package:soz_pratik/features/engagement/presentation/today_plan_card.dart';

import 'celebration/celebration_overlay.dart';
import 'celebration/level_celebration.dart';
import 'header/journey_header.dart';
import 'map/journey_map.dart';
import 'map/starfield.dart';
import 'sheet/level_sheet.dart';

/// Builds the page that runs [exercise]. It must pop `true` once the
/// exercise has been recorded. The app shell supplies the real runner, which
/// keeps this feature free of a dependency on practice.
typedef ExercisePageBuilder = Widget Function(
  JourneyExercise exercise,
  JourneyLevel level,
);

/// The journey tab: space backdrop, stats header and the galaxy map.
class JourneyScreen extends ConsumerStatefulWidget {
  const JourneyScreen({super.key, required this.exercisePage});

  final ExercisePageBuilder exercisePage;

  @override
  ConsumerState<JourneyScreen> createState() => _JourneyScreenState();
}

class _JourneyScreenState extends ConsumerState<JourneyScreen> {
  final _scroll = ScrollController();
  final _mapController = JourneyMapController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _openLevel(JourneyLevel level) async {
    final progress = ref.read(journeyProgressProvider).value;
    if (progress == null) return;
    final exercise = await showLevelSheet(
      context,
      progress: progress.of(level),
    );
    if (exercise == null || !mounted) return;
    final opened = await openIntakeIfReminderAccepts(
      context,
      ref,
      IntakeReminderTrigger.exercise,
    );
    if (opened || !mounted) return;
    await _runExercise(progress, exercise, level);
  }

  Future<void> _runExercise(
    JourneyProgress before,
    JourneyExercise exercise,
    JourneyLevel level,
  ) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => widget.exercisePage(exercise, level),
      ),
    );
    if (saved != true || !mounted) return;
    final after = ref.read(journeyProgressProvider).value;
    if (after == null) return;
    final celebration = LevelCelebration.between(
      before,
      after,
      level: level,
      xpGained: exercise.xp,
    );
    if (celebration == null) return;
    await showLevelCelebration(context, celebration);
    if (mounted) _mapController.scrollToLevel(celebration.focusLevel);
  }

  @override
  Widget build(BuildContext context) {
    final progress = ref.watch(journeyProgressProvider);
    final reduced = MediaQuery.disableAnimationsOf(context);
    return Stack(
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: RepaintBoundary(
              child: CustomPaint(
                painter: StarfieldPainter(scroll: _scroll, parallax: !reduced),
              ),
            ),
          ),
        ),
        SafeArea(
          bottom: false,
          child: Column(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: const JourneyHeader(),
                ),
              ),
              Expanded(
                child: Stack(
                  children: [
                    _body(context, progress),
                    PositionedDirectional(
                      top: 8,
                      end: 8,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: 340,
                          maxHeight: MediaQuery.sizeOf(context).height * 0.55,
                        ),
                        child: SingleChildScrollView(
                          child: TodayPlanCard(onOpenLevel: _openLevel),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _body(BuildContext context, AsyncValue<JourneyProgress> progress) =>
      switch (progress) {
        AsyncData(:final value) when value.catalog.levels.isEmpty =>
          _LightPanel(
            child: MessageView(
              icon: Icons.travel_explore_rounded,
              title: context.l10n.journeyEmptyTitle,
              message: context.l10n.journeyEmptyBody,
            ),
          ),
        AsyncData(:final value) => JourneyMap(
          progress: value,
          scroll: _scroll,
          controller: _mapController,
          onOpenLevel: _openLevel,
        ),
        AsyncError() => _LightPanel(
          child: ErrorView(
            title: context.l10n.journeyErrorTitle,
            message: context.l10n.journeyErrorBody,
            onRetry: () => ref.invalidate(journeyCatalogProvider),
          ),
        ),
        _ => Theme(
          data: Theme.of(context).copyWith(
            progressIndicatorTheme: const ProgressIndicatorThemeData(
              color: SozPalette.sun,
            ),
          ),
          child: LoadingView(label: context.l10n.journeyLoading),
        ),
      };
}

/// Light card so the shared state views stay readable on the dark backdrop.
class _LightPanel extends StatelessWidget {
  const _LightPanel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440, maxHeight: 420),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: SozPalette.surface,
            borderRadius: BorderRadius.circular(context.tokens.radiusLg),
          ),
          child: child,
        ),
      ),
    ),
  );
}
