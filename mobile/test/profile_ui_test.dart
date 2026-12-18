import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/profile/presentation/portrait_avatar.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/settings/settings.dart';

import 'support/account_harness.dart';

class _Strings {
  const _Strings({
    required this.locale,
    required this.nameEmpty,
    required this.nameSave,
    required this.withdraw,
    required this.withdrawBody,
    required this.withdrawConfirm,
    required this.cancel,
    required this.minorNotice,
    required this.deleteAll,
    required this.deleteAllConfirm,
    required this.deleteAllDone,
    required this.deleteAllError,
    required this.setupMissing,
    required this.audioError,
  });

  final Locale locale;
  final String nameEmpty;
  final String nameSave;
  final String withdraw;
  final String withdrawBody;
  final String withdrawConfirm;
  final String cancel;
  final String minorNotice;
  final String deleteAll;
  final String deleteAllConfirm;
  final String deleteAllDone;
  final String deleteAllError;
  final String setupMissing;
  final String audioError;
}

const _tr = _Strings(
  locale: trLocale,
  nameEmpty: 'Bir ad ya da takma ad yaz.',
  nameSave: 'Kaydet',
  withdraw: 'Profil onayını geri al',
  withdrawBody: 'Pratik geçmişin ve ses kayıtların bu cihazda kalır',
  withdrawConfirm: 'Onayı geri al',
  cancel: 'Vazgeç',
  minorNotice: 'Yazılı pratikleri kullanabilirsin.',
  deleteAll: 'Tüm verileri sil',
  deleteAllConfirm: 'Evet, hepsini sil',
  deleteAllDone: 'Tüm yerel veriler silindi.',
  deleteAllError: 'Hiçbir şey kaybolmadı',
  setupMissing: 'Kurulum tamamlanmadı',
  audioError: 'Ses saklama tercihin güncellenemedi',
);

const _en = _Strings(
  locale: enLocale,
  nameEmpty: 'Enter a name or nickname.',
  nameSave: 'Save',
  withdraw: 'Withdraw profile consent',
  withdrawBody: 'practice history and recordings stay on this device',
  withdrawConfirm: 'Withdraw consent',
  cancel: 'Cancel',
  minorNotice: 'You can still use the written practices.',
  deleteAll: 'Delete all data',
  deleteAllConfirm: 'Yes, delete everything',
  deleteAllDone: 'All local data was deleted.',
  deleteAllError: 'Nothing was lost',
  setupMissing: 'Setup not finished',
  audioError: 'couldn\'t be updated',
);

Finder _key(String key) => find.byKey(ValueKey(key));

Finder _switchOf(String key) =>
    find.descendant(of: _key(key), matching: find.byType(Switch));

