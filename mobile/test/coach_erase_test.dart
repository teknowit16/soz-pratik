import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/coach/coach.dart';

import 'support/coach_fakes.dart';

void main() {
  test('erasing app data resets the decision and open conversations', () async {
    final database = LocalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final container = ProviderContainer.test(
      overrides: [
        localDatabaseProvider.overrideWithValue(database),
        coachRepositoryProvider.overrideWith(
          (ref) async => FakeCoachRepository(),
        ),
      ],
    );
    const config = ChatConfig(
      locale: 'en',
      mode: CoachMode.freeChat,
      opening: 'Hello!',
    );
    container.listen(chatControllerProvider(config), (_, _) {});

    await container.read(coachConsentProvider.future);
    await container.read(coachConsentProvider.notifier).decide(granted: true);
    await container.read(chatControllerProvider(config).notifier).send('Hi');
    expect(container.read(coachConsentProvider).value?.granted, isTrue);
    expect(
      container.read(chatControllerProvider(config)).entries,
      hasLength(3),
    );

    await container.read(coachDataEraserProvider)();
    await database.clear();
    container.invalidate(coachConsentProvider);

    expect(await container.read(coachConsentProvider.future), isNull);
    expect(
      await container.read(coachConsentProvider.notifier).isGranted(),
      isFalse,
    );
    expect(
      container.read(chatControllerProvider(config)).entries,
      hasLength(1),
    );
  });
}
