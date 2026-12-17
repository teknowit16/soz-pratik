import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/core/data/local_database.dart';

import '../data/local_profile_repository.dart';
import '../domain/privacy_consent.dart';
import '../domain/profile_repository.dart';
import '../domain/user_model.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => LocalProfileRepository(ref.watch(localDatabaseProvider)),
);

final profileStateProvider = AsyncNotifierProvider<ProfileState, UserModel>(
  ProfileState.new,
);

final adultProfileProvider = Provider<bool>(
  (ref) =>
      ref.watch(profileStateProvider).asData?.value.ageGroup == AgeGroup.adult,
);

/// Missing, loading, unreadable and underage profiles cannot use analysis.
final speechAnalysisAllowedProvider = Provider<bool>(
  (ref) =>
      ref.watch(profileStateProvider).asData?.value.speechAnalysisAllowed ??
      false,
);

/// Controls retention on this device, separately from speech analysis.
final localAudioAllowedProvider = Provider<bool>(
  (ref) =>
      ref.watch(profileStateProvider).asData?.value.localAudioAllowed ?? false,
);

final class ProfileState extends AsyncNotifier<UserModel> {
  Future<void> _writes = Future.value();

  @override
  Future<UserModel> build() =>
      ref.watch(profileRepositoryProvider).loadOrCreateGuest();

  Future<void> completeOnboarding({
    required AgeGroup ageGroup,
    required PracticeGoal goal,
    required bool acceptLocalProfile,
    bool? allowLocalAudio,
    bool? allowSpeechAnalysis,
    String? displayName,
    int? ageYears,
    Uint8List? portraitPng,
  }) async {
    if (!acceptLocalProfile) {
      throw ArgumentError('Local profile consent is required.');
    }

    await _update((current) {
      final isAdult = ageGroup == AgeGroup.adult;
      final now = DateTime.now().toUtc();
      final decisions = [
        for (final (kind, accepted) in [
          (ConsentKind.localProfile, true),
          (
            ConsentKind.localAudio,
            isAdult && (allowLocalAudio ?? current.localAudioAllowed),
          ),
          (
            ConsentKind.speechAnalysis,
            isAdult && (allowSpeechAnalysis ?? current.speechAnalysisAllowed),
          ),
        ])
          if (!current.onboardingCompleted ||
              current.consent.allows(kind) != accepted)
            ConsentDecision(kind: kind, accepted: accepted, recordedAt: now),
      ];
      if (decisions.isEmpty &&
          current.ageGroup == ageGroup &&
          current.goal == goal &&
          current.displayName == displayName &&
          current.ageYears == ageYears &&
          _sameBytes(current.portraitPng, portraitPng)) {
        return current;
      }
      return current.copyWith(
        ageGroup: ageGroup,
        goal: goal,
        consent: current.consent.record(decisions),
        displayName: displayName,
        clearName: displayName == null,
        ageYears: ageYears,
        clearAge: ageYears == null,
        portraitPng: portraitPng,
        clearPortrait: portraitPng == null,
      );
    });
  }

  Future<void> withdrawProfileConsent() => _update((current) {
    if (current.ageGroup == null &&
        current.goal == null &&
        current.displayName == null &&
        !current.consent.allows(ConsentKind.localProfile)) {
      return current;
    }
    final now = DateTime.now().toUtc();
    return UserModel(
      id: current.id,
      consent: PrivacyConsent([
        for (final kind in ConsentKind.values)
          ConsentDecision(kind: kind, accepted: false, recordedAt: now),
      ]),
    );
  });

  Future<void> updatePersonal({
    required String name,
    int? ageYears,
    Uint8List? portraitPng,
    bool clearPortrait = false,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isNotEmpty) {
      final validation = validateDisplayName(trimmed);
      if (validation != null) {
        throw ArgumentError.value(name, 'name', validation.name);
      }
    }
    if (ageYears != null &&
        (ageYears < minProfileAge || ageYears > maxProfileAge)) {
      throw ArgumentError.value(ageYears, 'ageYears');
    }
    await _update((current) {
      if (!current.onboardingCompleted) {
        throw StateError('Onboarding is not complete.');
      }
      return current.copyWith(
        displayName: trimmed.isEmpty ? null : trimmed,
        clearName: trimmed.isEmpty,
        ageYears: ageYears,
        clearAge: ageYears == null,
        portraitPng: portraitPng,
        clearPortrait: clearPortrait,
      );
    });
  }

  Future<void> updateName(String input) async {
    final validation = validateDisplayName(input);
    if (validation != null) {
      throw ArgumentError.value(input, 'input', validation.name);
    }
    final name = input.trim();
    await _update((current) {
      if (!current.onboardingCompleted) {
        throw StateError('Onboarding is not complete.');
      }
      if (current.displayName == name) return current;
      return current.copyWith(displayName: name);
    });
  }

  Future<void> setLocalAudioAllowed(bool allowed) =>
      _setOptionalConsent(ConsentKind.localAudio, allowed);

  Future<void> setSpeechAnalysisAllowed(bool allowed) =>
      _setOptionalConsent(ConsentKind.speechAnalysis, allowed);

  Future<void> _setOptionalConsent(ConsentKind kind, bool allowed) =>
      _update((current) {
        if (!current.onboardingCompleted ||
            (allowed && current.ageGroup != AgeGroup.adult)) {
          throw StateError('This profile cannot change that permission.');
        }
        if (current.consent.allows(kind) == allowed) return current;
        return current.copyWith(
          consent: current.consent.record([
            ConsentDecision(
              kind: kind,
              accepted: allowed,
              recordedAt: DateTime.now().toUtc(),
            ),
          ]),
        );
      });

  Future<void> _update(UserModel Function(UserModel) change) {
    final repository = ref.read(profileRepositoryProvider);
    final operation = _writes.then((_) async {
      final current = await future;
      final updated = change(current);
      if (identical(current, updated)) return;
      await repository.save(updated);
      if (ref.mounted) state = AsyncData(updated);
    });
    // Keep later edits independent of this edit's outcome.
    _writes = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }
}

bool _sameBytes(Uint8List? a, Uint8List? b) {
  if (identical(a, b)) return true;
  if (a == null || b == null || a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

const maxDisplayNameLength = 50;

enum DisplayNameError { empty, tooLong }

DisplayNameError? validateDisplayName(String? input) {
  final name = input?.trim() ?? '';
  if (name.isEmpty) return DisplayNameError.empty;
  if (name.runes.length > maxDisplayNameLength) return DisplayNameError.tooLong;
  return null;
}