SwitchListTile _tile(WidgetTester tester, String key) =>
    tester.widget<SwitchListTile>(_key(key));

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      220,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await _reveal(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Widget _profileWithErase() => Consumer(
  builder: (context, ref, _) => Scaffold(
    body: ProfileSettingsScreen(
      onDeleteAllData: ref.read(localDataEraserProvider).eraseAll,
    ),
  ),
);

void main() {
  for (final s in [_tr, _en]) {
    group(s.locale.languageCode, () {
      testWidgets('validates the name and saves a valid one', (tester) async {
        final repository = MemoryProfileRepository(ageGroup: AgeGroup.adult);
        await pumpAccountScreen(
          tester,
          const Scaffold(body: ProfileSettingsScreen()),
          locale: s.locale,
          profile: repository,
        );

        await _tap(tester, find.text(s.nameSave));
        expect(find.text(s.nameEmpty), findsOneWidget);
        expect(repository.user.displayName, isNull);

        await tester.enterText(_key('profile-name'), 'Ada');
        await _tap(tester, find.text(s.nameSave));
        expect(repository.user.displayName, 'Ada');
      });

      testWidgets('revokes only speech analysis', (tester) async {
        final repository = MemoryProfileRepository(
          ageGroup: AgeGroup.adult,
          allowLocalAudio: true,
          allowSpeechAnalysis: true,
        );
        final container = await pumpAccountScreen(
          tester,
          const Scaffold(body: ProfileSettingsScreen()),
          locale: s.locale,
          profile: repository,
        );

        await _reveal(tester, _key('privacy-analysis'));
        expect(
          tester.widget<Switch>(_switchOf('privacy-analysis')).value,
          isTrue,
        );
        await tester.tap(_switchOf('privacy-analysis'));
        await tester.pumpAndSettle();
        expect(container.read(speechAnalysisAllowedProvider), isFalse);
        expect(container.read(localAudioAllowedProvider), isTrue);
        expect(repository.user.speechAnalysisAllowed, isFalse);
        expect(_tile(tester, 'privacy-cloud').onChanged, isNull);
        expect(_tile(tester, 'privacy-usage-logs').onChanged, isNull);
      });

      testWidgets('a failed save keeps the previous permission', (
        tester,
      ) async {
        final repository = MemoryProfileRepository(
          ageGroup: AgeGroup.adult,
          allowLocalAudio: true,
        );
        await pumpAccountScreen(
          tester,
          const Scaffold(body: ProfileSettingsScreen()),
          locale: s.locale,
          profile: repository,
        );

        await _reveal(tester, _key('privacy-local-audio'));
        repository.failNextSave = true;
        await tester.tap(_switchOf('privacy-local-audio'));
        await tester.pumpAndSettle();
        expect(repository.user.localAudioAllowed, isTrue);
        expect(
          tester.widget<Switch>(_switchOf('privacy-local-audio')).value,
          isTrue,
        );
        expect(find.textContaining(s.audioError), findsOneWidget);
      });

      testWidgets('minors see disabled voice controls', (tester) async {
        await pumpAccountScreen(
          tester,
          const Scaffold(body: ProfileSettingsScreen()),
          locale: s.locale,
          profile: MemoryProfileRepository(ageGroup: AgeGroup.minor),
        );

        expect(find.textContaining(s.minorNotice), findsOneWidget);
        await _reveal(tester, _key('privacy-analysis'));
        expect(_tile(tester, 'privacy-analysis').onChanged, isNull);
        expect(_tile(tester, 'privacy-local-audio').onChanged, isNull);
      });

      testWidgets('withdrawal asks first and can be cancelled', (tester) async {
        final repository = MemoryProfileRepository(ageGroup: AgeGroup.adult);
        await pumpAccountScreen(
          tester,
          const Scaffold(body: ProfileSettingsScreen()),
          locale: s.locale,
          profile: repository,
        );

        await _tap(tester, _key('profile-withdraw'));
        expect(find.textContaining(s.withdrawBody), findsOneWidget);
        await tester.tap(find.text(s.cancel));
        await tester.pumpAndSettle();
        expect(repository.user.onboardingCompleted, isTrue);

        await _tap(tester, _key('profile-withdraw'));
        await tester.tap(find.text(s.withdrawConfirm));
        await tester.pumpAndSettle();
        expect(repository.user.onboardingCompleted, isFalse);
        expect(repository.user.id, 'test-guest');
      });

      testWidgets('an unfinished setup offers to open it', (tester) async {
        var opened = false;
        await pumpAccountScreen(
          tester,
          Scaffold(
            body: ProfileSettingsScreen(onOpenOnboarding: () => opened = true),
          ),
          locale: s.locale,
          profile: MemoryProfileRepository(),
        );

        expect(find.text(s.setupMissing), findsOneWidget);
        await tester.tap(find.byType(FilledButton).first);
        expect(opened, isTrue);
      });

      testWidgets('delete-all asks first, then erases every store', (
        tester,
      ) async {
        var extraErased = 0;
        final container = await pumpAccountScreen(
          tester,
          _profileWithErase(),
          locale: s.locale,
          overrides: [
            extraDataErasersProvider.overrideWithValue([
              () async => extraErased++,
            ]),
          ],
        );
        final database = container.read(localDatabaseProvider);
        await tester.runAsync(() => database.write('probe', 'value'));

        await _tap(tester, _key('profile-delete-all'));
        await tester.tap(find.text(s.cancel));
        await tester.pumpAndSettle();
        expect(extraErased, 0);
        expect(await tester.runAsync(() => database.read('probe')), 'value');

        await _tap(tester, _key('profile-delete-all'));
        await tester.runAsync(() async {
          await tester.tap(_key('profile-delete-all-confirm'));
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        await tester.pumpAndSettle();
        expect(extraErased, 1);
        expect(await tester.runAsync(() => database.read('probe')), isNull);
        expect(find.text(s.deleteAllDone), findsOneWidget);
      });

      testWidgets('a failing eraser reports the error and keeps data', (
        tester,
      ) async {
        final container = await pumpAccountScreen(
          tester,
          _profileWithErase(),
          locale: s.locale,
          overrides: [
            extraDataErasersProvider.overrideWithValue([
              () async => throw StateError('disk'),
            ]),
          ],
        );
        final database = container.read(localDatabaseProvider);
        await tester.runAsync(() => database.write('probe', 'value'));

        await _tap(tester, _key('profile-delete-all'));
        await tester.runAsync(() async {
          await tester.tap(_key('profile-delete-all-confirm'));
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        await tester.pumpAndSettle();
        expect(find.textContaining(s.deleteAllError), findsOneWidget);
        expect(await tester.runAsync(() => database.read('probe')), 'value');
        expect(_key('profile-delete-all'), findsOneWidget);
        expect(
          tester.widget<FilledButton>(_key('profile-delete-all')).onPressed,
          isNotNull,
        );
      });
    });
  }

  testWidgets(
    'a rejected photo stays visible and a good one is saved at once',
    (tester) async {
      addTearDown(() => portraitChooser = pickPortraitFromGallery);
      final repository = MemoryProfileRepository(ageGroup: AgeGroup.adult);
      portraitChooser = () async => const PortraitFailed();
      await pumpAccountScreen(
        tester,
        const Scaffold(body: ProfileSettingsScreen()),
        locale: trLocale,
        profile: repository,
      );

      await _tap(tester, _key('profile-portrait-pick'));
      expect(
        find.text('Bu fotoğraf açılamadı. Başka bir görsel dene.'),
        findsOneWidget,
      );
      expect(repository.user.portraitPng, isNull);
      expect(find.byType(Image), findsNothing);

      final png = base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
      );
      repository.failNextSave = true;
      portraitChooser = () async => PortraitReady(png);
      await _tap(tester, _key('profile-portrait-pick'));
      expect(
        find.text('Fotoğraf bu cihaza kaydedilemedi. Yeniden dene.'),
        findsOneWidget,
      );
      expect(repository.user.portraitPng, isNull);
      expect(find.byType(Image), findsNothing);

      repository.failNextSave = false;
      await _tap(tester, _key('profile-portrait-pick'));
      expect(
        find.byKey(const ValueKey('profile-portrait-error')),
        findsNothing,
      );
      expect(repository.user.portraitPng, png);
      expect(find.byType(Image), findsOneWidget);
    },
  );
}
