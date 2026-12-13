import 'package:soz_pratik/l10n/generated/app_localizations.dart';

import '../../domain/coach_models.dart';

extension CoachFailureText on AppLocalizations {
  /// A friendly, localised sentence for [failure]; never shows technical
  /// details.
  String coachFailureMessage(CoachException failure) => switch (failure) {
    CoachNetworkException() => coachErrorNetwork,
    CoachRateLimitedException(:final retryAfter) => coachErrorRateLimited(
      retryAfter.inSeconds < 1 ? 1 : retryAfter.inSeconds,
    ),
    CoachInvalidException() => coachErrorInvalid,
    CoachUnavailableException() => coachErrorUnavailable,
    CoachConsentRequiredException() => coachErrorConsentRequired,
    CoachBusyException(:final retryAfter) => coachErrorBusy(
      retryAfter.inSeconds < 1 ? 1 : retryAfter.inSeconds,
    ),
    CoachSessionInvalidException() => coachErrorSession,
    CoachNoSpeechException() => coachVoiceNoSpeech,
  };
}
