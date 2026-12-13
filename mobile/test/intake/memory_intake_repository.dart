import 'package:soz_pratik/features/intake/data/intake_documents.dart';
import 'package:soz_pratik/features/intake/data/intake_repository.dart';
import 'package:soz_pratik/features/intake/domain/intake_narrative.dart';

/// In-memory store for widget tests. The trimming and narrative rules match
/// [LocalIntakeRepository].
final class MemoryIntakeRepository implements IntakeRepository {
  MemoryIntakeRepository([this.snapshot = const IntakeSnapshot()]);

  IntakeSnapshot snapshot;

  @override
  Future<IntakeSnapshot> load() async => snapshot;

  @override
  Future<IntakeSnapshot> saveDraft(IntakeDraft draft) async {
    snapshot = snapshot.copyWith(draft: draft);
    return snapshot;
  }

  @override
  Future<IntakeSnapshot> discardDraft() async {
    snapshot = snapshot.copyWith(clearDraft: true);
    return snapshot;
  }

  @override
  Future<IntakeSnapshot> commit(IntakeResult result) async {
    snapshot = committedSnapshot(snapshot: snapshot, result: result);
    return snapshot;
  }

  @override
  Future<IntakeSnapshot> attachNarrative({
    required String resultId,
    required IntakeNarrative narrative,
    required DateTime updatedAt,
  }) async {
    snapshot = withNarrative(
      snapshot: snapshot,
      resultId: resultId,
      narrative: narrative,
      updatedAt: updatedAt,
    );
    return snapshot;
  }
}
