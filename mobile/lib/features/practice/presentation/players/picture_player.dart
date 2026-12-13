import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/voice/voice.dart';

import '../../domain/exercise_run.dart';

/// Describe a scene out loud for at least [PictureSpec.minSeconds]. Optionally
/// the coach adds fresh questions about the picture.
class PicturePlayer extends ConsumerStatefulWidget {
  const PicturePlayer({super.key, required this.run, required this.spec});

  final ExerciseRun run;
  final PictureSpec spec;

  /// Most questions the coach may add on top of the scripted ones.
  static const maxExtraPrompts = 6;

  @override
  ConsumerState<PicturePlayer> createState() => _PicturePlayerState();
}

const _maxScenePrompts = 8;
const _maxPromptChars = 240;

enum _AskStatus { none, asking, added, failed }

class _Prompt {
  const _Prompt(this.text, {this.fromCoach = false});

  final String text;
  final bool fromCoach;
}

class _PicturePlayerState extends ConsumerState<PicturePlayer> {
  Timer? _ticker;
  int _seconds = 0;
  int _index = 0;
  final List<_Prompt> _extra = [];
  _AskStatus _status = _AskStatus.none;
  CoachException? _failure;
  bool _finished = false;

  bool get _running => _ticker != null;
  bool get _reached => _seconds >= widget.spec.minSeconds;

  List<_Prompt> get _prompts => [
    for (final prompt in widget.spec.prompts)
      _Prompt(context.localized(prompt)),
    ..._extra,
  ];

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _start() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });
    setState(() {});
  }

  void _pause() {
    _ticker?.cancel();
    setState(() => _ticker = null);
  }

  void _reset() {
    _ticker?.cancel();
    setState(() {
      _ticker = null;
      _seconds = 0;
    });
  }

  void _go(int delta) {
    final count = _prompts.length;
    setState(() => _index = (_index + delta) % count);
  }

  Future<void> _ask() async {
    if (_status == _AskStatus.asking ||
        _extra.length >= PicturePlayer.maxExtraPrompts) {
      return;
    }
    final allowed = await ensureCoachConsent(context, ref);
    if (!mounted) return;
    if (!allowed) {
      setState(() {
        _status = _AskStatus.failed;
        _failure = const CoachConsentRequiredException();
      });
      return;
    }
    final locale = coachLocaleCode(context);
    final alt = context.localized(widget.spec.alt);
    final known = _prompts;
    setState(() {
      _status = _AskStatus.asking;
      _failure = null;
    });
    try {
      final learner = await ref.read(learnerContextLoaderProvider)();
      if (!mounted) return;
      final reply = await ref
          .read(coachGatewayProvider)
          .ask(
            CoachRequest(
              locale: locale,
              mode: CoachMode.sceneQuestions,
              sceneAlt: alt,
              scenePrompts: [
                for (final prompt in known.take(_maxScenePrompts))
                  String.fromCharCodes(prompt.text.runes.take(_maxPromptChars)),
              ],
            ).withLearner(learner),
          );
      if (!mounted) return;
      final seen = {for (final prompt in known) prompt.text.toLowerCase()};
      final room = PicturePlayer.maxExtraPrompts - _extra.length;
      final fresh = [
        for (final question in reply.questions)
          if (seen.add(question.toLowerCase()))
            _Prompt(question, fromCoach: true),
      ].take(room).toList();
      setState(() {
        if (fresh.isNotEmpty) {
          _index = known.length;
          _extra.addAll(fresh);
        }
        _status = _AskStatus.added;
      });
    } on CoachException catch (error) {
      if (!mounted) return;
      setState(() {
        _status = _AskStatus.failed;
        _failure = error;
      });
    }
  }

  Future<void> _finish() async {
    if (_finished) return;
    if (!_reached) {
      final l10n = context.l10n;
      final wasRunning = _running;
      _pause();
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.coachPictureEarlyTitle),
          content: Text(l10n.coachPictureEarlyBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.coachPictureEarlyContinue),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.coachPictureEarlyFinish),
            ),
          ],
        ),
      );
      if (!mounted) return;
      if (confirmed != true) {
        if (wasRunning) _start();
        return;
      }
    }
    _ticker?.cancel();
    setState(() {
      _ticker = null;
      _finished = true;
    });
    widget.run.finish();
  }

  String _clock(int seconds) {
    final minutes = (seconds ~/ 60).toString().padLeft(2, '0');
    final rest = (seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$rest';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final spec = widget.spec;
    final prompts = _prompts;
    final index = _index.clamp(0, prompts.length - 1);
    final limitReached = _extra.length >= PicturePlayer.maxExtraPrompts;
    final progress = spec.minSeconds == 0
        ? 1.0
        : (_seconds / spec.minSeconds).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Text(
          l10n.coachPictureHint,
          style: text.bodyMedium?.copyWith(color: SozPalette.muted),
        ),
        const SizedBox(height: 12),
        _SceneImage(
          asset: spec.image,
          alt: context.localized(spec.alt),
          fallback: l10n.coachPictureImageFallback,
        ),
        const SizedBox(height: 12),
        _PromptCarousel(
          prompt: prompts[index],
          index: index,
          total: prompts.length,
          onPrevious: prompts.length > 1 ? () => _go(-1) : null,
          onNext: prompts.length > 1 ? () => _go(1) : null,
        ),
        if (spec.aiFeedback) ...[
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: _status == _AskStatus.asking || limitReached
                ? null
                : _ask,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.auto_awesome_rounded),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    l10n.coachPictureAsk,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
          Semantics(
            liveRegion: true,
            child: _askMessage(context, limitReached),
          ),
        ],
        const SizedBox(height: 16),
        SozCard(
          child: Column(
            children: [
              Semantics(
                label: l10n.coachPictureTimerLabel(_clock(_seconds)),
                child: ExcludeSemantics(
                  child: ProgressRing(
                    value: progress,
                    size: 112,
                    stroke: 10,
                    color: _reached ? SozPalette.success : SozPalette.violet,
                    child: Text(_clock(_seconds), style: text.headlineSmall),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.coachPictureTarget(spec.minSeconds),
                style: text.bodySmall?.copyWith(color: SozPalette.muted),
              ),
              const SizedBox(height: 12),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 12,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: _finished
                        ? null
                        : _running
                        ? _pause
                        : _start,
                    icon: Icon(
                      _running ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    ),
                    label: Text(
                      _running
                          ? l10n.coachPicturePause
                          : _seconds == 0
                          ? l10n.coachPictureStart
                          : l10n.coachPictureResume,
                    ),
                  ),
                  if (_seconds > 0)
                    TextButton(
                      onPressed: _finished ? null : _reset,
                      child: Text(l10n.coachPictureReset),
                    ),
                ],
              ),
              if (_reached && spec.minSeconds > 0) ...[
                const SizedBox(height: 8),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.coachPictureReached,
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(color: SozPalette.success),
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        VoiceTakePanel(takeId: widget.run.exercise.id),
        const SizedBox(height: 16),
        _reached
            ? FilledButton(
                onPressed: _finished ? null : _finish,
                child: Text(l10n.coachPictureFinish),
              )
            : OutlinedButton(
                onPressed: _finished ? null : _finish,
                child: Text(l10n.coachPictureFinish),
              ),
      ],
    );
  }

  Widget _askMessage(BuildContext context, bool limitReached) {
    final l10n = context.l10n;
    final style = Theme.of(context).textTheme.bodySmall;
    final message = switch (_status) {
      _AskStatus.asking => l10n.coachPictureAsking,
      _AskStatus.failed => l10n.coachFailureMessage(_failure!),
      _ when limitReached => l10n.coachPictureAskLimit,
      _AskStatus.added => l10n.coachPictureAsked,
      _AskStatus.none => null,
    };
    if (message == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        message,
        style: style?.copyWith(
          color: _status == _AskStatus.failed
              ? SozPalette.danger
              : SozPalette.muted,
        ),
      ),
    );
  }
}

