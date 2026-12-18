import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:soz_pratik/features/coach/domain/learner_profile.dart';
import 'package:soz_pratik/features/profile/domain/user_model.dart';

void main() {
  test('the coach receives the name, birth date and goal, never the photo', () {
    final born = DateTime(1992, 12, 18);
    final person = PersonContext.fromUser(
      UserModel(
        id: 'guest',
        displayName: ' Ada ',
        birthDate: born,
        goal: PracticeGoal.work,
        portraitPng: Uint8List.fromList(const [1, 2, 3]),
      ),
    );

    expect(person?.toJson(), {
      'name': 'Ada',
      'birthDate': '1992-12-18',
      'ageYears': ageInYears(born, DateTime.now()),
      'goal': 'work',
    });
    expect(person!.toJson().containsKey('portraitPng'), isFalse);
    expect(PersonContext.fromUser(UserModel(id: 'guest')), isNull);
  });
}
