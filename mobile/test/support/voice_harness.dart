import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/assessment/assessment.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/progress/progress.dart';

/// 16-bit mono silence of the given length, as a complete WAV file.
Uint8List silentWav(Duration length, {int sampleRate = voiceSampleRate}) =>
    encodeWav(
      Uint8List(length.inMicroseconds * sampleRate * 2 ~/ 1000000),
      sampleRate: sampleRate,
    );

/// A [VoiceRecorder] driven by the test.
class FakeVoiceRecorder implements VoiceRecorder {
  MicAccess access = MicAccess.granted;
  bool settingsOpened = true;
  Object? startError;
  Object? stopError;
  Duration takeLength = const Duration(seconds: 2);

  int accessRequests = 0;
  int starts = 0;
  int stops = 0;
  int cancels = 0;
  int settingsCalls = 0;
  bool disposed = false;
  bool recording = false;
  bool? lastKeepAudio;

  void Function(LevelFrame frame)? _onLevel;
  void Function()? _onInterrupted;

  /// Feeds one level frame, as the microphone would.
  void emit(LevelFrame frame) => _onLevel?.call(frame);

  /// Feeds a frame every 10 ms of [length] at the given level.
  void emitFor(Duration length, double db) {
    for (var i = 0; i < length.inMilliseconds ~/ 10; i++) {
      emit(LevelFrame.flat(db));
    }
  }

  /// The platform ending capture by itself (a phone call, say).
  void interrupt() => _onInterrupted?.call();

  @override
  Future<MicAccess> requestAccess() async {
    accessRequests++;
    return access;
  }

  @override
  Future<bool> openSettings() async {
    settingsCalls++;
    return settingsOpened;
  }

  @override
  Future<void> start({
    required bool keepAudio,
    required void Function(LevelFrame frame) onLevel,
    required void Function() onInterrupted,
  }) async {
    final error = startError;
    if (error != null) throw error;
    starts++;
    recording = true;
    lastKeepAudio = keepAudio;
    _onLevel = onLevel;
    _onInterrupted = onInterrupted;
  }

  @override
  Future<RecordedTake?> stop() async {
    stops++;
    final error = stopError;
    recording = false;
    if (error != null) throw error;
    if (lastKeepAudio == false) return null;
    return RecordedTake(wav: silentWav(takeLength), duration: takeLength);
  }

  @override
  Future<void> cancel() async {
    cancels++;
    recording = false;
  }

  @override
  Future<void> dispose() async {
    disposed = true;
    recording = false;
  }
}

/// A [TakePlayer] driven by the test.
class FakeTakePlayer implements TakePlayer {
  final _snapshots = StreamController<PlayerSnapshot>.broadcast();
  Duration? length = const Duration(seconds: 2);
  Object? openError;
  Uri? opened;
  int plays = 0;
  int pauses = 0;
  final seeks = <Duration>[];
  bool disposed = false;

  @override
  Stream<PlayerSnapshot> get snapshots => _snapshots.stream;

  void emit(PlayerSnapshot snapshot) => _snapshots.add(snapshot);

  void complete() => emit(const PlayerSnapshot(completed: true));

  @override
  Future<Duration?> open(Uri uri) async {
    final error = openError;
    if (error != null) throw error;
    opened = uri;
    return length;
  }

  @override
  Future<void> play() async {
    plays++;
    emit(const PlayerSnapshot(playing: true));
  }

  @override
  Future<void> pause() async {
    pauses++;
    emit(const PlayerSnapshot());
  }

  @override
  Future<void> seek(Duration position) async => seeks.add(position);

  @override
  Future<void> dispose() async {
    disposed = true;
    await _snapshots.close();
  }
}

/// Progress storage that records what was added.
class FakeProgressRepository implements ProgressRepository {
  final entries = <PracticeEntry>[];

  @override
  Future<PracticeProgress> load() async => PracticeProgress(entries: entries);

  @override
  Future<PracticeProgress> add(PracticeEntry entry) async {
    entries.add(entry);
    return load();
  }

  @override
  Future<PracticeProgress> setWeeklyTarget(int minutes) async =>
      PracticeProgress(entries: entries, weeklyTarget: minutes);
}

class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository(this.user);

  UserModel user;

  @override
  Future<UserModel> loadOrCreateGuest() async => user;

  @override
  Future<void> save(UserModel user) async => this.user = user;
}

enum TestProfile { adultWithAudio, adultWithoutAudio, minor }

UserModel testUser(TestProfile profile) {
  final now = DateTime.utc(2026, 1, 1);
  ConsentDecision decision(ConsentKind kind, bool accepted) =>
      ConsentDecision(kind: kind, accepted: accepted, recordedAt: now);
  return UserModel(
    id: 'test-user',
    ageGroup: profile == TestProfile.minor ? AgeGroup.minor : AgeGroup.adult,
    goal: PracticeGoal.daily,
    consent: PrivacyConsent([
      decision(ConsentKind.localProfile, true),
      decision(ConsentKind.localAudio, profile == TestProfile.adultWithAudio),
      decision(ConsentKind.speechAnalysis, false),
    ]),
  );
}

