import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/core/data/local_database.dart';

import '../data/coach_consent_repository.dart';
import '../data/coach_endpoint.dart';
import '../data/coach_repository.dart';
import '../data/http_coach_repository.dart';
import '../data/offline_coach_repository.dart';
import '../domain/coach_models.dart';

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

final coachLocalizationsLoaderProvider = Provider<CoachLocalizationsLoader>(
  (ref) => loadCoachLocalizations,
);

final offlineCoachRepositoryProvider = Provider<CoachRepository>(
  (ref) => OfflineCoachRepository(
    loadLocalizations: ref.watch(coachLocalizationsLoaderProvider),
  ),
);

/// The server-backed repository, or the offline one when no endpoint exists.
final coachRepositoryProvider = FutureProvider<CoachRepository>((ref) async {
  final endpoint = await ref.watch(coachEndpointProvider.future);
  return endpoint == null
      ? ref.watch(offlineCoachRepositoryProvider)
      : HttpCoachRepository(endpoint: endpoint);
});

/// Decides per request whether a message may leave the device.
class CoachGateway {
  CoachGateway({
    required this.consentGranted,
    required this.online,
    required this.offline,
  });

  final Future<bool> Function() consentGranted;
  final Future<CoachRepository> Function() online;
  final CoachRepository offline;

  /// Sends [request] to the AI only when the user has allowed it; otherwise,
  /// or when [offlineOnly] is set, answers with the scripted partner.
  Future<CoachReply> ask(
    CoachRequest request, {
    bool offlineOnly = false,
  }) async {
    if (offlineOnly || !await consentGranted()) return offline.send(request);
    return (await online()).send(request);
  }
}

final coachGatewayProvider = Provider<CoachGateway>(
  (ref) => CoachGateway(
    consentGranted: () => ref.read(coachConsentProvider.notifier).isGranted(),
    online: () => ref.read(coachRepositoryProvider.future),
    offline: ref.watch(offlineCoachRepositoryProvider),
  ),
);
