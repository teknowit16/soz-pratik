import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/assessment/assessment.dart';

final _recordingsProvider = FutureProvider.autoDispose<List<SessionRecord>>(
  (ref) => ref.watch(sessionRepositoryProvider).list(),
);

class RecordingsScreen extends ConsumerWidget {
  const RecordingsScreen({super.key});

  Future<void> _record(
    BuildContext context,
    WidgetRef ref, {
    String? exerciseTitle,
  }) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RecorderScreen(exerciseTitle: exerciseTitle),
      ),
    );
    if (context.mounted) ref.invalidate(_recordingsProvider);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final records = ref.watch(_recordingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Ses kayıtları')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Kayıt ve sonuçlar',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          const Text(
            'Sakladığın kayıt veya örnek sonuçları buradan açabilir ve silebilirsin.',
          ),
          const SizedBox(height: 18),
          ...records.when(
            loading: () => [const LinearProgressIndicator()],
            error: (_, _) => [
              const Text('Kayıt geçmişi okunamadı.'),
              TextButton(
                onPressed: () => ref.invalidate(_recordingsProvider),
                child: const Text('Yeniden dene'),
              ),
            ],
            data: (items) => [
              if (items.isEmpty) const Text('Henüz kayıtlı oturum yok.'),
              for (final item in items)
                ListTile(
                  leading: Icon(
                    item.audio == null
                        ? Icons.assignment_outlined
                        : Icons.mic_none,
                    color: SozColors.green,
                  ),
                  title: Text(
                    item.exerciseTitle ?? 'Başlangıç değerlendirmesi',
                  ),
                  subtitle: Text(
                    '${MaterialLocalizations.of(context).formatMediumDate(item.createdAt.toLocal())}'
                    ' · ${item.report.isExample ? 'Örnek sonuç' : 'Analiz sonucu'}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () async {
                    final result = await Navigator.of(context)
                        .push<AssessmentResultAction>(
                          MaterialPageRoute(
                            builder: (_) => AnalysisResultScreen(record: item),
                          ),
                        );
                    if (!context.mounted) return;
                    if (result == AssessmentResultAction.repeat) {
                      await _record(
                        context,
                        ref,
                        exerciseTitle: item.exerciseTitle,
                      );
                    } else {
                      ref.invalidate(_recordingsProvider);
                    }
                  },
                ),
            ],
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: () => _record(context, ref),
            child: const Text('Yeni başlangıç kaydı'),
          ),
        ],
      ),
    );
  }
}
