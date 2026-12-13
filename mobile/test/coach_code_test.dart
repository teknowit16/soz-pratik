import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/features/coach/data/coach_http_error.dart';

void main() {
  test(
    'the practice code stays on the device and rejects short values',
    () async {
      final database = LocalDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repository = LocalCoachCodeRepository(database);
      expect(await repository.load(), isNull);
      expect(() => repository.save('short'), throwsFormatException);
      await repository.save('practice-code');
      expect(await repository.load(), 'practice-code');
      expect(
        await database.read(LocalCoachCodeRepository.key),
        'practice-code',
      );
    },
  );

  test('a 401 and a locked coach map to distinct failures', () async {
    Stream<List<int>> body(String code) =>
        Stream.value(utf8.encode('{"error":"$code"}'));
    expect(
      await coachExceptionForStatus(401, body('coach_code_required')),
      isA<CoachCodeRequiredException>(),
    );
    expect(
      await coachExceptionForStatus(503, body('coach_locked')),
      isA<CoachLockedException>(),
    );
    expect(
      await coachExceptionForStatus(503, body('ai_unavailable')),
      isA<CoachUnavailableException>(),
    );
  });
}
