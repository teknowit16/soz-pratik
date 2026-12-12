import '../domain/user_model.dart';

extension AgeGroupLabel on AgeGroup {
  String get label => switch (this) {
    AgeGroup.adult => '18 yaş ve üzeri',
    AgeGroup.minor => '18 yaş altı',
  };
}

extension PracticeGoalLabel on PracticeGoal {
  String get label => switch (this) {
    PracticeGoal.phone => 'Telefon görüşmesi',
    PracticeGoal.work => 'İş yerinde konuşma',
    PracticeGoal.daily => 'Günlük sohbet',
  };
}
