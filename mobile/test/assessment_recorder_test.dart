import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/analysis/analysis.dart';
import 'package:soz_pratik/features/assessment/assessment.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/assessment/assessment_controller.dart'
    show recordingLimit;
import 'package:soz_pratik/features/profile/profile.dart';

import 'support/voice_harness.dart';

const _locales = [Locale('tr'), Locale('en')];

void main() {
  for (final locale in _locales) {
    final l10n = lookupAppLocalizations(locale);

    group('RecorderScreen ${locale.languageCode}', () {
      late VoiceHarness harness;
      late int completions;
      late int clientCreations;
      late bool failNextWrite;
      late Map<String, String> documents;

      Future<void> load(
        WidgetTester tester, {
        String? exerciseTitle,
        bool configured = false,
        bool allowed = false,
        bool allowRetention = false,
        Size size = const Size(390, 844),
        double textScale = 1,
      }) async {
        completions = 0;
        clientCreations = 0;
        failNextWrite = false;
        documents = {};
        final store = MemoryTakeStore();
        harness = VoiceHarness(
          profile: allowRetention
              ? TestProfile.adultWithAudio
              : TestProfile.adultWithoutAudio,
          store: store,
          sessionRepository: SessionRepository(
            read: (key) async => documents[key],
            write: (key, value) async {
              if (failNextWrite) {
                failNextWrite = false;
                throw StateError('Test write failure');
              }
              documents[key] = value;
            },
            takes: store,
          ),
        );
        await harness.pump(
          tester,
          RecorderScreen(
            exerciseTitle: exerciseTitle,
            onCompleted: () => completions++,
          ),
          locale: locale,
          size: size,
          textScale: textScale,
          scaffold: false,
          extraOverrides: [
            if (allowed) speechAnalysisAllowedProvider.overrideWithValue(true),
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
        );
        await settle(tester);
      }

      Future<void> tap(WidgetTester tester, String label) async {
        final control = find.text(label);
        if (control.evaluate().isEmpty) {
          await tester.scrollUntilVisible(
            control,
            150,
            scrollable: find.byType(Scrollable).last,
          );
        }
        await tester.ensureVisible(control);
        await tester.pump();
        await tester.tap(control);
        await settle(tester);
      }

      Future<void> recordTake(WidgetTester tester) async {
        await tap(tester, l10n.assessmentStart);
        expect(harness.recorder.recording, isTrue);
        await tap(tester, l10n.voiceRecordStop);
      }

      testWidgets('baseline can skip recording and finish once', (
        tester,
      ) async {
        await load(tester);
        await tap(tester, l10n.assessmentSkip);
        expect(find.text(l10n.assessmentExampleNoteTitle), findsOneWidget);
        expect(
          find.text(l10n.assessmentDisclaimer, skipOffstage: false),
          findsOneWidget,
        );
        expect(
          find.text(l10n.assessmentConfidence(50), skipOffstage: false),
          findsNothing,
        );
        expect(harness.recorder.starts, 0);
        expect(completions, 1);
        expect(clientCreations, 0);
        await tap(tester, l10n.assessmentCloseResult);
        await tap(tester, l10n.assessmentSkip);
        expect(completions, 1);
        expect(
          (await harness.sessions.list()).every(
            (record) => record.audio == null,
          ),
          isTrue,
        );
      });

      testWidgets('permission denial is readable and can be retried', (
        tester,
      ) async {
        await load(tester);
        harness.recorder.access = MicAccess.blocked;
        await tap(tester, l10n.assessmentStart);
        expect(
          find.text(l10n.assessmentIssuePermissionBlocked),
          findsOneWidget,
        );
        await tap(tester, l10n.voiceOpenSettings);
        expect(harness.recorder.settingsCalls, 1);
        expect(harness.recorder.starts, 0);

        harness.recorder.access = MicAccess.granted;
        await tap(tester, l10n.assessmentStart);
        await tap(tester, l10n.voiceRecordStop);
        expect(find.text(l10n.assessmentPreviewTitle), findsOneWidget);
        expect(await harness.drafts.list(), hasLength(1));
        await tap(tester, l10n.assessmentDiscard);
        expect(await harness.drafts.list(), isEmpty);
        expect(completions, 0);
      });

      testWidgets('a denied prompt and an unsupported browser are explained', (
        tester,
      ) async {
        await load(tester);
        harness.recorder.access = MicAccess.denied;
        await tap(tester, l10n.assessmentStart);
        expect(find.text(l10n.assessmentIssuePermissionDenied), findsOneWidget);
        harness.recorder.access = MicAccess.unsupported;
        await tap(tester, l10n.assessmentStart);
        expect(find.text(l10n.assessmentIssueUnsupported), findsOneWidget);
        expect(harness.recorder.starts, 0);
      });

      testWidgets('failed save keeps the preview; a saved session deletes', (
        tester,
      ) async {
        await load(
          tester,
          exerciseTitle: 'Okuma alıştırması',
          allowRetention: true,
        );
        expect(find.text(l10n.assessmentSkip), findsNothing);
        await recordTake(tester);
        failNextWrite = true;
        await tap(tester, l10n.assessmentExampleResult);
        expect(find.text(l10n.assessmentIssueSaveFailed), findsOneWidget);
        expect(completions, 0);
        expect(await harness.drafts.list(), hasLength(1));
        expect(await harness.sessions.list(), isEmpty);

        await tap(tester, l10n.assessmentExampleResult);
        expect(completions, 1);
        final session = (await harness.sessions.list()).single;
        expect(session.exerciseTitle, 'Okuma alıştırması');
        expect(await harness.drafts.list(), isEmpty);
        expect(await harness.store.find(session.audio!.takeId), isNotNull);

        await tap(tester, l10n.assessmentDeleteRecordingAndResult);
        expect(find.text(l10n.assessmentDeleteTitle), findsOneWidget);
        await tester.tap(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.text(l10n.commonDelete),
          ),
        );
        await settle(tester);
        expect(await harness.sessions.list(), isEmpty);
        expect(await harness.store.list(), isEmpty);
      });

      testWidgets('real analysis needs permission and explicit approval', (
        tester,
      ) async {
        await load(tester, configured: true, allowed: true);
        await recordTake(tester);
        await tap(tester, l10n.assessmentRealAnalysis);
        expect(find.textContaining('example.test'), findsOneWidget);
        await tap(tester, l10n.commonCancel);
        expect(clientCreations, 0);
        await tap(tester, l10n.assessmentExampleResult);
        expect(clientCreations, 0);
        expect(find.text(l10n.assessmentExampleNoteTitle), findsOneWidget);
      });

      testWidgets('without retention consent only the report is kept', (
        tester,
      ) async {
        await load(tester, configured: true);
        await recordTake(tester);
        expect(find.text(l10n.assessmentRealAnalysis), findsNothing);
        expect(
          find.textContaining(l10n.assessmentRetainOff, skipOffstage: false),
          findsOneWidget,
        );
        await tap(tester, l10n.assessmentExampleResult);
        expect((await harness.sessions.list()).single.audio, isNull);
        expect(await harness.drafts.list(), isEmpty);
        expect(await harness.store.list(), isEmpty);
        expect(clientCreations, 0);
      });

      testWidgets('closing the screen releases the microphone', (tester) async {
        await load(tester);
        await tap(tester, l10n.assessmentStart);
        expect(harness.recorder.recording, isTrue);
        await harness.leave(tester);
        expect(harness.recorder.recording, isFalse);
        expect(harness.recorder.disposed, isTrue);
      });

      testWidgets('stops at the recording limit', (tester) async {
        await load(tester);
        await tap(tester, l10n.assessmentStart);
        await tester.pump(recordingLimit + const Duration(seconds: 1));
        await settle(tester);
        expect(harness.recorder.stops, 1);
        expect(find.text(l10n.assessmentPreviewTitle), findsOneWidget);
      });

      testWidgets('fits 360 px at 1.3x text in every step', (tester) async {
        await load(
          tester,
          allowRetention: true,
          configured: true,
          allowed: true,
          size: const Size(360, 640),
          textScale: 1.3,
        );
        expect(tester.takeException(), isNull);
        await tap(tester, l10n.assessmentStart);
        expect(tester.takeException(), isNull);
        await tap(tester, l10n.voiceRecordStop);
        expect(tester.takeException(), isNull);
        await tap(tester, l10n.assessmentRealAnalysis);
        expect(tester.takeException(), isNull);
        await tap(tester, l10n.commonCancel);
        await tap(tester, l10n.assessmentExampleResult);
        expect(tester.takeException(), isNull);
      });
    });
  }
}
