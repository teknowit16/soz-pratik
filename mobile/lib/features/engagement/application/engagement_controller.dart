import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/journey/application/journey_providers.dart';
import 'package:soz_pratik/features/practice/data/local_ladder_repository.dart';
import 'package:soz_pratik/features/practice/data/local_thought_record_repository.dart';
import 'package:soz_pratik/features/progress/domain/practice_progress.dart';
import 'package:soz_pratik/features/progress/presentation/progress_notifier.dart';

import '../data/local_engagement_repository.dart';
import '../domain/achievements.dart';
import '../domain/calendar_day.dart';
import '../domain/engagement_memory.dart';
import '../domain/engagement_view.dart';
import 'reminder_scheduler.dart';
import 'reminder_scheduler_factory.dart'
    if (dart.library.io) 'reminder_scheduler_io.dart';

final engagementRepositoryProvider = Provider<EngagementRepository>(
  (ref) => LocalEngagementRepository(ref.watch(localDatabaseProvider)),
);

final reminderSchedulerProvider = Provider<PracticeReminderScheduler>(
  (ref) => createReminderScheduler(),
);

final engagementControllerProvider =
    AsyncNotifierProvider<EngagementController, EngagementView>(
      EngagementController.new,
    );

/// Builds [EngagementView] from practice, the journey catalog and the
/// engagement document. Celebrations are seeded once the catalog has settled,
/// so badges the person already earned are not cheered on first open.
class EngagementController extends AsyncNotifier<EngagementView> {
  @override
  Future<EngagementView> build() async {
    final progress = await ref.watch(progressProvider.future);
    final now = ref.watch(clockProvider)();
    // Wait until the catalog settles so the first celebration seed includes
    // galaxy badges. A catalog error still lets practice badges through.
    try {
      await ref.watch(journeyCatalogProvider.future);
    } catch (_) {}
    final catalogState = ref.read(journeyCatalogProvider);
    final database = ref.watch(localDatabaseProvider);
    final repository = ref.watch(engagementRepositoryProvider);
    var memory = await repository.load();
    final journal = await _journalCounts(database);
    var view = _view(progress, now, memory, journal);
    if (!memory.celebrationsSeeded && !catalogState.isLoading) {
      final unlocked = view.unlocked;
      memory = await repository.update(
        (current) => current.celebrationsSeeded
            ? current
            : current.seedCelebrations(unlocked),
      );
      view = _view(progress, now, memory, journal);
    }
    return view;
  }

  Future<void> acknowledge(AchievementId id) async {
    final memory = await ref
        .read(engagementRepositoryProvider)
        .update((current) => current.markSeen(id));
    await _publish(memory);
  }

  Future<void> dismissWelcome() async {
    final view = await future;
    final last = view.streak.lastPractice?.iso;
    if (last == null) return;
    final memory = await ref
        .read(engagementRepositoryProvider)
        .update((current) => current.copyWith(welcomeDismissedFor: last));
    await _publish(memory);
  }

  /// Parks today's plan in the corner, or opens it again.
  Future<void> setPlanCollapsed(bool collapsed) async {
    final memory = await ref
        .read(engagementRepositoryProvider)
        .update((current) => current.copyWith(planCollapsed: collapsed));
    await _publish(memory);
  }

  Future<void> dismissReminderBanner() async {
    final day = CalendarDay.of(ref.read(clockProvider)()).iso;
    final memory = await ref
        .read(engagementRepositoryProvider)
        .update((current) => current.copyWith(bannerDismissedOn: day));
    await _publish(memory);
  }

  /// Turns the daily reminder on or off. A denied or missing system
  /// permission still keeps the reminder on, so the in-app banner can cover it.
  /// Permission is requested only when the reminder goes from off to on.
  Future<ReminderPermission> setReminder({
    required bool enabled,
    int? minutesFromMidnight,
    required String title,
    required String body,
  }) async {
    final scheduler = ref.read(reminderSchedulerProvider);
    final view = await future;
    final minutes = minutesFromMidnight ?? view.memory.reminderMinutes;
    if (minutes < 0 || minutes >= EngagementMemory.minutesPerDay) {
      throw ArgumentError.value(minutes, 'minutesFromMidnight');
    }
    if (!enabled) {
      try {
        await scheduler.cancel();
      } catch (_) {}
      final memory = await ref
          .read(engagementRepositoryProvider)
          .update(
            (current) => current.copyWith(
              reminderEnabled: false,
              notificationsGranted: false,
              clearBanner: true,
            ),
          );
      await _publish(memory);
      return ReminderPermission.unsupported;
    }

    var permission = view.memory.notificationsGranted
        ? ReminderPermission.granted
        : ReminderPermission.unsupported;
    if (!view.memory.reminderEnabled) {
      try {
        permission = await scheduler.ensurePermission();
      } catch (_) {
        permission = ReminderPermission.denied;
      }
    }
    if (permission == ReminderPermission.granted) {
      try {
        await scheduler.scheduleDaily(
          minutesFromMidnight: minutes,
          title: title,
          body: body,
        );
      } catch (_) {
        permission = ReminderPermission.denied;
      }
    }
    final memory = await ref
        .read(engagementRepositoryProvider)
        .update(
          (current) => current.copyWith(
            reminderEnabled: true,
            reminderMinutes: minutes,
            notificationsGranted: permission == ReminderPermission.granted,
            clearBanner: true,
          ),
        );
    await _publish(memory);
    return permission;
  }

  /// Re-schedules an already granted reminder after launch or a language
  /// change, without asking for permission again.
  Future<void> syncReminder({
    required String title,
    required String body,
  }) async {
    final memory = (await future).memory;
    if (!memory.reminderEnabled || !memory.notificationsGranted) return;
    try {
      await ref
          .read(reminderSchedulerProvider)
          .scheduleDaily(
            minutesFromMidnight: memory.reminderMinutes,
            title: title,
            body: body,
          );
    } catch (_) {
      final next = await ref
          .read(engagementRepositoryProvider)
          .update((current) => current.copyWith(notificationsGranted: false));
      await _publish(next);
    }
  }

  Future<({int thoughts, int ladderSteps})> _journalCounts(
    LocalDatabase database,
  ) async {
    final thoughts = await LocalThoughtRecordRepository(database).load();
    final ladder = await LocalLadderRepository(
      database,
      clock: ref.read(clockProvider),
    ).load();
    return (thoughts: thoughts.length, ladderSteps: ladder?.doneCount ?? 0);
  }

  EngagementView _view(
    PracticeProgress progress,
    DateTime now,
    EngagementMemory memory,
    ({int thoughts, int ladderSteps}) journal,
  ) => composeEngagement(
    progress: progress,
    now: now,
    memory: memory,
    catalog: ref.read(journeyCatalogProvider).asData?.value,
    thoughtRecords: journal.thoughts,
    ladderStepsDone: journal.ladderSteps,
  );

  Future<void> _publish(EngagementMemory memory) async {
    if (!ref.mounted) return;
    final progress = ref.read(progressProvider).value;
    if (progress == null) {
      ref.invalidateSelf();
      return;
    }
    final journal = await _journalCounts(ref.read(localDatabaseProvider));
    if (!ref.mounted) return;
    state = AsyncData(
      _view(progress, ref.read(clockProvider)(), memory, journal),
    );
  }
}
