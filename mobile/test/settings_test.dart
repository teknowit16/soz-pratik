import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/auth/auth.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/settings/settings.dart';
import 'package:soz_pratik/routes/recordings_screen.dart';

import 'support/account_harness.dart';

class _FakeLauncher implements ExternalLinkLauncher {
  _FakeLauncher({this.succeeds = true});

  final bool succeeds;
  final opened = <Uri>[];

  @override
  Future<bool> open(Uri url) async {
    opened.add(url);
    return succeeds;
  }
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _openFromSettings(WidgetTester tester, String key) async {
  final tile = _key(key);
  await tester.scrollUntilVisible(
    tile,
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(tile);
  await tester.pumpAndSettle();
  await tester.tap(tile);
  await tester.pumpAndSettle();
}

Future<ProviderContainer> _pumpSettings(
  WidgetTester tester,
  Locale locale, {
  List<Override> overrides = const [],
  Size size = const Size(390, 844),
  double textScale = 1,
}) => pumpAccountScreen(
  tester,
  const Scaffold(body: SettingsScreen()),
  locale: locale,
  overrides: overrides,
  size: size,
  textScale: textScale,
);

void main() {
  group('isSafeExternalUrl', () {
    test('accepts plain https links only', () {
      expect(isSafeExternalUrl(Uri.parse('https://example.org/a?b=1')), isTrue);
      expect(isSafeExternalUrl(Uri.parse('http://example.org')), isFalse);
      expect(isSafeExternalUrl(Uri.parse('javascript:alert(1)')), isFalse);
      expect(isSafeExternalUrl(Uri.parse('file:///etc/passwd')), isFalse);
      expect(isSafeExternalUrl(Uri.parse('https:///no-host')), isFalse);
      expect(
        isSafeExternalUrl(Uri.parse('https://user:pw@example.org')),
        isFalse,
      );
      expect(isSafeExternalUrl(Uri.parse('/relative/path')), isFalse);
    });

    test(
      'the system launcher refuses unsafe links without launching',
      () async {
        expect(
          await const SystemLinkLauncher().open(Uri.parse('http://x.org')),
          isFalse,
        );
      },
    );
  });

  group('LocalDataEraser', () {
    test(
      'runs file erasers first, clears documents last, then notifies',
      () async {
        final log = <String>[];
        final eraser = LocalDataEraser(
          erasers: [
            () async => log.add('sessions'),
            () async => log.add('takes'),
          ],
          clearDocuments: () async => log.add('documents'),
          onErased: () => log.add('notified'),
        );
        await eraser.eraseAll();
        expect(log, ['sessions', 'takes', 'documents', 'notified']);
      },
    );

    test(
      'a failing eraser keeps the documents so the user can retry',
      () async {
        final log = <String>[];
        var fail = true;
        final eraser = LocalDataEraser(
          erasers: [
            () async {
              if (fail) throw StateError('disk');
              log.add('takes');
            },
          ],
          clearDocuments: () async => log.add('documents'),
          onErased: () => log.add('notified'),
        );
        await expectLater(eraser.eraseAll(), throwsStateError);
        expect(log, isEmpty);
        fail = false;
        await eraser.eraseAll();
        expect(log, ['takes', 'documents', 'notified']);
      },
    );
  });

  for (final locale in [trLocale, enLocale]) {
    final l10n = lookupAppLocalizations(locale);
    group(locale.languageCode, () {
      testWidgets('lists every area and the app version', (tester) async {
        await _pumpSettings(tester, locale);
        expect(find.text(l10n.settingsTitle), findsOneWidget);
        for (final key in [
          'settings-language',
          'settings-share',
          'settings-coach-code',
          'weekly-target-tile',
          'settings-profile',
          'settings-recordings',
          'settings-redo',
          'settings-intake',
          'settings-sources',
          'settings-safety',
        ]) {
          await tester.scrollUntilVisible(
            _key(key),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          expect(_key(key), findsOneWidget, reason: key);
        }
        final version = find.text(l10n.settingsAboutVersion(appVersion));
        await tester.scrollUntilVisible(
          version,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(version, findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('the share button opens the access page', (tester) async {
        final launcher = _FakeLauncher();
        await _pumpSettings(
          tester,
          locale,
          overrides: [externalLinkLauncherProvider.overrideWithValue(launcher)],
        );
        await tester.tap(_key('settings-share-open'));
        await tester.pumpAndSettle();
        expect(
          launcher.opened.single.toString(),
          'https://cursor.com/dashboard/apps/soz-pratik.apps.grok.bot',
        );
      });

      testWidgets('switching the language relabels the screen at once', (
        tester,
      ) async {
        await _pumpSettings(tester, locale);
        final other = locale == trLocale ? enLocale : trLocale;
        final otherL10n = lookupAppLocalizations(other);
        final label = locale == trLocale
            ? l10n.commonLanguageEnglish
            : l10n.commonLanguageTurkish;
        await tester.tap(
          find.descendant(
            of: _key('settings-language'),
            matching: find.text(label),
          ),
        );
        await settleReal(tester);
        expect(find.text(otherL10n.settingsTitle), findsOneWidget);
        expect(find.text(l10n.settingsTitle), findsNothing);
      });

      testWidgets('profile page opens and redo restarts onboarding', (
        tester,
      ) async {
        await _pumpSettings(tester, locale);
        await _openFromSettings(tester, 'settings-profile');
        expect(find.text(l10n.profileTitle), findsWidgets);
        expect(
          _key('profile-delete-all'),
          findsNothing,
          reason: 'delete-all sits below the fold',
        );
        Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
        await tester.pumpAndSettle();

        await _openFromSettings(tester, 'settings-redo');
        expect(find.byType(OnboardingScreen), findsOneWidget);
      });

      testWidgets('recordings page opens', (tester) async {
        await _pumpSettings(tester, locale);
        await _openFromSettings(tester, 'settings-recordings');
        expect(find.byType(RecordingsScreen), findsOneWidget);
      });

      testWidgets('licenses page opens', (tester) async {
        await _pumpSettings(tester, locale);
        await _openFromSettings(tester, 'settings-licenses');
        expect(find.byType(LicensePage), findsOneWidget);
      });

      testWidgets('the safety page says söz. is not therapy and gives 112', (
        tester,
      ) async {
        await _pumpSettings(tester, locale);
        await _openFromSettings(tester, 'settings-safety');
        expect(find.text(l10n.settingsSafetyTitle), findsWidgets);
        expect(_key('safety-not-therapy'), findsOneWidget);
        await tester.scrollUntilVisible(
          _key('safety-crisis'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.textContaining('112'), findsOneWidget);
      });

      testWidgets('delete-all from the profile page erases local data', (
        tester,
      ) async {
        var extra = 0;
        final container = await _pumpSettings(
          tester,
          locale,
          overrides: [
            extraDataErasersProvider.overrideWithValue([() async => extra++]),
          ],
        );
        final database = container.read(localDatabaseProvider);
        await tester.runAsync(() => database.write('probe', 'value'));

        await _openFromSettings(tester, 'settings-profile');
        await tester.scrollUntilVisible(
          _key('profile-delete-all'),
          300,
          scrollable: find
              .descendant(
                of: find.byType(ProfileSettingsScreen),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.ensureVisible(_key('profile-delete-all'));
        await tester.pumpAndSettle();
        await tester.tap(_key('profile-delete-all'));
        await tester.pumpAndSettle();
        expect(find.text(l10n.profileDeleteAllConfirmTitle), findsOneWidget);
        expect(extra, 0, reason: 'nothing is erased before confirmation');
        await tester.runAsync(() async {
          await tester.tap(_key('profile-delete-all-confirm'));
          await Future<void>.delayed(const Duration(milliseconds: 100));
        });
        await tester.pumpAndSettle();
        expect(extra, 1);
        expect(await tester.runAsync(() => database.read('probe')), isNull);
      });

      testWidgets('fits 360 px at 1.3x text', (tester) async {
        await _pumpSettings(
          tester,
          locale,
          size: const Size(360, 740),
          textScale: 1.3,
        );
        await tester.drag(
          find.byType(Scrollable).first,
          const Offset(0, -3000),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    });
  }

  for (final locale in [trLocale, enLocale]) {
    final l10n = lookupAppLocalizations(locale);
    group('sources ${locale.languageCode}', () {
      Future<_FakeLauncher> pumpSources(
        WidgetTester tester, {
        bool succeeds = true,
        double textScale = 1,
        Size size = const Size(390, 844),
      }) async {
        final launcher = _FakeLauncher(succeeds: succeeds);
        await pumpAccountScreen(
          tester,
          const SourcesScreen(),
          locale: locale,
          size: size,
          textScale: textScale,
          overrides: [externalLinkLauncherProvider.overrideWithValue(launcher)],
        );
        return launcher;
      }

      testWidgets('explains the method and lists the sources', (tester) async {
        await pumpSources(tester);
        expect(find.text(l10n.settingsSourcesTitle), findsOneWidget);
        expect(_key('sources-method'), findsOneWidget);
        await tester.scrollUntilVisible(
          _key('source-src'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(_key('source-src'), findsOneWidget);
      });

      testWidgets('opening a source hands its https link to the launcher', (
        tester,
      ) async {
        final launcher = await pumpSources(tester);
        await tester.scrollUntilVisible(
          _key('source-open-src'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(_key('source-open-src'));
        await tester.pumpAndSettle();
        expect(launcher.opened, [Uri.parse('https://example.org/source')]);
        expect(find.text(l10n.settingsSourceOpenError), findsNothing);
      });

      testWidgets('a link that cannot be opened is reported', (tester) async {
        await pumpSources(tester, succeeds: false);
        await tester.scrollUntilVisible(
          _key('source-open-src'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(_key('source-open-src'));
        await tester.pumpAndSettle();
        expect(find.text(l10n.settingsSourceOpenError), findsOneWidget);
      });

      testWidgets('the open action is at least 48 px tall and fits 1.3x text', (
        tester,
      ) async {
        await pumpSources(tester, textScale: 1.3, size: const Size(360, 740));
        await tester.scrollUntilVisible(
          _key('source-open-src'),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          tester.getSize(_key('source-open-src')).height,
          greaterThanOrEqualTo(48),
        );
        expect(tester.takeException(), isNull);
      });
    });
  }
}
