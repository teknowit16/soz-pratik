import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show CheckboxListTile, FilledButton, Scaffold, SwitchListTile;
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/auth/auth.dart';
import 'package:soz_pratik/features/profile/profile.dart';

import 'support/account_harness.dart';

Finder get _continue => find.byKey(const ValueKey('onboarding-continue'));

Future<void> _next(WidgetTester tester) async {
  await tester.ensureVisible(_continue);
  await tester.tap(_continue);
  await tester.pumpAndSettle();
}

Future<void> _reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      120,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
}

Future<void> _tapKey(WidgetTester tester, String key) async {
  final finder = find.byKey(ValueKey(key));
  await _reveal(tester, finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

bool _enabled(WidgetTester tester) =>
    tester.widget<FilledButton>(_continue).onPressed != null;

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(Scaffold).first));

void main() {
  for (final locale in [trLocale, enLocale]) {
    group('onboarding (${locale.languageCode})', () {
      testWidgets('full adult flow saves profile, target and consent', (
        tester,
      ) async {
        final profile = MemoryProfileRepository();
        final progress = MemoryProgressRepository();
        var done = false;
        await pumpAccountScreen(
          tester,
          OnboardingScreen(onDone: () => done = true),
          locale: locale,
          profile: profile,
          progress: progress,
        );
        final l10n = _l10n(tester);

        expect(find.text(l10n.onboardingWelcomeTitle), findsOneWidget);
        expect(
          find.text(l10n.onboardingWelcomeNotTherapyTitle),
          findsOneWidget,
        );
        expect(find.byKey(const ValueKey('onboarding-back')), findsNothing);
        await _next(tester);

        expect(find.text(l10n.onboardingLanguageTitle), findsOneWidget);
        await _next(tester);

        expect(find.text(l10n.onboardingAgeTitle), findsOneWidget);
        expect(_enabled(tester), isFalse);
        await _tapKey(tester, 'onboarding-age-adult');
        expect(_enabled(tester), isTrue);
        await _next(tester);

        expect(find.text(l10n.onboardingGoalTitle), findsOneWidget);
        expect(_enabled(tester), isFalse);
        await _tapKey(tester, 'onboarding-goal-work');
        await _next(tester);

        expect(find.text(l10n.onboardingPrivacyTitle), findsOneWidget);
        expect(_enabled(tester), isFalse);
        expect(find.text(l10n.onboardingConsentRequired), findsOneWidget);
        await _tapKey(tester, 'onboarding-local-profile-consent');
        expect(_enabled(tester), isTrue);
        await _tapKey(tester, 'privacy-local-audio');
        await _next(tester);

        expect(find.text(l10n.onboardingTargetTitle), findsOneWidget);
        expect(find.text(l10n.progressTargetRecommended), findsOneWidget);
        await _tapKey(tester, 'weekly-target-90');
        await _next(tester);
        expect(find.text(l10n.onboardingPortraitTitle), findsOneWidget);
        expect(find.text(l10n.onboardingPortraitSkip), findsOneWidget);
        if (locale == trLocale) {
          await _reveal(
            tester,
            find.byKey(const ValueKey('onboarding-portrait-name')),
          );
          await tester.enterText(
            find.byKey(const ValueKey('onboarding-portrait-name')),
            'Ada',
          );
          await tester.enterText(
            find.byKey(const ValueKey('onboarding-birth-date')),
            '18.12.1992',
          );
          await tester.pump();
          expect(_enabled(tester), isTrue);
          await _next(tester);
        } else {
          await _tapKey(tester, 'onboarding-portrait-skip');
        }
        expect(find.text(l10n.intakeOnboardingTitle), findsOneWidget);
        expect(find.text(l10n.intakeOnboardingLater), findsOneWidget);
        await _next(tester);

        expect(done, isTrue);
        expect(profile.user.onboardingCompleted, isTrue);
        expect(profile.user.ageGroup, AgeGroup.adult);
        expect(profile.user.goal, PracticeGoal.work);
        expect(profile.user.localAudioAllowed, isTrue);
        expect(profile.user.speechAnalysisAllowed, isFalse);
        expect(progress.progress.weeklyTarget, 90);
        if (locale == trLocale) {
          expect(profile.user.displayName, 'Ada');
          expect(profile.user.birthDate, DateTime(1992, 12, 18));
          expect(
            profile.user.ageYears,
            ageInYears(DateTime(1992, 12, 18), DateTime.now()),
          );
        } else {
          expect(profile.user.displayName, isNull);
          expect(profile.user.birthDate, isNull);
          expect(profile.user.ageYears, isNull);
        }
      });

      testWidgets('back keeps answers and the consent gate is enforced', (
        tester,
      ) async {
        final profile = MemoryProfileRepository();
        await pumpAccountScreen(
          tester,
          OnboardingScreen(onDone: () {}),
          locale: locale,
          profile: profile,
        );
        final l10n = _l10n(tester);
        await _next(tester);
        await _next(tester);
        await _tapKey(tester, 'onboarding-age-adult');
        await _next(tester);
        await _tapKey(tester, 'onboarding-goal-phone');
        await _next(tester);
        expect(find.text(l10n.onboardingPrivacyTitle), findsOneWidget);

        await _tapKey(tester, 'onboarding-back');
        expect(find.text(l10n.onboardingGoalTitle), findsOneWidget);
        expect(_enabled(tester), isTrue, reason: 'goal is still selected');
        await _tapKey(tester, 'onboarding-back');
        await _tapKey(tester, 'onboarding-back');
        expect(find.text(l10n.onboardingLanguageTitle), findsOneWidget);
        expect(profile.user.onboardingCompleted, isFalse, reason: 'unsaved');
      });

      testWidgets('minor can continue with voice features disabled', (
        tester,
      ) async {
        final profile = MemoryProfileRepository();
        await pumpAccountScreen(
          tester,
          OnboardingScreen(onDone: () {}),
          locale: locale,
          profile: profile,
        );
        final l10n = _l10n(tester);
        await _next(tester);
        await _next(tester);
        expect(
          find.byKey(const ValueKey('onboarding-minor-notice')),
          findsNothing,
        );
        await _tapKey(tester, 'onboarding-age-minor');
        expect(find.text(l10n.onboardingAgeMinorNotice), findsOneWidget);
        await _next(tester);
        await _tapKey(tester, 'onboarding-goal-daily');
        await _next(tester);

        expect(find.text(l10n.profileMinorNotice), findsOneWidget);
        final audio = find.byKey(const ValueKey('privacy-local-audio'));
        await tester.ensureVisible(audio);
        expect(tester.widget<SwitchListTile>(audio).onChanged, isNull);
        await _tapKey(tester, 'onboarding-local-profile-consent');
        await _next(tester);
        await _next(tester);
        await _next(tester);
        await _next(tester);

        expect(profile.user.onboardingCompleted, isTrue);
        expect(profile.user.ageGroup, AgeGroup.minor);
        expect(profile.user.localAudioAllowed, isFalse);
        expect(profile.user.speechAnalysisAllowed, isFalse);
      });

      testWidgets('a failed save shows an error and can be retried', (
        tester,
      ) async {
        final profile = MemoryProfileRepository();
        var done = false;
        await pumpAccountScreen(
          tester,
          OnboardingScreen(onDone: () => done = true),
          locale: locale,
          profile: profile,
        );
        final l10n = _l10n(tester);
        await _next(tester);
        await _next(tester);
        await _tapKey(tester, 'onboarding-age-adult');
        await _next(tester);
        await _tapKey(tester, 'onboarding-goal-daily');
        await _next(tester);
        await _tapKey(tester, 'onboarding-local-profile-consent');
        await _next(tester);
        await _next(tester);
        await _next(tester);

        profile.failNextSave = true;
        await _next(tester);
        expect(find.text(l10n.onboardingSaveError), findsOneWidget);
        expect(done, isFalse);
        expect(profile.user.onboardingCompleted, isFalse);

        await _next(tester);
        expect(done, isTrue);
        expect(profile.user.onboardingCompleted, isTrue);
        expect(find.text(l10n.onboardingSaveError), findsNothing);
      });
    });
  }

  testWidgets('choosing a language applies immediately', (tester) async {
    await pumpAccountScreen(tester, OnboardingScreen(onDone: () {}));
    await _next(tester);
    expect(find.text('Hangi dilde devam edelim?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('onboarding-lang-en')));
    await settleReal(tester);
    expect(find.text('Which language should we use?'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('onboarding-lang-tr')));
    await settleReal(tester);
    expect(find.text('Hangi dilde devam edelim?'), findsOneWidget);
  });

  testWidgets('redoing onboarding prefills saved answers', (tester) async {
    final profile = MemoryProfileRepository(
      ageGroup: AgeGroup.adult,
      goal: PracticeGoal.phone,
      allowLocalAudio: true,
    );
    var done = false;
    await pumpAccountScreen(
      tester,
      OnboardingScreen(onDone: () => done = true),
      profile: profile,
    );
    await _next(tester);
    await _next(tester);
    await _next(tester);
    await _next(tester);
    final consent = find.byKey(
      const ValueKey('onboarding-local-profile-consent'),
    );
    await _reveal(tester, consent);
    expect(tester.widget<CheckboxListTile>(consent).value, isTrue);
    await _next(tester);
    await _tapKey(tester, 'weekly-target-30');
    await _next(tester);
    await _next(tester);
    expect(find.text('Tercihleri kaydet'), findsOneWidget);
    await _next(tester);
    expect(done, isTrue);
    expect(profile.user.goal, PracticeGoal.phone);
    expect(profile.user.localAudioAllowed, isTrue);
  });

  testWidgets('layout survives 1.3x text on a 360 px wide phone', (
    tester,
  ) async {
    await pumpAccountScreen(
      tester,
      OnboardingScreen(onDone: () {}),
      size: const Size(360, 640),
      textScale: 1.3,
      profile: MemoryProfileRepository(),
    );
    for (var i = 0; i < 2; i++) {
      await _next(tester);
    }
    await _tapKey(tester, 'onboarding-age-minor');
    await _next(tester);
    await _tapKey(tester, 'onboarding-goal-work');
    await _next(tester);
    final consent = find.byKey(
      const ValueKey('onboarding-local-profile-consent'),
    );
    await _reveal(tester, consent);
    expect(consent, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('FirstRunGate', () {
    testWidgets('blocks the child until onboarding completes', (tester) async {
      final profile = MemoryProfileRepository();
      await pumpAccountScreen(
        tester,
        const FirstRunGate(child: Scaffold(body: Text('child-home'))),
        profile: profile,
      );
      expect(find.text('child-home'), findsNothing);
      await _next(tester);
      await _next(tester);
      await _tapKey(tester, 'onboarding-age-adult');
      await _next(tester);
      await _tapKey(tester, 'onboarding-goal-daily');
      await _next(tester);
      await _tapKey(tester, 'onboarding-local-profile-consent');
      await _next(tester);
      await _next(tester);
      await _next(tester);
      await _next(tester);
      expect(find.text('child-home'), findsOneWidget);
    });

    testWidgets('shows the child straight away for a completed profile', (
      tester,
    ) async {
      await pumpAccountScreen(
        tester,
        const FirstRunGate(child: Scaffold(body: Text('child-home'))),
      );
      expect(find.text('child-home'), findsOneWidget);
    });

    testWidgets('withdrawing consent returns to onboarding', (tester) async {
      final container = await pumpAccountScreen(
        tester,
        const FirstRunGate(child: Scaffold(body: Text('child-home'))),
      );
      await container
          .read(profileStateProvider.notifier)
          .withdrawProfileConsent();
      await tester.pumpAndSettle();
      expect(find.text('child-home'), findsNothing);
      expect(find.text("söz.'e hoş geldin"), findsOneWidget);
    });

    testWidgets('a profile that cannot be read can be retried', (tester) async {
      final profile = _FlakyProfileRepository();
      await pumpAccountScreen(
        tester,
        const FirstRunGate(child: Scaffold(body: Text('child-home'))),
        profile: profile,
        preload: false,
      );
      expect(find.text('Profilin açılamadı'), findsOneWidget);
      await tester.tap(find.text('Tekrar dene'));
      await tester.pumpAndSettle();
      expect(find.text('child-home'), findsOneWidget);
    });
  });
}

class _FlakyProfileRepository extends MemoryProfileRepository {
  _FlakyProfileRepository() : super(ageGroup: AgeGroup.adult);

  bool _failed = false;

  @override
  Future<UserModel> loadOrCreateGuest() async {
    if (!_failed) {
      _failed = true;
      throw StateError('Test storage failure');
    }
    return super.loadOrCreateGuest();
  }
}
