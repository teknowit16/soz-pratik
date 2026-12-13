import '../domain/coach_models.dart';
import '../domain/session_review.dart';

/// Source of partner replies. Implementations throw a [CoachException]
/// subtype on failure and never any other exception type.
abstract interface class CoachRepository {
  Future<CoachReply> send(CoachRequest request);

  /// Asks for a structured note about [request]'s transcript.
  Future<SessionReview> review(CoachRequest request);
}
