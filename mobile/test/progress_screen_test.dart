import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/features/progress/presentation/progress_charts.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import 'support/account_harness.dart';

final _now = DateTime(2026, 12, 12, 15);

PracticeEntry _entry(
  DateTime at, {
  PracticeKind kind = PracticeKind.exercise,
  int minutes = 5,
  int xp = 10,
  int? rating,
  String id = 'ex-1',
}) => PracticeEntry(
  kind: kind,
  activityId: id,
  minutes: minutes,
  xp: xp,
  selfRating: rating,
  completedAt: at,
);

PracticeProgress _populated() => PracticeProgress(
  entries: [
    _entry(DateTime(2026, 12, 12, 9), rating: 3),
    _entry(DateTime(2026, 12, 11, 20), kind: PracticeKind.coach, id: 'phone'),
    _entry(DateTime(2026, 12, 8, 8), minutes: 7, rating: 5),
    _entry(DateTime(2026, 11, 20), kind: PracticeKind.recording, id: 'r'),
    _entry(DateTime(2026, 11, 1), rating: 7),
  ],
);

Widget _screen({VoidCallback? onOpenDaily}) => Consumer(
  builder: (context, ref, _) => Scaffold(
    body: ProgressScreen(
      onOpenDaily: onOpenDaily ?? () {},
      describeEntry: (context, entry) => 'Egzersiz ${entry.activityId}',
    ),
  ),
);

Finder _key(String key) => find.byKey(ValueKey(key));

