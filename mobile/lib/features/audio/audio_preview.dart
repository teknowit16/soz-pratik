import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import 'recorded_audio.dart';

class AudioPreview extends ConsumerStatefulWidget {
  const AudioPreview({super.key, required this.audio});

  final RecordedAudio audio;

  @override
  ConsumerState<AudioPreview> createState() => _AudioPreviewState();
}

class _AudioPreviewState extends ConsumerState<AudioPreview> {
  AudioPlayer? _player;
  bool _loading = false;
  bool _failed = false;

  Future<void> _toggle() async {
    if (_loading) return;
    final previous = _player;
    if (previous != null &&
        previous.playing &&
        previous.processingState != ProcessingState.completed) {
      try {
        await previous.pause();
      } catch (_) {
        if (mounted) setState(() => _failed = true);
      }
      return;
    }

    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final path = await ref
          .read(audioStoreProvider)
          .playbackPath(widget.audio);
      if (!mounted) return;
      final player = _player ??= AudioPlayer();
      if (previous == null || player.processingState == ProcessingState.idle) {
        await player.setFilePath(path);
      }
      if (!mounted) return;
      if (player.processingState == ProcessingState.completed) {
        await player.seek(Duration.zero);
      }
      if (mounted) unawaited(_play(player));
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _play(AudioPlayer player) async {
    try {
      // play() completes when playback pauses, ends, or is stopped.
      await player.play();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  @override
  void dispose() {
    final player = _player;
    if (player != null) unawaited(_disposePlayer(player));
    super.dispose();
  }

  Future<void> _disposePlayer(AudioPlayer player) async {
    try {
      await player.dispose();
    } catch (_) {
      // The widget is already gone; there is no player to retry.
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: SozColors.deep,
      borderRadius: BorderRadius.circular(22),
    ),
    child: StreamBuilder<PlayerState>(
      stream: _player?.playerStateStream,
      builder: (context, playerState) => StreamBuilder<Duration>(
        stream: _player?.positionStream,
        builder: (context, position) {
          final playing =
              playerState.data?.playing == true &&
              playerState.data?.processingState != ProcessingState.completed;
          final elapsed = position.data ?? Duration.zero;
          final duration = widget.audio.duration;
          final fraction = (elapsed.inMicroseconds / duration.inMicroseconds)
              .clamp(0.0, 1.0);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'SES ÖRNEĞİ',
                    style: TextStyle(
                      color: SozColors.mint,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    formatAudioDuration(duration, padMinutes: true),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton.filled(
                    tooltip: playing ? 'Duraklat' : 'Kaydı dinle',
                    style: IconButton.styleFrom(
                      backgroundColor: SozColors.mint,
                      foregroundColor: SozColors.deep,
                    ),
                    onPressed: _loading ? null : _toggle,
                    icon: _loading
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(playing ? Icons.pause : Icons.play_arrow),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ExcludeSemantics(
                      child: SizedBox(
                        height: 36,
                        child: CustomPaint(painter: _Waveform(fraction)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                _failed
                    ? 'Kayıt çalınamadı. Dinlemek için yeniden dene.'
                    : '${formatAudioDuration(elapsed)} / ${formatAudioDuration(duration)}',
                style: const TextStyle(color: SozColors.mint, fontSize: 13),
              ),
            ],
          );
        },
      ),
    ),
  );
}

String formatAudioDuration(Duration duration, {bool padMinutes = false}) {
  final minutes = duration.inMinutes.toString();
  final seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
  return '${padMinutes ? minutes.padLeft(2, '0') : minutes}:$seconds';
}

// Decorative progress illustration; it does not claim to show measured audio.
class _Waveform extends CustomPainter {
  const _Waveform(this.progress);

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const marks = [8, 12, 19, 9, 24, 33, 14, 29, 38, 21, 12, 25, 30, 18, 11];
    final bars = math.max(1, (size.width / 8).floor());
    final paint = Paint()
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var index = 0; index < bars; index++) {
      final fraction = (index + 0.5) / bars;
      final x = size.width * fraction;
      final height = marks[index % marks.length] * size.height / 44;
      paint.color = SozColors.mint.withValues(
        alpha: fraction <= progress ? 1 : .58,
      );
      canvas.drawLine(
        Offset(x, (size.height - height) / 2),
        Offset(x, (size.height + height) / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_Waveform oldDelegate) => oldDelegate.progress != progress;
}
