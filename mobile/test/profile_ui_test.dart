import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/auth/auth.dart';
import 'package:soz_pratik/features/profile/profile.dart';

void main() {
  testWidgets('guest can finish without optional permissions', (tester) async {
    final repository = _MemoryProfileRepository();
    var finished = false;
    await _pump(
      tester,
      repository,
      GuestOnboardingScreen(onDone: () => finished = true),
    );

    expect(find.byType(TextFormField), findsNothing);
    final continueButton = find.byKey(const ValueKey('onboarding-continue'));
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);
    await tester.tap(find.text('18 yaş ve üzeri'));
    await tester.pumpAndSettle();
    await tester.tap(continueButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Günlük sohbet'));
    await tester.pumpAndSettle();
    await tester.tap(continueButton);
    await tester.pumpAndSettle();
    expect(find.text('Verilerin, senin kararın.'), findsOneWidget);

    final policy = find.text('KVKK ve gizlilik metnini oku');
    await tester.tap(policy);
    await tester.pumpAndSettle();
    expect(find.text('KVKK ve gizlilik'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Kapat'),
      180,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.tap(find.text('Kapat'));
    await tester.pumpAndSettle();

    final analysis = find.byKey(const ValueKey('privacy-analysis'));
    final localAudio = find.byKey(const ValueKey('privacy-local-audio'));
    expect(tester.widget<SwitchListTile>(analysis).value, isFalse);
    expect(tester.widget<SwitchListTile>(localAudio).value, isFalse);
    expect(tester.widget<FilledButton>(continueButton).onPressed, isNull);

    await tester.tap(
      find.byKey(const ValueKey('onboarding-local-profile-consent')),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(continueButton);
    await tester.tap(continueButton);
    await tester.pumpAndSettle();
    expect(finished, isTrue);
    expect(repository.user.onboardingCompleted, isTrue);
    expect(repository.user.speechAnalysisAllowed, isFalse);
    expect(repository.user.localAudioAllowed, isFalse);
  });

  testWidgets('completed onboarding opens for editing with saved permissions', (
    tester,
  ) async {
    final repository = _MemoryProfileRepository(
      ageGroup: AgeGroup.adult,
      allowLocalAudio: true,
    );
    var saved = false;
    await _pump(
      tester,
      repository,
      GuestOnboardingScreen(onDone: () => saved = true),
    );
    expect(find.text('Başlangıç tercihleri'), findsOneWidget);
    final next = find.byKey(const ValueKey('onboarding-continue'));
    await tester.tap(next);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Telefon görüşmesi'));
    await tester.pumpAndSettle();
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('Tercihleri kaydet'), findsOneWidget);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(saved, isTrue);
    expect(repository.user.goal, PracticeGoal.phone);
    expect(repository.user.localAudioAllowed, isTrue);
    expect(repository.user.speechAnalysisAllowed, isFalse);
  });

  testWidgets('profile validates name and can revoke just speech analysis', (
    tester,
  ) async {
    final repository = _MemoryProfileRepository(
      ageGroup: AgeGroup.adult,
      allowLocalAudio: true,
      allowSpeechAnalysis: true,
    );
    final container = await _pump(
      tester,
      repository,
      const Scaffold(body: ProfileSettingsScreen()),
    );

    final save = find.text('Adı kaydet');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Bir ad ya da takma ad yaz.'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('profile-name')), 'Ada');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(repository.user.displayName, 'Ada');

    final analysis = find.byKey(const ValueKey('privacy-analysis'));
    await tester.ensureVisible(analysis);
    await tester.pumpAndSettle();
    await tester.tap(analysis);
    await tester.pumpAndSettle();
    expect(container.read(speechAnalysisAllowedProvider), isFalse);
    expect(container.read(localAudioAllowedProvider), isTrue);
    expect(
      tester
          .widget<SwitchListTile>(find.byKey(const ValueKey('privacy-cloud')))
          .onChanged,
      isNull,
    );
  });

  testWidgets('minor sees disabled controls and can use written practices', (
    tester,
  ) async {
    final repository = _MemoryProfileRepository(ageGroup: AgeGroup.minor);
    await _pump(
      tester,
      repository,
      const Scaffold(body: ProfileSettingsScreen()),
    );

    expect(
      find.textContaining('Yazılı provaları kullanabilirsin.'),
      findsOneWidget,
    );
    final analysis = find.byKey(const ValueKey('privacy-analysis'));
    final audio = find.byKey(const ValueKey('privacy-local-audio'));
    expect(tester.widget<SwitchListTile>(analysis).onChanged, isNull);
    expect(tester.widget<SwitchListTile>(audio).onChanged, isNull);
  });

  testWidgets('profile withdrawal asks before clearing profile', (
    tester,
  ) async {
    final repository = _MemoryProfileRepository(ageGroup: AgeGroup.adult);
    await _pump(
      tester,
      repository,
      const Scaffold(body: ProfileSettingsScreen()),
    );
    final withdrawal = find.text('Profil onayını geri al');
    await tester.scrollUntilVisible(
      withdrawal,
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<SwitchListTile>(
            find.byKey(const ValueKey('privacy-usage-logs')),
          )
          .onChanged,
      isNull,
    );
    await tester.tap(withdrawal);
    await tester.pumpAndSettle();
    expect(find.textContaining('Mevcut ses kayıtların kalır'), findsOneWidget);
    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(repository.user.onboardingCompleted, isTrue);
    await tester.tap(withdrawal);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Onayı geri al'));
    await tester.pumpAndSettle();
    expect(repository.user.onboardingCompleted, isFalse);
    expect(repository.user.id, 'test-guest');
  });
}

Future<ProviderContainer> _pump(
  WidgetTester tester,
  ProfileRepository repository,
  Widget home,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  final container = ProviderContainer.test(
    overrides: [profileRepositoryProvider.overrideWithValue(repository)],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: sozTheme(), home: home),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

class _MemoryProfileRepository implements ProfileRepository {
  _MemoryProfileRepository({
    AgeGroup? ageGroup,
    bool allowLocalAudio = false,
    bool allowSpeechAnalysis = false,
  }) : user = UserModel(
         id: 'test-guest',
         ageGroup: ageGroup,
         goal: ageGroup == null ? null : PracticeGoal.daily,
         consent: PrivacyConsent([
           if (ageGroup != null)
             for (final (kind, accepted) in [
               (ConsentKind.localProfile, true),
               (ConsentKind.localAudio, allowLocalAudio),
               (ConsentKind.speechAnalysis, allowSpeechAnalysis),
             ])
               ConsentDecision(
                 kind: kind,
                 accepted: accepted,
                 recordedAt: DateTime.utc(2026),
               ),
         ]),
       );

  UserModel user;

  @override
  Future<UserModel> loadOrCreateGuest() async => user;

  @override
  Future<void> save(UserModel user) async => this.user = user;
}
