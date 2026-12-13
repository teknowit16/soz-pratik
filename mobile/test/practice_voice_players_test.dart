import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/practice/domain/exercise_run.dart';
import 'package:soz_pratik/features/practice/presentation/players/onset_player.dart';
import 'package:soz_pratik/features/practice/presentation/players/reading_player.dart';
import 'package:soz_pratik/features/practice/presentation/players/technique_player.dart';
import 'package:soz_pratik/features/voice/voice.dart';

import 'support/journey_fixture.dart';
import 'support/voice_harness.dart';

const _locales = [Locale('tr'), Locale('en')];

Finder _key(String key) => find.byKey(ValueKey(key));

double _db(double amplitude) =>
    amplitude <= 0 ? silenceDb : 20 * math.log(amplitude) / math.ln10;

LevelFrame _frame(double amplitude) =>
    LevelFrame(rmsDb: _db(amplitude), peakDb: _db(amplitude * 1.4));

/// Feeds a quiet lead-in followed by a voice that rises over [riseMs].
void _speak(
  FakeVoiceRecorder recorder, {
  required int riseMs,
  double peak = 0.1,
  double floorDb = -70,
}) {
  for (var i = 0; i < 60; i++) {
    recorder.emit(LevelFrame.flat(floorDb));
  }
  for (var ms = 0; ms < riseMs; ms += 10) {
    recorder.emit(_frame(math.max(0.0003, peak * (ms + 10) / riseMs)));
  }
  for (var ms = 0; ms < 900; ms += 10) {
    recorder.emit(_frame(peak));
  }
  for (var i = 0; i < 40; i++) {
    recorder.emit(LevelFrame.flat(floorDb));
  }
}

typedef _Built = ({ExerciseRun run, JourneyExercise exercise});

_Built _build(ExerciseKind kind, void Function() onFinished) {
  final fixture = fixtureExercise(kind);
  final run = ExerciseRun(
    exercise: fixture.exercise,
    level: fixture.level,
    onFinished: (_) => onFinished(),
  );
  return (run: run, exercise: fixture.exercise);
}

JourneyCatalog _realCatalog() {
  final directory = Directory(JourneyRepository.directory);
  final index = File('${directory.path}/${JourneyRepository.indexFile}')
      .readAsStringSync();
  final decoded = jsonDecode(index) as Map<String, Object?>;
  final names = [
    decoded['sources']! as String,
    ...(decoded['galaxies']! as List).cast<String>(),
  ];
  return JourneyParser.parse(
    index: index,
    files: {
      for (final name in names)
        name: File('${directory.path}/$name').readAsStringSync(),
    },
  );
}

Widget _playerFor(ExerciseRun run, ExerciseSpec spec) => switch (spec) {
  OnsetSpec() => OnsetPlayer(run: run, spec: spec),
  ReadingSpec() => ReadingPlayer(run: run, spec: spec),
  TechniqueSpec() => TechniquePlayer(run: run, spec: spec),
  _ => throw ArgumentError('not a voice player: $spec'),
};

