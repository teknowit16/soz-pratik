import 'dart:convert';

import 'package:soz_pratik/core/data/local_database.dart';

import '../domain/thought_record.dart';
import 'journal_document.dart';

/// Stores thought records, newest first, as one versioned JSON document.
/// Each write re-reads inside a transaction, so concurrent edits and a
/// "delete all local data" in between never resurrect removed entries.
class LocalThoughtRecordRepository implements ThoughtRecordRepository {
  const LocalThoughtRecordRepository(this.database);

  static const storageKey = 'practice.thoughts';
  static const version = 1;

  final LocalDatabase database;

  @override
  Future<List<ThoughtEntry>> load() async =>
      decode(await database.read(storageKey));

  @override
  Future<List<ThoughtEntry>> add(ThoughtEntry entry) => _update(
    (entries) => [
      entry,
      ...entries.where((e) => e.id != entry.id),
    ].take(ThoughtEntry.maxEntries).toList(),
  );

  @override
  Future<List<ThoughtEntry>> delete(String id) =>
      _update((entries) => [...entries.where((e) => e.id != id)]);

  Future<List<ThoughtEntry>> _update(
    List<ThoughtEntry> Function(List<ThoughtEntry>) change,
  ) => database.transaction(() async {
    final entries = change(decode(await database.read(storageKey)));
    await database.write(storageKey, encode(entries));
    return entries;
  });

  static String encode(List<ThoughtEntry> entries) => jsonEncode({
    'version': version,
    'entries': [
      for (final e in entries)
        {
          'id': e.id,
          'createdAt': e.createdAt.toUtc().toIso8601String(),
          'situation': e.situation,
          'thought': e.thought,
          'feelings': [for (final f in e.feelings) f.name],
          'intensityBefore': e.intensityBefore,
          'evidenceFor': e.evidenceFor,
          'evidenceAgainst': e.evidenceAgainst,
          'balanced': e.balanced,
          'intensityAfter': e.intensityAfter,
        },
    ],
  });

  static List<ThoughtEntry> decode(String? raw) {
    final json = decodeJournalDocument(raw, version: version);
    final items = json == null ? null : JournalObject(json).list('entries');
    if (items == null) return const [];
    final entries = <ThoughtEntry>[];
    final ids = <String>{};
    for (final item in items) {
      final entry = _entry(item);
      if (entry != null && ids.add(entry.id)) entries.add(entry);
    }
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries.take(ThoughtEntry.maxEntries).toList();
  }

  static ThoughtEntry? _entry(Object? item) {
    final o = JournalObject.from(item);
    if (o == null) return null;
    const max = ThoughtEntry.maxTextLength;
    final id = o.text('id', maxLength: 64);
    final createdAt = o.date('createdAt');
    final situation = o.text('situation', maxLength: max);
    final thought = o.text('thought', maxLength: max);
    final balanced = o.text('balanced', maxLength: max);
    final evidenceFor = o.text('evidenceFor', maxLength: max, allowEmpty: true);
    final evidenceAgainst = o.text(
      'evidenceAgainst',
      maxLength: max,
      allowEmpty: true,
    );
    final before = o.integer('intensityBefore', min: 0, max: 100);
    final after = o.integer('intensityAfter', min: 0, max: 100);
    final feelingNames = o.list('feelings');
    if (id == null ||
        createdAt == null ||
        situation == null ||
        thought == null ||
        balanced == null ||
        evidenceFor == null ||
        evidenceAgainst == null ||
        before == null ||
        after == null ||
        feelingNames == null) {
      return null;
    }
    final byName = ThoughtFeeling.values.asNameMap();
    return ThoughtEntry(
      id: id,
      createdAt: createdAt,
      situation: situation,
      thought: thought,
      feelings: [
        for (final name in feelingNames)
          if (name is String && byName[name] != null) byName[name]!,
      ],
      intensityBefore: before,
      evidenceFor: evidenceFor,
      evidenceAgainst: evidenceAgainst,
      balanced: balanced,
      intensityAfter: after,
    );
  }
}
