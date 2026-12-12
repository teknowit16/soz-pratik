import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/curriculum_repository.dart';
import '../domain/curriculum_models.dart';

final curriculumProvider =
    AsyncNotifierProvider<CurriculumNotifier, List<TrackModel>>(
      CurriculumNotifier.new,
    );

final class CurriculumNotifier extends AsyncNotifier<List<TrackModel>> {
  @override
  Future<List<TrackModel>> build() => CurriculumRepository(rootBundle).load();
}
