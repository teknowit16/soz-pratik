import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/intake/application/intake_launch.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import 'journey_map_fixture.dart';

final harnessNow = DateTime(2026, 12, 13, 10);

const trLocale = Locale('tr');
const enLocale = Locale('en');

/// A stand-in for the exercise runner: records the exercise and pops `true`,
/// exactly like `ExerciseRunnerScreen` does once progress is saved.
class FakeRunner extends ConsumerWidget {
  const FakeRunner({super.key, required this.exercise, required this.level});

  final JourneyExercise exercise;
  final JourneyLevel level;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text('runner:${exercise.id}')),
    body: Center(
      child: FilledButton(
        key: const ValueKey('runner-finish'),
        onPressed: () async {
          await ref
              .read(progressProvider.notifier)
              .recordExercise(
                exerciseId: exercise.id,
                levelId: level.id,
                xp: exercise.xp,
                activeTime: const Duration(minutes: 2),
              );
          if (context.mounted) Navigator.of(context).pop(true);
        },
        child: const Text('finish'),
      ),
    ),
  );
}

Widget fakeRunnerPage(JourneyExercise exercise, JourneyLevel level) =>
    FakeRunner(exercise: exercise, level: level);

typedef HarnessHandle = ({
  ProviderContainer container,
  FakeProgressRepository repository,
});

/// Wraps [child] in the app theme, localisation and a provider scope with the
/// journey and progress providers replaced by in-memory fakes.
Future<HarnessHandle> pumpWithProviders(
  WidgetTester tester, {
  required Widget child,
  JourneyCatalog? catalog,
  Map<String, int> counts = const {},
  Locale locale = trLocale,
  Size size = const Size(390, 844),
  double textScale = 1,
  bool reduceMotion = true,
  List<Override> overrides = const [],
  bool useFixtureCatalog = true,
  bool settle = true,
  bool showIntakeReminder = false,
  LocalDatabase? database,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final journey = catalog ?? mapFixtureCatalog();
  final repository = FakeProgressRepository(
    entriesFor(journey, counts, day: harnessNow),
  );
  final ownedDatabase = database == null;
  final documents = database ?? LocalDatabase(NativeDatabase.memory());
  if (ownedDatabase) addTearDown(documents.close);
  final container = ProviderContainer(
    overrides: [
      if (!showIntakeReminder)
        intakeReminderSnoozeProvider.overrideWith(
          () => IntakeReminderSnooze(initiallySnoozed: true),
        ),
      localDatabaseProvider.overrideWithValue(documents),
      if (useFixtureCatalog)
        journeyCatalogProvider.overrideWith((ref) async => journey),
      progressRepositoryProvider.overrideWithValue(repository),
      clockProvider.overrideWithValue(() => harnessNow),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: sozTheme(),
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (context, app) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: reduceMotion,
            textScaler: TextScaler.linear(textScale),
          ),
          child: app!,
        ),
        home: Scaffold(body: child),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
  return (container: container, repository: repository);
}

Future<HarnessHandle> pumpJourney(
  WidgetTester tester, {
  JourneyCatalog? catalog,
  Map<String, int> counts = const {},
  Locale locale = trLocale,
  Size size = const Size(390, 844),
  double textScale = 1,
  bool reduceMotion = true,
  List<Override> overrides = const [],
  bool useFixtureCatalog = true,
  bool settle = true,
  bool showIntakeReminder = false,
  ExercisePageBuilder exercisePage = fakeRunnerPage,
}) => pumpWithProviders(
  tester,
  child: JourneyScreen(exercisePage: exercisePage),
  catalog: catalog,
  counts: counts,
  locale: locale,
  size: size,
  textScale: textScale,
  reduceMotion: reduceMotion,
  overrides: overrides,
  useFixtureCatalog: useFixtureCatalog,
  settle: settle,
  showIntakeReminder: showIntakeReminder,
);

double mapScrollOffset(WidgetTester tester) => tester
    .state<ScrollableState>(find.byType(Scrollable).first)
    .position
    .pixels;
