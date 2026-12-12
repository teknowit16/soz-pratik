import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/audio/audio.dart';

import 'assessment_layout.dart';
import 'session_repository.dart';

enum AssessmentResultAction { repeat, deleted }

class AnalysisResultScreen extends ConsumerStatefulWidget {
  const AnalysisResultScreen({super.key, required this.record});

  final SessionRecord record;

  @override
  ConsumerState<AnalysisResultScreen> createState() =>
      _AnalysisResultScreenState();
}

class _AnalysisResultScreenState extends ConsumerState<AnalysisResultScreen> {
  bool _deleting = false;
  bool _deleteFailed = false;

  Future<void> _delete() async {
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Bu oturum silinsin mi?'),
        content: const Text('Varsa ses kaydı ve bu sonuç cihazından silinir.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    if (!mounted || approved != true) return;
    setState(() {
      _deleting = true;
      _deleteFailed = false;
    });
    try {
      await ref.read(sessionRepositoryProvider).delete(widget.record.id);
      if (mounted) Navigator.pop(context, AssessmentResultAction.deleted);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _deleting = false;
        _deleteFailed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final record = widget.record;
    final report = record.report;
    final confidence = report.confidence;

    return AssessmentLayout(
      title: record.exerciseTitle ?? 'Başlangıç değerlendirmesi',
      step: record.exerciseTitle == null ? 4 : null,
      busy: _deleting,
      sections: [
        AssessmentHeading(
          label: report.isExample ? 'ÖRNEK GERİ BİLDİRİM' : 'KONUŞMA PRATİĞİ',
          title: report.isExample ? 'Örnek sonuç' : 'Analiz sonucu',
          description: report.isExample
              ? 'Örnek puanlar sonucun nasıl görüneceğini gösterir. Performansını ölçmez.'
              : 'Bu geri bildirim yalnızca bu ses örneğine aittir.',
        ),
        if (report.isExample)
          const AssessmentNote(
            icon: Icons.info_outline,
            title: 'Örnek sonuç · konuşman analiz edilmedi',
            message: 'Gösterilen puanlar sabittir; sesin kullanılmadığı için güven düzeyi yoktur.',
          )
        else if (report.hasLowConfidence)
          const AssessmentNote(
            icon: Icons.info_outline,
            title: 'Güven düzeyi düşük',
            message: 'Puan gösterilmiyor. Daha sessiz bir yerde mikrofonu yaklaştır, birkaç cümle söyle ve yeniden dene.',
          ),
        if (confidence != null) ...[
          const SizedBox(height: 12),
          Text('Analizin güven düzeyi: %${(confidence * 100).round()}'),
        ],
        if (!report.hasLowConfidence) ...[
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            elevation: 0,
            color: SozColors.deep,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  _RatingRow(
                    label: report.isExample ? 'Örnek puan' : 'Genel puan',
                    rating: report.score,
                    prominent: true,
                  ),
                  const Divider(color: SozColors.muted),
                  _RatingRow(label: 'Akıcılık', rating: report.fluency),
                  _RatingRow(label: 'Konuşma temposu', rating: report.pace),
                  _RatingRow(label: 'Duraklamalar', rating: report.pauses),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        const Text(
          'Bu bir pratik geri bildirimidir; seviye tespiti veya tıbbi tanı değildir.',
          style: TextStyle(color: SozColors.muted, fontSize: 13),
        ),
        if (record.audio case final audio? when !_deleting) ...[
          const SizedBox(height: 16),
          AudioPreview(key: ValueKey(audio.fileName), audio: audio),
        ],
        const SizedBox(height: 14),
        const Text(
          'Söz sonucu ve varsa ses kaydını cihazında saklar. İstediğinde ikisini de silebilirsin.',
          style: TextStyle(color: SozColors.muted, fontSize: 13),
        ),
        if (_deleteFailed) ...[
          const SizedBox(height: 12),
          const AssessmentNote(
            icon: Icons.error_outline,
            title: 'Oturum silinemedi',
            message: 'Silme işlemini yeniden dene.',
            isError: true,
          ),
        ],
        const SizedBox(height: 12),
        if (_deleting)
          const LinearProgressIndicator(semanticsLabel: 'Oturum siliniyor')
        else
          OutlinedButton.icon(
            onPressed: _delete,
            style: OutlinedButton.styleFrom(
              foregroundColor: SozColors.error,
              backgroundColor: Colors.white,
            ),
            icon: const Icon(Icons.delete_outline),
            label: Text(
              record.audio == null ? 'Sonucu sil' : 'Kaydı ve sonucu sil',
            ),
          ),
      ],
      actions: [
        if (!_deleting) ...[
          if (report.hasLowConfidence)
            FilledButton.icon(
              onPressed: () =>
                  Navigator.pop(context, AssessmentResultAction.repeat),
              icon: const Icon(Icons.replay),
              label: const Text('Yeniden kaydet'),
            )
          else
            FilledButton(
              onPressed: () => Navigator.maybePop(context),
              child: const Text('Sonucu kapat'),
            ),
          if (report.hasLowConfidence)
            OutlinedButton(
              onPressed: () => Navigator.maybePop(context),
              child: const Text('Sonucu kapat'),
            )
          else
            OutlinedButton.icon(
              onPressed: () =>
                  Navigator.pop(context, AssessmentResultAction.repeat),
              icon: const Icon(Icons.replay),
              label: const Text('Yeniden kaydet'),
            ),
        ],
      ],
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({
    required this.label,
    required this.rating,
    this.prominent = false,
  });

  final String label;
  final int rating;
  final bool prominent;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: SozColors.mint,
              fontSize: prominent ? 16 : 14,
              fontWeight: prominent ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
        Text(
          '$rating / 100',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
