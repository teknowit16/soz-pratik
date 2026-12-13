import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import '../application/practice_providers.dart';
import '../domain/active_time.dart';
import '../domain/exercise_run.dart';
import '../domain/level_preview.dart';
import '../domain/runner_flow.dart';
import 'player_registry.dart';
import 'runner_completion.dart';
import 'runner_header.dart';
import 'runner_intro.dart';

/// Runs one exercise: intro → player → completion. Records progress exactly
/// once (retrying after a failure, never losing the result) and pops `true`
/// once it is saved.
class ExerciseRunnerScreen extends ConsumerStatefulWidget {
  const ExerciseRunnerScreen({
    super.key,
    required this.exercise,
    required this.level,
  });

  final JourneyExercise exercise;
  final JourneyLevel level;

  @override
  ConsumerState<ExerciseRunnerScreen> createState() =>
      _ExerciseRunnerScreenState();
}

class _ExerciseRunnerScreenState extends ConsumerState<ExerciseRunnerScreen> {
  final _flow = RunnerFlow();
  late final ActiveTimeTracker _tracker = ActiveTimeTracker(
    ref.read(exerciseClockProvider),
  );
  late final ExerciseRun _run = ExerciseRun(
    exercise: widget.exercise,
    level: widget.level,
    onFinished: _onFinished,
  );
  late final AppLifecycleListener _lifecycle;
  Duration _activeTime = Duration.zero;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onStateChange: _onLifecycle);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _onLifecycle(AppLifecycleState state) {
    if (_flow.phase != RunnerPhase.playing) return;
    switch (state) {
      case AppLifecycleState.resumed:
        _tracker.resume();
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        _tracker.pause();
      case AppLifecycleState.detached:
        break;
    }
  }

  void _start() {
    if (!_flow.start()) return;
    _tracker.start();
    setState(() {});
  }

  void _onFinished(ExerciseOutcome outcome) {
    if (!_flow.complete(outcome)) return;
    _activeTime = _tracker.stop();
    setState(() {});
    _save();
  }

  Future<void> _save() async {
    if (!_flow.beginSave()) return;
    final outcome = _flow.outcome!;
    setState(() {});
    try {
      await ref
          .read(progressProvider.notifier)
          .recordExercise(
            exerciseId: widget.exercise.id,
            levelId: widget.level.id,
            xp: widget.exercise.xp,
            activeTime: _activeTime,
            selfRating: outcome.selfRating,
          );
      _flow.saveSucceeded();
    } on Object {
      _flow.saveFailed();
    }
    if (mounted) setState(() {});
  }

  Future<bool> _confirmLeave(LeaveDecision decision) async {
    final l10n = context.l10n;
    final unsaved = decision == LeaveDecision.confirmDiscardResult;
    final leave = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          unsaved
              ? l10n.practiceRunnerLeaveUnsavedTitle
              : l10n.practiceRunnerLeaveTitle,
        ),
        content: Text(
          unsaved
              ? l10n.practiceRunnerLeaveUnsavedBody
              : l10n.practiceRunnerLeaveBody,
        ),
        actions: [
          TextButton(
            key: const ValueKey('runner-stay'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.practiceRunnerStay),
          ),
          FilledButton(
            key: const ValueKey('runner-leave'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.practiceRunnerLeave),
          ),
        ],
      ),
    );
    return leave ?? false;
  }

  Future<void> _requestLeave() async {
    final decision = _flow.leaveDecision;
    switch (decision) {
      case LeaveDecision.leaveNow:
        Navigator.of(context).pop();
      case LeaveDecision.leaveSaved:
        Navigator.of(context).pop(true);
      case LeaveDecision.wait:
        break;
      case LeaveDecision.confirmDiscardProgress:
      case LeaveDecision.confirmDiscardResult:
        if (await _confirmLeave(decision) && mounted) {
          Navigator.of(context).pop();
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(journeyCatalogProvider).value;
    final progress = ref.watch(progressProvider).value;
    final exercise = widget.exercise;
    final sources = [
      for (final id in exercise.sourceIds) ?catalog?.sources[id],
    ];
    final saved = _flow.saveStatus == SaveStatus.saved;
    final preview = LevelPreview.of(
      widget.level,
      progress?.exerciseCounts ?? const {},
      alsoCompleting: saved ? null : exercise.id,
    );
    final tokens = context.tokens;
    return PopScope(
      canPop: _flow.leaveDecision == LeaveDecision.leaveNow,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _requestLeave();
      },
      child: Scaffold(
        body: Column(
          children: [
            RunnerHeader(
              exercise: exercise,
              level: widget.level,
              phase: _flow.phase,
              onClose: _requestLeave,
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: AnimatedSwitcher(
                  duration: tokens.motion(context, tokens.motionMedium),
                  child: KeyedSubtree(
                    key: ValueKey(_flow.phase),
                    child: switch (_flow.phase) {
                      RunnerPhase.intro => RunnerIntro(
                        exercise: exercise,
                        sources: sources,
                        onStart: _start,
                      ),
                      RunnerPhase.playing => buildExercisePlayer(_run),
                      RunnerPhase.completion => RunnerCompletion(
                        exercise: exercise,
                        level: widget.level,
                        outcome: _flow.outcome!,
                        saveStatus: _flow.saveStatus,
                        preview: preview,
                        onRetry: _save,
                        onContinue: () => Navigator.of(context).pop(true),
                      ),
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
