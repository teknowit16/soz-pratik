import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/voice/domain/onset_analyzer.dart';
import 'package:soz_pratik/features/voice/presentation/onset_curve_view.dart';

import '../../domain/exercise_run.dart';

/// Easy-onset (vowel) and light-contact practice with live feedback from the
/// microphone level. Without a usable microphone every item can still be
/// practised and marked done by hand.
class OnsetPlayer extends ConsumerStatefulWidget {
  const OnsetPlayer({super.key, required this.run, required this.spec});

  final ExerciseRun run;
  final OnsetSpec spec;

  @override
  ConsumerState<OnsetPlayer> createState() => _OnsetPlayerState();
}

enum _Stage { ready, attempt, feedback }

enum _Outcome { soft, hard, unmeasured, manual }

class _OnsetPlayerState extends ConsumerState<OnsetPlayer> {
  late final CaptureController _capture;
  final _frames = ValueNotifier<int>(0);
  late OnsetAnalyzer _analyzer = _newAnalyzer();
  _Stage _stage = _Stage.ready;
  int _step = 0;
  bool _micWorks = true;
  final _history = <_Outcome>[];

  int get _total => widget.spec.items.length * widget.spec.repetitions;
  bool get _done => _step >= _total;

  OnsetAnalyzer _newAnalyzer() => OnsetAnalyzer(mode: widget.spec.mode);

  @override
  void initState() {
    super.initState();
    _capture = CaptureController(
      recorder: ref.read(voiceRecorderFactoryProvider)(),
      focus: ref.read(audioFocusProvider),
      maxDuration:
          const OnsetThresholds().maxWait +
          const OnsetThresholds().calibration +
          const Duration(seconds: 2),
      keepAudio: false,
      onLevel: _onFrame,
    )..addListener(_onCapture);
  }

  @override
  void dispose() {
    _capture
      ..removeListener(_onCapture)
      ..dispose();
    _frames.dispose();
    super.dispose();
  }

  void _onFrame(LevelFrame frame) {
    if (_stage != _Stage.attempt) return;
    final before = _analyzer.phase;
    _analyzer.add(frame);
    _frames.value++;
    if (_analyzer.phase != before && mounted) setState(() {});
    if (_analyzer.phase == OnsetPhase.done) unawaited(_capture.stop());
  }

  void _onCapture() {
    if (!mounted) return;
    final capture = _capture.state;
    if (capture.issue != null && _stage != _Stage.feedback) {
      setState(() {
        _micWorks = false;
        _stage = _Stage.ready;
      });
      return;
    }
    if (_stage == _Stage.attempt &&
        capture.phase == CapturePhase.idle &&
        !capture.isBusy) {
      _finishAttempt();
    }
  }

  void _finishAttempt() {
    final result = _analyzer.finish();
    final outcome = switch (result.verdict) {
      OnsetVerdict.soft => _Outcome.soft,
      OnsetVerdict.hard => _Outcome.hard,
      _ => _Outcome.unmeasured,
    };
    setState(() {
      _stage = _Stage.feedback;
      _history.add(outcome);
    });
  }

  Future<void> _startAttempt() async {
    _analyzer = _newAnalyzer();
    _frames.value++;
    setState(() => _stage = _Stage.attempt);
    await _capture.start();
    if (!mounted) return;
    if (_capture.state.phase == CapturePhase.idle &&
        _capture.state.issue == null &&
        _stage == _Stage.attempt) {
      // Focus was taken or the app is hidden: nothing was recorded.
      setState(() => _stage = _Stage.ready);
    }
  }

  Future<void> _cancelAttempt() async {
    setState(() => _stage = _Stage.ready);
    await _capture.cancel();
  }

  void _markManual() => setState(() {
    _stage = _Stage.feedback;
    _history.add(_Outcome.manual);
  });

  void _retry() {
    _capture.dismissIssue();
    setState(() {
      _analyzer = _newAnalyzer();
      _stage = _Stage.ready;
    });
  }

  void _useMicrophone() {
    _capture.dismissIssue();
    setState(() => _micWorks = true);
  }

