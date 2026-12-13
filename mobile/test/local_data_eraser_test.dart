import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/features/settings/application/local_data_eraser.dart';

import 'audio_wav_fixture.dart';
import 'support/coach_fakes.dart';

void main() {
  test(
    'deleting all data removes takes, drafts, coach consent and documents',
    () async {
      final database = LocalDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final takes = MemoryTakeStore();
      final drafts = MemoryTakeStore();
      final container = ProviderContainer.test(
        overrides: [
          localDatabaseProvider.overrideWithValue(database),
          takeStoreProvider.overrideWithValue(takes),
          draftTakeStoreProvider.overrideWithValue(drafts),
          coachRepositoryProvider.overrideWith(
            (ref) async => FakeCoachRepository(),
          ),
        ],
      );

      await takes.save('reading-1', fakeWav());
      await drafts.save('draft-1', fakeWav());
      await database.write('practice.thoughts', '{"version":1,"items":[]}');
      await container.read(coachConsentProvider.future);
      await container.read(coachConsentProvider.notifier).decide(granted: true);

      await container.read(localDataEraserProvider).eraseAll();

      expect(await takes.list(), isEmpty);
      expect(await drafts.list(), isEmpty);
      expect(await database.read('practice.thoughts'), isNull);
      expect(await container.read(coachConsentProvider.future), isNull);
    },
  );
}
