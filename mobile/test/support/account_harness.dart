import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart' show MaterialApp;
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import 'journey_fixture.dart';

const trLocale = Locale('tr');
const enLocale = Locale('en');

/// In-memory profile store; set [failNextSave] to simulate a storage error.
class MemoryProfileRepository implements ProfileRepository {
  MemoryProfileRepository({
    AgeGroup? ageGroup,
    PracticeGoal goal = PracticeGoal.daily,
    bool allowLocalAudio = false,
    bool allowSpeechAnalysis = false,
  }) : user = UserModel(
         id: 'test-guest',
         ageGroup: ageGroup,
         goal: ageGroup == null ? null : goal,
         consent: PrivacyConsent([
           if (ageGroup != null)
             for (final (kind, accepted) in [
               (ConsentKind.localProfile, true),
               (ConsentKind.localAudio, allowLocalAudio),
               (ConsentKind.speechAnalysis, allowSpeechAnalysis),
             ])
               ConsentDecision(
                 kind: kind,
                 accepted: accepted,
                 recordedAt: DateTime.utc(2026),
               ),
         ]),
       );

  UserModel user;
  bool failNextSave = false;

  @override
  Future<UserModel> loadOrCreateGuest() async => user;

  @override
  Future<void> save(UserModel user) async {
    if (failNextSave) {
      failNextSave = false;
      throw StateError('Test storage failure');
    }
    this.user = user;
  }
}

/// In-memory practice history.
class MemoryProgressRepository implements ProgressRepository {
  MemoryProgressRepository([PracticeProgress? initial])
    : progress = initial ?? PracticeProgress();

  PracticeProgress progress;
  bool failNextWrite = false;

  @override
  Future<PracticeProgress> load() async => progress;

  @override
  Future<PracticeProgress> add(PracticeEntry entry) async {
    progress = PracticeProgress(
      entries: [entry, ...progress.entries],
      weeklyTarget: progress.weeklyTarget,
    );
    return progress;
  }

  @override
  Future<PracticeProgress> setWeeklyTarget(int minutes) async {
    if (failNextWrite) {
      failNextWrite = false;
      throw StateError('Test storage failure');
    }
    progress = PracticeProgress(
      entries: progress.entries,
      weeklyTarget: minutes,
    );
    return progress;
  }
}

/// Lets real asynchronous work (the in-memory database) finish, then
/// rebuilds. Widget tests run in fake time, where drift futures never fire.
Future<void> settleReal(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 50)),
  );
  await tester.pumpAndSettle();
}

/// Mounts [home] in a localised app with in-memory stores.
///
/// Returns the container so tests can read providers and storage.
Future<ProviderContainer> pumpAccountScreen(
  WidgetTester tester,
  Widget home, {
  Locale locale = trLocale,
  ProfileRepository? profile,
  ProgressRepository? progress,
  DateTime? now,
  List<Override> overrides = const [],
  Size size = const Size(390, 844),
  double textScale = 1,
  bool settle = true,
  bool preload = true,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  final database = LocalDatabase(NativeDatabase.memory());
  addTearDown(database.close);
  await tester.runAsync(
    () => database.write(
      AppLanguageNotifier.storageKey,
      locale == enLocale ? AppLanguage.en.name : AppLanguage.tr.name,
    ),
  );
  final container = ProviderContainer.test(
    overrides: [
      profileRepositoryProvider.overrideWithValue(
        profile ?? MemoryProfileRepository(ageGroup: AgeGroup.adult),
      ),
      progressRepositoryProvider.overrideWithValue(
        progress ?? MemoryProgressRepository(),
      ),
      localDatabaseProvider.overrideWithValue(database),
      journeyCatalogProvider.overrideWith((ref) => fixtureCatalog()),
      takeStoreProvider.overrideWithValue(MemoryTakeStore()),
      draftTakeStoreProvider.overrideWithValue(MemoryTakeStore()),
      if (now != null) clockProvider.overrideWithValue(() => now),
      ...overrides,
    ],
  );
  await tester.runAsync(() => container.read(appLanguageProvider.future));
  if (preload) {
    await container.read(profileStateProvider.future);
    await container.read(progressProvider.future);
  }
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: Consumer(
        builder: (context, ref, _) {
          final language =
              ref.watch(appLanguageProvider).value ?? AppLanguage.system;
          return MaterialApp(
            theme: sozTheme(),
            locale: language.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
            home: home,
          );
        },
      ),
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return container;
}
