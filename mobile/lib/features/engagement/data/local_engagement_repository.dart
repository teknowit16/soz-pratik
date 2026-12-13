import 'package:soz_pratik/core/data/local_database.dart';

import '../domain/engagement_memory.dart';
import 'engagement_document.dart';

abstract interface class EngagementRepository {
  Future<EngagementMemory> load();

  /// Reads the stored document again inside a transaction, then writes the
  /// result of [change]. A clear that lands in between cannot be overwritten
  /// by a stale copy.
  Future<EngagementMemory> update(
    EngagementMemory Function(EngagementMemory current) change,
  );
}

/// One JSON document under [storageKey]. Clearing [LocalDatabase] removes it.
class LocalEngagementRepository implements EngagementRepository {
  const LocalEngagementRepository(this.database);

  static const storageKey = 'engagement';

  final LocalDatabase database;

  @override
  Future<EngagementMemory> load() async =>
      EngagementDocument.decode(await database.read(storageKey));

  @override
  Future<EngagementMemory> update(
    EngagementMemory Function(EngagementMemory current) change,
  ) => database.transaction(() async {
    final next = change(await load());
    await database.write(storageKey, EngagementDocument.encode(next));
    return next;
  });
}
