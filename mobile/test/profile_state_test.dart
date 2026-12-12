import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/auth/auth.dart';
import 'package:soz_pratik/features/profile/profile.dart';

void main() {
  test('guest session creates a stable local ID without onboarding', () async {
    final database = LocalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final first = ProviderContainer(
      overrides: [localDatabaseProvider.overrideWithValue(database)],
    );
    addTearDown(first.dispose);

    expect(first.read(guestSessionProvider).isLoading, isTrue);
    expect(first.read(speechAnalysisAllowedProvider), isFalse);
    expect(first.read(adultProfileProvider), isFalse);
    final user = await first.read(profileStateProvider.future);
    expect(user.id, matches(r'^guest-[a-f0-9]{32}$'));
    expect(first.read(guestSessionProvider).asData?.value, user.id);
    expect(user.onboardingCompleted, isFalse);
    expect(user.consent.decisions, isEmpty);

    final restarted = ProviderContainer(
      overrides: [localDatabaseProvider.overrideWithValue(database)],
    );
    addTearDown(restarted.dispose);
    expect((await restarted.read(profileStateProvider.future)).id, user.id);
    expect(restarted.read(localAudioAllowedProvider), isFalse);
  });

  test(
    'local audio and analysis consent persist and can change independently',
    () async {
      final database = LocalDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final container = ProviderContainer(
        overrides: [localDatabaseProvider.overrideWithValue(database)],
      );
      addTearDown(container.dispose);
      final state = container.read(profileStateProvider.notifier);

      await expectLater(
        state.completeOnboarding(
          ageGroup: AgeGroup.adult,
          goal: PracticeGoal.work,
          acceptLocalProfile: false,
          allowSpeechAnalysis: true,
        ),
        throwsArgumentError,
      );
      expect(
        (await container.read(profileStateProvider.future)).onboardingCompleted,
        isFalse,
      );
      await state.completeOnboarding(
        ageGroup: AgeGroup.adult,
        goal: PracticeGoal.work,
        acceptLocalProfile: true,
        allowSpeechAnalysis: true,
      );
      expect(container.read(adultProfileProvider), isTrue);
      expect(container.read(speechAnalysisAllowedProvider), isTrue);
      expect(container.read(localAudioAllowedProvider), isFalse);

      await Future.wait([
        state.setSpeechAnalysisAllowed(false),
        state.setLocalAudioAllowed(true),
      ]);
      final restarted = ProviderContainer(
        overrides: [localDatabaseProvider.overrideWithValue(database)],
      );
      addTearDown(restarted.dispose);
      final user = await restarted.read(profileStateProvider.future);
      expect(user.goal, PracticeGoal.work);
      expect(user.onboardingCompleted, isTrue);
      expect(restarted.read(adultProfileProvider), isTrue);
      expect(restarted.read(speechAnalysisAllowedProvider), isFalse);
      expect(restarted.read(localAudioAllowedProvider), isTrue);
      final decisions = user.consent.decisions;
      expect(decisions, hasLength(5));
      expect(decisions.every((decision) => decision.recordedAt.isUtc), isTrue);
      expect(decisions[3].kind, ConsentKind.speechAnalysis);
      expect(decisions[3].accepted, isFalse);
      expect(decisions.last.kind, ConsentKind.localAudio);
      expect(decisions.last.accepted, isTrue);
    },
  );

  test('minor guard applies on setup and direct state mutation', () async {
    final repository = _MemoryProfileRepository();
    final container = ProviderContainer.test(
      overrides: [profileRepositoryProvider.overrideWithValue(repository)],
    );
    final state = container.read(profileStateProvider.notifier);
    await state.completeOnboarding(
      ageGroup: AgeGroup.minor,
      goal: PracticeGoal.daily,
      acceptLocalProfile: true,
      allowSpeechAnalysis: true,
      allowLocalAudio: true,
    );

    expect(repository.user.onboardingCompleted, isTrue);
    expect(container.read(adultProfileProvider), isFalse);
    expect(container.read(speechAnalysisAllowedProvider), isFalse);
    expect(container.read(localAudioAllowedProvider), isFalse);
    await expectLater(state.setSpeechAnalysisAllowed(true), throwsStateError);
    await expectLater(state.setLocalAudioAllowed(true), throwsStateError);
    expect(repository.user.consent.decisions, hasLength(3));
    expect(repository.user.consent.decisions.last.accepted, isFalse);
  });

  test(
    'name is validated and a failed write preserves the saved profile',
    () async {
      final repository = _MemoryProfileRepository();
      final container = ProviderContainer.test(
        overrides: [profileRepositoryProvider.overrideWithValue(repository)],
      );
      final state = container.read(profileStateProvider.notifier);
      await state.completeOnboarding(
        ageGroup: AgeGroup.adult,
        goal: PracticeGoal.phone,
        acceptLocalProfile: true,
      );
      await expectLater(state.updateName('   '), throwsArgumentError);
      repository.failNextSave = true;
      await expectLater(state.updateName('Deniz'), throwsStateError);
      expect(
        (await container.read(profileStateProvider.future)).displayName,
        isNull,
      );
      await state.updateName('  Deniz  ');
      expect(repository.user.displayName, 'Deniz');
    },
  );

  test('legacy or stale consent does not grant optional access', () {
    final legacy = UserModel.fromJson({
      'id': 'guest',
      'ageGroup': 'adult',
      'goal': 'phone',
    });
    final oldNotice = UserModel.fromJson({
      ...legacy.toJson(),
      'consentDecisions': [
        {
          'kind': 'localProfile',
          'accepted': true,
          'recordedAt': '2026-01-01T10:00:00Z',
        },
        {
          'kind': 'speechAnalysis',
          'accepted': true,
          'recordedAt': '2026-01-01T10:00:00Z',
        },
      ],
    });
    expect(legacy.onboardingCompleted, isFalse);
    expect(legacy.speechAnalysisAllowed, isFalse);
    expect(oldNotice.onboardingCompleted, isFalse);
    expect(oldNotice.speechAnalysisAllowed, isFalse);
  });
}

class _MemoryProfileRepository implements ProfileRepository {
  UserModel user = UserModel(id: 'test-guest');
  bool failNextSave = false;

  @override
  Future<UserModel> loadOrCreateGuest() async => user;

  @override
  Future<void> save(UserModel user) async {
    if (failNextSave) {
      failNextSave = false;
      throw StateError('Test storage failure');
    }
    this.user = user;
  }
}
