import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/progress/progress.dart';
import 'package:soz_pratik/features/voice/voice.dart';

import 'audio_wav_fixture.dart';
import 'support/voice_harness.dart';

const _locales = [Locale('tr'), Locale('en')];

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _record(WidgetTester tester, VoiceHarness harness) async {
  await tapVisible(tester, _key('voice-record'));
  await settle(tester);
  expect(harness.recorder.recording, isTrue);
  harness.recorder.emitFor(const Duration(milliseconds: 300), -25);
  await tester.pump(const Duration(milliseconds: 300));
  await tapVisible(tester, _key('voice-stop'));
  await settle(tester);
}

void main() {
  for (final locale in _locales) {
    final l10n = lookupAppLocalizations(locale);

    group('VoiceTakePanel ${locale.languageCode}', () {
      testWidgets('asks for consent before recording and then enables it', (
        tester,
      ) async {
        final harness = VoiceHarness(profile: TestProfile.adultWithoutAudio);
        await harness.pump(
          tester,
          const VoiceTakePanel(takeId: 'x1'),
          locale: locale,
        );
        expect(find.text(l10n.voiceConsentTitle), findsOneWidget);
        expect(_key('voice-record'), findsNothing);

        await tapVisible(tester, _key('voice-enable-audio'));
        await settle(tester);
        expect(harness.container.read(localAudioAllowedProvider), isTrue);
        expect(_key('voice-record'), findsOneWidget);
        expect(find.text(l10n.voiceRecordStart), findsOneWidget);
        expect(harness.recorder.accessRequests, 0);
      });

      testWidgets('is disabled for minors and never touches the mic', (
        tester,
      ) async {
        final harness = VoiceHarness(profile: TestProfile.minor);
        await harness.pump(
          tester,
          const VoiceTakePanel(takeId: 'x1'),
          locale: locale,
        );
        expect(find.text(l10n.voiceMinorTitle), findsOneWidget);
        expect(find.text(l10n.voiceMinorBody), findsOneWidget);
        expect(_key('voice-enable-audio'), findsNothing);
        final disabled = tester.widget<FilledButton>(
          _key('voice-record-disabled'),
        );
        expect(disabled.onPressed, isNull);
        expect(harness.recorder.accessRequests, 0);
      });

      testWidgets('explains a denied permission and allows another try', (
        tester,
      ) async {
        final harness = VoiceHarness();
        harness.recorder.access = MicAccess.denied;
        await harness.pump(
          tester,
          const VoiceTakePanel(takeId: 'x1'),
          locale: locale,
        );
        await tapVisible(tester, _key('voice-record'));
        await settle(tester);
        expect(find.text(l10n.voiceIssueDenied), findsOneWidget);
        expect(harness.recorder.starts, 0);
        expect(_key('voice-open-settings'), findsNothing);

        harness.recorder.access = MicAccess.granted;
        await tapVisible(tester, _key('voice-record'));
        await settle(tester);
        expect(find.text(l10n.voiceIssueDenied), findsNothing);
        expect(_key('voice-stop'), findsOneWidget);
        await tapVisible(tester, _key('voice-stop'));
        await settle(tester);
      });

      testWidgets('a blocked microphone offers the system settings', (
        tester,
      ) async {
        final harness = VoiceHarness();
        harness.recorder.access = MicAccess.blocked;
        await harness.pump(
          tester,
          const VoiceTakePanel(takeId: 'x1'),
          locale: locale,
        );
        await tapVisible(tester, _key('voice-record'));
        await settle(tester);
        expect(find.text(l10n.voiceIssueBlocked), findsOneWidget);
        await tapVisible(tester, _key('voice-open-settings'));
        expect(harness.recorder.settingsCalls, 1);
        await tapVisible(tester, _key('voice-dismiss-issue'));
        expect(find.text(l10n.voiceIssueBlocked), findsNothing);
      });

      testWidgets('an unsupported microphone is reported', (tester) async {
        final harness = VoiceHarness();
        harness.recorder.access = MicAccess.unsupported;
        await harness.pump(
          tester,
          const VoiceTakePanel(takeId: 'x1'),
          locale: locale,
        );
        await tapVisible(tester, _key('voice-record'));
        await settle(tester);
        expect(find.text(l10n.voiceIssueUnsupported), findsOneWidget);
      });

      testWidgets('records, plays back, re-records and deletes', (
        tester,
      ) async {
        final harness = VoiceHarness();
        final changes = <bool>[];
        await harness.pump(
          tester,
          VoiceTakePanel(takeId: 'x1', onTakeChanged: changes.add),
          locale: locale,
        );
        expect(find.text(l10n.voiceIdleHint('3:00')), findsOneWidget);

        await tapVisible(tester, _key('voice-record'));
        await settle(tester);
        expect(find.text(l10n.voiceRecordStop), findsOneWidget);
        expect(
          find.bySemanticsLabel(l10n.voiceRecordingStatus(0)),
          findsOneWidget,
        );
        harness.recorder.emitFor(const Duration(milliseconds: 300), -25);
        await tester.pump(const Duration(milliseconds: 1100));
        expect(find.text('0:01'), findsOneWidget);
        await tapVisible(tester, _key('voice-stop'));
        await settle(tester);

        expect(find.text(l10n.voiceReadyTitle), findsOneWidget);
        expect(changes, [true]);
        expect(await harness.store.find('x1'), isNotNull);
        expect(harness.progress.entries.single.kind, PracticeKind.recording);
        expect(harness.recorder.recording, isFalse);

        await tapVisible(tester, _key('take-play'));
        await settle(tester);
        expect(harness.player.plays, 1);
        expect(harness.player.opened, isNotNull);
        await tapVisible(tester, _key('take-play'));
        await settle(tester);
        expect(harness.player.pauses, greaterThan(0));

        harness.recorder.takeLength = const Duration(seconds: 4);
        await tapVisible(tester, _key('voice-rerecord'));
        await settle(tester);
        expect(harness.player.pauses, greaterThan(0));
        await tapVisible(tester, _key('voice-stop'));
        await settle(tester);
        expect(await harness.store.list(), hasLength(1));
        expect(
          (await harness.store.find('x1'))!.duration,
          const Duration(seconds: 4),
        );
        expect(changes, [true], reason: 'a replacement is not a new take');
        expect(harness.progress.entries, hasLength(2));

        await tapVisible(tester, _key('voice-delete'));
        await settle(tester);
        expect(find.text(l10n.voiceDeleteTitle), findsOneWidget);
        await tapVisible(tester, find.text(l10n.commonCancel));
        await settle(tester);
        expect(await harness.store.find('x1'), isNotNull);

        await tapVisible(tester, _key('voice-delete'));
        await settle(tester);
        await tapVisible(tester, _key('voice-delete-confirm'));
        await settle(tester);
        expect(await harness.store.find('x1'), isNull);
        expect(_key('voice-record'), findsOneWidget);
        expect(changes, [true, false]);
      });

      testWidgets('shows an existing take on open without notifying', (
        tester,
      ) async {
        final harness = VoiceHarness();
        await harness.store.save('x1', fakeWav(seconds: 3));
        final changes = <bool>[];
        await harness.pump(
          tester,
          VoiceTakePanel(takeId: 'x1', onTakeChanged: changes.add),
          locale: locale,
        );
        await settle(tester);
        expect(find.text(l10n.voiceReadyTitle), findsOneWidget);
        expect(changes, [true]);
      });

      testWidgets('reports a take that could not be saved', (tester) async {
        final harness = VoiceHarness(store: FlakyTakeStore()..failSave = true);
        await harness.pump(
          tester,
          const VoiceTakePanel(takeId: 'x1'),
          locale: locale,
        );
        await _record(tester, harness);
        expect(find.text(l10n.voiceSaveFailed), findsOneWidget);
        expect(_key('voice-record'), findsOneWidget);
        expect(harness.progress.entries, isEmpty);
      });

      testWidgets('stops at the maximum duration', (tester) async {
        final harness = VoiceHarness();
        await harness.pump(
          tester,
          const VoiceTakePanel(
            takeId: 'x1',
            maxDuration: Duration(seconds: 2),
          ),
          locale: locale,
        );
        await tapVisible(tester, _key('voice-record'));
        await settle(tester);
        await tester.pump(const Duration(milliseconds: 2300));
        await settle(tester);
        expect(harness.recorder.stops, 1);
        expect(find.text(l10n.voiceReadyTitle), findsOneWidget);
      });

      testWidgets('releases the microphone when removed mid-recording', (
        tester,
      ) async {
        final harness = VoiceHarness();
        await harness.pump(
          tester,
          const VoiceTakePanel(takeId: 'x1'),
          locale: locale,
        );
        await tapVisible(tester, _key('voice-record'));
        await settle(tester);
        expect(harness.recorder.recording, isTrue);
        await tester.pumpWidget(const SizedBox());
        await tester.pump();
        expect(harness.recorder.recording, isFalse);
        expect(harness.recorder.disposed, isTrue);
        expect(await harness.store.list(), isEmpty);
      });

      testWidgets('stops recording when the app is hidden', (tester) async {
        final harness = VoiceHarness();
        await harness.pump(
          tester,
          const VoiceTakePanel(takeId: 'x1'),
          locale: locale,
        );
        await tapVisible(tester, _key('voice-record'));
        await settle(tester);
        harness.focus.suspend();
        await settle(tester);
        expect(harness.recorder.recording, isFalse);
        expect(find.text(l10n.voiceReadyTitle), findsOneWidget);
        harness.focus.resume();
      });

      testWidgets('fits 360 px wide at 1.3x text in every state', (
        tester,
      ) async {
        final harness = VoiceHarness();
        await harness.pump(
          tester,
          const VoiceTakePanel(takeId: 'x1'),
          locale: locale,
          size: const Size(360, 640),
          textScale: 1.3,
        );
        expect(tester.takeException(), isNull);
        await tapVisible(tester, _key('voice-record'));
        await settle(tester);
        expect(tester.takeException(), isNull);
        await tapVisible(tester, _key('voice-stop'));
        await settle(tester);
        expect(tester.takeException(), isNull);
        for (final key in ['voice-rerecord', 'voice-delete', 'take-play']) {
          final size = tester.getSize(_key(key));
          expect(size.height, greaterThanOrEqualTo(47.9), reason: key);
          expect(size.width, greaterThanOrEqualTo(47.9), reason: key);
        }
      });
    });
  }

  testWidgets('recording status is a live region for screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final harness = VoiceHarness();
    await harness.pump(tester, const VoiceTakePanel(takeId: 'x1'));
    await tapVisible(tester, _key('voice-record'));
    await settle(tester);
    final node = tester.getSemantics(
      find.bySemanticsLabel(lookupAppLocalizations(const Locale('tr')).voiceRecordingStatus(0)),
    );
    expect(node.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
    await tapVisible(tester, _key('voice-stop'));
    await settle(tester);
    handle.dispose();
  });
}
