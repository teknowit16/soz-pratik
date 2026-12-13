import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/data/local_database.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/features/progress/progress.dart';
import 'package:soz_pratik/l10n/generated/app_localizations.dart';

import 'support/account_harness.dart';
import 'support/coach_fakes.dart';

SessionReview _review(
  String summary, {
  List<String> next = const ['Try one line.'],
}) => SessionReview(
  createdAt: DateTime.utc(2026, 12, 14, 12),
  summary: summary,
  strengths: const ['You stayed with it.'],
  techniquesNoticed: const ['easyOnset'],
  nextSteps: next,
  suggestedLevels: const [6],
);

void main() {
  test('reviews are stored newest first and capped at 50', () async {
    final database = LocalDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final repository = LocalSessionReviewRepository(database);
    expect(await repository.load(), isEmpty);

    final many = [for (var i = 0; i < 60; i++) _review('Note $i')];
    final saved = await repository.save(many);
    expect(saved, hasLength(50));
    expect(saved.first.summary, 'Note 0');
    expect((await repository.load()).first.summary, 'Note 0');

    await database.write(LocalSessionReviewRepository.key, '{');
    expect(await repository.load(), isEmpty);
    await database.clear();
    expect(await repository.load(), isEmpty);
  });

  test('a server review without a timestamp is accepted', () {
    final review = SessionReview.tryParse(
      jsonEncode({
        'summary': 'You ordered the tea.',
        'strengths': ['You said the real item.'],
        'techniquesNoticed': ['easyOnset'],
        'nextSteps': ['Try the same line once more.'],
        'suggestedLevels': [6],
      }),
    );
    expect(review?.summary, 'You ordered the tea.');
    expect(SessionReview.tryParse('{"summary":"","strengths":[]}'), isNull);
    expect(
      SessionReview.tryParse(
        jsonEncode({
          'summary': 'Ok',
          'strengths': [],
          'techniquesNoticed': ['not-real'],
          'nextSteps': [],
          'suggestedLevels': [],
        }),
      ),
      isNull,
    );
  });

  test('the third turn stores one session note', () async {
    final repository = FakeCoachRepository();
    final reviews = MemorySessionReviewRepository();
    final container = ProviderContainer.test(
      overrides: coachOverrides(
        repository: repository,
        consent: MemoryConsentRepository(grantedConsent()),
        reviews: reviews,
      ),
    );
    addTearDown(container.dispose);
    const config = ChatConfig(
      locale: 'en',
      mode: CoachMode.freeChat,
      opening: 'Hello',
    );
    container.listen(chatControllerProvider(config), (_, _) {});
    final controller = container.read(chatControllerProvider(config).notifier);
    await controller.send('One');
    await controller.send('Two');
    expect(repository.reviews, isEmpty);
    await controller.send('Three');
    await pumpEventQueue();
    await pumpEventQueue();
    expect(repository.reviews, hasLength(1));
    expect(repository.reviews.single.mode, CoachMode.sessionReview);
    expect(reviews.reviews, hasLength(1));
    expect(reviews.reviews.single.summary, 'You stayed with the line.');

    await controller.send('Four');
    await pumpEventQueue();
    expect(repository.reviews, hasLength(1));
  });

  testWidgets('progress shows the latest note and its history', (tester) async {
    final l10n = lookupAppLocalizations(const Locale('tr'));
    final reviews = MemorySessionReviewRepository()
      ..reviews = [
        _review('Son not', next: const ['Bir cümle daha dene.']),
        _review('Eski not'),
      ];
    await pumpAccountScreen(
      tester,
      const _ProgressHost(),
      overrides: [sessionReviewRepositoryProvider.overrideWithValue(reviews)],
    );
    expect(find.text(l10n.coachSessionNotesTitle), findsOneWidget);
    expect(find.text('Son not'), findsOneWidget);
    expect(find.text(l10n.coachTechniqueEasyOnset), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('progress-session-history')));
    await tester.pumpAndSettle();
    expect(find.text('Eski not'), findsOneWidget);
  });
}

class _ProgressHost extends StatelessWidget {
  const _ProgressHost();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ProgressScreen(
        onOpenDaily: () {},
        describeEntry: (context, entry) => entry.activityId,
      ),
    );
  }
}
