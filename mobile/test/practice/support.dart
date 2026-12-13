import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/l10n/localized_text.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/practice/domain/active_time.dart';
import 'package:soz_pratik/features/practice/domain/exercise_run.dart';
import 'package:soz_pratik/features/practice/presentation/player_registry.dart';

import '../support/journey_fixture.dart';

/// The parsed spec of the fixture exercise for [kind].
T specOf<T extends ExerciseSpec>(ExerciseKind kind) =>
    fixtureExercise(kind).exercise.spec as T;

LocalizedText text(String value) => LocalizedText(tr: value, en: value);

const trLocale = Locale('tr');
const enLocale = Locale('en');

/// The real bundled curriculum, parsed once.
JourneyCatalog loadBundledCatalog() => _bundled ??= _parseBundled();
JourneyCatalog? _bundled;

JourneyCatalog _parseBundled() {
  final directory = Directory(JourneyRepository.directory);
  final index = File('${directory.path}/${JourneyRepository.indexFile}')
      .readAsStringSync();
  final decoded = jsonDecode(index) as Map<String, Object?>;
  final names = [
    decoded['sources']! as String,
    ...(decoded['galaxies']! as List).cast<String>(),
  ];
  return JourneyParser.parse(
    index: index,
    files: {
      for (final name in names)
        name: File('${directory.path}/$name').readAsStringSync(),
    },
  );
}

/// A clock the test advances by hand.
final class FakeClock implements MonotonicClock {
  Duration _now = Duration.zero;

  @override
  Duration get now => _now;

  void advance(Duration by) => _now += by;
}

/// Wraps [home] in an app with the real theme and localisations.
Widget testApp({
  required Widget home,
  Locale locale = trLocale,
  double textScale = 1,
  bool reduceMotion = false,
}) => MaterialApp(
  theme: sozTheme(),
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(
      textScaler: TextScaler.linear(textScale),
      disableAnimations: reduceMotion,
    ),
    child: child!,
  ),
  home: Scaffold(body: home),
);

void useNarrowScreen(WidgetTester tester, {double height = 700, Size? size}) {
  tester.view.physicalSize = size ?? Size(360, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

LocalDatabase memoryDatabase() => LocalDatabase(NativeDatabase.memory());

/// A player mounted on its own, with the outcomes it reports.
final class PlayerHarness {
  PlayerHarness._(this.run, this.outcomes);

  final ExerciseRun run;
  final List<ExerciseOutcome> outcomes;

  int get finishCount => outcomes.length;
}

Future<PlayerHarness> pumpPlayer(
  WidgetTester tester, {
  required JourneyExercise exercise,
  required JourneyLevel level,
  Locale locale = trLocale,
  double textScale = 1,
  bool reduceMotion = false,
  LocalDatabase? database,
  List<Override> overrides = const [],
}) async {
  final outcomes = <ExerciseOutcome>[];
  final run = ExerciseRun(
    exercise: exercise,
    level: level,
    onFinished: outcomes.add,
  );
  final db = database ?? memoryDatabase();
  if (database == null) addTearDown(db.close);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [localDatabaseProvider.overrideWithValue(db), ...overrides],
      child: testApp(
        home: Builder(builder: (_) => buildExercisePlayer(run)),
        locale: locale,
        textScale: textScale,
        reduceMotion: reduceMotion,
      ),
    ),
  );
  await tester.pump();
  return PlayerHarness._(run, outcomes);
}

/// Pumps [total] of fake time in [step] slices so tickers and timers run.
Future<void> elapse(
  WidgetTester tester,
  Duration total, {
  Duration step = const Duration(milliseconds: 100),
}) async {
  var left = total;
  while (left > Duration.zero) {
    final slice = left < step ? left : step;
    await tester.pump(slice);
    left -= slice;
  }
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
}

/// Haptics go through a platform channel that flutter_test leaves unhandled.
void silenceHaptics(WidgetTester tester) {
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (_) async => null,
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
}

/// Fails with the full diagnostic (not just the summary) if the framework
/// reported an error, such as a RenderFlex overflow.
void expectNoFrameworkError(WidgetTester tester) {
  final error = tester.takeException();
  if (error == null) return;
  fail(error is FlutterError ? error.toStringDeep() : error.toString());
}

/// Like `fixtureExercise`, with [edit] applied to the exercise `params`.
({JourneyExercise exercise, JourneyLevel level}) fixtureExerciseWith(
  ExerciseKind kind,
  void Function(Map<String, Object?> params) edit,
) {
  final files = fixtureJourneyFiles(
    levels: [
      [kind, ExerciseKind.learn],
    ],
  );
  final galaxy = jsonDecode(files.files['g.json']!) as Map<String, Object?>;
  final exercises =
      ((galaxy['levels']! as List).single as Map)['exercises']! as List;
  edit((exercises.first as Map)['params']! as Map<String, Object?>);
  final catalog = JourneyParser.parse(
    index: files.index,
    files: {...files.files, 'g.json': jsonEncode(galaxy)},
  );
  final level = catalog.levels.single;
  return (exercise: level.exercises.first, level: level);
}
