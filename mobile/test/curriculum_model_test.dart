import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/curriculum/curriculum.dart';
import 'package:soz_pratik/features/curriculum/data/curriculum_repository.dart';
import 'package:soz_pratik/features/exercises/application/breathing_player_notifier.dart';
import 'package:soz_pratik/features/exercises/domain/breathing_cycle.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final repository = CurriculumRepository(rootBundle);
  const breathing = BreathingParameters(
    inhaleSeconds: 4,
    holdSeconds: 4,
    exhaleSeconds: 4,
    rounds: 3,
  );

  test('asset provides the curriculum and each typed exercise', () async {
    final tracks = await repository.load();
    final sequence = CurriculumSequence(tracks);
    final breathing = sequence.locate('nefesle-basla')!.lesson.exercises.single;

    expect(tracks.first.title, 'Temel Teknikler');
    expect(sequence.lessons.first.lesson.startsCompleted, isTrue);
    expect(breathing.title, '4–4–4 nefes döngüsü');
    expect(breathing.type, ExerciseType.breathing);
    final parameters = breathing.parameters as BreathingParameters;
    expect(
      (
        parameters.inhaleSeconds,
        parameters.holdSeconds,
        parameters.exhaleSeconds,
        parameters.rounds,
      ),
      (4, 4, 4, 3),
    );
    expect(
      sequence.locate('kelimeye-gecis')!.lesson.exercises.single.parameters,
      isA<ReadingParameters>(),
    );
    expect(
      sequence
          .locate('yumusak-ses-baslangici')!
          .lesson
          .exercises
          .single
          .parameters,
      isA<SpeechParameters>(),
    );
  });

  test(
    'every unfinished prerequisite keeps later lessons and levels locked',
    () async {
      final sequence = CurriculumSequence(await repository.load());
      final initial = sequence.statuses({});
      expect(initial['rahat-bir-baslangic'], LessonStatus.completed);
      expect(initial['nefesle-basla'], LessonStatus.available);
      expect(initial['yumusak-ses-baslangici'], LessonStatus.locked);
      expect(initial['kafede-siparis'], LessonStatus.locked);

      final gap = sequence.statuses({'kelimeye-gecis'});
      expect(gap['nefesle-basla'], LessonStatus.available);
      expect(gap['kafede-siparis'], LessonStatus.locked);

      final completedFirstTrack = sequence.statuses({
        'nefesle-basla',
        'yumusak-ses-baslangici',
        'kelimeye-gecis',
      });
      expect(completedFirstTrack['kafede-siparis'], LessonStatus.available);
      expect(sequence.nextAfter('kelimeye-gecis')?.lesson.id, 'kafede-siparis');
    },
  );

  test(
    'asset decoder rejects unknown exercise types and invalid durations',
    () async {
      final json = await rootBundle.loadString(CurriculumRepository.assetPath);
      expect(
        () => CurriculumRepository.parse(
          json.replaceFirst('"breathing"', '"other"'),
        ),
        throwsFormatException,
      );
      expect(
        () => CurriculumRepository.parse(
          json.replaceFirst('"rounds": 3', '"rounds": 0'),
        ),
        throwsFormatException,
      );
    },
  );

  test('4–4–4 breathing follows three full consecutive rounds', () {
    const cycle = BreathingCycle(breathing);

    expect(cycle.duration, const Duration(seconds: 36));
    final start = cycle.frameAt(Duration.zero);
    expect(
      (start.round, start.phase, start.secondsLeft),
      (1, BreathPhase.inhale, 4),
    );
    expect(cycle.frameAt(const Duration(seconds: 4)).phase, BreathPhase.hold);
    expect(cycle.frameAt(const Duration(seconds: 8)).phase, BreathPhase.exhale);
    expect(cycle.frameAt(const Duration(seconds: 12)).round, 2);
    expect(cycle.frameAt(const Duration(seconds: 24)).round, 3);
    expect(cycle.frameAt(const Duration(milliseconds: 35999)).secondsLeft, 1);
  });

  test(
    'breathing Notifier freezes time and completes at the end of round 3',
    () {
      final container = ProviderContainer.test();
      final session = breathingPlayerProvider((
        parameters: breathing,
        identity: Object(),
      ));
      final notifier = container.read(session.notifier);

      notifier.advance(const Duration(seconds: 5));
      notifier.pause();
      notifier.advance(const Duration(minutes: 2));
      var state = container.read(session);
      expect(state.phase, BreathingPlayerPhase.paused);
      expect(state.elapsed, const Duration(seconds: 5));
      expect(state.frame.phase, BreathPhase.hold);

      notifier.resume();
      notifier.advance(const Duration(seconds: 19));
      state = container.read(session);
      expect(state.phase, BreathingPlayerPhase.playing);
      expect(state.frame.round, 3);
      expect(state.frame.phase, BreathPhase.inhale);

      notifier.advance(const Duration(seconds: 15));
      notifier.resume();
      notifier.pause();
      state = container.read(session);
      expect(state.phase, BreathingPlayerPhase.completed);
      expect(state.elapsed, const Duration(seconds: 36));
      expect(state.frame.round, 3);
      expect(state.frame.phase, BreathPhase.exhale);
    },
  );
}
