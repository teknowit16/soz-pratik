import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/app/app.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/auth/auth.dart';
import 'package:soz_pratik/features/engagement/application/engagement_controller.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/progress/progress.dart';

Future<ProviderContainer> bootApp(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.tr,
  bool onboarded = true,
}) async {
  // The current planet pulses forever; reduce-motion keeps pumpAndSettle finite.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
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
    await database.write(AppLanguageNotifier.storageKey, language.name);
    await container.read(appLanguageProvider.future);
    await container.read(journeyCatalogProvider.future);
    await container.read(progressProvider.future);
    if (onboarded) {
      await container
          .read(profileStateProvider.notifier)
          .completeOnboarding(
            ageGroup: AgeGroup.adult,
            goal: PracticeGoal.daily,
            acceptLocalProfile: true,
          );
      // The journey reads engagement during the first frame. Warm it here,
      // with the other stores, so the frame does not leave a database call
      // in flight when the test closes the connection.
      await container.read(engagementControllerProvider.future);
    }
  });
  await tester.pumpWidget(
    UncontrolledProviderScope(container: container, child: const SozApp()),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('the journey opens in the stored language', (tester) async {
    await bootApp(tester);
    expect(find.text('Keşif Bulutsusu'), findsOneWidget);
    expect(find.text('Yolculuk'), findsOneWidget);
  });

  testWidgets('first run shows onboarding instead of the journey', (
    tester,
  ) async {
    await bootApp(tester, onboarded: false);
    expect(find.text("söz.'e hoş geldin"), findsOneWidget);
    expect(find.text('Keşif Bulutsusu'), findsNothing);
  });

  testWidgets('switching the language updates content and chrome', (
    tester,
  ) async {
    final container = await bootApp(tester);
    await tester.runAsync(
      () => container.read(appLanguageProvider.notifier).select(AppLanguage.en),
    );
    await tester.pumpAndSettle();
    expect(find.text('Discovery Nebula'), findsOneWidget);
    expect(find.text('Journey'), findsOneWidget);
  });
}
