import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/engagement/application/engagement_controller.dart';
import 'package:soz_pratik/features/engagement/application/engagement_eraser.dart';
import 'package:soz_pratik/features/engagement/application/reminder_scheduler.dart';
import 'package:soz_pratik/features/engagement/data/engagement_document.dart';
import 'package:soz_pratik/features/engagement/data/local_engagement_repository.dart';
import 'package:soz_pratik/features/engagement/domain/achievements.dart';
import 'package:soz_pratik/features/engagement/domain/engagement_memory.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/practice/data/local_ladder_repository.dart';
import 'package:soz_pratik/features/practice/domain/fear_ladder.dart';
import 'package:soz_pratik/features/progress/data/local_progress_repository.dart';
import 'package:soz_pratik/features/progress/domain/practice_progress.dart';
import 'package:soz_pratik/features/progress/presentation/progress_notifier.dart';

import 'support/journey_map_fixture.dart';

void main() {
  group('EngagementDocument', () {
    test('drops corrupt, foreign and partial documents', () {
      expect(EngagementDocument.decode(null).reminderEnabled, isFalse);
      expect(EngagementDocument.decode('').celebrationsSeeded, isFalse);
      expect(EngagementDocument.decode('{').reminderMinutes, 19 * 60);
      expect(EngagementDocument.decode('[]').seen, isEmpty);
      expect(
        EngagementDocument.decode(
          '{"version":9,"seen":["firstSession"],"reminderEnabled":true}',
        ).celebrationsSeeded,
        isFalse,
      );
      final partial = EngagementDocument.decode(
        '{"version":1,"seen":["firstSession","nope",1],'
        '"reminderEnabled":true,"reminderMinutes":2000,'
        '"welcomeDismissedFor":"yesterday","bannerDismissedOn":"2026-06-15",'
        '"notificationsGranted":true}',
      );
      expect(partial.seen, {AchievementId.firstSession});
      expect(partial.reminderEnabled, isTrue);
      expect(partial.reminderMinutes, EngagementMemory.defaultReminderMinutes);
      expect(partial.welcomeDismissedFor, isNull);
      expect(partial.bannerDismissedOn, '2026-06-15');
      expect(partial.notificationsGranted, isTrue);
      expect(partial.planCollapsed, isTrue);
    });

    test('round-trips a full document', () {
      final memory = EngagementMemory(
        celebrationsSeeded: true,
        seen: {AchievementId.comeback, AchievementId.hourOfPractice},
        welcomeDismissedFor: '2026-06-12',
        reminderEnabled: true,
        reminderMinutes: 8 * 60,
        notificationsGranted: true,
        bannerDismissedOn: '2026-06-15',
        planCollapsed: true,
      );
      final decoded = EngagementDocument.decode(
        EngagementDocument.encode(memory),
      );
      expect(decoded.celebrationsSeeded, isTrue);
      expect(decoded.seen, memory.seen);
      expect(decoded.welcomeDismissedFor, '2026-06-12');
      expect(decoded.reminderEnabled, isTrue);
      expect(decoded.reminderMinutes, 8 * 60);
      expect(decoded.notificationsGranted, isTrue);
      expect(decoded.bannerDismissedOn, '2026-06-15');
      expect(decoded.planCollapsed, isTrue);
      expect(
        EngagementDocument.decode(
          EngagementDocument.encode(EngagementMemory(planCollapsed: false)),
        ).planCollapsed,
        isFalse,
      );
    });
  });

  group('LocalEngagementRepository', () {
    late LocalDatabase database;
    late LocalEngagementRepository repository;

    setUp(() {
      database = LocalDatabase(NativeDatabase.memory());
      repository = LocalEngagementRepository(database);
    });
    tearDown(() => database.close());

    test(
      'update reads inside the transaction, and clear drops the document',
      () async {
        await repository.update(
          (current) =>
              current.copyWith(reminderEnabled: true, reminderMinutes: 480),
        );
        await database.clear();
        final next = await repository.update(
          (current) => current.copyWith(reminderMinutes: 600),
        );
        expect(next.reminderEnabled, isFalse);
        expect(next.reminderMinutes, 600);
        await database.clear();
        expect((await repository.load()).reminderMinutes, 19 * 60);
      },
    );
  });

  group('EngagementController', () {
    late LocalDatabase database;
    late _FakeScheduler scheduler;
    late ProviderContainer container;
    final now = DateTime(2026, 6, 15, 18);

    setUp(() {
      database = LocalDatabase(NativeDatabase.memory());
      scheduler = _FakeScheduler();
      container = ProviderContainer.test(
        overrides: [
          localDatabaseProvider.overrideWithValue(database),
          journeyCatalogProvider.overrideWith(
            (ref) async => mapFixtureCatalog(galaxies: [1]),
          ),
          clockProvider.overrideWithValue(() => now),
          reminderSchedulerProvider.overrideWithValue(scheduler),
        ],
      );
    });

    tearDown(() async {
      container.dispose();
      await database.close();
    });

    test('existing practice is seeded without a celebration', () async {
      await LocalProgressRepository(database).add(
        PracticeEntry(
          kind: PracticeKind.exercise,
          activityId: 'lv1-e0',
          levelId: 'lv1',
          minutes: 4,
          xp: 10,
          completedAt: DateTime(2026, 6, 12, 10),
        ),
      );
      await LocalLadderRepository(database, clock: () => now).save(
        FearLadder(
          steps: const [
            LadderStep(id: 'step', text: 'Telefon etmek', suds: 20, done: true),
          ],
          updatedAt: now,
        ),
      );
      final view = await container.read(engagementControllerProvider.future);
      expect(view.memory.celebrationsSeeded, isTrue);
      expect(view.pendingCelebration, isNull);
      expect(view.unlocked, contains(AchievementId.firstSession));
      expect(view.unlocked, contains(AchievementId.firstRealWorld));
      expect(view.showWelcome, isTrue);

      await container
          .read(engagementControllerProvider.notifier)
          .dismissWelcome();
      expect(
        container.read(engagementControllerProvider).requireValue.showWelcome,
        isFalse,
      );
    });

    test('a badge earned after seeding is celebrated once', () async {
      final first = await container.read(engagementControllerProvider.future);
      expect(first.pendingCelebration, isNull);

      await container
          .read(progressProvider.notifier)
          .recordExercise(
            exerciseId: 'lv1-e0',
            levelId: 'lv1',
            xp: 10,
            activeTime: const Duration(minutes: 4),
          );
      final earned = await container.read(engagementControllerProvider.future);
      expect(earned.pendingCelebration, AchievementId.firstSession);

      await container
          .read(engagementControllerProvider.notifier)
          .acknowledge(AchievementId.firstSession);
      final quiet = container.read(engagementControllerProvider).requireValue;
      expect(quiet.pendingCelebration, isNull);
      expect(quiet.memory.seen, contains(AchievementId.firstSession));
    });

    test(
      'enabling a reminder asks once and a later time change does not',
      () async {
        await container.read(engagementControllerProvider.future);
        final notifier = container.read(engagementControllerProvider.notifier);
        scheduler.permission = ReminderPermission.denied;
        final denied = await notifier.setReminder(
          enabled: true,
          minutesFromMidnight: 19 * 60,
          title: 'Kısa bir pratik',
          body: 'Birkaç dakika yeter.',
        );
        expect(denied, ReminderPermission.denied);
        expect(scheduler.permissionAsks, 1);
        expect(scheduler.scheduled, isNull);
        expect(
          container
              .read(engagementControllerProvider)
              .requireValue
              .memory
              .reminderEnabled,
          isTrue,
        );

        scheduler.permission = ReminderPermission.granted;
        final changed = await notifier.setReminder(
          enabled: true,
          minutesFromMidnight: 8 * 60,
          title: 'Morning',
          body: 'A few minutes is enough.',
        );
        expect(changed, ReminderPermission.unsupported);
        expect(scheduler.permissionAsks, 1);
        expect(scheduler.scheduled, isNull);

        await notifier.setReminder(
          enabled: false,
          title: 'Morning',
          body: 'A few minutes is enough.',
        );
        expect(scheduler.cancels, 1);
        final stored = await LocalEngagementRepository(database).load();
        expect(stored.reminderEnabled, isFalse);

        scheduler.permission = ReminderPermission.granted;
        final granted = await notifier.setReminder(
          enabled: true,
          minutesFromMidnight: 8 * 60,
          title: 'Morning',
          body: 'A few minutes is enough.',
        );
        expect(granted, ReminderPermission.granted);
        expect(scheduler.scheduled?.minutes, 8 * 60);
        expect(scheduler.permissionAsks, 2);

        scheduler.throwOnSchedule = true;
        await notifier.syncReminder(title: 'Morning', body: 'Still here.');
        expect(
          container
              .read(engagementControllerProvider)
              .requireValue
              .memory
              .notificationsGranted,
          isFalse,
        );
      },
    );

    test(
      'the eraser cancels notifications and leaves the document for clear',
      () async {
        await container.read(engagementControllerProvider.future);
        await container
            .read(engagementControllerProvider.notifier)
            .setReminder(
              enabled: true,
              minutesFromMidnight: 19 * 60,
              title: 'Title',
              body: 'Body',
            );
        await container.read(engagementDataEraserProvider)();
        expect(scheduler.cancels, 1);
        expect(
          (await LocalEngagementRepository(database).load()).reminderEnabled,
          isTrue,
        );
        await database.clear();
        expect(
          (await LocalEngagementRepository(database).load()).reminderEnabled,
          isFalse,
        );
      },
    );
  });

  test('this runtime schedules reminders on the device', () {
    final container = ProviderContainer.test();
    addTearDown(container.dispose);
    expect(
      container.read(reminderSchedulerProvider),
      isNot(isA<UnavailableReminderScheduler>()),
    );
  });
}

final class _FakeScheduler implements PracticeReminderScheduler {
  ReminderPermission permission = ReminderPermission.granted;
  int permissionAsks = 0;
  int cancels = 0;
  bool throwOnSchedule = false;
  ({int minutes, String title, String body})? scheduled;

  @override
  Future<ReminderPermission> ensurePermission() async {
    permissionAsks += 1;
    return permission;
  }

  @override
  Future<void> scheduleDaily({
    required int minutesFromMidnight,
    required String title,
    required String body,
  }) async {
    if (throwOnSchedule) throw StateError('schedule failed');
    scheduled = (minutes: minutesFromMidnight, title: title, body: body);
  }

  @override
  Future<void> cancel() async {
    cancels += 1;
  }
}
