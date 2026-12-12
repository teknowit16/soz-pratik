import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/auth/auth.dart';
import 'package:soz_pratik/features/curriculum/curriculum.dart';
import 'package:soz_pratik/features/progress/progress.dart';
import 'package:soz_pratik/main.dart';

void main() {
  testWidgets('guest daily opens the next lesson without signing in', (
    tester,
  ) async {
    final database = LocalDatabase(NativeDatabase.memory());
    final container = ProviderContainer(
      overrides: [
        localDatabaseProvider.overrideWithValue(database),
        guestSessionProvider.overrideWithValue(const AsyncData('guest-test')),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    await tester.runAsync(() async {
      await container.read(curriculumProvider.future);
      await container.read(progressProvider.future);
    });
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SozApp()),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kendi hızında ilerle.'), findsOneWidget);
    expect(find.text('Nefesle başla'), findsOneWidget);

    await tester.tap(find.text('Pratiğe başla'));
    await tester.pumpAndSettle();
    expect(find.byType(LessonDetailScreen), findsOneWidget);
    expect(find.text('Nefesle başla'), findsOneWidget);
  });
}
