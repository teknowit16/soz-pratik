import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/l10n/generated/app_localizations.dart';

import '../data/coach_consent_repository.dart';
import '../data/coach_endpoint.dart';
import '../data/coach_repository.dart';
import '../data/coach_session_client.dart';
import '../data/coach_voice_repository.dart';
import '../data/http_coach_repository.dart';
import '../domain/coach_models.dart';
import '../domain/learner_profile.dart';
import '../domain/session_review.dart';

final coachConsentRepositoryProvider = Provider<CoachConsentRepository>(
  (ref) => LocalCoachConsentRepository(ref.watch(localDatabaseProvider)),
);

/// The user's stored AI decision; null while undecided.
final coachConsentProvider =
    AsyncNotifierProvider<CoachConsentNotifier, CoachConsent?>(
      CoachConsentNotifier.new,
    );

class CoachConsentNotifier extends AsyncNotifier<CoachConsent?> {
  @override
  Future<CoachConsent?> build() =>
      ref.watch(coachConsentRepositoryProvider).load();

  /// Re-reads the stored decision, so a cleared database or a withdrawal made
  /// elsewhere takes effect immediately, and reports whether AI is allowed.
  Future<bool> isGranted() async {
    try {
      final consent = await ref.read(coachConsentRepositoryProvider).load();
      if (ref.mounted) state = AsyncData(consent);
      return consent?.granted ?? false;
    } on Exception {
      return false;
    }
  }

  /// Persists the decision. Throws when it could not be stored.
  Future<void> decide({required bool granted}) async {
    final consent = CoachConsent(granted: granted, decidedAt: DateTime.now());
    await ref.read(coachConsentRepositoryProvider).save(consent);
    if (ref.mounted) state = AsyncData(consent);
  }
}

typedef CoachLocalizationsLoader = Future<AppLocalizations> Function(String);

Future<AppLocalizations> loadCoachLocalizations(String languageCode) =>
    AppLocalizations.delegate.load(Locale(languageCode));

final coachLocalizationsLoaderProvider = Provider<CoachLocalizationsLoader>(
  (ref) => loadCoachLocalizations,
);

/// Reads the intake profile and the journey. A missing or broken document
/// becomes null and never blocks a request.
final learnerContextLoaderProvider =
    Provider<Future<LearnerContext> Function()>((ref) {
      return () async {
        LearnerProfile? profile;
        try {
          final raw = await ref
              .read(localDatabaseProvider)
              .read(learnerProfileKey);
          profile = LearnerProfile.tryParse(raw);
        } on Object {
          profile = null;
        }
        JourneyContext? journey;
        try {
          journey = JourneyContext.fromProgress(
            ref.read(journeyProgressProvider).asData?.value,
          );
        } on Object {
          journey = null;
        }
        return LearnerContext(
          profile: profile,
          journey: journey,
          person: PersonContext.fromUser(
            ref.read(profileStateProvider).asData?.value,
          ),
        );
      };
    });

/// One anonymous session shared by chat and speech, so they mint once.
final coachSessionClientProvider = FutureProvider<CoachSessionClient>((
  ref,
) async {
  final endpoint = await ref.watch(coachEndpointProvider.future);
  if (endpoint == null) throw const CoachUnavailableException();
  return HttpCoachSessionClient(
    endpoint: endpoint.replace(path: '/api/session'),
  );
});

/// The server-backed repository; throws [CoachUnavailableException] when this
/// build has no server to talk to.
final coachRepositoryProvider = FutureProvider<CoachRepository>((ref) async {
  final endpoint = await ref.watch(coachEndpointProvider.future);
  if (endpoint == null) throw const CoachUnavailableException();
  final sessions = await ref.watch(coachSessionClientProvider.future);
  return HttpCoachRepository(endpoint: endpoint, sessions: sessions);
});

/// Decides per request whether a message may leave the device.
class CoachGateway {
  CoachGateway({required this.consentGranted, required this.online});

  final Future<bool> Function() consentGranted;
  final Future<CoachRepository> Function() online;

  /// Sends [request] to the AI. Throws [CoachConsentRequiredException] unless
  /// the user has allowed AI replies; there is no scripted stand-in.
  Future<CoachReply> ask(CoachRequest request) async {
    if (!await consentGranted()) throw const CoachConsentRequiredException();
    return (await online()).send(request);
  }

  /// Asks for a session note. Same consent rule as [ask].
  Future<SessionReview> review(CoachRequest request) async {
    if (!await consentGranted()) throw const CoachConsentRequiredException();
    return (await online()).review(request);
  }
}

final coachGatewayProvider = Provider<CoachGateway>(
  (ref) => CoachGateway(
    consentGranted: () => ref.read(coachConsentProvider.notifier).isGranted(),
    online: () => ref.read(coachRepositoryProvider.future),
  ),
);

/// Speech to text and text to speech; throws [CoachUnavailableException]
/// when this build has no server to talk to.
final coachVoiceRepositoryProvider = FutureProvider<CoachVoiceRepository>((
  ref,
) async {
  final endpoint = await ref.watch(coachEndpointProvider.future);
  if (endpoint == null) throw const CoachUnavailableException();
  final sessions = await ref.watch(coachSessionClientProvider.future);
  return HttpCoachVoiceRepository(coachEndpoint: endpoint, sessions: sessions);
});

/// Whether this build can reach the coach server at all (voice needs it).
/// Null while the endpoint is still being resolved.
final coachEndpointAvailableProvider = Provider<bool?>(
  (ref) =>
      ref.watch(coachEndpointProvider).whenData((uri) => uri != null).value,
);
