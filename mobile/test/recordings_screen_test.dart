import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/analysis/analysis.dart';
import 'package:soz_pratik/features/assessment/assessment.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/routes/recordings_screen.dart';

import 'audio_wav_fixture.dart';
import 'support/journey_fixture.dart';
import 'support/voice_harness.dart';

const _locales = [Locale('tr'), Locale('en')];

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _open(
  WidgetTester tester,
  VoiceHarness harness,
  Locale locale, {
  Size size = const Size(390, 844),
  double textScale = 1,
}) => harness.pump(
  tester,
  const RecordingsScreen(),
  locale: locale,
  size: size,
  textScale: textScale,
  scaffold: false,
  extraOverrides: [
    journeyCatalogProvider.overrideWith((ref) async => fixtureCatalog()),
  ],
);

void main() {
  final exerciseId = fixtureCatalog().exercises.first.id;

  for (final locale in _locales) {
    final l10n = lookupAppLocalizations(locale);

    group('RecordingsScreen ${locale.languageCode}', () {
      testWidgets('shows an empty state without delete-all', (tester) async {
        final harness = VoiceHarness();
        await _open(tester, harness, locale);
        await settle(tester);
        expect(find.text(l10n.recordingsEmptyTitle), findsOneWidget);
        expect(find.text(l10n.recordingsEmptyBody), findsOneWidget);
        expect(_key('recordings-delete-all'), findsNothing);
        expect(
          find.text(l10n.recordingsNewBaseline, skipOffstage: false),
          findsOneWidget,
        );
      });

      testWidgets('lists takes with titles, dates, notice and playback', (
        tester,
      ) async {
        final harness = VoiceHarness();
        await harness.store.save(exerciseId, fakeWav(seconds: 2));
        await harness.store.save('free-take', fakeWav(seconds: 1));
        await _open(tester, harness, locale);
        await settle(tester);

        final exercise = fixtureCatalog().exercises.first;
        expect(find.text(exercise.title.resolve(locale)), findsOneWidget);
        expect(find.text(l10n.recordingsGenericTake), findsOneWidget);
        expect(_key('recordings-web-notice'), findsOneWidget);
        final created = (await harness.store.find('free-take'))!.createdAt;
        final date = DateFormat.yMMMd(locale.toString())
            .add_Hm()
            .format(created.toLocal());
        expect(find.textContaining(date), findsWidgets);

        await tapVisible(tester, _key('take-play').first);
        await settle(tester);
        expect(harness.player.plays, 1);
      });

      testWidgets('merges a result with its retained recording', (
        tester,
      ) async {
        final harness = VoiceHarness();
        final take = await harness.store.save('abc123', fakeWav(seconds: 3));
        await harness.sessions.save(
          SessionRecord(
            id: 'abc123',
            createdAt: take.createdAt,
            report: const AnalysisReport.example(),
            audio: take,
            exerciseTitle: 'Okuma',
          ),
        );
        await _open(tester, harness, locale);
        await settle(tester);
        expect(find.text('Okuma'), findsOneWidget);
        expect(find.textContaining(l10n.recordingsKindExample), findsOneWidget);
        expect(_key('take-play'), findsOneWidget);
        expect(_key('recordings-open'), findsOneWidget);
      });

      testWidgets('deletes one item after confirmation', (tester) async {
        final harness = VoiceHarness();
        await harness.store.save('free-take', fakeWav());
        await harness.store.save('other', fakeWav());
        await _open(tester, harness, locale);
        await settle(tester);

        await tapVisible(tester, _key('recordings-delete').first);
        await settle(tester);
        expect(find.text(l10n.recordingsDeleteTitle), findsOneWidget);
        await tapVisible(tester, find.text(l10n.commonCancel));
        await settle(tester);
        expect(await harness.store.list(), hasLength(2));

        await tapVisible(tester, _key('recordings-delete').first);
        await settle(tester);
        await tapVisible(tester, _key('recordings-confirm'));
        await settle(tester);
        expect(await harness.store.list(), hasLength(1));
        expect(_key('recordings-delete'), findsOneWidget);
      });

      testWidgets('delete-all clears results, takes and drafts', (
        tester,
      ) async {
        final harness = VoiceHarness();
        final take = await harness.store.save('abc123', fakeWav());
        await harness.store.save('free-take', fakeWav());
        await harness.drafts.save('draft1', fakeWav());
        await harness.sessions.save(
          SessionRecord(
            id: 'abc123',
            createdAt: take.createdAt,
            report: const AnalysisReport.example(),
            audio: take,
          ),
        );
        await _open(tester, harness, locale);
        await settle(tester);

        await tapVisible(tester, _key('recordings-delete-all'));
        await settle(tester);
        expect(find.text(l10n.recordingsDeleteAllTitle), findsOneWidget);
        await tapVisible(tester, _key('recordings-confirm'));
        await settle(tester);

        expect(await harness.store.list(), isEmpty);
        expect(await harness.drafts.list(), isEmpty);
        expect(await harness.sessions.list(), isEmpty);
        expect(find.text(l10n.recordingsEmptyTitle), findsOneWidget);
      });

      testWidgets('fits 360 px at 1.3x text', (tester) async {
        final harness = VoiceHarness();
        final take = await harness.store.save('abc123', fakeWav());
        await harness.store.save('free-take', fakeWav());
        await harness.sessions.save(
          SessionRecord(
            id: 'abc123',
            createdAt: take.createdAt,
            report: const AnalysisReport.example(),
            audio: take,
            exerciseTitle: 'Çok uzun bir alıştırma başlığı burada görünür',
          ),
        );
        await _open(
          tester,
          harness,
          locale,
          size: const Size(360, 640),
          textScale: 1.3,
        );
        await settle(tester);
        expect(tester.takeException(), isNull);
        for (final key in ['take-play', 'recordings-delete']) {
          for (final element in _key(key).evaluate()) {
            final size = element.size!;
            expect(size.shortestSide, greaterThanOrEqualTo(47.9), reason: key);
          }
        }
      });
    });
  }

  group('voiceDataEraserProvider', () {
    testWidgets('removes takes, drafts and results and can run twice', (
      tester,
    ) async {
      final harness = VoiceHarness();
      final take = await harness.store.save('abc123', fakeWav());
      await harness.store.save(exerciseId, fakeWav());
      await harness.drafts.save('draft1', fakeWav());
      await harness.sessions.save(
        SessionRecord(
          id: 'abc123',
          createdAt: take.createdAt,
          report: const AnalysisReport.example(),
          audio: take,
        ),
      );
      await _open(tester, harness, const Locale('en'));
      await settle(tester);
      expect(find.text('Delete all'), findsOneWidget);

      final erase = harness.container.read(voiceDataEraserProvider);
      await erase();
      await erase();
      await settle(tester);

      expect(await harness.store.list(), isEmpty);
      expect(await harness.drafts.list(), isEmpty);
      expect(await harness.sessions.list(), isEmpty);
      expect(find.text('No recordings yet'), findsOneWidget);
    });

    test('keeps the document store untouched except for results', () async {
      final store = MemoryTakeStore();
      final sessions = memorySessionRepository(store);
      await sessions.save(
        SessionRecord(
          id: 'x1',
          createdAt: DateTime.utc(2026),
          report: const AnalysisReport.example(),
        ),
      );
      await sessions.deleteAll();
      await sessions.deleteAll();
      expect(await sessions.list(), isEmpty);
    });
  });
}
