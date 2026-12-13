import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/coach/coach.dart';

void main() {
  group('classifySpeakingSituation', () {
    test('reads the situations the coach is asked about', () {
      expect(
        classifySpeakingSituation(['Biraz kekemen var. Nasıl düzeltirim?']),
        SpeakingSituation.practice,
      );
      expect(
        classifySpeakingSituation(['Kelime takılıp kalıyor, blok oluyor.']),
        SpeakingSituation.block,
      );
      expect(
        classifySpeakingSituation(['İş görüşmesinde çok korkuyorum.']),
        SpeakingSituation.fear,
      );
      expect(
        classifySpeakingSituation(['Telefonda konuşmak zor.']),
        SpeakingSituation.phone,
      );
      expect(
        classifySpeakingSituation(['I rush and speak too fast.']),
        SpeakingSituation.rush,
      );
      expect(
        classifySpeakingSituation(['A tea, please.']),
        isNull,
      );
    });

    test('a block wins over the setting it happened in', () {
      expect(
        classifySpeakingSituation(['I block on the phone.']),
        SpeakingSituation.block,
      );
    });

    test('folds Turkish capitals', () {
      expect(
        classifySpeakingSituation(['SUNUM YAPARKEN TAKILIYORUM']),
        SpeakingSituation.block,
      );
    });
  });

  test('notes round-trip without any message text', () async {
    final database = LocalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = LocalCoachInsightRepository(database);
    final stored = await repository.save([
      CoachInsight(
        situation: SpeakingSituation.practice,
        place: 'freeChat',
        focus: 'Duraklama',
        at: DateTime.utc(2026, 12, 13, 9),
      ),
    ]);
    final loaded = await repository.load();
    expect(loaded.single.situation, stored.single.situation);
    expect(loaded.single.focus, 'Duraklama');
    expect(loaded.single.at.toUtc(), DateTime.utc(2026, 12, 13, 9));
    final raw = await database.read(LocalCoachInsightRepository.key);
    expect(raw, isNot(contains('kekem')));
  });
}
