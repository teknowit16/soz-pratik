import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/intake/application/intake_launch.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/features/progress/progress.dart';
import 'package:soz_pratik/l10n/generated/app_localizations.dart';

import 'voice_harness.dart';

/// Answers each request with [handler] and records what was sent.
class FakeCoachRepository implements CoachRepository {
  FakeCoachRepository([FutureOr<CoachReply> Function(CoachRequest)? handler])
    : handler = handler ?? _echo;

  final FutureOr<CoachReply> Function(CoachRequest) handler;
  final requests = <CoachRequest>[];

  static CoachReply _echo(CoachRequest request) =>
      request.mode == CoachMode.sceneQuestions
      ? CoachReply(
          text: 'Here are new questions.',
          source: CoachSource.grok,
          questions: const ['What is the weather like?', 'Who looks happy?'],
        )
      : CoachReply(
          text: 'Reply ${request.userTurns}',
          source: CoachSource.grok,
        );

  @override
  Future<CoachReply> send(CoachRequest request) async {
    requests.add(request);
    return handler(request);
  }

  final reviews = <CoachRequest>[];

  @override
  Future<SessionReview> review(CoachRequest request) async {
    reviews.add(request);
    return SessionReview(
      createdAt: DateTime.utc(2026, 12, 14),
      summary: 'You stayed with the line.',
      strengths: const ['You said the real item.'],
      techniquesNoticed: const ['easyOnset'],
      nextSteps: const ['Try the same line once more.'],
      suggestedLevels: const [6],
    );
  }
}

class MemoryConsentRepository implements CoachConsentRepository {
  MemoryConsentRepository([this.value]);

  CoachConsent? value;
  bool failSave = false;

  @override
  Future<CoachConsent?> load() async => value;

  @override
  Future<void> save(CoachConsent consent) async {
    if (failSave) throw Exception('disk full');
    value = consent;
  }
}

CoachConsent grantedConsent({bool granted = true}) =>
    CoachConsent(granted: granted, decidedAt: DateTime.utc(2026, 12, 1));

class MemoryProgressRepository implements ProgressRepository {
  final entries = <PracticeEntry>[];
  bool failAdd = false;

  @override
  Future<PracticeProgress> load() async => PracticeProgress(entries: entries);

  @override
  Future<PracticeProgress> add(PracticeEntry entry) async {
    if (failAdd) throw Exception('disk full');
    entries.add(entry);
    return load();
  }

  @override
  Future<PracticeProgress> setWeeklyTarget(int minutes) async =>
      PracticeProgress(entries: entries, weeklyTarget: minutes);
}

/// Speech to text and text to speech driven by the test.
class FakeCoachVoiceRepository implements CoachVoiceRepository {
  String transcript = 'A tea, please.';
  Object? transcribeError;
  Object? speakError;
  Completer<Uint8List>? speakGate;
  final transcribed =
      <
        ({
          Uint8List wav,
          String locale,
          LearnerProfile? profile,
          JourneyContext? journey,
        })
      >[];
  final spoken =
      <
        ({
          String text,
          String locale,
          LearnerProfile? profile,
          JourneyContext? journey,
        })
      >[];

  @override
  Future<String> transcribe(
    Uint8List wav, {
    required String locale,
    LearnerProfile? profile,
    JourneyContext? journey,
  }) async {
    transcribed.add((
      wav: wav,
      locale: locale,
      profile: profile,
      journey: journey,
    ));
    final error = transcribeError;
    if (error != null) throw error;
    return transcript;
  }

  @override
  Future<Uint8List> speak(
    String text, {
    required String locale,
    LearnerProfile? profile,
    JourneyContext? journey,
  }) async {
    spoken.add((
      text: text,
      locale: locale,
      profile: profile,
      journey: journey,
    ));
    final error = speakError;
    if (error != null) throw error;
    final gate = speakGate;
    if (gate != null) return gate.future;
    return Uint8List.fromList([1, 2, 3]);
  }
}

class MemorySessionReviewRepository implements SessionReviewRepository {
  List<SessionReview> reviews = const [];

  @override
  Future<List<SessionReview>> load() async => reviews;

  @override
  Future<List<SessionReview>> save(List<SessionReview> next) async {
    reviews = next;
    return next;
  }
}

class MemoryCoachInsightRepository implements CoachInsightRepository {
  List<CoachInsight> insights = const [];

  @override
  Future<List<CoachInsight>> load() async => insights;

  @override
  Future<List<CoachInsight>> save(List<CoachInsight> next) async {
    insights = next;
    return next;
  }
}

List<Override> coachOverrides({
  CoachRepository? repository,
  CoachConsentRepository? consent,
  ProgressRepository? progress,
  CoachVoiceRepository? voice,
  FakeVoiceRecorder? recorder,
  FakeTakePlayer? player,
  LearnerContext? learner,
  SessionReviewRepository? reviews,
}) => [
  if (voice != null) ...[
    coachEndpointProvider.overrideWith(
      (ref) async => Uri.parse('https://soz.test/api/coach'),
    ),
    coachVoiceRepositoryProvider.overrideWith((ref) async => voice),
    voiceRecorderFactoryProvider.overrideWithValue(
      () => recorder ?? FakeVoiceRecorder(),
    ),
    takePlayerFactoryProvider.overrideWithValue(
      () => player ?? FakeTakePlayer(),
    ),
    speechClipsProvider.overrideWithValue(const DataSpeechClips()),
  ],
  coachRepositoryProvider.overrideWith(
    (ref) async => repository ?? FakeCoachRepository(),
  ),
  coachConsentRepositoryProvider.overrideWithValue(
    consent ?? MemoryConsentRepository(),
  ),
  progressRepositoryProvider.overrideWithValue(
    progress ?? MemoryProgressRepository(),
  ),
  coachInsightRepositoryProvider.overrideWithValue(
    MemoryCoachInsightRepository(),
  ),
  learnerContextLoaderProvider.overrideWithValue(
    () async => learner ?? const LearnerContext(),
  ),
  sessionReviewRepositoryProvider.overrideWithValue(
    reviews ?? MemorySessionReviewRepository(),
  ),
];

/// Pumps [child] in a phone-sized window, optionally with a larger text scale.
Future<void> pumpCoach(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('tr'),
  List<Override> overrides = const [],
  Size size = const Size(360, 740),
  double textScale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        intakeReminderSnoozeProvider.overrideWith(
          () => IntakeReminderSnooze(initiallySnoozed: true),
        ),
        takeStoreProvider.overrideWithValue(MemoryTakeStore()),
        draftTakeStoreProvider.overrideWithValue(MemoryTakeStore()),
        ...overrides,
      ],
      child: MaterialApp(
        theme: sozTheme(),
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(body: child),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