class _SceneImage extends StatelessWidget {
  const _SceneImage({
    required this.asset,
    required this.alt,
    required this.fallback,
  });

  final String asset;
  final String alt;
  final String fallback;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxHeight: 280),
    child: AspectRatio(
      aspectRatio: 4 / 3,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.asset(
          asset,
          fit: BoxFit.cover,
          semanticLabel: alt,
          errorBuilder: (context, error, stackTrace) => Semantics(
            label: alt,
            child: ColoredBox(
              color: SozPalette.violetSoft,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.image_not_supported_outlined,
                        color: SozPalette.violetDark,
                      ),
                      const SizedBox(height: 8),
                      Text(fallback, textAlign: TextAlign.center),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _PromptCarousel extends StatelessWidget {
  const _PromptCarousel({
    required this.prompt,
    required this.index,
    required this.total,
    required this.onPrevious,
    required this.onNext,
  });

  final _Prompt prompt;
  final int index;
  final int total;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity < -200) onNext?.call();
        if (velocity > 200) onPrevious?.call();
      },
      child: SozCard(
        color: prompt.fromCoach ? SozPalette.violetSoft : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 4,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.coachPicturePromptCounter(index + 1, total),
                  style: text.labelMedium?.copyWith(color: SozPalette.muted),
                ),
                if (prompt.fromCoach)
                  SozPill(
                    label: l10n.coachPictureAiBadge,
                    icon: Icons.auto_awesome_rounded,
                    color: SozPalette.violetDark,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Semantics(
              liveRegion: true,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Text(prompt.text, style: text.titleMedium),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: l10n.coachPicturePrev,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: onPrevious,
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                IconButton(
                  tooltip: l10n.coachPictureNext,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: onNext,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
