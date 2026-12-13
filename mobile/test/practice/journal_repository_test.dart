import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/practice/data/local_ladder_repository.dart';
import 'package:soz_pratik/features/practice/data/local_thought_record_repository.dart';
import 'package:soz_pratik/features/practice/domain/fear_ladder.dart';
import 'package:soz_pratik/features/practice/domain/thought_record.dart';

ThoughtEntry _entry(String id, int day) => ThoughtEntry(
  id: id,
  createdAt: DateTime.utc(2026, 12, day),
  situation: 'situation $id',
  thought: 'thought',
  feelings: const [ThoughtFeeling.anxious, ThoughtFeeling.tense],
  intensityBefore: 70,
  evidenceFor: '',
  evidenceAgainst: 'against',
  balanced: 'balanced',
  intensityAfter: 40,
);

FearLadder _ladder() => FearLadder(
  steps: const [
    LadderStep(id: 'b', text: 'Phone call', suds: 80),
    LadderStep(id: 'a', text: 'Ask the time', suds: 20, done: true),
  ],
  updatedAt: DateTime.utc(2026, 12, 12),
);

void main() {
  late LocalDatabase database;

  setUp(() => database = LocalDatabase(NativeDatabase.memory()));
  tearDown(() => database.close());

  group('LocalLadderRepository', () {
    late LocalLadderRepository repository;
    setUp(
      () => repository = LocalLadderRepository(
        database,
        clock: () => DateTime.utc(2027),
      ),
    );

    test('no document means no ladder', () async {
      expect(await repository.load(), isNull);
      expect(await repository.setDone('a', done: true), isNull);
    });

    test('round-trips, sorted, and marks steps done', () async {
      await repository.save(_ladder());
      final loaded = (await repository.load())!;
      expect([for (final s in loaded.steps) s.id], ['a', 'b']);
      expect(loaded.steps.first.done, isTrue);
      expect(loaded.updatedAt, DateTime.utc(2026, 12, 12));
      final updated = (await repository.setDone('b', done: true))!;
      expect(updated.doneCount, 2);
      expect(updated.updatedAt, DateTime.utc(2027));
      expect((await repository.load())!.doneCount, 2);
    });

    test('corrupt documents load as no ladder', () async {
      for (final raw in [
        'not json',
        '[]',
        '{"version": 99, "steps": []}',
        '{"version": 1}',
        '{"version": 1, "steps": "x"}',
        '{"version": 1, "steps": [1, null, {"id": 3}]}',
      ]) {
        await database.write(LocalLadderRepository.storageKey, raw);
        expect(await repository.load(), isNull, reason: raw);
      }
    });

    test('invalid and duplicate steps are dropped, valid ones kept', () async {
      await database.write(
        LocalLadderRepository.storageKey,
        jsonEncode({
          'version': 1,
          'updatedAt': 'garbage',
          'steps': [
            {'id': 'a', 'text': 'ok', 'suds': 40},
            {'id': 'a', 'text': 'dup id', 'suds': 10},
            {'id': 'b', 'text': '', 'suds': 10},
            {'id': 'c', 'text': 'too high', 'suds': 101},
            {'id': 'd', 'text': 'float', 'suds': 1.5},
            {'id': 'e', 'text': 'fine', 'suds': 5, 'done': 'yes'},
          ],
        }),
      );
      final ladder = (await repository.load())!;
      expect([for (final s in ladder.steps) s.id], ['e', 'a']);
      expect(ladder.steps.first.done, isFalse);
    });

    test('survives LocalDatabase.clear', () async {
      await repository.save(_ladder());
      await database.clear();
      expect(await repository.load(), isNull);
      expect(await repository.setDone('a', done: false), isNull);
    });
  });

  group('LocalThoughtRecordRepository', () {
    late LocalThoughtRecordRepository repository;
    setUp(() => repository = LocalThoughtRecordRepository(database));

    test('starts empty; add keeps newest first; delete removes', () async {
      expect(await repository.load(), isEmpty);
      await repository.add(_entry('one', 10));
      await repository.add(_entry('two', 11));
      var entries = await repository.load();
      expect([for (final e in entries) e.id], ['two', 'one']);
      expect(entries.first.feelings, {
        ThoughtFeeling.anxious,
        ThoughtFeeling.tense,
      });
      entries = await repository.delete('two');
      expect([for (final e in entries) e.id], ['one']);
      expect(await repository.delete('missing'), hasLength(1));
    });

    test('re-adding an id replaces it; concurrent adds are kept', () async {
      await Future.wait([
        repository.add(_entry('a', 1)),
        repository.add(_entry('b', 2)),
        repository.add(_entry('c', 3)),
      ]);
      await repository.add(_entry('a', 4));
      expect([for (final e in await repository.load()) e.id], ['a', 'c', 'b']);
    });

    test('caps stored entries', () async {
      for (var i = 0; i < ThoughtEntry.maxEntries + 5; i++) {
        await repository.add(
          ThoughtEntry(
            id: 'e$i',
            createdAt: DateTime.utc(2026).add(Duration(minutes: i)),
            situation: 's',
            thought: 't',
            feelings: const [ThoughtFeeling.sad],
            intensityBefore: 1,
            evidenceFor: '',
            evidenceAgainst: 'x',
            balanced: 'b',
            intensityAfter: 1,
          ),
        );
      }
      final entries = await repository.load();
      expect(entries, hasLength(ThoughtEntry.maxEntries));
      expect(entries.first.id, 'e${ThoughtEntry.maxEntries + 4}');
    });

    test('corrupt documents and entries never crash', () async {
      for (final raw in [
        '{',
        '"x"',
        '{"version":2,"entries":[]}',
        '{"version":1}',
      ]) {
        await database.write(LocalThoughtRecordRepository.storageKey, raw);
        expect(await repository.load(), isEmpty, reason: raw);
      }
      await database.write(
        LocalThoughtRecordRepository.storageKey,
        jsonEncode({
          'version': 1,
          'entries': [
            7,
            {'id': 'bad'},
            jsonDecode(
              LocalThoughtRecordRepository.encode([_entry('ok', 5)]),
            )['entries'][0],
          ],
        }),
      );
      expect([for (final e in await repository.load()) e.id], ['ok']);
      await database.write(LocalThoughtRecordRepository.storageKey, 'junk');
      final entries = await repository.add(_entry('fresh', 6));
      expect([for (final e in entries) e.id], ['fresh']);
    });

    test(
      'unknown feelings are ignored; out-of-range ratings drop the entry',
      () async {
        final good =
            jsonDecode(
                  LocalThoughtRecordRepository.encode([_entry('x', 5)]),
                )['entries'][0]
                as Map<String, Object?>;
        await database.write(
          LocalThoughtRecordRepository.storageKey,
          jsonEncode({
            'version': 1,
            'entries': [
              {
                ...good,
                'feelings': ['anxious', 'bogus', 4],
              },
              {...good, 'id': 'high', 'intensityBefore': 101},
            ],
          }),
        );
        final entries = await repository.load();
        expect(entries, hasLength(1));
        expect(entries.single.feelings, {ThoughtFeeling.anxious});
      },
    );

    test('survives LocalDatabase.clear', () async {
      await repository.add(_entry('one', 10));
      await database.clear();
      expect(await repository.load(), isEmpty);
      expect(await repository.delete('one'), isEmpty);
    });
  });
}