void main() {
  for (final locale in [trLocale, enLocale]) {
    final l10n = lookupAppLocalizations(locale);
    group(locale.languageCode, () {
      testWidgets('empty state invites the first practice', (tester) async {
        var opened = 0;
        await pumpAccountScreen(
          tester,
          _screen(onOpenDaily: () => opened++),
          locale: locale,
          now: _now,
        );

        expect(find.text(l10n.progressEmptyTitle), findsOneWidget);
        expect(find.text(l10n.progressCoachNotesTitle), findsNothing);
        expect(_key('progress-hero'), findsNothing);
        expect(_key('weekly-target-tile'), findsOneWidget);
        expect(
          find.text(l10n.progressTargetSummary(70, dailyMinutesHint(70))),
          findsOneWidget,
        );
        await tester.tap(_key('progress-start'));
        expect(opened, 1);
      });

      testWidgets('populated dashboard shows stats, charts and activity', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pumpAccountScreen(
          tester,
          _screen(),
          locale: locale,
          now: _now,
          size: const Size(390, 2600),
          progress: MemoryProgressRepository(_populated()),
        );

        expect(_key('progress-hero'), findsOneWidget);
        expect(find.text(l10n.progressStreakDays(2)), findsWidgets);
        expect(find.text(l10n.progressXpTotal(50)), findsOneWidget);
        expect(_key('progress-levels'), findsOneWidget);
        expect(_key('progress-stars'), findsOneWidget);

        final week = WeekChartData.from(_populated(), _now);
        expect(week.total, 17);
        expect(
          find.bySemanticsLabel(
            RegExp(
              RegExp.escape(
                l10n.progressWeekChartSummary(week.total, week.activeDays),
              ),
            ),
          ),
          findsOneWidget,
        );
        expect(_key('weekly-bar-chart'), findsOneWidget);

        final ratings = RatingTrendData(_populated().selfRatings);
        expect(_key('rating-trend-chart'), findsOneWidget);
        expect(
          find.text(ratingTrendText(l10n, ratings)!),
          findsOneWidget,
          reason: 'the trend is shown in words, not only in the chart',
        );
        expect(find.text(l10n.progressRatingExplain), findsOneWidget);
        expect(
          find.bySemanticsLabel(
            RegExp(RegExp.escape(ratingSummary(l10n, ratings))),
          ),
          findsOneWidget,
        );

        expect(find.text('Egzersiz ex-1'), findsWidgets);
        expect(find.textContaining(l10n.progressToday), findsOneWidget);
        expect(find.textContaining(l10n.progressYesterday), findsOneWidget);
        expect(find.textContaining(l10n.progressDaysAgo(4)), findsOneWidget);
        semantics.dispose();
      });

      testWidgets('changing the weekly target saves it', (tester) async {
        final repository = MemoryProgressRepository(_populated());
        await pumpAccountScreen(
          tester,
          _screen(),
          locale: locale,
          now: _now,
          size: const Size(390, 2600),
          progress: repository,
        );

        await tester.tap(_key('weekly-target-tile'));
        await tester.pumpAndSettle();
        expect(find.text(l10n.progressTargetPickerTitle), findsOneWidget);
        await tester.tap(_key('weekly-target-105'));
        await tester.pumpAndSettle();
        expect(repository.progress.weeklyTarget, 105);
        expect(
          find.text(l10n.progressTargetSummary(105, dailyMinutesHint(105))),
          findsOneWidget,
        );
      });

      testWidgets('a failed target save keeps the old value and says so', (
        tester,
      ) async {
        final repository = MemoryProgressRepository(_populated());
        await pumpAccountScreen(
          tester,
          _screen(),
          locale: locale,
          now: _now,
          size: const Size(390, 2600),
          progress: repository,
        );

        repository.failNextWrite = true;
        await tester.tap(_key('weekly-target-tile'));
        await tester.pumpAndSettle();
        await tester.tap(_key('weekly-target-30'));
        await tester.pumpAndSettle();
        expect(find.text(l10n.progressTargetSaveError), findsOneWidget);
        expect(repository.progress.weeklyTarget, 70);
        expect(
          find.text(l10n.progressTargetSummary(70, dailyMinutesHint(70))),
          findsOneWidget,
        );
      });

      testWidgets('a load error can be retried', (tester) async {
        final repository = _FlakyProgress(_populated());
        await pumpAccountScreen(
          tester,
          _screen(),
          locale: locale,
          now: _now,
          progress: repository,
          preload: false,
        );
        await settleReal(tester);

        expect(find.text(l10n.progressLoadErrorTitle), findsOneWidget);
        await tester.tap(find.text(l10n.commonRetry));
        await settleReal(tester);
        expect(find.text(l10n.progressLoadErrorTitle), findsNothing);
        expect(_key('progress-hero'), findsOneWidget);
      });

      testWidgets('fits a 360 px phone at 1.3x text', (tester) async {
        await pumpAccountScreen(
          tester,
          _screen(),
          locale: locale,
          now: _now,
          size: const Size(360, 740),
          textScale: 1.3,
          progress: MemoryProgressRepository(_populated()),
        );

        final scrollable = find.byType(Scrollable).first;
        await tester.drag(scrollable, const Offset(0, -3000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(_key('weekly-target-tile'), findsOneWidget);
      });

      testWidgets('a coach note shows the practice step, not the message', (
        tester,
      ) async {
        final container = await pumpAccountScreen(
          tester,
          _screen(),
          locale: locale,
          now: _now,
        );
        await tester.runAsync(
          () => container.read(coachInsightsProvider.notifier).record(
            situation: SpeakingSituation.block,
            place: 'freeChat',
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(l10n.progressCoachNotesTitle), findsOneWidget);
        expect(find.text(l10n.progressCoachNoteBlockTitle), findsOneWidget);
        expect(find.text(l10n.progressCoachNoteBlockBody), findsOneWidget);
        expect(find.textContaining('kekek'), findsNothing);
      });
    });
  }
}

class _FlakyProgress extends MemoryProgressRepository {
  _FlakyProgress(super.initial);

  bool failed = false;

  @override
  Future<PracticeProgress> load() async {
    if (!failed) {
      failed = true;
      throw StateError('Test storage failure');
    }
    return super.load();
  }
}
