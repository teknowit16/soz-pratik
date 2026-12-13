import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/practice/domain/exercise_run.dart';
import 'package:soz_pratik/features/practice/domain/fear_ladder.dart';
import 'package:soz_pratik/features/practice/domain/learn_session.dart';
import 'package:soz_pratik/features/practice/domain/runner_flow.dart';
import 'package:soz_pratik/features/practice/domain/thought_record.dart';
import 'package:soz_pratik/features/practice/domain/video_pose.dart';
import 'package:soz_pratik/features/practice/domain/video_timeline.dart';

import 'support.dart';

LearnSpec _learn({int questions = 2, int cards = 2}) => LearnSpec(
  cards: [
    for (var i = 0; i < cards; i++)
      LearnCard(title: text('t$i'), body: text('b$i')),
  ],
  quiz: [
    for (var i = 0; i < questions; i++)
      QuizQuestion(
        question: text('q$i'),
        options: [text('a'), text('b'), text('c')],
        answer: 1,
        explanation: text('why'),
      ),
  ],
);

VideoSpec _video() => VideoSpec(
  technique: VideoTechnique.easyOnset,
  segments: [
    VideoSegment(caption: text('a'), action: VideoAction.inhale, ms: 1000),
    VideoSegment(caption: text('b'), action: VideoAction.softStart, ms: 2000),
    VideoSegment(caption: text('c'), action: VideoAction.voiceOn, ms: 1000),
  ],
);

