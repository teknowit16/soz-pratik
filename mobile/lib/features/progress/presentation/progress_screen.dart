import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../domain/practice_progress.dart';
import 'progress_notifier.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({
    super.key,
    required this.onOpenDaily,
    required this.describeEntry,
  });

  final VoidCallback onOpenDaily;

  /// Localized title for an entry; the journey catalog lives outside this
  /// feature, so the shell supplies it.
  final String Function(BuildContext context, PracticeEntry entry)
  describeEntry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(progressProvider);
    final now = DateTime.now();
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Text('Geçmiş', style: Theme.of(context).textTheme.displaySmall),
        const SizedBox(height: 8),
        const Text('Kendi hızında attığın adımlar.'),
        const SizedBox(height: 20),
        ...value.when(
          loading: () => [const Center(child: CircularProgressIndicator())],
          error: (_, _) => [
            const Text('Pratik geçmişin okunamadı.'),
            TextButton(
              onPressed: () => ref.invalidate(progressProvider),
              child: const Text('Yeniden dene'),
            ),
          ],
          data: (progress) => [
            if (progress.entries.isEmpty) ...[
              const Text('Henüz tamamlanmış pratiğin yok.'),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: onOpenDaily,
                child: const Text('Günlük pratiğe dön'),
              ),
            ] else ...[
              Text(
                '${progress.weeklyMinutes(now)} dk bu hafta · ${progress.streakDays(now)} günlük seri',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: SozColors.green,
                ),
              ),
              const SizedBox(height: 12),
              for (final entry in progress.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    color: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      side: const BorderSide(color: SozColors.line),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: ListTile(
                      leading: const Icon(
                        Icons.check_circle_outline,
                        color: SozColors.green,
                      ),
                      title: Text(describeEntry(context, entry)),
                      subtitle: Text(
                        '${MaterialLocalizations.of(context).formatMediumDate(entry.completedAt.toLocal())} · ${entry.minutes} dk',
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ],
    );
  }
}

class WeeklyTargetTile extends ConsumerWidget {
  const WeeklyTargetTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(progressProvider);
    return value.when(
      loading: () => const LinearProgressIndicator(),
      error: (_, _) => ListTile(
        title: const Text('Haftalık hedef okunamadı'),
        onTap: () => ref.invalidate(progressProvider),
        trailing: const Icon(Icons.refresh),
      ),
      data: (progress) => ListTile(
        leading: const Icon(Icons.flag_outlined),
        title: const Text('Haftalık hedef'),
        subtitle: Text('${progress.weeklyTarget} dakika'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () async {
          final target = await showModalBottomSheet<int>(
            context: context,
            builder: (context) => SafeArea(
              child: ListView(
                shrinkWrap: true,
                children: [
                  const ListTile(title: Text('Haftalık hedefini seç')),
                  for (final target in PracticeProgress.targets)
                    ListTile(
                      title: Text('$target dakika'),
                      trailing: target == progress.weeklyTarget
                          ? const Icon(Icons.check, color: SozColors.green)
                          : null,
                      onTap: () => Navigator.pop(context, target),
                    ),
                ],
              ),
            ),
          );
          if (target == null || !context.mounted) return;
          try {
            await ref.read(progressProvider.notifier).setWeeklyTarget(target);
          } catch (_) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Hedef kaydedilemedi. Yeniden dene.'),
                ),
              );
            }
          }
        },
      ),
    );
  }
}
