import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/practice/domain/active_time.dart';
import 'package:soz_pratik/features/practice/domain/breathing_schedule.dart';
import 'package:soz_pratik/features/practice/domain/guided_session.dart';
import 'package:soz_pratik/features/practice/domain/pacing_session.dart';
import 'package:soz_pratik/features/practice/domain/phrasing_session.dart';
import 'package:soz_pratik/features/practice/domain/timed_controller.dart';

import 'support.dart';

const _second = Duration(seconds: 1);

class _FakeClock implements MonotonicClock {
  @override
  Duration now = Duration.zero;
}

BreathingSpec _breathing({
  int inhale = 2,
  int hold = 1,
  int exhale = 3,
  int rest = 0,
  int rounds = 2,
}) => BreathingSpec(
  inhaleSeconds: inhale,
  holdSeconds: hold,
  exhaleSeconds: exhale,
  restSeconds: rest,
  rounds: rounds,
);

void main() {
  group('helpers', () {
    test('wholeSecondsLeft rounds up and never goes negative', () {
      expect(wholeSecondsLeft(const Duration(milliseconds: 2400)), 3);
      expect(wholeSecondsLeft(const Duration(milliseconds: 1)), 1);
      expect(wholeSecondsLeft(Duration.zero), 0);
      expect(wholeSecondsLeft(const Duration(seconds: -3)), 0);
    });

    test('fractionOf clamps and treats an empty span as complete', () {
      expect(fractionOf(_second, _second * 4), 0.25);
      expect(fractionOf(_second * 9, _second * 4), 1);
      expect(fractionOf(-_second, _second * 4), 0);
      expect(fractionOf(_second, Duration.zero), 1);
    });
  });

  group('ActiveTimeTracker', () {
    test('counts only running time and ignores pauses', () {
      final clock = _FakeClock();
      final tracker = ActiveTimeTracker(clock)..start();
      clock.now = _second * 10;
      tracker.pause();
      clock.now = _second * 70;
      expect(tracker.elapsed, _second * 10);
      tracker.resume();
      clock.now = _second * 75;
      expect(tracker.elapsed, _second * 15);
      expect(tracker.stop(), _second * 15);
      clock.now = _second * 200;
      tracker.resume();
      expect(tracker.elapsed, _second * 15);
    });

    test('resume before start does nothing; double pause is harmless', () {
      final clock = _FakeClock();
      final tracker = ActiveTimeTracker(clock)..resume();
      expect(tracker.isRunning, isFalse);
      tracker.start();
      clock.now = _second * 3;
      tracker
        ..pause()
        ..pause();
      expect(tracker.elapsed, _second * 3);
    });
  });

  group('BreathingSchedule', () {
    test('skips empty phases and totals rounds', () {
      final schedule = BreathingSchedule(_breathing());
      expect(schedule.steps.map((s) => s.phase), [
        BreathPhase.inhale,
        BreathPhase.hold,
        BreathPhase.exhale,
      ]);
      expect(schedule.roundDuration, _second * 6);
      expect(schedule.total, _second * 12);
    });

    test('maps time to round, phase and countdown', () {
      final schedule = BreathingSchedule(_breathing(rest: 2));
      var m = schedule.at(Duration.zero);
      expect((m.round, m.phase, m.secondsLeft), (1, BreathPhase.inhale, 2));
      m = schedule.at(const Duration(milliseconds: 1500));
      expect(m.secondsLeft, 1);
      expect(m.progress, closeTo(0.75, 1e-9));
      m = schedule.at(_second * 2);
      expect(m.phase, BreathPhase.hold);
      m = schedule.at(_second * 3);
      expect(m.phase, BreathPhase.exhale);
      m = schedule.at(_second * 6);
      expect(m.phase, BreathPhase.rest);
      m = schedule.at(_second * 8);
      expect((m.round, m.phase, m.step), (2, BreathPhase.inhale, 4));
      expect(schedule.at(_second * 16).isComplete, isTrue);
    });

    test('lung fill grows, holds full, then shrinks', () {
      final schedule = BreathingSchedule(_breathing(rounds: 2));
      expect(schedule.at(Duration.zero).lungFill, 0);
      expect(schedule.at(_second).lungFill, closeTo(0.5, 1e-9));
      expect(schedule.at(const Duration(milliseconds: 2500)).lungFill, 1);
      expect(
        schedule.at(const Duration(milliseconds: 4500)).lungFill,
        closeTo(0.5, 1e-9),
      );
    });

    test('controller runs, pauses, resumes and completes', () {
      final controller = BreathingController(BreathingSchedule(_breathing()));
      addTearDown(controller.dispose);
      controller.advance(_second);
      expect(controller.elapsed, Duration.zero, reason: 'not started yet');
      controller.start();
      controller.advance(_second);
      controller.pause();
      controller.advance(_second * 5);
      expect(controller.elapsed, _second);
      expect(controller.status, BreathingStatus.paused);
      controller.resume();
      controller.advance(_second * 30);
      expect(controller.status, BreathingStatus.complete);
      expect(controller.elapsed, _second * 12);
      expect(controller.isPlaying, isFalse);
      expect(controller.moment.isComplete, isTrue);
      controller.restart();
      expect(controller.status, BreathingStatus.running);
      expect(controller.elapsed, Duration.zero);
    });

    test('works with the parsed fixture spec', () {
      final spec = specOf<BreathingSpec>(ExerciseKind.breathing);
      final schedule = BreathingSchedule(spec);
      expect(schedule.rounds, 2);
      expect(schedule.total, _second * 12);
    });
  });

  group('GuidedController', () {
    GuidedController make() => GuidedController(
      GuidedSpec(
        steps: [
          GuidedStep(text: text('a'), seconds: 3),
          GuidedStep(text: text('b'), seconds: 4),
          GuidedStep(text: text('c'), seconds: 5),
        ],
      ),
    );

    test('auto-advances and carries overflow into the next step', () {
      final c = make();
      addTearDown(c.dispose);
      c.advance(const Duration(milliseconds: 3500));
      expect(c.index, 1);
      expect(c.stepElapsed, const Duration(milliseconds: 500));
      expect(c.secondsLeft, 4);
      c.advance(_second * 3);
      expect(c.index, 1);
      c.advance(_second);
      expect(c.index, 2);
      c.advance(_second * 100);
      expect(c.isComplete, isTrue);
      expect(c.overallProgress, 1);
      expect(c.isPlaying, isFalse);
    });

    test('a large frame skips several steps correctly', () {
      final c = make()..advance(_second * 8);
      addTearDown(c.dispose);
      expect(c.index, 2);
      expect(c.stepElapsed, _second);
    });

    test('pause stops time; skip and back navigate', () {
      final c = make()..advance(_second);
      addTearDown(c.dispose);
      c.pause();
      c.advance(_second * 10);
      expect(c.stepElapsed, _second);
      c.skip();
      expect(c.index, 1);
      expect(c.stepElapsed, Duration.zero);
      expect(c.status, GuidedStatus.paused);
      c.resume();
      c.back();
      expect(c.index, 0);
      c.back();
      expect(c.index, 0);
      c.skip();
      c.skip();
      c.skip();
      expect(c.isComplete, isTrue);
      c.back();
      expect(c.isComplete, isFalse);
      expect(c.index, 2);
      expect(c.isPlaying, isTrue);
    });

    test('overall progress accumulates finished steps', () {
      final c = make()..advance(const Duration(milliseconds: 4500));
      addTearDown(c.dispose);
      expect(c.overallProgress, closeTo(4.5 / 12, 1e-9));
    });
  });

  group('PacedItem', () {
    test('splits words and syllables with word-end flags', () {
      final item = PacedItem.parse('a·ra·ba geç·ti');
      expect(item.length, 5);
      expect(item.syllables.map((s) => s.text), ['a', 'ra', 'ba', 'geç', 'ti']);
      expect(item.syllables.map((s) => s.word), [0, 0, 0, 1, 1]);
      expect(item.syllables.map((s) => s.isWordEnd), [
        false,
        false,
        true,
        false,
        true,
      ]);
      expect(item.plainText, 'araba geçti');
    });
  });

  group('PacingController', () {
    PacingController make({int spm = 60}) => PacingController(
      spec: PacingSpec(
        style: PacingStyle.stretch,
        syllablesPerMinute: spm,
        items: [text('a·ra·ba'), text('top')],
      ),
      items: const ['a·ra·ba', 'top'],
    );

    test('beat derives from syllables per minute', () {
      expect(make().beat, _second);
      expect(make(spm: 120).beat, const Duration(milliseconds: 500));
    });

    test('count-in then one syllable per beat, then done', () {
      final c = make();
      addTearDown(c.dispose);
      expect(c.status, PacingStatus.ready);
      c.play();
      expect(c.status, PacingStatus.countIn);
      expect((c.countInLeft, c.syllableIndex), (3, -1));
      c.advance(const Duration(milliseconds: 1100));
      expect(c.countInLeft, 2);
      c.advance(const Duration(milliseconds: 1900));
      expect(c.status, PacingStatus.playing);
      expect((c.countInLeft, c.syllableIndex), (0, 0));
      c.advance(const Duration(milliseconds: 1500));
      expect(c.syllableIndex, 1);
      expect(c.syllableProgress, closeTo(0.5, 1e-9));
      c.advance(_second * 2);
      expect(c.status, PacingStatus.itemDone);
      expect(c.syllableIndex, 3);
      expect(c.completedItems, {0});
      expect(c.isPlaying, isFalse);
    });

    test('pause during count-in resumes into count-in', () {
      final c = make()..play();
      addTearDown(c.dispose);
      c.advance(_second);
      c.pause();
      c.advance(_second * 9);
      c.play();
      expect(c.status, PacingStatus.countIn);
      c.advance(_second * 2);
      expect(c.status, PacingStatus.playing);
    });

    test('item navigation resets, repeat restarts, all done tracked', () {
      final c = make()..play();
      addTearDown(c.dispose);
      c.advance(_second * 6);
      expect(c.status, PacingStatus.itemDone);
      c.repeat();
      expect(c.status, PacingStatus.countIn);
      c.nextItem();
      expect(c.itemIndex, 1);
      expect(c.status, PacingStatus.ready);
      expect(c.allItemsDone, isFalse);
      c.play();
      c.advance(_second * 4);
      expect(c.allItemsDone, isTrue);
      c.previousItem();
      expect(c.itemIndex, 0);
      c.goToItem(9);
      expect(c.itemIndex, 0);
    });

    test('beat counter changes once per beat for the metronome', () {
      final c = make()..play();
      addTearDown(c.dispose);
      c.advance(const Duration(milliseconds: 900));
      final first = c.beatCount;
      c.advance(const Duration(milliseconds: 200));
      expect(c.beatCount, first + 1);
    });
  });

  group('PhrasingTimeline', () {
    test('counts vowel groups as syllables and has a minimum', () {
      expect(PhrasingTimeline.syllableCount('Sabah'), 2);
      expect(PhrasingTimeline.syllableCount('erkenden'), 3);
      expect(PhrasingTimeline.syllableCount('hmm'), 1);
      final t = PhrasingTimeline(phrases: const ['a'], pauseMs: 500);
      expect(t.total, PhrasingTimeline.minimumPhrase);
    });

    test('alternates phrases and pauses', () {
      final t = PhrasingTimeline(
        phrases: const ['Sabah', 'erkenden', 'çıktık'],
        pauseMs: 800,
      );
      expect(t.segments.map((s) => s.kind), [
        PhrasingSegmentKind.phrase,
        PhrasingSegmentKind.pause,
        PhrasingSegmentKind.phrase,
        PhrasingSegmentKind.pause,
        PhrasingSegmentKind.phrase,
      ]);
      expect(t.segments[1].duration, const Duration(milliseconds: 800));
      final pause = t.at(
        t.segments[1].start + const Duration(milliseconds: 400),
      );
      expect(pause.isPause, isTrue);
      expect(pause.segment.phrase, 1, reason: 'pause precedes phrase 1');
      expect(pause.progress, closeTo(0.5, 1e-9));
      expect(t.at(t.total).isComplete, isTrue);
    });
  });

  group('PhrasingController', () {
    test('guided pass completes, then free practice unlocks', () {
      final c = PhrasingController(
        phrases: const ['Sabah', 'erkenden'],
        pauseMs: 500,
      );
      addTearDown(c.dispose);
      expect(c.activePhrase, isNull);
      expect(c.canPractiseFreely, isFalse);
      c.practiseFreely();
      expect(c.mode, PhrasingMode.guided);
      c.play();
      expect(c.activePhrase, 0);
      c.advance(_second * 30);
      expect(c.status, PhrasingStatus.complete);
      expect(c.guidedPasses, 1);
      c.practiseFreely();
      expect(c.mode, PhrasingMode.free);
      c.nextPhrase();
      expect(c.activePhrase, 1);
      c.nextPhrase();
      expect(c.activePhrase, 0, reason: 'wraps around');
      c.previousPhrase();
      expect(c.activePhrase, 0);
      c.backToGuided();
      expect(c.status, PhrasingStatus.ready);
    });

    test('pause holds the position; play after completion restarts', () {
      final c = PhrasingController(
        phrases: const ['Sabah', 'erkenden'],
        pauseMs: 500,
      )..play();
      addTearDown(c.dispose);
      c.advance(const Duration(milliseconds: 300));
      c.pause();
      c.advance(_second * 5);
      expect(c.overallProgress, lessThan(0.2));
      c.play();
      c.advance(_second * 30);
      expect(c.status, PhrasingStatus.complete);
      c.play();
      expect(c.status, PhrasingStatus.playing);
      expect(c.overallProgress, 0);
    });
  });
}