void main() {
  for (final locale in _locales) {
    final l10n = lookupAppLocalizations(locale);

    group('OnsetPlayer ${locale.languageCode}', () {
      Future<(VoiceHarness, int Function())> open(
        WidgetTester tester, {
        TestProfile profile = TestProfile.adultWithAudio,
        Size size = const Size(390, 844),
        double textScale = 1,
      }) async {
        var finished = 0;
        final built = _build(ExerciseKind.onset, () => finished++);
        final harness = VoiceHarness(profile: profile);
        await harness.pump(
          tester,
          OnsetPlayer(run: built.run, spec: built.exercise.spec as OnsetSpec),
          locale: locale,
          size: size,
          textScale: textScale,
        );
        return (harness, () => finished);
      }

      testWidgets('soft attempt, hard attempt and finishing once', (
        tester,
      ) async {
        final (harness, finished) = await open(tester);
        expect(find.text(l10n.voiceOnsetMicNote), findsOneWidget);
        expect(find.text(l10n.voiceOnsetStep(1, 4)), findsOneWidget);

        await tapVisible(tester, _key('onset-try'));
        await settle(tester);
        expect(harness.recorder.lastKeepAudio, isFalse);
        expect(find.text(l10n.voiceOnsetCalibrating), findsOneWidget);
        _speak(harness.recorder, riseMs: 320);
        await settle(tester, 6);
        expect(find.text(l10n.voiceOnsetSoftTitle), findsOneWidget);
        expect(harness.recorder.recording, isFalse);
        expect(await harness.store.list(), isEmpty);

        await tapVisible(tester, _key('onset-next'));
        await settle(tester);
        expect(find.text(l10n.voiceOnsetStep(2, 4)), findsOneWidget);
        await tapVisible(tester, _key('onset-try'));
        await settle(tester);
        _speak(harness.recorder, riseMs: 20);
        await settle(tester, 6);
        expect(find.text(l10n.voiceOnsetHardTitle), findsOneWidget);
        expect(_key('onset-retry'), findsOneWidget);
        expect(
          find.text(l10n.voiceOnsetHistory, skipOffstage: false),
          findsOneWidget,
        );
        expect(
          find.text(l10n.voiceOnsetHistorySoft, skipOffstage: false),
          findsOneWidget,
        );
        expect(
          find.text(l10n.voiceOnsetHistoryHard, skipOffstage: false),
          findsOneWidget,
        );

        await tapVisible(tester, _key('onset-next'));
        await settle(tester);
        for (var step = 3; step <= 4; step++) {
          expect(finished(), 0);
          await tapVisible(tester, _key('onset-try'));
          await settle(tester);
          _speak(harness.recorder, riseMs: 300);
          await settle(tester, 6);
          await tapVisible(tester, _key('onset-next'));
          await settle(tester);
        }
        expect(finished(), 1);
        expect(harness.recorder.recording, isFalse);
      });

      testWidgets('reports a noisy room, silence and clipping', (tester) async {
        final (harness, _) = await open(tester);
        await tapVisible(tester, _key('onset-try'));
        await settle(tester);
        for (var i = 0; i < 60; i++) {
          harness.recorder.emit(const LevelFrame.flat(-25));
        }
        await settle(tester, 6);
        expect(find.text(l10n.voiceOnsetNoisyTitle), findsOneWidget);

        await tapVisible(tester, _key('onset-retry'));
        await settle(tester);
        await tapVisible(tester, _key('onset-try'));
        await settle(tester);
        for (var i = 0; i < 60; i++) {
          harness.recorder.emit(const LevelFrame.flat(-70));
        }
        for (var i = 0; i < 6; i++) {
          harness.recorder.emit(_frame(0.02 * (i + 1)));
        }
        for (var i = 0; i < 80; i++) {
          harness.recorder.emit(const LevelFrame(rmsDb: -1, peakDb: 0));
        }
        for (var i = 0; i < 40; i++) {
          harness.recorder.emit(const LevelFrame.flat(-70));
        }
        await settle(tester, 6);
        expect(find.text(l10n.voiceOnsetClippedTitle), findsOneWidget);
        expect(
          find.text(l10n.voiceOnsetHistoryUnmeasured, skipOffstage: false),
          findsWidgets,
        );
      });

      testWidgets('cancelling an attempt closes the microphone', (
        tester,
      ) async {
        final (harness, finished) = await open(tester);
        await tapVisible(tester, _key('onset-try'));
        await settle(tester);
        expect(harness.recorder.recording, isTrue);
        await tapVisible(tester, _key('onset-cancel'));
        await settle(tester);
        expect(harness.recorder.recording, isFalse);
        expect(_key('onset-try'), findsOneWidget);
        expect(finished(), 0);
      });

      testWidgets('a denied microphone falls back to manual practice', (
        tester,
      ) async {
        final (harness, finished) = await open(tester);
        harness.recorder.access = MicAccess.denied;
        await tapVisible(tester, _key('onset-try'));
        await settle(tester);
        expect(find.text(l10n.voiceOnsetNoMic), findsOneWidget);
        expect(_key('onset-use-mic'), findsOneWidget);
        for (var i = 0; i < 4; i++) {
          await tapVisible(tester, _key('onset-manual'));
          await settle(tester);
          expect(find.text(l10n.voiceOnsetManualDone), findsOneWidget);
          await tapVisible(tester, _key('onset-next'));
          await settle(tester);
        }
        expect(finished(), 1);

        harness.recorder.access = MicAccess.granted;
      });

      testWidgets('minors practise by hand and the mic is never used', (
        tester,
      ) async {
        final (harness, finished) = await open(
          tester,
          profile: TestProfile.minor,
        );
        expect(find.text(l10n.voiceOnsetNoMicMinor), findsOneWidget);
        expect(_key('onset-try'), findsNothing);
        expect(_key('onset-use-mic'), findsNothing);
        for (var i = 0; i < 4; i++) {
          await tapVisible(tester, _key('onset-manual'));
          await settle(tester);
          await tapVisible(tester, _key('onset-next'));
          await settle(tester);
        }
        expect(finished(), 1);
        expect(harness.recorder.accessRequests, 0);
      });

      testWidgets('fits 360 px at 1.3x text while measuring', (tester) async {
        final (harness, _) = await open(
          tester,
          size: const Size(360, 640),
          textScale: 1.3,
        );
        expect(tester.takeException(), isNull);
        await tapVisible(tester, _key('onset-try'));
        await settle(tester);
        harness.recorder.emitFor(const Duration(milliseconds: 500), -70);
        await settle(tester);
        expect(tester.takeException(), isNull);
        await tapVisible(tester, _key('onset-cancel'));
        await settle(tester);
        harness.recorder.access = MicAccess.denied;
        await tapVisible(tester, _key('onset-try'));
        await settle(tester);
        await tapVisible(tester, _key('onset-manual'));
        await settle(tester);
        expect(tester.takeException(), isNull);
        for (final key in ['onset-next', 'onset-manual']) {
          final finder = _key(key);
          if (finder.evaluate().isEmpty) continue;
          expect(tester.getSize(finder).height, greaterThanOrEqualTo(47.9));
        }
      });
    });

    group('ReadingPlayer ${locale.languageCode}', () {
      testWidgets('adjusts text, highlights lines and finishes once', (
        tester,
      ) async {
        var finished = 0;
        final built = _build(ExerciseKind.reading, () => finished++);
        final spec = built.exercise.spec as ReadingSpec;
        final harness = VoiceHarness();
        await harness.pump(
          tester,
          ReadingPlayer(run: built.run, spec: spec),
          locale: locale,
        );
        expect(
          find.text(
            l10n.voiceReadingFocus('Easy onset (${locale.languageCode})'),
          ),
          findsOneWidget,
        );
        expect(find.byType(VoiceTakePanel), findsOneWidget);

        double size() => tester
            .widget<Text>(find.byKey(const ValueKey('reading-text')))
            .style!
            .fontSize!;
        final before = size();
        await tapVisible(tester, _key('reading-larger'));
        expect(size(), greaterThan(before));
        await tapVisible(tester, _key('reading-smaller'));
        await tapVisible(tester, _key('reading-smaller'));
        expect(size(), lessThan(before));

        await tapVisible(tester, _key('reading-line-mode'));
        expect(_key('reading-line-0'), findsOneWidget);

        await tapVisible(tester, _key('reading-finish'));
        await tapVisible(tester, _key('reading-finish'));
        expect(finished, 1);
      });
    });

    group('TechniquePlayer ${locale.languageCode}', () {
      testWidgets('ticks items off and finishes once', (tester) async {
        var finished = 0;
        final built = _build(ExerciseKind.technique, () => finished++);
        final spec = built.exercise.spec as TechniqueSpec;
        final harness = VoiceHarness();
        await harness.pump(
          tester,
          TechniquePlayer(run: built.run, spec: spec),
          locale: locale,
        );
        expect(find.text(l10n.voiceTechniqueSteps), findsOneWidget);
        expect(find.text(l10n.voiceTechniqueProgress(0, 2)), findsOneWidget);
        expect(find.byType(VoiceTakePanel), findsOneWidget);
        await tapVisible(tester, _key('technique-item-0'));
        expect(find.text(l10n.voiceTechniqueProgress(1, 2)), findsOneWidget);
        await tapVisible(tester, _key('technique-item-0'));
        expect(find.text(l10n.voiceTechniqueProgress(0, 2)), findsOneWidget);
        await tapVisible(tester, _key('technique-item-0'));
        await tapVisible(tester, _key('technique-item-1'));
        expect(find.text(l10n.voiceTechniqueProgress(2, 2)), findsOneWidget);
        await tapVisible(tester, _key('technique-finish'));
        await tapVisible(tester, _key('technique-finish'));
        expect(finished, 1);
      });
    });
  }

  group('real curriculum content', () {
    late JourneyCatalog catalog;
    setUpAll(() => catalog = _realCatalog());

    test('contains onset, reading and technique exercises', () {
      final specs = catalog.exercises.map((e) => e.spec);
      expect(specs.whereType<OnsetSpec>(), isNotEmpty);
      expect(specs.whereType<ReadingSpec>(), isNotEmpty);
      expect(specs.whereType<TechniqueSpec>(), isNotEmpty);
    });

    for (final locale in _locales) {
      testWidgets(
        'every voice player renders and finishes in ${locale.languageCode}',
        (tester) async {
          final exercises = catalog.exercises.where(
            (e) =>
                e.spec is OnsetSpec ||
                e.spec is ReadingSpec ||
                e.spec is TechniqueSpec,
          );
          expect(exercises, isNotEmpty);
          for (final exercise in exercises) {
            var finished = 0;
            final level = catalog.levels.firstWhere(
              (l) => l.exercises.contains(exercise),
            );
            final run = ExerciseRun(
              exercise: exercise,
              level: level,
              onFinished: (_) => finished++,
            );
            final harness = VoiceHarness();
            await harness.pump(
              tester,
              _playerFor(run, exercise.spec),
              locale: locale,
              size: const Size(360, 640),
              textScale: 1.3,
            );
            await settle(tester);
            expect(
              tester.takeException(),
              isNull,
              reason: '${exercise.id} (${locale.languageCode})',
            );
            switch (exercise.spec) {
              case OnsetSpec(:final items, :final repetitions):
                for (var i = 0; i < items.length * repetitions; i++) {
                  await tapVisible(tester, _key('onset-try'));
                  await settle(tester);
                  _speak(harness.recorder, riseMs: 300);
                  await settle(tester, 6);
                  await tapVisible(tester, _key('onset-next'));
                  await settle(tester);
                }
              case ReadingSpec():
                await tapVisible(tester, _key('reading-line-mode'));
                await tapVisible(tester, _key('reading-finish'));
              case TechniqueSpec():
                await tapVisible(tester, _key('technique-finish'));
              default:
                break;
            }
            expect(finished, 1, reason: exercise.id);
            expect(
              tester.takeException(),
              isNull,
              reason: '${exercise.id} (${locale.languageCode})',
            );
            await tester.pumpWidget(const SizedBox());
            expect(harness.recorder.recording, isFalse, reason: exercise.id);
          }
        },
      );
    }
  });
}
