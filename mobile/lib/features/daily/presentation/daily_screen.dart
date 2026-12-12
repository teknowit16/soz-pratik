import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/curriculum/curriculum.dart';
import 'package:soz_pratik/features/progress/progress.dart';

class DailyScreen extends ConsumerWidget {
  const DailyScreen({
    super.key,
    required this.openPath,
    required this.openLesson,
    required this.openCafe,
    required this.openRecorder,
    required this.openCoach,
  });

  final VoidCallback openPath;
  final ValueChanged<LessonModel> openLesson;
  final VoidCallback openCafe;
  final VoidCallback openRecorder;
  final VoidCallback openCoach;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(curriculumProvider);
    final progress = ref.watch(progressProvider);
    final catalogData = catalog.asData?.value;
    final progressData = progress.asData?.value;
    final recommended = catalogData == null || progressData == null
        ? null
        : CurriculumSequence(catalogData).lessons.where((entry) {
            return !CurriculumSequence.isCompleted(
              entry.lesson,
              progressData.completedLessonIds,
            );
          }).firstOrNull;
    final now = DateTime.now();
    return ListView(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
      children: [
        Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: SozColors.green,
                borderRadius: BorderRadius.circular(13),
              ),
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(
                  Icons.monitor_heart_outlined,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'söz.',
              style: TextStyle(fontFamily: 'Fraunces', fontSize: 26),
            ),
            const Spacer(),
            const _Label('Günlük pratik'),
          ],
        ),
        const SizedBox(height: 17),
        Text(
          'Kendi hızında ilerle.',
          style: Theme.of(context).textTheme.displaySmall,
        ),
        const SizedBox(height: 6),
        const Text(
          'Bugün sesine biraz zaman ayır.',
          style: TextStyle(color: SozColors.muted, fontSize: 16),
        ),
        const SizedBox(height: 20),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: SozColors.deep,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Stack(
            children: [
              const Positioned(
                top: -6,
                right: -40,
                child: ExcludeSemantics(
                  child: CustomPaint(size: Size(160, 160), painter: _Rings()),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const _Label('Bugünün pratiği', color: SozColors.mint),
                    const SizedBox(height: 8),
                    Text(
                      catalog.when(
                        data: (_) =>
                            recommended?.lesson.title ?? 'Kendi ritmine dön',
                        error: (_, _) => 'Pratikleri aç',
                        loading: () => 'Pratikler yükleniyor…',
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      recommended == null
                          ? 'Öğrenme yolundaki pratikleri keşfet.'
                          : 'Seviye ${recommended.level} · ${recommended.unit.title}',
                      style: const TextStyle(color: SozColors.mint),
                    ),
                    if (recommended != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        '${recommended.lesson.minutes} dk · ${recommended.lesson.exercises.length} egzersiz',
                        style: const TextStyle(
                          color: SozColors.mint,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: SozColors.mint,
                        foregroundColor: SozColors.deep,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      onPressed: recommended == null
                          ? openPath
                          : () => openLesson(recommended.lesson),
                      child: const Row(
                        children: [
                          Expanded(child: Text('Pratiğe başla')),
                          Icon(Icons.arrow_forward_rounded, size: 19),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        progress.when(
          data: (value) => _ProgressCard(
            minutes: value.weeklyMinutes(now),
            target: value.weeklyTarget,
            streak: value.streakDays(now),
          ),
          error: (_, _) => OutlinedButton(
            onPressed: () => ref.invalidate(progressProvider),
            child: const Text('İlerlemeyi yeniden yükle'),
          ),
          loading: () => const LinearProgressIndicator(),
        ),
        const SizedBox(height: 20),
        Text('Keşfet', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        _DailyLink(
          title: 'Kafe siparişi',
          description: 'Yazılı senaryo · Mikrofon gerekmez',
          icon: Icons.chat_bubble_outline,
          warm: true,
          onTap: openCafe,
        ),
        const SizedBox(height: 8),
        _DailyLink(
          title: 'Başlangıç kaydı',
          description: 'İsteğe bağlı · Cihazında saklanır',
          icon: Icons.mic_none,
          onTap: openRecorder,
        ),
        const SizedBox(height: 8),
        _DailyLink(
          title: 'Pratik odası',
          description: 'Kendi hızında yazılı konuşma provası',
          icon: Icons.forum_outlined,
          onTap: openCoach,
        ),
      ],
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({
    required this.minutes,
    required this.target,
    required this.streak,
  });

  final int minutes;
  final int target;
  final int streak;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: SozColors.line),
    ),
    padding: const EdgeInsets.all(15),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Bu hafta',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            Text(
              '$minutes / $target dk',
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: SozColors.green,
              ),
            ),
          ],
        ),
        const SizedBox(height: 9),
        LinearProgressIndicator(
          value: math.min(minutes / target, 1.0),
          backgroundColor: SozColors.mint,
          minHeight: 6,
          borderRadius: BorderRadius.circular(6),
          semanticsLabel: 'Haftalık pratik hedefi',
        ),
        const SizedBox(height: 7),
        Text(
          minutes < target
              ? 'Haftalık hedefine ${target - minutes} dakika kaldı.'
              : 'Haftalık hedefine ulaştın.',
          style: const TextStyle(color: SozColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 11),
        Row(
          children: [
            const Icon(
              Icons.local_fire_department_outlined,
              color: SozColors.green,
              size: 18,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                streak > 0
                    ? '$streak günlük pratik serisi'
                    : 'İlk pratiğinle serini başlat',
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _DailyLink extends StatelessWidget {
  const _DailyLink({
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
    this.warm = false,
  });

  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;
  final bool warm;

  @override
  Widget build(BuildContext context) => Material(
    color: warm ? SozColors.sand : Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(17),
      side: BorderSide(color: warm ? SozColors.sand : SozColors.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: ListTile(
      onTap: onTap,
      leading: DecoratedBox(
        decoration: BoxDecoration(
          color: warm ? const Color(0xFFF0DEC3) : SozColors.mint,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Padding(
          padding: const EdgeInsets.all(11),
          child: Icon(icon, size: 21, color: SozColors.green),
        ),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(
        description,
        style: const TextStyle(fontSize: 12, color: SozColors.muted),
      ),
      trailing: const Icon(
        Icons.arrow_forward_rounded,
        size: 18,
        color: SozColors.green,
      ),
    ),
  );
}

class _Label extends StatelessWidget {
  const _Label(this.text, {this.color = SozColors.green});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Text(
    text.replaceAll('ı', 'I').replaceAll('i', 'İ').toUpperCase(),
    style: TextStyle(
      color: color,
      fontSize: 10,
      letterSpacing: 1.3,
      fontWeight: FontWeight.w800,
    ),
  );
}

class _Rings extends CustomPainter {
  const _Rings();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..color = const Color(0x5577AA91)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var radius = 16.0; radius <= 76; radius += 10) {
      canvas.drawCircle(center, radius, paint);
    }
    final pulse = Path()
      ..moveTo(28, 80)
      ..lineTo(64, 80)
      ..lineTo(71, 65)
      ..lineTo(78, 93)
      ..lineTo(88, 52)
      ..lineTo(99, 99)
      ..lineTo(108, 80)
      ..lineTo(146, 80);
    canvas.drawPath(pulse, paint..color = const Color(0xA077AA91));
  }

  @override
  bool shouldRepaint(_Rings oldDelegate) => false;
}