/// Everything a voice widget test needs: fakes wired through providers and a
/// one-call way to put a widget on screen.
class VoiceHarness {
  VoiceHarness({
    this.profile = TestProfile.adultWithAudio,
    TakeStore? store,
    TakeStore? drafts,
    SessionRepository? sessionRepository,
  }) : _sessionRepository = sessionRepository,
       store = store ?? MemoryTakeStore(),
       drafts = drafts ?? MemoryTakeStore() {
    profiles = FakeProfileRepository(testUser(profile));
  }

  final TestProfile profile;
  final TakeStore store;
  final TakeStore drafts;
  final recorder = FakeVoiceRecorder();
  final progress = FakeProgressRepository();
  final focus = AudioFocus();
  final players = <FakeTakePlayer>[];
  late final FakeProfileRepository profiles;
  final SessionRepository? _sessionRepository;
  late final SessionRepository sessions =
      _sessionRepository ?? memorySessionRepository(store);
  late ProviderContainer container;

  FakeTakePlayer get player => players.last;

  List<Override> get overrides => [
    takeStoreProvider.overrideWithValue(store),
    draftTakeStoreProvider.overrideWithValue(drafts),
    audioFocusProvider.overrideWithValue(focus),
    voiceRecorderFactoryProvider.overrideWithValue(() => recorder),
    takePlayerFactoryProvider.overrideWithValue(() {
      final player = FakeTakePlayer();
      players.add(player);
      return player;
    }),
    progressRepositoryProvider.overrideWithValue(progress),
    profileRepositoryProvider.overrideWithValue(profiles),
    sessionRepositoryProvider.overrideWithValue(sessions),
  ];

  /// Replaces the whole screen while keeping the provider scope alive, as
  /// navigating away does in the real app, so auto-disposed providers go.
  Future<void> leave(WidgetTester tester) async {
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const SizedBox()),
    );
    await settle(tester);
  }

  /// Pumps [child] in a themed app at [size] (logical pixels) and [locale].
  Future<void> pump(
    WidgetTester tester,
    Widget child, {
    Locale locale = const Locale('tr'),
    Size size = const Size(390, 844),
    double textScale = 1.0,
    List<Override> extraOverrides = const [],
    bool scaffold = true,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    container = ProviderContainer(overrides: [...overrides, ...extraOverrides]);
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: sozTheme(),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          builder: (context, app) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(textScale)),
            child: app!,
          ),
          home: scaffold ? Scaffold(body: child) : child,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
    // The profile loads asynchronously.
    await container.read(profileStateProvider.future);
    await tester.pump();
  }
}

/// Taps [finder], scrolling it into view first.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final scrollable = find.byType(Scrollable).first;
    tester.state<ScrollableState>(scrollable).position.jumpTo(0);
    await tester.pump();
    if (finder.evaluate().isEmpty) {
      await tester.scrollUntilVisible(finder, 120, scrollable: scrollable);
    }
  }
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pump();
}

/// Lets queued microtasks and short timers run.
Future<void> settle(WidgetTester tester, [int pumps = 4]) async {
  for (var i = 0; i < pumps; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

/// A [TakeStore] that delegates to [inner] and can be told to fail.
class FlakyTakeStore implements TakeStore {
  FlakyTakeStore([TakeStore? inner]) : inner = inner ?? MemoryTakeStore();

  final TakeStore inner;
  bool failSave = false;
  bool failDelete = false;

  @override
  bool get keepsTakesAfterSession => inner.keepsTakesAfterSession;

  @override
  Stream<void> get changes => inner.changes;

  @override
  Future<List<TakeInfo>> list() => inner.list();

  @override
  Future<TakeInfo?> find(String takeId) => inner.find(takeId);

  @override
  Future<TakeInfo> save(String takeId, Uint8List wav) async {
    if (failSave) throw StateError('disk full');
    return inner.save(takeId, wav);
  }

  @override
  Future<Uint8List> read(String takeId) => inner.read(takeId);

  @override
  Future<Uri> playbackUri(String takeId) => inner.playbackUri(takeId);

  @override
  Future<void> delete(String takeId) async {
    if (failDelete) throw StateError('locked');
    return inner.delete(takeId);
  }

  @override
  Future<void> deleteAll() => inner.deleteAll();
}

/// A [SessionRepository] over an in-memory document map.
SessionRepository memorySessionRepository(TakeStore takes) {
  final documents = <String, String>{};
  return SessionRepository(
    read: (key) async => documents[key],
    write: (key, value) async => documents[key] = value,
    takes: takes,
  );
}
