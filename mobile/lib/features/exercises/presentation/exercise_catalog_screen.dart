import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../../curriculum/application/curriculum_provider.dart';
import '../../curriculum/domain/curriculum_models.dart';
import '../../curriculum/domain/exercise_model.dart';
import 'exercise_player_screen.dart';
import 'exercise_widgets.dart';

class ExerciseCatalogScreen extends ConsumerStatefulWidget {
  const ExerciseCatalogScreen({super.key});

  @override
  ConsumerState<ExerciseCatalogScreen> createState() =>
      _ExerciseCatalogScreenState();
}

class _ExerciseCatalogScreenState extends ConsumerState<ExerciseCatalogScreen> {
  ExerciseType? _filter;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Egzersiz kataloğu')),
    body: SafeArea(
      top: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ref
              .watch(curriculumProvider)
              .when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 12,
                      children: [
                        const Text('Egzersizler yüklenemedi.'),
                        OutlinedButton(
                          onPressed: () => ref.invalidate(curriculumProvider),
                          child: const Text('Yeniden dene'),
                        ),
                      ],
                    ),
                  ),
                ),
                data: _catalog,
              ),
        ),
      ),
    ),
  );

  Widget _catalog(List<TrackModel> tracks) {
    final exercises = [
      for (final entry in CurriculumSequence(tracks).lessons)
        for (final exercise in entry.lesson.exercises)
          if (_filter == null || exercise.type == _filter) exercise,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
      children: [
        const ExerciseKicker('SERBEST PRATİK'),
        const SizedBox(height: 8),
        Text('Egzersizler', style: Theme.of(context).textTheme.displaySmall),
        const SizedBox(height: 8),
        const Text(
          'Bugün ihtiyacına uygun pratiği seç. Buradaki egzersizler ders ilerlemeni değiştirmez.',
          style: TextStyle(color: SozColors.muted, fontSize: 15, height: 1.5),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final type in <ExerciseType?>[null, ...ExerciseType.values])
              ChoiceChip(
                label: Text(type?.label ?? 'Tümü'),
                selected: type == _filter,
                onSelected: (_) => setState(() => _filter = type),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (exercises.isEmpty) const Text('Bu türde henüz egzersiz yok.'),
        for (final exercise in exercises)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: ExerciseTile(
              exercise: exercise,
              onTap: () => Navigator.of(context).push<ExerciseExit>(
                MaterialPageRoute(
                  builder: (_) => ExercisePlayerScreen(exercise: exercise),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
