import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

final localDatabaseProvider = Provider<LocalDatabase>((ref) {
  final database = LocalDatabase();
  ref.onDispose(database.close);
  return database;
});

/// Private, on-device storage for feature-owned JSON documents.
class LocalDatabase {
  LocalDatabase([QueryExecutor? executor])
    : _connection = _DocumentConnection(
        executor ??
            driftDatabase(
              name: 'soz_pratik',
              native: DriftNativeOptions(
                databaseDirectory: () async {
                  final directory = await Directory(
                    p.join(
                      (await getApplicationSupportDirectory()).path,
                      'soz',
                    ),
                  ).create(recursive: true);
                  return directory;
                },
              ),
              // Served next to index.html; versions must match pubspec.lock
              // (sqlite3 3.9.3, drift 2.36.0).
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ),
      );

  final _DocumentConnection _connection;

  Future<String?> read(String key) async {
    final row = await _connection
        .customSelect(
          'SELECT document_json FROM local_documents WHERE document_key = ?',
          variables: [Variable<String>(key)],
        )
        .getSingleOrNull();
    return row?.read<String>('document_json');
  }

  Future<void> write(String key, String json) => _connection.customStatement(
    'INSERT INTO local_documents (document_key, document_json) VALUES (?, ?) '
    'ON CONFLICT(document_key) DO UPDATE SET document_json=excluded.document_json',
    [key, json],
  );

  Future<void> delete(String key) => _connection.customStatement(
    'DELETE FROM local_documents WHERE document_key = ?',
    [key],
  );

  /// Removes every stored document, whichever feature wrote it.
  Future<void> clear() =>
      _connection.customStatement('DELETE FROM local_documents');

  Future<T> transaction<T>(Future<T> Function() action) =>
      _connection.transaction(action);

  Future<void> close() => _connection.close();
}

class _DocumentConnection extends GeneratedDatabase {
  _DocumentConnection(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => const [];

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (_) => customStatement(
      'CREATE TABLE local_documents ('
      'document_key TEXT NOT NULL PRIMARY KEY, document_json TEXT NOT NULL)',
    ),
  );
}
