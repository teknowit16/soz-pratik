import 'dart:convert';

import 'package:soz_pratik/core/data/local_database.dart';

import '../domain/fear_ladder.dart';
import 'journal_document.dart';

/// Stores the personal fear ladder as one versioned JSON document shared by
/// every ladder exercise. Invalid steps are dropped on read; a document that
/// cannot be read at all loads as "no ladder yet".
class LocalLadderRepository implements LadderRepository {
  const LocalLadderRepository(this.database, {required this.clock});

  static const storageKey = 'practice.ladder.personal';
  static const version = 1;

  final LocalDatabase database;
  final DateTime Function() clock;

  @override
  Future<FearLadder?> load() async => decode(await database.read(storageKey));

  @override
  Future<FearLadder> save(FearLadder ladder) async {
    await database.write(storageKey, encode(ladder));
    return ladder;
  }

  @override
  Future<FearLadder?> setDone(String stepId, {required bool done}) =>
      database.transaction(() async {
        final ladder = decode(await database.read(storageKey));
        if (ladder == null) return null;
        final updated = ladder.withDone(stepId, done, clock());
        await database.write(storageKey, encode(updated));
        return updated;
      });

  static String encode(FearLadder ladder) => jsonEncode({
    'version': version,
    'updatedAt': ladder.updatedAt.toUtc().toIso8601String(),
    'steps': [
      for (final step in ladder.steps)
        {
          'id': step.id,
          'text': step.text,
          'suds': step.suds,
          'done': step.done,
        },
    ],
  });

  static FearLadder? decode(String? raw) {
    final json = decodeJournalDocument(raw, version: version);
    if (json == null) return null;
    final document = JournalObject(json);
    final items = document.list('steps');
    if (items == null) return null;
    final steps = <LadderStep>[];
    final ids = <String>{};
    for (final item in items) {
      final object = JournalObject.from(item);
      if (object == null) continue;
      final id = object.text('id', maxLength: 64);
      final text = object.text('text', maxLength: LadderStep.maxTextLength);
      final suds = object.integer(
        'suds',
        min: LadderStep.minSuds,
        max: LadderStep.maxSuds,
      );
      if (id == null || text == null || suds == null || !ids.add(id)) {
        continue;
      }
      steps.add(
        LadderStep(
          id: id,
          text: text,
          suds: suds,
          done: object.flag('done') ?? false,
        ),
      );
      if (steps.length == FearLadder.maxSteps) break;
    }
    if (steps.isEmpty) return null;
    return FearLadder(
      steps: steps,
      updatedAt:
          document.date('updatedAt') ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