  void _next() {
    setState(() {
      _step++;
      _stage = _Stage.ready;
      _analyzer = _newAnalyzer();
    });
    if (_done) widget.run.finish();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final adult = ref.watch(adultProfileProvider);
    final useMic = adult && _micWorks;
    final spec = widget.spec;
    final vowel = spec.mode == OnsetMode.vowel;
    final step = _done ? _total - 1 : _step;
    final item = context.localized(spec.items[step ~/ spec.repetitions]);
    final repetition = step % spec.repetitions + 1;
    final progress = _total == 0 ? 1.0 : _step / _total;
    final tokens = context.tokens;

    return ListView(
      padding: EdgeInsets.all(tokens.space5),
      children: [
        Row(
          children: [
            Flexible(
              child: SozPill(
                label: vowel
                    ? l10n.voiceOnsetModeVowel
                    : l10n.voiceOnsetModeContact,
                icon: vowel ? Icons.air_rounded : Icons.touch_app_rounded,
                color: SozPalette.violetDark,
              ),
            ),
            const SizedBox(width: 12),
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.voiceOnsetStep(_done ? _total : _step + 1, _total),
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: progress, minHeight: 8),
        ),
        SizedBox(height: tokens.space4),
        SozCard(
          gradient: LinearGradient(
            colors: [SozPalette.violet, SozPalette.violetDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          child: Column(
            children: [
              if (spec.repetitions > 1)
                Text(
                  l10n.voiceOnsetRepetition(repetition, spec.repetitions),
                  style: const TextStyle(color: SozPalette.violetSoft),
                ),
              const SizedBox(height: 4),
              Semantics(
                header: true,
                child: Text(
                  item,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.displaySmall
                      ?.copyWith(color: Colors.white),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                vowel ? l10n.voiceOnsetHowVowel : l10n.voiceOnsetHowContact,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.space4),
        if (!_done) ..._practice(context, useMic: useMic, adult: adult),
        if (_history.isNotEmpty) ...[
          SizedBox(height: tokens.space4),
          SectionHeader(title: l10n.voiceOnsetHistory),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final outcome in _history) _OutcomeChip(outcome)],
          ),
        ],
      ],
    );
  }

  List<Widget> _practice(
    BuildContext context, {
    required bool useMic,
    required bool adult,
  }) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final capture = _capture.state;
    final last = _step == _total - 1;
    final mayAdvance = _stage == _Stage.feedback;
    return [
      if (useMic) ...[
        OnsetCurveView(analyzer: _analyzer, repaint: _frames),
        SizedBox(height: tokens.space3),
        _StatusLine(
          stage: _stage,
          analyzer: _analyzer,
          mode: widget.spec.mode,
          requesting: capture.phase == CapturePhase.requesting,
        ),
        SizedBox(height: tokens.space2),
        Text(
          l10n.voiceOnsetMicNote,
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: SozPalette.muted),
        ),
      ] else ...[
        SozCard(
          color: SozPalette.warningSoft,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.mic_off_rounded, color: SozPalette.warning),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  adult ? l10n.voiceOnsetNoMic : l10n.voiceOnsetNoMicMinor,
                ),
              ),
            ],
          ),
        ),
      ],
      SizedBox(height: tokens.space4),
      if (_stage == _Stage.feedback && useMic && _history.isNotEmpty)
        _Feedback(analyzer: _analyzer),
      if (_stage == _Stage.feedback && !useMic)
        Semantics(
          liveRegion: true,
          child: Text(
            l10n.voiceOnsetManualDone,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
      SizedBox(height: tokens.space3),
      if (_stage == _Stage.attempt)
        OutlinedButton.icon(
          key: const ValueKey('onset-cancel'),
          onPressed: _cancelAttempt,
          icon: const Icon(Icons.close_rounded),
          label: Text(l10n.commonCancel),
        )
      else if (mayAdvance) ...[
        FilledButton.icon(
          key: const ValueKey('onset-next'),
          onPressed: _next,
          icon: Icon(last ? Icons.check_rounded : Icons.arrow_forward_rounded),
          label: Text(last ? l10n.commonFinish : l10n.voiceOnsetNext),
        ),
        const SizedBox(height: 8),
        if (useMic)
          OutlinedButton.icon(
            key: const ValueKey('onset-retry'),
            onPressed: _retry,
            icon: const Icon(Icons.replay_rounded),
            label: Text(l10n.voiceOnsetTryAgain),
          ),
      ] else if (useMic)
        FilledButton.icon(
          key: const ValueKey('onset-try'),
          onPressed: capture.isBusy ? null : _startAttempt,
          icon: const Icon(Icons.mic_rounded),
          label: Text(l10n.voiceOnsetTry),
        )
      else ...[
        FilledButton.icon(
          key: const ValueKey('onset-manual'),
          onPressed: _markManual,
          icon: const Icon(Icons.check_rounded),
          label: Text(l10n.voiceOnsetManual),
        ),
        if (adult && !_micWorks) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const ValueKey('onset-use-mic'),
            onPressed: _useMicrophone,
            icon: const Icon(Icons.mic_rounded),
            label: Text(l10n.voiceOnsetUseMic),
          ),
        ],
      ],
    ];
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.stage,
    required this.analyzer,
    required this.mode,
    required this.requesting,
  });

  final _Stage stage;
  final OnsetAnalyzer analyzer;
  final OnsetMode mode;
  final bool requesting;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = switch (stage) {
      _Stage.ready => l10n.voiceOnsetReadyHint,
      _Stage.feedback => '',
      _Stage.attempt when requesting => l10n.voiceRequesting,
      _Stage.attempt => switch (analyzer.phase) {
        OnsetPhase.calibrating => l10n.voiceOnsetCalibrating,
        OnsetPhase.listening => l10n.voiceOnsetSpeakNow,
        OnsetPhase.voicing => l10n.voiceOnsetListening,
        OnsetPhase.done => '',
      },
    };
    if (text.isEmpty) return const SizedBox.shrink();
    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color:
              stage == _Stage.attempt && analyzer.phase == OnsetPhase.listening
              ? SozPalette.success
              : SozPalette.ink,
        ),
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.analyzer});

  final OnsetAnalyzer analyzer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final result = analyzer.result!;
    final target = analyzer.thresholds.riseFor(analyzer.mode).inMilliseconds;
    final contact = analyzer.mode == OnsetMode.contact;
    final (title, body, color, icon) = switch (result.verdict) {
      OnsetVerdict.soft => (
        l10n.voiceOnsetSoftTitle,
        l10n.voiceOnsetRise(result.riseTime!.inMilliseconds, target),
        SozPalette.success,
        Icons.check_circle_rounded,
      ),
      OnsetVerdict.hard => (
        l10n.voiceOnsetHardTitle,
        '${l10n.voiceOnsetRise(result.riseTime!.inMilliseconds, target)} '
            '${result.burst || contact ? l10n.voiceOnsetHardTipContact : l10n.voiceOnsetHardTipVowel}',
        SozPalette.warning,
        Icons.trending_up_rounded,
      ),
      OnsetVerdict.noVoice => (
        l10n.voiceOnsetNoVoiceTitle,
        l10n.voiceOnsetNoVoiceBody,
        SozPalette.muted,
        Icons.hearing_disabled_rounded,
      ),
      OnsetVerdict.tooQuiet => (
        l10n.voiceOnsetTooQuietTitle,
        l10n.voiceOnsetTooQuietBody,
        SozPalette.muted,
        Icons.volume_down_rounded,
      ),
      OnsetVerdict.noisy => (
        l10n.voiceOnsetNoisyTitle,
        l10n.voiceOnsetNoisyBody,
        SozPalette.muted,
        Icons.graphic_eq_rounded,
      ),
      OnsetVerdict.clipped => (
        l10n.voiceOnsetClippedTitle,
        l10n.voiceOnsetClippedBody,
        SozPalette.muted,
        Icons.volume_up_rounded,
      ),
    };
    return Semantics(
      liveRegion: true,
      container: true,
      child: SozCard(
        borderColor: color,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(body),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OutcomeChip extends StatelessWidget {
  const _OutcomeChip(this.outcome);

  final _Outcome outcome;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, icon, color) = switch (outcome) {
      _Outcome.soft => (
        l10n.voiceOnsetHistorySoft,
        Icons.check_circle_rounded,
        SozPalette.success,
      ),
      _Outcome.hard => (
        l10n.voiceOnsetHistoryHard,
        Icons.trending_up_rounded,
        SozPalette.warning,
      ),
      _Outcome.unmeasured => (
        l10n.voiceOnsetHistoryUnmeasured,
        Icons.remove_circle_outline_rounded,
        SozPalette.muted,
      ),
      _Outcome.manual => (
        l10n.voiceOnsetHistoryManual,
        Icons.task_alt_rounded,
        SozPalette.violet,
      ),
    };
    return SozPill(label: label, icon: icon, color: color);
  }
}
