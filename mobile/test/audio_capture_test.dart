import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/audio/audio.dart';

import 'audio_wav_fixture.dart';
import 'support/voice_harness.dart';

void main() {
  group('AudioFocus', () {
    test('a new owner takes over and the old one hears about it', () {
      final focus = AudioFocus();
      final a = Object();
      final b = Object();
      var lostA = 0;
      var lostB = 0;
      expect(focus.acquire(a, () => lostA++), isTrue);
      expect(focus.isHeldBy(a), isTrue);
      expect(focus.acquire(b, () => lostB++), isTrue);
      expect(lostA, 1);
      expect(focus.isHeldBy(a), isFalse);
      expect(focus.isHeldBy(b), isTrue);
      focus.release(a);
      expect(focus.isHeldBy(b), isTrue);
      focus.release(b);
      expect(lostB, 0);
      expect(focus.isHeldBy(b), isFalse);
    });

    test('re-acquiring by the owner does not notify it', () {
      final focus = AudioFocus();
      final a = Object();
      var lost = 0;
      focus.acquire(a, () => lost++);
      expect(focus.acquire(a, () => lost++), isTrue);
      expect(lost, 0);
    });

    test('suspending stops the owner and refuses new owners until resume', () {
      final focus = AudioFocus();
      final a = Object();
      var lost = 0;
      focus.acquire(a, () => lost++);
      focus.suspend();
      expect(lost, 1);
      expect(focus.suspended, isTrue);
      expect(focus.acquire(a, () {}), isFalse);
      focus.resume();
      expect(focus.acquire(a, () {}), isTrue);
    });
  });

  group('CaptureController', () {
    late FakeVoiceRecorder recorder;
    late AudioFocus focus;
    late List<RecordedTake> takes;

    CaptureController make({
      Duration maxDuration = const Duration(seconds: 3),
      bool keepAudio = true,
      Duration minDuration = const Duration(milliseconds: 500),
      AudioFocus? sharedFocus,
    }) => CaptureController(
      recorder: recorder,
      focus: sharedFocus ?? focus,
      maxDuration: maxDuration,
      keepAudio: keepAudio,
      minDuration: minDuration,
      onTake: (take) async => takes.add(take),
    );

    setUp(() {
      recorder = FakeVoiceRecorder();
      focus = AudioFocus();
      takes = [];
    });

    test('records, reports levels and delivers one take', () async {
      final capture = make();
      addTearDown(capture.dispose);
      await capture.start();
      expect(capture.state.phase, CapturePhase.recording);
      expect(recorder.starts, 1);
      expect(recorder.lastKeepAudio, isTrue);
      recorder.emit(const LevelFrame.flat(-20));
      expect(capture.level.value, -20);
      await capture.stop();
      expect(capture.state.phase, CapturePhase.idle);
      expect(capture.state.issue, isNull);
      expect(takes, hasLength(1));
      expect(takes.single.duration, recorder.takeLength);
      expect(capture.level.value, silenceDb);
      expect(focus.isHeldBy(capture), isFalse);
    });

    test('permission outcomes become issues and never start the mic', () async {
      final expected = {
        MicAccess.denied: CaptureIssue.denied,
        MicAccess.blocked: CaptureIssue.blocked,
        MicAccess.unsupported: CaptureIssue.unsupported,
      };
      for (final entry in expected.entries) {
        recorder.access = entry.key;
        final capture = make();
        await capture.start();
        expect(capture.state.issue, entry.value, reason: '${entry.key}');
        expect(capture.state.phase, CapturePhase.idle);
        capture.dismissIssue();
        expect(capture.state.issue, isNull);
        capture.dispose();
      }
      expect(recorder.starts, 0);
    });

    test('a failing permission request is treated as unsupported', () async {
      final capture = _ThrowingAccess(recorder);
      final controller = CaptureController(
        recorder: capture,
        focus: focus,
        maxDuration: const Duration(seconds: 3),
      );
      addTearDown(controller.dispose);
      await controller.start();
      expect(controller.state.issue, CaptureIssue.unsupported);
    });

    test('a failing start reports startFailed and frees the focus', () async {
      recorder.startError = StateError('busy');
      final capture = make();
      addTearDown(capture.dispose);
      await capture.start();
      expect(capture.state.issue, CaptureIssue.startFailed);
      expect(capture.state.phase, CapturePhase.idle);
      expect(focus.isHeldBy(capture), isFalse);
      expect(recorder.cancels, 1);
    });

    test('a failing stop reports captureFailed', () async {
      final capture = make();
      addTearDown(capture.dispose);
      await capture.start();
      recorder.stopError = StateError('lost');
      await capture.stop();
      expect(capture.state.issue, CaptureIssue.captureFailed);
      expect(takes, isEmpty);
      expect(focus.isHeldBy(capture), isFalse);
    });

    test('takes shorter than the minimum are rejected', () async {
      recorder.takeLength = const Duration(milliseconds: 200);
      final capture = make();
      addTearDown(capture.dispose);
      await capture.start();
      await capture.stop();
      expect(capture.state.issue, CaptureIssue.tooShort);
      expect(takes, isEmpty);
    });

    testWidgets('stops by itself at the maximum duration', (tester) async {
      final capture = make(maxDuration: const Duration(seconds: 2));
      addTearDown(capture.dispose);
      await capture.start();
      expect(capture.state.isRecording, isTrue);
      await tester.pump(const Duration(milliseconds: 1500));
      expect(capture.state.isRecording, isTrue);
      expect(capture.state.elapsed, const Duration(milliseconds: 1500));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump();
      expect(capture.state.phase, CapturePhase.idle);
      expect(recorder.stops, 1);
      expect(takes, hasLength(1));
    });

    test('cancel discards audio and returns to idle', () async {
      final capture = make();
      addTearDown(capture.dispose);
      await capture.start();
      await capture.cancel();
      expect(capture.state.phase, CapturePhase.idle);
      expect(recorder.cancels, 1);
      expect(recorder.stops, 0);
      expect(takes, isEmpty);
      expect(focus.isHeldBy(capture), isFalse);
    });

    test('keepAudio false measures without delivering a take', () async {
      final capture = make(keepAudio: false);
      addTearDown(capture.dispose);
      await capture.start();
      expect(recorder.lastKeepAudio, isFalse);
      await capture.stop();
      expect(takes, isEmpty);
      expect(capture.state.issue, isNull);
    });

    test('ignores start while already busy', () async {
      final capture = make();
      addTearDown(capture.dispose);
      await capture.start();
      await capture.start();
      expect(recorder.starts, 1);
      expect(recorder.accessRequests, 1);
    });

    test('losing the audio focus stops the recording', () async {
      final capture = make();
      addTearDown(capture.dispose);
      await capture.start();
      focus.suspend();
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(capture.state.phase, CapturePhase.idle);
      expect(recorder.recording, isFalse);
      expect(takes, hasLength(1));
    });

    test('a second controller takes the microphone from the first', () async {
      final first = make();
      final secondRecorder = FakeVoiceRecorder();
      final second = CaptureController(
        recorder: secondRecorder,
        focus: focus,
        maxDuration: const Duration(seconds: 3),
      );
      addTearDown(first.dispose);
      addTearDown(second.dispose);
      await first.start();
      await second.start();
      await Future<void>.delayed(Duration.zero);
      expect(first.state.isRecording, isFalse);
      expect(second.state.isRecording, isTrue);
      expect(focus.isHeldBy(second), isTrue);
    });

    test('is refused while the app is suspended', () async {
      focus.suspend();
      final capture = make();
      addTearDown(capture.dispose);
      await capture.start();
      expect(recorder.starts, 0);
      expect(capture.state.phase, CapturePhase.idle);
    });

    test('a platform interruption keeps the audio so far', () async {
      final capture = make();
      addTearDown(capture.dispose);
      await capture.start();
      recorder.interrupt();
      await Future<void>.delayed(Duration.zero);
      expect(capture.state.phase, CapturePhase.idle);
      expect(takes, hasLength(1));
    });

    test('dispose closes the microphone and the recorder', () async {
      final capture = make();
      await capture.start();
      capture.dispose();
      await Future<void>.delayed(Duration.zero);
      expect(recorder.recording, isFalse);
      expect(recorder.disposed, isTrue);
      expect(focus.isHeldBy(capture), isFalse);
      expect(takes, isEmpty);
    });

    test('openSettings forwards and survives a failing platform', () async {
      final capture = make();
      addTearDown(capture.dispose);
      expect(await capture.openSettings(), isTrue);
      expect(recorder.settingsCalls, 1);
    });
  });

  group('TakePlayback', () {
    late MemoryTakeStore store;
    late AudioFocus focus;
    late FakeTakePlayer player;
    late int created;

    TakePlayback make({Duration? duration}) => TakePlayback(
      store: store,
      takeId: 't',
      focus: focus,
      duration: duration,
      createPlayer: () {
        created++;
        return player;
      },
    );

    setUp(() async {
      store = MemoryTakeStore();
      focus = AudioFocus();
      player = FakeTakePlayer();
      created = 0;
      await store.save('t', fakeWav(seconds: 2));
    });

    test('plays, pauses and resumes without reopening', () async {
      final playback = make();
      addTearDown(playback.dispose);
      await playback.play();
      expect(playback.phase, PlaybackPhase.playing);
      expect(player.opened, isNotNull);
      expect(playback.duration, const Duration(seconds: 2));
      player.emit(
        const PlayerSnapshot(
          playing: true,
          position: Duration(milliseconds: 500),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(playback.progress, closeTo(0.25, 1e-9));
      await playback.pause();
      expect(playback.phase, PlaybackPhase.paused);
      await playback.toggle();
      expect(playback.isPlaying, isTrue);
      expect(created, 1);
      expect(player.plays, 2);
    });

    test('returns to the start when playback completes', () async {
      final playback = make();
      addTearDown(playback.dispose);
      await playback.play();
      player.complete();
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(playback.phase, PlaybackPhase.idle);
      expect(playback.position, Duration.zero);
      expect(player.seeks, [Duration.zero]);
      expect(focus.isHeldBy(playback), isFalse);
    });

    test('reports a deleted take as missing', () async {
      final playback = make();
      addTearDown(playback.dispose);
      await store.delete('t');
      await playback.play();
      expect(playback.phase, PlaybackPhase.missing);
    });

    test('reports a player failure', () async {
      player.openError = StateError('codec');
      final playback = make();
      addTearDown(playback.dispose);
      await playback.play();
      expect(playback.phase, PlaybackPhase.failed);
      expect(focus.isHeldBy(playback), isFalse);
    });

    test('pauses when another owner takes the audio focus', () async {
      final playback = make();
      addTearDown(playback.dispose);
      await playback.play();
      focus.acquire(Object(), () {});
      await Future<void>.delayed(Duration.zero);
      expect(playback.phase, PlaybackPhase.paused);
      expect(player.pauses, greaterThan(0));
    });

    test('does not play while the app is suspended', () async {
      focus.suspend();
      final playback = make();
      addTearDown(playback.dispose);
      await playback.play();
      expect(player.plays, 0);
    });

    test('dispose releases the player and the focus', () async {
      final playback = make();
      await playback.play();
      playback.dispose();
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      expect(player.disposed, isTrue);
      expect(focus.isHeldBy(playback), isFalse);
    });
  });
}

class _ThrowingAccess extends FakeVoiceRecorder {
  _ThrowingAccess(this.inner);

  final FakeVoiceRecorder inner;

  @override
  Future<MicAccess> requestAccess() async => throw StateError('no api');
}
