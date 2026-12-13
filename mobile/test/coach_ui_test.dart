import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/l10n/generated/app_localizations.dart';

import 'support/coach_fakes.dart';

const _locales = [Locale('tr'), Locale('en')];

Future<void> _type(
  WidgetTester tester,
  AppLocalizations l10n,
  String text,
) async {
  await tester.enterText(find.byType(TextField), text);
  await tester.pump();
  await tester.tap(find.byTooltip(l10n.coachSend));
  await tester.pump();
}

Future<void> _openCafe(WidgetTester tester, AppLocalizations l10n) async {
  final card = find.byKey(const ValueKey('coach-scenario-cafe'));
  if (card.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      card,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(card);
  await tester.pumpAndSettle();
  await tester.tap(card);
  await tester.pumpAndSettle();
}

void main() {
  for (final locale in _locales) {
    final l10n = lookupAppLocalizations(locale);

    group('Coach tab (${locale.languageCode})', () {
      testWidgets('lists every scenario and free chat with difficulty', (
        tester,
      ) async {
        await pumpCoach(
          tester,
          const PracticeRoomScreen(),
          locale: locale,
          overrides: coachOverrides(),
        );
        expect(find.text(l10n.coachTabTitle), findsOneWidget);
        expect(find.byKey(const ValueKey('coach-free-chat')), findsOneWidget);
        for (final scenario in RoleplayScenario.values) {
          final card = find.byKey(ValueKey('coach-scenario-${scenario.name}'));
          await tester.ensureVisible(card);
          expect(card, findsOneWidget, reason: scenario.name);
          expect(
            find.descendant(
              of: card,
              matching: find.text(l10n.scenarioTitle(scenario)),
            ),
            findsOneWidget,
          );
        }
        expect(find.text(l10n.coachAiStatusUndecidedTitle), findsOneWidget);
      });

      testWidgets('the first message asks for consent, then uses the AI', (
        tester,
      ) async {
        final repository = FakeCoachRepository();
        final consent = MemoryConsentRepository();
        await pumpCoach(
          tester,
          const PracticeRoomScreen(),
          locale: locale,
          overrides: coachOverrides(repository: repository, consent: consent),
        );
        await _openCafe(tester, l10n);
        expect(
          find.text(l10n.scenarioOpening(RoleplayScenario.cafe)),
          findsOneWidget,
        );
        expect(find.text(l10n.coachSpeakAloudTip), findsOneWidget);

        await _type(tester, l10n, 'A tea, please.');
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachConsentTitle), findsOneWidget);
        expect(repository.requests, isEmpty);

        await tester.tap(find.text(l10n.coachConsentAllow));
        await tester.pumpAndSettle();
        expect(consent.value?.granted, isTrue);
        expect(repository.requests, hasLength(1));
        expect(find.text('Reply 1'), findsOneWidget);
        expect(find.text(l10n.coachSourceGrok), findsOneWidget);
        expect(find.text('A tea, please.'), findsOneWidget);

        await _type(tester, l10n, 'Thanks.');
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachConsentTitle), findsNothing);
        expect(repository.requests, hasLength(2));
      });

      testWidgets(
        'declining sends nothing, is remembered and offers to allow',
        (tester) async {
          final repository = FakeCoachRepository();
          final consent = MemoryConsentRepository();
          await pumpCoach(
            tester,
            const PracticeRoomScreen(),
            locale: locale,
            overrides: coachOverrides(repository: repository, consent: consent),
          );
          await _openCafe(tester, l10n);
          await _type(tester, l10n, 'A tea, please.');
          await tester.pumpAndSettle();
          await tester.tap(find.text(l10n.coachConsentDecline));
          await tester.pumpAndSettle();

          expect(consent.value?.granted, isFalse);
          expect(repository.requests, isEmpty);
          expect(find.text(l10n.coachErrorConsentRequired), findsOneWidget);
          expect(find.text(l10n.coachConsentAllow), findsOneWidget);
          expect(find.text('Reply 1'), findsNothing);

          await tester.tap(find.text(l10n.coachConsentAllow));
          await tester.pumpAndSettle();
          expect(find.text(l10n.coachConsentTitle), findsOneWidget);
          await tester.tap(find.text(l10n.coachConsentAllow).last);
          await tester.pumpAndSettle();
          expect(consent.value?.granted, isTrue);
          expect(repository.requests, hasLength(1));
          expect(find.text('Reply 1'), findsOneWidget);
          expect(find.text(l10n.coachErrorConsentRequired), findsNothing);
        },
      );

      testWidgets('dismissing the sheet sends nothing and remembers nothing', (
        tester,
      ) async {
        final repository = FakeCoachRepository();
        final consent = MemoryConsentRepository();
        await pumpCoach(
          tester,
          const PracticeRoomScreen(),
          locale: locale,
          overrides: coachOverrides(repository: repository, consent: consent),
        );
        await _openCafe(tester, l10n);
        await _type(tester, l10n, 'Hello');
        await tester.pumpAndSettle();
        tester.state<NavigatorState>(find.byType(Navigator)).pop();
        await tester.pumpAndSettle();

        expect(consent.value, isNull);
        expect(repository.requests, isEmpty);
        expect(find.text(l10n.coachErrorConsentRequired), findsOneWidget);
      });

      testWidgets('a cleared database makes the sheet appear again', (
        tester,
      ) async {
        final consent = MemoryConsentRepository(grantedConsent());
        await pumpCoach(
          tester,
          const PracticeRoomScreen(),
          locale: locale,
          overrides: coachOverrides(consent: consent),
        );
        await _openCafe(tester, l10n);
        consent.value = null;
        await _type(tester, l10n, 'Hello');
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachConsentTitle), findsOneWidget);
      });

      testWidgets('consent can be withdrawn from the picker', (tester) async {
        final consent = MemoryConsentRepository(grantedConsent());
        await pumpCoach(
          tester,
          const PracticeRoomScreen(),
          locale: locale,
          overrides: coachOverrides(consent: consent),
        );
        expect(find.text(l10n.coachAiStatusOnTitle), findsOneWidget);
        await tester.tap(find.text(l10n.coachAiManage));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.coachConsentWithdraw));
        await tester.pumpAndSettle();
        expect(consent.value?.granted, isFalse);
        expect(find.text(l10n.coachAiStatusOffTitle), findsOneWidget);
      });

      testWidgets('a consent that cannot be saved explains why', (
        tester,
      ) async {
        final consent = MemoryConsentRepository()..failSave = true;
        await pumpCoach(
          tester,
          const PracticeRoomScreen(),
          locale: locale,
          overrides: coachOverrides(consent: consent),
        );
        await tester.tap(find.text(l10n.coachAiManage));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.coachConsentAllow));
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachConsentSaveFailed), findsOneWidget);
        expect(find.text(l10n.coachConsentAllow), findsOneWidget);
      });

      testWidgets('crisis text shows the 112 card and sends nothing', (
        tester,
      ) async {
        final repository = FakeCoachRepository();
        await pumpCoach(
          tester,
          const PracticeRoomScreen(),
          locale: locale,
          overrides: coachOverrides(repository: repository),
        );
        await tester.tap(find.byKey(const ValueKey('coach-free-chat')));
        await tester.pumpAndSettle();
        await _type(
          tester,
          l10n,
          locale.languageCode == 'tr'
              ? 'Kendimi öldürmek istiyorum'
              : 'I want to kill myself',
        );
        await tester.pumpAndSettle();

        expect(find.text(l10n.coachConsentTitle), findsNothing);
        expect(repository.requests, isEmpty);
        expect(find.text(l10n.coachCrisisCardTitle), findsOneWidget);
        expect(find.text('112'), findsWidgets);
        expect(find.text(l10n.coachCrisisCardBody), findsOneWidget);
      });

      testWidgets('failures offer retry and never a canned reply', (
        tester,
      ) async {
        var calls = 0;
        final repository = FakeCoachRepository((request) {
          calls++;
          if (calls == 1) throw const CoachNetworkException();
          if (calls == 2) {
            throw const CoachRateLimitedException(Duration(seconds: 9));
          }
          return CoachReply(text: 'Welcome back', source: CoachSource.grok);
        });
        await pumpCoach(
          tester,
          const PracticeRoomScreen(),
          locale: locale,
          overrides: coachOverrides(
            repository: repository,
            consent: MemoryConsentRepository(grantedConsent()),
          ),
        );
        await _openCafe(tester, l10n);
        await _type(tester, l10n, 'Hello');
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachErrorNetwork), findsOneWidget);

        await tester.tap(find.text(l10n.commonRetry));
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachErrorRateLimited(9)), findsOneWidget);

        await tester.tap(find.text(l10n.commonRetry));
        await tester.pumpAndSettle();
        expect(find.text('Welcome back'), findsOneWidget);
        expect(find.text(l10n.coachErrorNetwork), findsNothing);
      });

      testWidgets('an unavailable AI says so instead of faking a reply', (
        tester,
      ) async {
        final repository = FakeCoachRepository(
          (_) => throw const CoachUnavailableException(),
        );
        await pumpCoach(
          tester,
          const PracticeRoomScreen(),
          locale: locale,
          overrides: coachOverrides(
            repository: repository,
            consent: MemoryConsentRepository(grantedConsent()),
          ),
        );
        await _openCafe(tester, l10n);
        await _type(tester, l10n, 'Hello');
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachErrorUnavailable), findsOneWidget);
        expect(find.text(l10n.commonRetry), findsOneWidget);
        expect(find.text(l10n.coachSourceGrok), findsNothing);
      });

      testWidgets('clearing asks first and restarts from the opening', (
        tester,
      ) async {
        await pumpCoach(
          tester,
          const PracticeRoomScreen(),
          locale: locale,
          overrides: coachOverrides(
            consent: MemoryConsentRepository(grantedConsent()),
          ),
        );
        await _openCafe(tester, l10n);
        await _type(tester, l10n, 'Hello');
        await tester.pumpAndSettle();
        expect(find.text('Reply 1'), findsOneWidget);

        await tester.tap(find.byTooltip(l10n.coachMenu));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.coachClear));
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachClearTitle), findsOneWidget);
        await tester.tap(find.text(l10n.commonCancel));
        await tester.pumpAndSettle();
        expect(find.text('Reply 1'), findsOneWidget);

        await tester.tap(find.byTooltip(l10n.coachMenu));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.coachClear));
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(FilledButton, l10n.coachClear));
        await tester.pumpAndSettle();
        expect(find.text('Reply 1'), findsNothing);
        expect(
          find.text(l10n.scenarioOpening(RoleplayScenario.cafe)),
          findsOneWidget,
        );
      });

      testWidgets('finishing saves the session time; leaving early does not', (
        tester,
      ) async {
        final progress = MemoryProgressRepository();
        await pumpCoach(
          tester,
          const PracticeRoomScreen(),
          locale: locale,
          overrides: coachOverrides(
            progress: progress,
            consent: MemoryConsentRepository(grantedConsent()),
          ),
        );
        await _openCafe(tester, l10n);
        await tester.tap(find.byTooltip(l10n.coachBack));
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachTabTitle), findsOneWidget);
        expect(progress.entries, isEmpty);

        await _openCafe(tester, l10n);
        await _type(tester, l10n, 'Hello');
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(l10n.coachBack));
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachFinishTitle), findsOneWidget);
        await tester.tap(find.text(l10n.coachKeepGoing));
        await tester.pumpAndSettle();
        expect(find.byType(TextField), findsOneWidget);

        await tester.tap(find.byTooltip(l10n.coachBack));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.coachFinishSave));
        await tester.pumpAndSettle();
        expect(progress.entries, hasLength(1));
        expect(progress.entries.single.activityId, 'cafe');
        expect(find.text(l10n.coachSessionSaved), findsOneWidget);
        expect(find.text(l10n.coachTabTitle), findsOneWidget);
      });

      testWidgets('a failed save keeps the conversation open', (tester) async {
        final progress = MemoryProgressRepository()..failAdd = true;
        await pumpCoach(
          tester,
          const PracticeRoomScreen(),
          locale: locale,
          overrides: coachOverrides(
            progress: progress,
            consent: MemoryConsentRepository(grantedConsent()),
          ),
        );
        await _openCafe(tester, l10n);
        await _type(tester, l10n, 'Hello');
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(l10n.coachBack));
        await tester.pumpAndSettle();
        await tester.tap(find.text(l10n.coachFinishSave));
        await tester.pumpAndSettle();
        expect(find.text(l10n.coachSessionSaveFailed), findsOneWidget);
        expect(find.byType(TextField), findsOneWidget);
      });

      testWidgets('fits a 360 px screen at 1.3x text without overflow', (
        tester,
      ) async {
        await pumpCoach(
          tester,
          const PracticeRoomScreen(),
          locale: locale,
          textScale: 1.3,
          overrides: coachOverrides(
            consent: MemoryConsentRepository(grantedConsent()),
          ),
        );
        expect(tester.takeException(), isNull);
        await _openCafe(tester, l10n);
        await _type(tester, l10n, 'Hello, I would like a tea and a sandwich.');
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip(l10n.coachMenu));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    });
  }
}
