import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/coach/coach.dart';

import 'support/coach_fakes.dart';

Map<String, Object?> _profile() => {
  'version': 1,
  'updatedAt': '2026-12-14T10:00:00.000Z',
  'locale': 'tr',
  'severity': 4,
  'situations': ['phone', 'ordering'],
  'avoidance': 'high',
  'anxiety': null,
  'goals': ['phone'],
  'techniques': ['easyOnset'],
  'flags': ['adultOnset'],
  'summary': 'Telefon konuşmaları zor geliyor.',
};

void main() {
  test('a contract profile round-trips and a broken one is ignored', () {
    final parsed = LearnerProfile.tryParse(jsonEncode(_profile()));
    expect(parsed, isNotNull);
    expect(parsed!.severity, 4);
    expect(parsed.situations, ['phone', 'ordering']);
    expect(parsed.toJson()['updatedAt'], '2026-12-14T10:00:00.000Z');
    expect(
      LearnerProfile.tryParse(jsonEncode(parsed.toJson()))?.summary,
      parsed.summary,
    );

    expect(LearnerProfile.tryParse(null), isNull);
    expect(LearnerProfile.tryParse('not json'), isNull);
    expect(
      LearnerProfile.tryParse(jsonEncode({..._profile(), 'nickname': 'Ada'})),
      isNull,
    );
    expect(
      LearnerProfile.tryParse(jsonEncode({..._profile(), 'severity': 9})),
      isNull,
    );
    expect(
      LearnerProfile.tryParse(jsonEncode({..._profile(), 'severity': 1.5})),
      isNull,
    );
    expect(
      LearnerProfile.tryParse(
        jsonEncode({..._profile(), 'situations': List.filled(6, 'phone')}),
      ),
      isNull,
    );
    expect(
      LearnerProfile.tryParse(
        jsonEncode({
          ..._profile(),
          'goals': ['fly'],
        }),
      ),
      isNull,
    );
    expect(
      LearnerProfile.tryParse(jsonEncode({..._profile()..remove('flags')})),
      isNull,
    );
    expect(
      LearnerProfile.tryParse(
        jsonEncode({..._profile(), 'summary': 'x' * 601}),
      ),
      isNull,
    );
  });

  test('journey context omits a current level outside 1 to 40', () {
    const open = JourneyContext(highestLevel: 0, currentLevel: 1);
    expect(open.toJson(), {'highestLevel': 0, 'currentLevel': 1});
    expect(const JourneyContext(highestLevel: 30).toJson(), {
      'highestLevel': 30,
    });
    expect(JourneyContext.fromProgress(null), isNull);
  });

  test('a stored profile and the journey travel with the turn', () async {
    final repository = FakeCoachRepository();
    final profile = LearnerProfile.tryParse(jsonEncode(_profile()))!;
    final container = ProviderContainer.test(
      overrides: coachOverrides(
        repository: repository,
        consent: MemoryConsentRepository(grantedConsent()),
        learner: LearnerContext(
          profile: profile,
          journey: const JourneyContext(highestLevel: 4, currentLevel: 5),
        ),
      ),
    );
    addTearDown(container.dispose);
    const config = ChatConfig(
      locale: 'tr',
      mode: CoachMode.freeChat,
      opening: 'Merhaba',
    );
    container.listen(chatControllerProvider(config), (_, _) {});
    await container
        .read(chatControllerProvider(config).notifier)
        .send('Deniyorum');
    final request = repository.requests.single;
    expect(request.profile?.techniques, ['easyOnset']);
    expect(request.journey?.highestLevel, 4);
    expect(request.journey?.currentLevel, 5);
    expect(request.toJson()['profile'], isA<Map<String, Object?>>());
  });
}
