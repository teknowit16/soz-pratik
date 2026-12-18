import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/auth/auth.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import 'support/account_harness.dart' show MemoryProgressRepository;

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
    await first.pump();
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
    'draft prefills preferences and discards unsaved edits on disposal',
    () async {
      final repository = _MemoryProfileRepository();
      final container = ProviderContainer.test(
        overrides: [
          profileRepositoryProvider.overrideWithValue(repository),
          progressRepositoryProvider.overrideWithValue(
            MemoryProgressRepository(),
          ),
        ],
      );
      final profile = container.read(profileStateProvider.notifier);
      await profile.completeOnboarding(
        ageGroup: AgeGroup.adult,
        goal: PracticeGoal.work,
        acceptLocalProfile: true,
        allowLocalAudio: true,
        allowSpeechAnalysis: true,
      );

      final subscription = container.listen(onboardingDraftProvider, (_, _) {});
      final draft = container.read(onboardingDraftProvider.notifier);
      expect(subscription.read().goal, PracticeGoal.work);
      expect(subscription.read().allowLocalAudio, isTrue);
      draft.selectAge(AgeGroup.minor);
      draft.selectAge(AgeGroup.adult);
      expect(subscription.read().allowLocalAudio, isTrue);
      draft.selectGoal(PracticeGoal.phone);
      draft.setSpeechAnalysis(false);
      expect(repository.user.goal, PracticeGoal.work);
      expect(repository.user.speechAnalysisAllowed, isTrue);
      subscription.close();
      await container.pump();

      final reopened = container.listen(onboardingDraftProvider, (_, _) {});
      addTearDown(reopened.close);
      expect(reopened.read().goal, PracticeGoal.work);
      expect(reopened.read().allowSpeechAnalysis, isTrue);
      final reopenedDraft = container.read(onboardingDraftProvider.notifier);
      await expectLater(reopenedDraft.save(), throwsStateError);
      reopenedDraft.selectGoal(PracticeGoal.phone);
      while (!reopened.read().isLastStep) {
        reopenedDraft.advance();
      }
      await reopenedDraft.save();
      expect(repository.user.goal, PracticeGoal.phone);
      expect(repository.user.speechAnalysisAllowed, isTrue);
      expect(repository.user.localAudioAllowed, isTrue);
      expect(repository.user.consent.decisions, hasLength(3));
    },
  );

  test(
    'saving onboarding stores the weekly target and effective consent',
    () async {
      final repository = _MemoryProfileRepository();
      final progress = MemoryProgressRepository();
      final container = ProviderContainer.test(
        overrides: [
          profileRepositoryProvider.overrideWithValue(repository),
          progressRepositoryProvider.overrideWithValue(progress),
        ],
      );
      await container.read(profileStateProvider.future);
      await container.read(progressProvider.future);
      final subscription = container.listen(onboardingDraftProvider, (_, _) {});
      addTearDown(subscription.close);
      final draft = container.read(onboardingDraftProvider.notifier);
      draft
        ..selectAge(AgeGroup.adult)
        ..setLocalAudio(true)
        ..selectAge(AgeGroup.minor)
        ..selectGoal(PracticeGoal.daily)
        ..setProfileConsent(true)
        ..selectWeeklyTarget(7)
        ..selectWeeklyTarget(105);
      while (!subscription.read().isLastStep) {
        draft.advance();
      }
      await draft.save();

      expect(progress.progress.weeklyTarget, 105);
      expect(repository.user.onboardingCompleted, isTrue);
      expect(repository.user.ageGroup, AgeGroup.minor);
      expect(repository.user.localAudioAllowed, isFalse);
    },
  );

  test('optional age and portrait round-trip and can be cleared', () async {
    final repository = _MemoryProfileRepository();
    final container = ProviderContainer.test(
      overrides: [profileRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    final state = container.read(profileStateProvider.notifier);
    final portrait = Uint8List.fromList(const [137, 80, 78, 71]);

    final born = DateTime(1992, 12, 18);
    await state.completeOnboarding(
      ageGroup: AgeGroup.adult,
      goal: PracticeGoal.daily,
      acceptLocalProfile: true,
      displayName: 'Ada',
      birthDate: born,
      portraitPng: portrait,
    );
    expect(repository.user.displayName, 'Ada');
    expect(repository.user.birthDate, born);
    expect(repository.user.ageYears, ageInYears(born, DateTime.now()));
    expect(repository.user.portraitPng, portrait);

    final stored = UserModel.fromJson(repository.user.toJson());
    expect(stored.birthDate, born);
    expect(stored.portraitPng, portrait);
    expect(stored.toJson().containsKey('ageYears'), isFalse);

    await state.updatePortrait(clear: true);
    expect(repository.user.birthDate, born);
    expect(repository.user.portraitPng, isNull);
    expect(repository.user.toJson().containsKey('portraitPng'), isFalse);

    await state.updatePersonal(name: 'Ada', updateBirthDate: true);
    expect(repository.user.birthDate, isNull);

    await expectLater(
      state.updatePersonal(
        name: 'Ada',
        birthDate: DateTime(DateTime.now().year - 5, 6, 15),
        updateBirthDate: true,
      ),
      throwsArgumentError,
    );
    expect(repository.user.birthDate, isNull);
  });

  test('display names are validated with typed errors', () {
    expect(validateDisplayName('  '), DisplayNameError.empty);
    expect(validateDisplayName(null), DisplayNameError.empty);
    expect(
      validateDisplayName('x' * (maxDisplayNameLength + 1)),
      DisplayNameError.tooLong,
    );
    expect(validateDisplayName('x' * maxDisplayNameLength), isNull);
    expect(validateDisplayName(' Deniz '), isNull);
  });

  test('profile withdrawal clears optional data but keeps guest ID', () async {
    final repository = _MemoryProfileRepository();
    final container = ProviderContainer.test(
      overrides: [profileRepositoryProvider.overrideWithValue(repository)],
    );
    final id = await container.read(authRepositoryProvider).signInAnonymously();
    final state = container.read(profileStateProvider.notifier);
    await state.completeOnboarding(
      ageGroup: AgeGroup.adult,
      goal: PracticeGoal.work,
      acceptLocalProfile: true,
      allowLocalAudio: true,
      allowSpeechAnalysis: true,
    );
    await state.updateName('Deniz');
    await state.withdrawProfileConsent();
    expect(
      await container.read(authRepositoryProvider).signInAnonymously(),
      id,
    );
    expect(repository.user.id, id);
    expect(repository.user.displayName, isNull);
    expect(repository.user.ageGroup, isNull);
    expect(repository.user.goal, isNull);
    expect(repository.user.onboardingCompleted, isFalse);
    expect(container.read(adultProfileProvider), isFalse);
    expect(container.read(localAudioAllowedProvider), isFalse);
    expect(container.read(speechAnalysisAllowedProvider), isFalse);
    expect(
      repository.user.consent.decisions.map((decision) => decision.accepted),
      everyElement(isFalse),
    );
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
    expect(legacy.birthDate, isNull);
    expect(legacy.ageYears, isNull);
    final rememberedAge = UserModel.fromJson({'id': 'guest', 'ageYears': 34});
    expect(rememberedAge.birthDate, isNull);
    expect(rememberedAge.ageYears, 34);
    expect(legacy.portraitPng, isNull);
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
