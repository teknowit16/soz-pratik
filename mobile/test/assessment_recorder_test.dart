import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/analysis/analysis.dart';
import 'package:soz_pratik/features/assessment/assessment.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/profile/profile.dart';

class _Capture implements AudioCapture {
  MicrophoneAccess access = MicrophoneAccess.granted;
  int starts = 0;
  int settings = 0;

  @override
  Future<MicrophoneAccess> requestMicrophone() async => access;

  @override
  Future<bool> openMicrophoneSettings() async {
    settings++;
    return true;
  }

  @override
  Future<void> start(String path) async => starts++;

  @override
  Future<bool> stop() async => true;

  @override
  Future<void> cancel() async {}

  @override
  Future<void> dispose() async {}
}

class _Store extends AudioStore {
  _Store() : super(() => throw UnsupportedError('No real audio files'));

  final deletedDrafts = <String>[];
  final deleted = <String>[];

  @override
  Future<String> createPath(String fileName, {bool draft = false}) async =>
      fileName;

  @override
  Future<RecordedAudio> inspect(String fileName, {bool draft = false}) async =>
      RecordedAudio(
        fileName: fileName,
        duration: const Duration(seconds: 2),
        isDraft: draft,
      );

  @override
  Future<RecordedAudio> retain(RecordedAudio audio) async =>
      RecordedAudio(fileName: audio.fileName, duration: audio.duration);

  @override
  Future<void> delete(String fileName, {bool draft = false}) async =>
      (draft ? deletedDrafts : deleted).add(fileName);
}

void main() {
  late _Capture capture;
  late _Store store;
  late SessionRepository repository;
  late int completions;
  late int clientCreations;
  var failNextWrite = false;

  setUp(() {
    String? contents;
    capture = _Capture();
    store = _Store();
    completions = 0;
    clientCreations = 0;
    failNextWrite = false;
    repository = SessionRepository(
      read: (_) async => contents,
      write: (_, data) async {
        if (failNextWrite) {
          failNextWrite = false;
          throw StateError('Test write failure');
        }
        contents = data;
      },
      audioStore: store,
    );
  });

  Future<void> load(
    WidgetTester tester, {
    String? exerciseTitle,
    bool configured = false,
    bool allowed = false,
    bool allowRetention = false,
  }) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionRepositoryProvider.overrideWithValue(repository),
          audioStoreProvider.overrideWithValue(store),
          audioCaptureFactoryProvider.overrideWithValue(() => capture),
          speechAnalysisAllowedProvider.overrideWithValue(allowed),
          localAudioAllowedProvider.overrideWithValue(allowRetention),
          analysisConfigProvider.overrideWith((_) async {
            return configured
                ? AnalysisConfig.fromAsset(
                    '{"analysisBaseUrl":"https://example.test/"}',
                  )
                : const AnalysisConfig.disabled();
          }),
          analysisHttpClientFactoryProvider.overrideWithValue(() {
            clientCreations++;
            throw StateError('No real network in widget tests');
          }),
        ],
        child: MaterialApp(
          theme: sozTheme(),
          home: RecorderScreen(
            exerciseTitle: exerciseTitle,
            onCompleted: () => completions++,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String label) async {
    final control = find.text(label);
    if (control.evaluate().isEmpty) {
      await tester.scrollUntilVisible(control, 150);
    }
    await tester.ensureVisible(control);
    await tester.pumpAndSettle();
    await tester.tap(control);
    await tester.pumpAndSettle();
  }

  testWidgets('baseline can skip recording and finish once', (tester) async {
    await load(tester);
    await tap(tester, 'Kayıt olmadan devam et');
    expect(find.text('Örnek sonuç · konuşman analiz edilmedi'), findsOneWidget);
    expect(find.textContaining('tıbbi tanı değildir'), findsOneWidget);
    expect(find.textContaining('Analizin güven düzeyi:'), findsNothing);
    expect(capture.starts, 0);
    expect(completions, 1);
    expect(clientCreations, 0);
    await tap(tester, 'Sonucu kapat');
    await tap(tester, 'Kayıt olmadan devam et');
    expect(completions, 1);
    expect(
      (await repository.list()).every((record) => record.audio == null),
      isTrue,
    );
  });

  testWidgets('permission denial is readable and recording can be retried', (
    tester,
  ) async {
    capture.access = MicrophoneAccess.settingsRequired;
    await load(tester);
    await tap(tester, 'Kayda başla');
    expect(find.textContaining('Mikrofon izni kapalı.'), findsOneWidget);
    await tap(tester, 'Uygulama ayarlarını aç');
    expect(capture.settings, 1);
    expect(capture.starts, 0);

    capture.access = MicrophoneAccess.granted;
    await tap(tester, 'Kayda başla');
    await tap(tester, 'Kaydı durdur');
    expect(find.text('Ses örneğini dinle'), findsOneWidget);
    await tap(tester, 'Kaydı sil');
    expect(store.deletedDrafts, hasLength(1));
    expect(completions, 0);
  });

  testWidgets(
    'failed save preserves preview and successful session can be deleted',
    (tester) async {
      await load(
        tester,
        exerciseTitle: 'Okuma alıştırması',
        allowRetention: true,
      );
      expect(find.text('Kayıt olmadan devam et'), findsNothing);
      await tap(tester, 'Kayda başla');
      await tap(tester, 'Kaydı durdur');
      failNextWrite = true;
      await tap(tester, 'Örnek sonucu gör');
      expect(find.textContaining('Sonuç kaydedilemedi.'), findsOneWidget);
      expect(completions, 0);
      expect(store.deleted, isEmpty);
      expect(store.deletedDrafts, isEmpty);

      await tap(tester, 'Örnek sonucu gör');
      expect(completions, 1);
      final session = (await repository.list()).single;
      expect(session.exerciseTitle, 'Okuma alıştırması');
      expect(store.deletedDrafts, [session.audio!.fileName]);
      await tap(tester, 'Kaydı ve sonucu sil');
      expect(find.text('Bu oturum silinsin mi?'), findsOneWidget);
      await tap(tester, 'Sil');
      expect(await repository.list(), isEmpty);
      expect(store.deleted, [session.audio!.fileName]);
    },
  );

  testWidgets(
    'configured analysis still requires current permission and explicit approval',
    (tester) async {
      await load(tester, configured: true, allowed: true);
      await tap(tester, 'Kayda başla');
      await tap(tester, 'Kaydı durdur');
      await tap(tester, 'Gerçek analizi seç');
      expect(find.textContaining('example.test'), findsOneWidget);
      await tap(tester, 'Vazgeç');
      expect(clientCreations, 0);
      await tap(tester, 'Örnek sonucu gör');
      expect(clientCreations, 0);
      expect(
        find.text('Örnek sonuç · konuşman analiz edilmedi'),
        findsOneWidget,
      );
    },
  );

  testWidgets('without retention consent only the report is kept', (
    tester,
  ) async {
    await load(tester, configured: true);
    await tap(tester, 'Kayda başla');
    await tap(tester, 'Kaydı durdur');
    expect(find.text('Gerçek analizi seç'), findsNothing);
    expect(find.textContaining('önizlemedeki ses geçicidir'), findsOneWidget);
    await tap(tester, 'Örnek sonucu gör');
    expect((await repository.list()).single.audio, isNull);
    expect(store.deletedDrafts, hasLength(1));
    expect(store.deleted, isEmpty);
    expect(clientCreations, 0);
  });
}
