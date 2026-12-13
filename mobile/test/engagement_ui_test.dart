import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/features/engagement/application/engagement_controller.dart';
import 'package:soz_pratik/features/engagement/data/local_engagement_repository.dart';
import 'package:soz_pratik/features/engagement/application/reminder_scheduler.dart';
import 'package:soz_pratik/features/engagement/domain/achievements.dart';
import 'package:soz_pratik/features/engagement/domain/engagement_memory.dart';
import 'package:soz_pratik/features/engagement/presentation/achievement_celebration.dart';
import 'package:soz_pratik/features/engagement/presentation/engagement_progress_section.dart';
import 'package:soz_pratik/features/engagement/presentation/reminder_settings_tile.dart';
import 'package:soz_pratik/features/engagement/presentation/today_plan_card.dart';
import 'package:soz_pratik/features/journey/domain/journey_models.dart';
import 'package:soz_pratik/features/progress/domain/practice_progress.dart';
import 'package:soz_pratik/features/settings/presentation/settings_screen.dart';

import 'support/account_harness.dart';
import 'support/journey_harness.dart' hide trLocale, enLocale;

const _phone = Size(360, 900);
const _text = 1.3;

Future<void> _openPlan(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('engagement-plan-chip')));
  await tester.pumpAndSettle();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final locale in [trLocale, enLocale]) {
    final tr = locale == trLocale;
    final name = tr ? 'tr' : 'en';

    testWidgets('$name today plan, rank and badges at 360 px and 1.3x', (
      tester,
    ) async {
      final now = DateTime(2026, 6, 18, 11);
      await pumpAccountScreen(
        tester,
        Scaffold(
          body: ListView(
            children: [
              TodayPlanCard(onOpenLevel: (_) {}),
              const EngagementProgressSection(),
            ],
          ),
        ),
        locale: locale,
        now: now,
        progress: MemoryProgressRepository(
          PracticeProgress(
            entries: [
              PracticeEntry(
                kind: PracticeKind.exercise,
                activityId: 'lv1-e0',
                levelId: 'lv1',
                minutes: 12,
                xp: 10,
                completedAt: DateTime(2026, 6, 16, 9),
              ),
            ],
          ),
        ),
        size: _phone,
        textScale: _text,
      );
      await _openPlan(tester);

      expect(tester.takeException(), isNull);
      expect(
        find.text(tr ? 'Kısa bir başlangıç' : 'A short restart'),
        findsOneWidget,
      );
      expect(
        find.text(
          tr
              ? 'Kısa bir seans, yeniden başlamanın nazik yolu.'
              : 'A short session is a kind way to begin again.',
        ),
        findsOneWidget,
      );
      expect(find.text(tr ? '0 / 10 dk' : '0 / 10 min'), findsOneWidget);
      final next = find.textContaining(tr ? 'Sıradaki' : 'Next:');
      expect(next, findsOneWidget);
      final nextText = tester.widget<Text>(next).data;
      expect(
        nextText,
        tr ? 'Sıradaki: selfRating (tr)' : 'Next: selfRating (en)',
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('engagement-recap')),
        300,
      );
      expect(find.text(tr ? 'Yıldız tozu' : 'Stardust'), findsWidgets);
      expect(
        find.text(
          tr
              ? 'Küçük adımlar birikiyor. Aynı tempo yeterli.'
              : 'Small steps are adding up. The same pace is plenty.',
        ),
        findsOneWidget,
      );
      expect(find.text(tr ? '12 dk' : '12 min'), findsOneWidget);
      expect(
        find.text(tr ? '1 gün pratik' : '1 day of practice'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('engagement-badge-firstSession')),
        300,
      );
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('engagement-badge-monthStreak')),
        300,
      );

      final badge = tester.getSemantics(
        find.byKey(const ValueKey('engagement-badge-firstSession')),
      );
      expect(badge.label, contains(tr ? 'İlk adım' : 'First step'));
      expect(badge.label, contains(tr ? 'Açıldı' : 'Unlocked'));
      final locked = tester.getSemantics(
        find.byKey(const ValueKey('engagement-badge-monthStreak')),
      );
      expect(locked.label, contains(tr ? 'Henüz değil' : 'Not yet'));

      await tester.scrollUntilVisible(
        find.byKey(const ValueKey('engagement-open-practice')),
        300,
      );
      final button = tester.getSize(
        find.byKey(const ValueKey('engagement-open-practice')),
      );
      expect(button.height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    });

    testWidgets('$name welcome back dismisses without guilt', (tester) async {
      final now = DateTime(2026, 6, 15, 10);
      await pumpAccountScreen(
        tester,
        Scaffold(body: TodayPlanCard(onOpenLevel: (_) {})),
        locale: locale,
        now: now,
        progress: MemoryProgressRepository(
          PracticeProgress(
            entries: [
              PracticeEntry(
                kind: PracticeKind.exercise,
                activityId: 'lv1-e0',
                levelId: 'lv1',
                minutes: 4,
                xp: 10,
                completedAt: DateTime(2026, 6, 11, 9),
              ),
            ],
          ),
        ),
        size: _phone,
        textScale: _text,
      );
      await _openPlan(tester);

      expect(
        find.text(tr ? 'Tekrar hoş geldin' : 'Welcome back'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('engagement-banner')), findsNothing);
      await tester.tap(
        find.byKey(const ValueKey('engagement-welcome-dismiss')),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(tr ? 'Tekrar hoş geldin' : 'Welcome back'),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('$name in-app reminder banner after the chosen time', (
      tester,
    ) async {
      final now = DateTime(2026, 6, 18, 20);
      await pumpAccountScreen(
        tester,
        Scaffold(
          body: ListView(children: [TodayPlanCard(onOpenLevel: (_) {})]),
        ),
        locale: locale,
        now: now,
        progress: MemoryProgressRepository(
          PracticeProgress(
            entries: [
              PracticeEntry(
                kind: PracticeKind.exercise,
                activityId: 'lv1-e0',
                levelId: 'lv1',
                minutes: 6,
                xp: 10,
                completedAt: DateTime(2026, 6, 17, 18),
              ),
            ],
          ),
        ),
        overrides: [
          engagementRepositoryProvider.overrideWithValue(
            _MemoryEngagement(EngagementMemory(reminderEnabled: true)),
          ),
        ],
        size: _phone,
        textScale: _text,
      );
      await _openPlan(tester);

      expect(
        find.text(
          tr
              ? 'Kısa bir pratik için iyi bir an'
              : 'A good moment for a short practice',
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('engagement-banner-start')),
        findsOneWidget,
      );
      final start = tester.getSize(
        find.byKey(const ValueKey('engagement-banner-start')),
      );
      expect(start.height, greaterThanOrEqualTo(48));
      await tester.tap(find.byKey(const ValueKey('engagement-banner-dismiss')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('engagement-banner')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('opening the plan step reports the current level', (
    tester,
  ) async {
    JourneyLevel? opened;
    await pumpAccountScreen(
      tester,
      Scaffold(body: TodayPlanCard(onOpenLevel: (level) => opened = level)),
      now: DateTime(2026, 6, 18, 11),
      progress: MemoryProgressRepository(
        PracticeProgress(
          entries: [
            PracticeEntry(
              kind: PracticeKind.exercise,
              activityId: 'lv1-e0',
              levelId: 'lv1',
              minutes: 4,
              xp: 10,
              completedAt: DateTime(2026, 6, 18, 9),
            ),
          ],
        ),
      ),
      size: _phone,
      textScale: _text,
    );
    await _openPlan(tester);

    await tester.tap(find.byKey(const ValueKey('engagement-open-practice')));
    await tester.pump();
    expect(opened?.id, 'lv1');
    expect(find.text('Bu adıma geç'), findsOneWidget);
  });

  testWidgets('a freeze that covered yesterday is said plainly', (
    tester,
  ) async {
    final now = DateTime(2026, 6, 15, 10);
    await pumpAccountScreen(
      tester,
      Scaffold(
        body: ListView(children: [TodayPlanCard(onOpenLevel: (_) {})]),
      ),
      now: now,
      progress: MemoryProgressRepository(
        PracticeProgress(
          entries: [
            for (var day = 7; day <= 13; day++)
              PracticeEntry(
                kind: PracticeKind.exercise,
                activityId: 'lv1-e0',
                levelId: 'lv1',
                minutes: 4,
                xp: 10,
                completedAt: DateTime(2026, 6, day, 9),
              ),
          ],
        ),
      ),
      size: _phone,
      textScale: _text,
    );
    await _openPlan(tester);

    expect(
      find.text('Dünkü boşluğu bir koruma kapattı. Serin duruyor.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('new badge celebration respects reduce motion', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final repository = _MemoryEngagement(
      EngagementMemory(celebrationsSeeded: true),
    );
    final container = await pumpAccountScreen(
      tester,
      const AchievementCelebrationHost(
        child: Scaffold(body: SizedBox.shrink()),
      ),
      now: DateTime(2026, 6, 18, 11),
      progress: MemoryProgressRepository(
        PracticeProgress(
          entries: [
            PracticeEntry(
              kind: PracticeKind.exercise,
              activityId: 'lv1-e0',
              levelId: 'lv1',
              minutes: 4,
              xp: 10,
              completedAt: DateTime(2026, 6, 18, 9),
            ),
          ],
        ),
      ),
      overrides: [engagementRepositoryProvider.overrideWithValue(repository)],
      size: _phone,
      textScale: _text,
    );

    expect(
      find.byKey(const ValueKey('engagement-celebration')),
      findsOneWidget,
    );
    expect(find.text('İlk adım'), findsOneWidget);
    final keep = tester.getSize(
      find.byKey(const ValueKey('engagement-celebration-keep')),
    );
    expect(keep.height, greaterThanOrEqualTo(48));
    await tester.tap(find.byKey(const ValueKey('engagement-celebration-keep')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('engagement-celebration')), findsNothing);
    expect(
      container.read(engagementControllerProvider).requireValue.memory.seen,
      contains(AchievementId.firstSession),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('english celebration uses the english badge', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpAccountScreen(
      tester,
      const AchievementCelebrationHost(
        child: Scaffold(body: SizedBox.shrink()),
      ),
      locale: enLocale,
      now: DateTime(2026, 6, 18, 11),
      progress: MemoryProgressRepository(
        PracticeProgress(
          entries: [
            PracticeEntry(
              kind: PracticeKind.exercise,
              activityId: 'lv1-e0',
              levelId: 'lv1',
              minutes: 4,
              xp: 10,
              completedAt: DateTime(2026, 6, 18, 9),
            ),
          ],
        ),
      ),
      overrides: [
        engagementRepositoryProvider.overrideWithValue(
          _MemoryEngagement(EngagementMemory(celebrationsSeeded: true)),
        ),
      ],
      size: _phone,
      textScale: _text,
    );

    expect(find.text('A new badge'), findsOneWidget);
    expect(find.text('First step'), findsOneWidget);
    expect(find.text("I'll keep it"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reminder stays off until the switch is opted in', (
    tester,
  ) async {
    final scheduler = _FakeScheduler();
    await pumpAccountScreen(
      tester,
      const SettingsScreen(),
      overrides: [reminderSchedulerProvider.overrideWithValue(scheduler)],
      size: _phone,
      textScale: _text,
    );

    final reminderSwitch = find
        .byKey(const ValueKey('engagement-reminder-switch'))
        .hitTestable();
    await tester.scrollUntilVisible(reminderSwitch, 200);
    expect(find.text('Günlük hatırlatma'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('engagement-reminder-time')),
      findsNothing,
    );
    await tester.tap(reminderSwitch);
    await tester.pumpAndSettle();
    expect(scheduler.asks, 1);
    expect(scheduler.schedules, 0);
    expect(find.textContaining('Sistem bildirimi kapalıysa'), findsOneWidget);
    final timeButton = find
        .byKey(const ValueKey('engagement-reminder-time'))
        .hitTestable();
    await tester.scrollUntilVisible(timeButton, 200);
    await tester.tap(timeButton);
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsOneWidget);
    await tester.tap(find.text('Tamam'));
    await tester.pumpAndSettle();
    expect(find.byType(TimePickerDialog), findsNothing);
    expect(scheduler.asks, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('english reminder explains the in-app fallback', (tester) async {
    await pumpAccountScreen(
      tester,
      const ReminderSettingsTile(),
      locale: enLocale,
      overrides: [
        engagementRepositoryProvider.overrideWithValue(
          _MemoryEngagement(EngagementMemory(reminderEnabled: true)),
        ),
        reminderSchedulerProvider.overrideWithValue(_FakeScheduler()),
      ],
      size: _phone,
      textScale: _text,
    );

    expect(find.text('Daily reminder'), findsOneWidget);
    expect(find.textContaining('Time '), findsOneWidget);
    expect(
      find.textContaining('If system notifications are off'),
      findsOneWidget,
    );
    final tile = tester.getSize(
      find.byKey(const ValueKey('engagement-reminder-time')),
    );
    expect(tile.height, greaterThanOrEqualTo(48));
    expect(tester.takeException(), isNull);
  });

  testWidgets('journey stays overflow-free at 360 px', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpJourney(
      tester,
      locale: trLocale,
      size: const Size(360, 640),
      textScale: _text,
    );
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('engagement-plan-chip')), findsOneWidget);
    await _openPlan(tester);
    expect(find.byKey(const ValueKey('engagement-today')), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(find.text('Yıldız tozu'), findsOneWidget);
  });

  testWidgets('the plan opens the level sheet', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await pumpJourney(
      tester,
      locale: enLocale,
      size: const Size(360, 900),
      textScale: _text,
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Stardust'), findsOneWidget);
    expect(find.text('0 XP'), findsOneWidget);
    expect(find.byKey(const ValueKey('engagement-plan-chip')), findsOneWidget);
    expect(find.byIcon(Icons.notification_important_rounded), findsOneWidget);
    await _openPlan(tester);
    expect(find.byKey(const ValueKey('engagement-today')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('engagement-plan-close')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('engagement-today')), findsNothing);
    expect(find.byKey(const ValueKey('engagement-plan-chip')), findsOneWidget);
    await _openPlan(tester);
    await tester.tap(find.byKey(const ValueKey('engagement-open-practice')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('level-sheet-cta')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _MemoryEngagement implements EngagementRepository {
  _MemoryEngagement(this.memory);

  EngagementMemory memory;

  @override
  Future<EngagementMemory> load() async => memory;

  @override
  Future<EngagementMemory> update(
    EngagementMemory Function(EngagementMemory current) change,
  ) async {
    memory = change(memory);
    return memory;
  }
}

class _FakeScheduler implements PracticeReminderScheduler {
  int asks = 0;
  int schedules = 0;

  @override
  Future<ReminderPermission> ensurePermission() async {
    asks += 1;
    return ReminderPermission.denied;
  }

  @override
  Future<void> scheduleDaily({
    required int minutesFromMidnight,
    required String title,
    required String body,
  }) async {
    schedules += 1;
  }

  @override
  Future<void> cancel() async {}
}