void main() {
  group('RunnerFlow', () {
    test('intro → playing → completion; outcome accepted once', () {
      final flow = RunnerFlow();
      expect(flow.complete(const ExerciseOutcome()), isFalse);
      expect(flow.start(), isTrue);
      expect(flow.start(), isFalse);
      expect(flow.complete(const ExerciseOutcome(selfRating: 3)), isTrue);
      expect(flow.complete(const ExerciseOutcome(selfRating: 5)), isFalse);
      expect(flow.outcome?.selfRating, 3);
    });

    test('saves exactly once; failure allows retry', () {
      final flow = RunnerFlow()..start();
      expect(flow.beginSave(), isFalse, reason: 'nothing to save yet');
      flow.complete(const ExerciseOutcome());
      expect(flow.beginSave(), isTrue);
      expect(flow.beginSave(), isFalse, reason: 'already saving');
      flow.saveFailed();
      expect(flow.saveStatus, SaveStatus.failed);
      expect(flow.beginSave(), isTrue);
      flow.saveSucceeded();
      expect(flow.beginSave(), isFalse);
      expect(flow.saveAttempts, 2);
    });

    test('leave decision follows the phase', () {
      final flow = RunnerFlow();
      expect(flow.leaveDecision, LeaveDecision.leaveNow);
      flow.start();
      expect(flow.leaveDecision, LeaveDecision.confirmDiscardProgress);
      flow.complete(const ExerciseOutcome());
      expect(flow.leaveDecision, LeaveDecision.confirmDiscardResult);
      flow.beginSave();
      expect(flow.leaveDecision, LeaveDecision.wait);
      flow.saveFailed();
      expect(flow.leaveDecision, LeaveDecision.confirmDiscardResult);
      flow.beginSave();
      flow.saveSucceeded();
      expect(flow.leaveDecision, LeaveDecision.leaveSaved);
    });
  });

  group('LearnSession', () {
    test('cards then quiz; wrong answers return until correct', () {
      final s = LearnSession(_learn());
      addTearDown(s.dispose);
      expect(s.stage, LearnStage.cards);
      s.previousCard();
      expect(s.cardIndex, 0);
      s.nextCard();
      expect(s.isLastCard, isTrue);
      s.nextCard();
      expect(s.stage, LearnStage.quiz);
      expect(s.currentQuestion, 0);

      s.check();
      expect(s.answerState, AnswerState.choosing, reason: 'nothing selected');
      s.select(0);
      s.check();
      expect(s.answerState, AnswerState.incorrect);
      s.select(1);
      expect(s.selectedOption, 0, reason: 'locked after checking');
      s.next();
      expect(s.currentQuestion, 1);
      expect(s.isRetry, isFalse);
      s.select(1);
      s.check();
      expect(s.answerState, AnswerState.correct);
      s.next();
      expect(s.currentQuestion, 0, reason: 'missed question comes back');
      expect(s.isRetry, isTrue);
      s.select(1);
      s.check();
      s.next();
      expect(s.stage, LearnStage.summary);
      expect(s.firstTryCorrect, 1);
      expect(s.questionCount, 2);
    });

    test('without a quiz the last card ends the lesson', () {
      final s = LearnSession(_learn(questions: 0, cards: 1))..nextCard();
      addTearDown(s.dispose);
      expect(s.stage, LearnStage.summary);
    });

    test('showCard clamps and select ignores bad options', () {
      final s = LearnSession(_learn());
      addTearDown(s.dispose);
      s.showCard(9);
      expect(s.cardIndex, 1);
      s.showCard(-4);
      expect(s.cardIndex, 0);
      s.nextCard();
      s.nextCard();
      s.select(7);
      expect(s.selectedOption, isNull);
      s.reviewCards();
      expect(s.stage, LearnStage.cards);
    });
  });

  group('Video timeline and playback', () {
    test('segment boundaries, ticks and lookup', () {
      final t = VideoTimeline(_video());
      expect(t.total, const Duration(seconds: 4));
      expect(t.startOf(1), const Duration(seconds: 1));
      expect(t.indexAt(const Duration(milliseconds: 999)), 0);
      expect(t.indexAt(const Duration(seconds: 1)), 1);
      expect(t.indexAt(const Duration(seconds: 9)), 2);
      expect(t.tickFractions, [0.25, 0.75]);
      expect(t.progressIn(1, const Duration(milliseconds: 2000)), 0.5);
    });

    test('play, pause, speed, end and replay', () {
      final c = VideoPlaybackController(VideoTimeline(_video()));
      addTearDown(c.dispose);
      c.advance(const Duration(seconds: 1));
      expect(c.position, Duration.zero, reason: 'idle does not advance');
      c.play();
      c.advance(const Duration(seconds: 1));
      expect(c.segmentIndex, 1);
      c.setSpeed(VideoSpeed.slow);
      c.advance(const Duration(seconds: 2));
      expect(c.position, const Duration(milliseconds: 2500));
      c.pause();
      c.advance(const Duration(seconds: 2));
      expect(c.position, const Duration(milliseconds: 2500));
      c.play();
      c.advance(const Duration(seconds: 10));
      expect(c.status, VideoStatus.ended);
      expect(c.hasWatched, isTrue);
      expect(c.progress, 1);
      c.play();
      expect(c.position, Duration.zero);
      expect(c.status, VideoStatus.playing);
      c.replay();
      expect(c.position, Duration.zero);
    });

    test('seek clamps and leaves ended state', () {
      final c = VideoPlaybackController(VideoTimeline(_video()));
      addTearDown(c.dispose);
      c.seek(const Duration(seconds: 99));
      expect(c.status, VideoStatus.ended);
      expect(c.hasWatched, isFalse, reason: 'seeking is not watching');
      c.seek(const Duration(seconds: -1));
      expect(c.position, Duration.zero);
      expect(c.status, VideoStatus.paused);
      c.seekToSegment(2);
      expect(c.segmentIndex, 2);
      c.seekToSegment(5);
      expect(c.segmentIndex, 2);
    });
  });

  group('poseFor', () {
    test('every action yields bounded values over its whole segment', () {
      for (final action in VideoAction.values) {
        for (var i = 0; i <= 20; i++) {
          final p = poseFor(action, i / 20, clock: i * 0.137);
          for (final value in [
            p.breath,
            p.mouthOpen,
            p.lipContact,
            p.tension,
            p.voice,
            p.smile,
            p.lipPressure,
            p.frozen,
          ]) {
            expect(value, inInclusiveRange(0, 1), reason: '$action @${i / 20}');
          }
          expect(p.airflow, inInclusiveRange(-1, 1));
        }
      }
    });

    test('breath fills on inhale and empties on exhale', () {
      expect(
        poseFor(VideoAction.inhale, 1).breath,
        greaterThan(poseFor(VideoAction.inhale, 0).breath),
      );
      expect(
        poseFor(VideoAction.exhale, 1).breath,
        lessThan(poseFor(VideoAction.exhale, 0).breath),
      );
      expect(poseFor(VideoAction.inhale, 0.5).airflow, isNegative);
      expect(poseFor(VideoAction.exhale, 0.5).airflow, isPositive);
    });

    test('tension builds on tense, holds on freeze, drops on release', () {
      expect(poseFor(VideoAction.tense, 1).tension, greaterThan(0.9));
      expect(poseFor(VideoAction.freeze, 0.5).frozen, 1);
      expect(poseFor(VideoAction.release, 1).tension, 0);
      expect(poseFor(VideoAction.softStart, 0).voice, 0);
      expect(poseFor(VideoAction.softStart, 1).voice, greaterThan(0.5));
      expect(poseFor(VideoAction.hum, 0.5).lipContact, 1);
      expect(poseFor(VideoAction.pause, 0.5).pauseMark, 1);
    });

    test('sampler blends between segments and respects reduce-motion', () {
      final sampler = VideoPoseSampler(VideoTimeline(_video()));
      final before = sampler.sample(const Duration(milliseconds: 990));
      final after = sampler.sample(const Duration(milliseconds: 1010));
      expect(
        (before.breath - after.breath).abs(),
        lessThan(0.15),
        reason: 'continuous across a boundary',
      );
      final still = sampler.sample(
        const Duration(milliseconds: 1500),
        still: true,
      );
      expect(still.voice, poseFor(VideoAction.softStart, 0.6).voice);
    });
  });

  group('LadderEditor', () {
    test('adds, trims, rejects empty, long, duplicate and over-limit', () {
      final e = LadderEditor(minSteps: 3);
      addTearDown(e.dispose);
      expect(e.add('  Order   coffee '), LadderAddResult.added);
      expect(e.steps.single.text, 'Order coffee');
      expect(e.add(''), LadderAddResult.empty);
      expect(e.add('   '), LadderAddResult.empty);
      expect(e.add('ORDER coffee'), LadderAddResult.duplicate);
      expect(e.add('x' * 81), LadderAddResult.tooLong);
      for (var i = 1; i < FearLadder.maxSteps; i++) {
        expect(e.add('step $i'), LadderAddResult.added);
      }
      expect(e.isFull, isTrue);
      expect(e.add('one more'), LadderAddResult.full);
    });

    test('needs min steps and all rated; sorts ascending and stably', () {
      final e = LadderEditor(minSteps: 3);
      addTearDown(e.dispose);
      for (final s in ['a', 'b', 'c']) {
        e.add(s);
      }
      expect(e.issue, LadderIssue.unrated);
      final ids = [for (final s in e.steps) s.id];
      e.rate(ids[0], 80);
      e.rate(ids[1], 20);
      e.rate(ids[2], 20);
      expect(e.canSave, isTrue);
      e.sortBySuds();
      expect([for (final s in e.steps) s.text], ['b', 'c', 'a']);
      final ladder = e.toLadder(DateTime(2026));
      expect([for (final s in ladder.steps) s.suds], [20, 20, 80]);
      e.remove(ids[0]);
      expect(e.issue, LadderIssue.tooFewSteps);
      expect(() => e.toLadder(DateTime(2026)), throwsStateError);
    });

    test('rating clamps; unrated steps sort last; move reorders', () {
      final e = LadderEditor(minSteps: 3);
      addTearDown(e.dispose);
      e.add('a');
      e.add('b');
      final ids = [for (final s in e.steps) s.id];
      e.rate(ids[0], 500);
      expect(e.steps[0].suds, 100);
      e.rate(ids[1], -4);
      expect(e.steps[1].suds, 0);
      e.add('c');
      e.sortBySuds();
      expect([for (final s in e.steps) s.text], ['b', 'a', 'c']);
      e.move(e.steps.last.id, -1);
      expect([for (final s in e.steps) s.text], ['b', 'c', 'a']);
      e.move(e.steps.first.id, -1);
      expect(e.steps.first.text, 'b');
    });

    test('FearLadder keeps done flags and finds the next step', () {
      final ladder = FearLadder(
        steps: const [
          LadderStep(id: 'x', text: 'hard', suds: 90),
          LadderStep(id: 'y', text: 'easy', suds: 10),
        ],
        updatedAt: DateTime(2026),
      );
      expect(ladder.nextStep?.id, 'y');
      final updated = ladder.withDone('y', true, DateTime(2027));
      expect(updated.nextStep?.id, 'x');
      expect(updated.doneCount, 1);
      expect(updated.updatedAt, DateTime(2027));
    });
  });

  group('ThoughtRecordForm', () {
    ThoughtRecordForm filled() {
      final f = ThoughtRecordForm();
      f.situation = ' Ordering ';
      f.next();
      f.thought = 'They will laugh';
      f.next();
      f.toggleFeeling(ThoughtFeeling.anxious);
      f.intensityBefore = 80;
      f.next();
      f.evidenceAgainst = 'Nobody laughed last time';
      f.next();
      f.balanced = 'Most people are patient';
      f.next();
      return f;
    }

    test('each step gates progress', () {
      final f = ThoughtRecordForm();
      addTearDown(f.dispose);
      f.next();
      expect(f.step, ThoughtStep.situation);
      f.situation = '   ';
      expect(f.canAdvance, isFalse);
      f.situation = 'x';
      f.next();
      f.next();
      expect(f.step, ThoughtStep.thought);
      f.back();
      f.back();
      expect(f.step, ThoughtStep.situation);
    });

    test('builds a trimmed entry; after defaults to before', () {
      final f = filled();
      addTearDown(f.dispose);
      expect(f.isComplete, isTrue);
      final entry = f.build(id: 'e1', now: DateTime(2026));
      expect(entry.situation, 'Ordering');
      expect(entry.intensityAfter, 80);
      f.intensityAfter = 30;
      expect(f.build(id: 'e2', now: DateTime(2026)).change, -50);
    });

    test('incomplete form refuses to build; text is capped', () {
      final f = ThoughtRecordForm();
      addTearDown(f.dispose);
      expect(() => f.build(id: 'x', now: DateTime(2026)), throwsStateError);
      f.situation = 'y' * 900;
      expect(f.situation.length, ThoughtEntry.maxTextLength);
    });
  });
}
