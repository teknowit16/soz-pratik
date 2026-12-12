import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/curriculum/curriculum_catalog.dart';

import '../application/breathing_player_notifier.dart';
import '../domain/breathing_cycle.dart';
import 'exercise_widgets.dart';

class BreathingExercisePlayer extends ConsumerStatefulWidget {
  const BreathingExercisePlayer({
    super.key,
    required this.title,
    required this.exerciseTitle,
    required this.parameters,
    required this.onCompleted,
  });

  final String title;
  final String exerciseTitle;
  final BreathingParameters parameters;
  final VoidCallback onCompleted;

  @override
  ConsumerState<BreathingExercisePlayer> createState() =>
      _BreathingExercisePlayerState();
}

class _BreathingExercisePlayerState
    extends ConsumerState<BreathingExercisePlayer>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final _session = breathingPlayerProvider((
    parameters: widget.parameters,
    identity: Object(),
  ));
  late final Ticker _ticker;
  Duration _lastTick = Duration.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = createTicker(_tick)..start();
  }

  void _tick(Duration elapsed) {
    final delta = elapsed - _lastTick;
    _lastTick = elapsed;
    ref.read(_session.notifier).advance(delta);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && _ticker.isActive) {
      ref.read(_session.notifier).pause();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final playback = ref.watch(_session);
    ref.listen(_session.select((state) => state.phase), (_, phase) {
      switch (phase) {
        case BreathingPlayerPhase.playing:
          _lastTick = Duration.zero;
          _ticker.start();
        case BreathingPlayerPhase.paused:
          _ticker.stop();
        case BreathingPlayerPhase.completed:
          _ticker.stop();
          widget.onCompleted();
      }
    });
    final paused = playback.phase == BreathingPlayerPhase.paused;
    final frame = playback.frame;
    final phase = switch (frame.phase) {
      BreathPhase.inhale => ('Nefes al', 'Zorlamadan, kendi ritminde.'),
      BreathPhase.hold => ('Tut', 'Sana rahat geldiği kadar bekle.'),
      BreathPhase.exhale => ('Nefes ver', 'Nefesini yavaşça bırak.'),
    };
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              children: [
                ExerciseHeader(
                  title: widget.title,
                  badge: '${frame.round}. TUR / ${widget.parameters.rounds}',
                  onClose: () => Navigator.of(context).maybePop(),
                ),
                const SizedBox(height: 23),
                ExerciseKicker(widget.exerciseTitle.toUpperCase()),
                const SizedBox(height: 6),
                Semantics(
                  liveRegion: true,
                  child: Text(
                    phase.$1,
                    style: Theme.of(context).textTheme.displaySmall,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  phase.$2,
                  style: const TextStyle(fontSize: 15, color: SozColors.muted),
                ),
                const SizedBox(height: 24),
                AspectRatio(
                  aspectRatio: 1.10,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: SozColors.deep,
                      borderRadius: BorderRadius.circular(26),
                    ),
                    child: CustomPaint(
                      painter: BreathDialPainter(
                        phaseProgress: reduceMotion
                            ? 1 -
                                  frame.secondsLeft /
                                      switch (frame.phase) {
                                        BreathPhase.inhale =>
                                          widget.parameters.inhaleSeconds,
                                        BreathPhase.hold =>
                                          widget.parameters.holdSeconds,
                                        BreathPhase.exhale =>
                                          widget.parameters.exhaleSeconds,
                                      }
                            : frame.phaseProgress,
                      ),
                      child: Center(
                        child: Semantics(
                          label: '${frame.secondsLeft} saniye',
                          excludeSemantics: true,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${frame.secondsLeft}'.padLeft(2, '0'),
                                style: Theme.of(context).textTheme.displaySmall
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontSize: 66,
                                      height: 1,
                                    ),
                              ),
                              const SizedBox(height: 3),
                              const Text(
                                'SANİYE',
                                style: TextStyle(
                                  color: SozColors.mint,
                                  letterSpacing: 1.5,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                BreathPhaseChips(
                  parameters: widget.parameters,
                  active: frame.phase.index,
                ),
                const SizedBox(height: 22),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.mic_off_outlined,
                      size: 15,
                      color: SozColors.muted,
                    ),
                    SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        'Mikrofon kapalı · Kayıt yapılmıyor',
                        style: TextStyle(fontSize: 13, color: SozColors.muted),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: ExerciseFooter(
        children: [
          FilledButton.icon(
            onPressed: () {
              final notifier = ref.read(_session.notifier);
              if (paused) {
                notifier.resume();
              } else {
                notifier.pause();
              }
            },
            icon: Icon(paused ? Icons.play_arrow_rounded : Icons.pause_rounded),
            label: Text(paused ? 'Devam et' : 'Duraklat'),
          ),
        ],
      ),
    );
  }
}

class BreathDialPainter extends CustomPainter {
  const BreathDialPainter({this.phaseProgress, this.light = false});

  final double? phaseProgress;
  final bool light;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide * (light ? .46 : .41);
    final ringColor = light ? SozColors.green : SozColors.mint;
    for (final (index, fraction) in [.42, .56, .71, .86, 1.0].indexed) {
      canvas.drawCircle(
        center,
        radius * fraction,
        Paint()
          ..color = ringColor.withValues(alpha: .28 - index * .035)
          ..style = PaintingStyle.stroke,
      );
    }

    if (phaseProgress case final progress?) {
      final arcRadius = radius * .71;
      canvas.drawCircle(
        center,
        arcRadius,
        Paint()..color = SozColors.green.withValues(alpha: .35),
      );
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: arcRadius),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..color = const Color(0xFFBADDBB)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(BreathDialPainter oldDelegate) =>
      phaseProgress != oldDelegate.phaseProgress || light != oldDelegate.light;
}

class ExerciseFooter extends StatelessWidget {
  const ExerciseFooter({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 14),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 472),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: children,
          ),
        ),
      ),
    ),
  );
}
