import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/analysis/analysis.dart';
import 'package:soz_pratik/features/audio/audio.dart';

final sessionRepositoryProvider = Provider<SessionRepository>((ref) {
  final database = ref.watch(localDatabaseProvider);
  return SessionRepository(
    read: database.read,
    write: database.write,
    audioStore: ref.watch(audioStoreProvider),
  );
});

final class SessionRecord {
  const SessionRecord({
    required this.id,
    required this.createdAt,
    required this.report,
    this.audio,
    this.exerciseTitle,
  });

  final String id;
  final DateTime createdAt;
  final AnalysisReport report;
  final RecordedAudio? audio;
  final String? exerciseTitle;

  factory SessionRecord.fromJson(Map<String, Object?> json) => SessionRecord(
    id: json['id'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    report: AnalysisReport.fromJson(json['report'] as Map<String, Object?>),
    audio: switch (json['audio']) {
      final Map<String, Object?> audio => RecordedAudio.fromJson(audio),
      null => null,
      _ => throw const FormatException('Kayıt bilgisi geçersiz.'),
    },
    exerciseTitle: json['exerciseTitle'] as String?,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'report': report.toJson(),
    'audio': audio?.toJson(),
    'exerciseTitle': exerciseTitle,
  };
}

class SessionRepository {
  factory SessionRepository({
    required Future<String?> Function(String) read,
    required Future<void> Function(String, String) write,
    required AudioStore audioStore,
  }) => SessionRepository._(read, write, audioStore);

  SessionRepository._(this._read, this._write, this._audioStore);

  static const _key = 'speech_assessment_sessions_v1';
  final Future<String?> Function(String) _read;
  final Future<void> Function(String, String) _write;
  final AudioStore _audioStore;
  Future<void>? _pending;

  /// Newest saved results first; includes sessions without an audio sample.
  Future<List<SessionRecord>> list() => _serialize(_load);

  Future<SessionRecord?> read(String id) => _serialize(() async {
    for (final record in await _load()) {
      if (record.id == id) return record;
    }
    return null;
  });

  Future<void> save(SessionRecord record) => _serialize(() async {
    final records = await _load();
    records.removeWhere((item) => item.id == record.id);
    records.insert(0, record);
    await _save(records);
  });

  /// Removes both the audio file (if present) and the associated result.
  /// Retrying after a partial deletion is safe.
  Future<void> delete(String id) => _serialize(() async {
    final records = await _load();
    final index = records.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final record = records.removeAt(index);
    final audio = record.audio;
    if (audio != null) await _audioStore.delete(audio.fileName);
    await _save(records);
  });

  Future<List<SessionRecord>> _load() async {
    final json = await _read(_key);
    if (json == null) return [];
    final decoded = jsonDecode(json);
    if (decoded is! List<Object?>) {
      throw const FormatException('Kayıt geçmişi okunamadı.');
    }
    return decoded
        .map((item) => SessionRecord.fromJson(item as Map<String, Object?>))
        .toList();
  }

  Future<void> _save(List<SessionRecord> records) => _write(
    _key,
    jsonEncode(records.map((record) => record.toJson()).toList()),
  );

  // Serialize read/modify/write so simultaneous routes cannot lose a result.
  Future<T> _serialize<T>(Future<T> Function() action) {
    final result = _pending?.then((_) => action()) ?? Future.sync(action);
    _pending = result.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return result;
  }
}
