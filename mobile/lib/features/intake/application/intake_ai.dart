import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../coach/data/coach_endpoint.dart';

import '../data/http_intake_client.dart';
import '../data/soz_session.dart';
import '../domain/intake_narrative.dart';

/// Why a paid intake call did not return a narrative or a transcript.
enum IntakeAiFailure { sessionInvalid, rateLimited, busy, invalid, unavailable }

final class IntakeAiException implements Exception {
  const IntakeAiException(this.failure);

  final IntakeAiFailure failure;
}

/// Follow-up questions and the narrative. A null provider means this build
/// has no server; local scores still save.
abstract interface class IntakeAiClient {
  Future<List<String>> followups({
    required String locale,
    required Map<String, Object?> payload,
  });

  Future<IntakeNarrative> analyze({
    required String locale,
    required Map<String, Object?> payload,
  });
}

abstract interface class IntakeTranscriber {
  Future<String> transcribe({required Uint8List wav, required String locale});
}

/// Null while the coach server is unknown, and on builds with no base URL.
/// Widget tests that pass their own client override this.
final intakeAiClientProvider = Provider<IntakeAiClient?>((ref) {
  final endpoint = ref.watch(coachEndpointProvider).asData?.value;
  if (endpoint == null) return null;
  return HttpIntakeClient(
    coachEndpoint: endpoint,
    session: ref.watch(sozSessionProvider(endpoint)),
  );
});

final intakeTranscriberProvider = Provider<IntakeTranscriber?>((ref) {
  final client = ref.watch(intakeAiClientProvider);
  if (client is! HttpIntakeClient) return null;
  return client;
});

/// What the model may see. Scores, a clipped note, and follow-up answers.
/// Recordings and full transcripts stay on the device.
Map<String, Object?> intakeModelPayload({
  required Map<String, Object?> scores,
  required String note,
  required List<String> questions,
  required List<String> answers,
}) {
  final pairs = <Map<String, String>>[];
  for (var index = 0; index < questions.length && index < 3; index++) {
    final answer = index < answers.length ? answers[index] : '';
    pairs.add({'question': questions[index], 'answer': answer});
  }
  return {'scores': scores, 'note': _clip(note, 600), 'followups': pairs};
}

String _clip(String raw, int maxChars) {
  final chars = raw.runes.toList();
  if (chars.length <= maxChars) return raw;
  return String.fromCharCodes(chars.take(maxChars));
}
