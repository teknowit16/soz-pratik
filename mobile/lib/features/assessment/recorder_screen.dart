import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/analysis/analysis.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/profile/profile.dart';

import 'analysis_result_screen.dart';
import 'assessment_controller.dart';
import 'assessment_layout.dart';

class RecorderScreen extends ConsumerStatefulWidget {
  const RecorderScreen({super.key, this.exerciseTitle, this.onCompleted});

  final String? exerciseTitle;
  final VoidCallback? onCompleted;

  @override
  ConsumerState<RecorderScreen> createState() => _RecorderScreenState();
}

class _RecorderScreenState extends ConsumerState<RecorderScreen>
    with WidgetsBindingObserver {
  final _route = Object();
  bool _completed = false;
  bool _showingResult = false;

  AssessmentController get _controller =>
      ref.read(assessmentProvider(_route).notifier);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.resumed:
        _controller.updateAppVisibility(backgrounded: false);
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _controller.updateAppVisibility(backgrounded: true);
      case AppLifecycleState.inactive:
        // The system permission prompt itself can make the app inactive.
        break;
    }
  }

  Future<void> _submit({Uri? endpoint}) async {
    if (_showingResult) return;
    _showingResult = true;
    try {
      if (endpoint != null) {
        final approved = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Bu ses kaydı gönderilsin mi?'),
            content: Text(
              'Yalnız bu kayıt, analiz için ${endpoint.host} sunucusuna '
              'HTTPS üzerinden gönderilir. Örnek sonuç için ses gönderilmez. '
              'Sonuç cihazında saklanır. Kaydın kalıcı olarak saklanması, '
              'ayrı ses saklama iznine bağlıdır.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Vazgeç'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Gönder ve analiz et'),
              ),
            ],
          ),
        );
        if (!mounted || approved != true) return;
      }

      final record = await _controller.submit(
        exerciseTitle: widget.exerciseTitle,
        consentedToSendThisRecording: endpoint != null,
      );
      if (!mounted || record == null) return;
      final result = Navigator.of(context).push<AssessmentResultAction>(
        MaterialPageRoute(
          builder: (context) => AnalysisResultScreen(record: record),
        ),
      );
      if (!_completed && !record.report.hasLowConfidence) {
        _completed = true;
        widget.onCompleted?.call();
      }
      if (await result == AssessmentResultAction.repeat && mounted) {
        unawaited(_controller.start());
      }
    } finally {
      _showingResult = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(assessmentProvider(_route));
    final endpoint = ref
        .watch(analysisConfigProvider)
        .asData
        ?.value
        .analyzeEndpoint;
    final canAnalyze =
        endpoint != null && ref.watch(speechAnalysisAllowedProvider);
    final canRetain = ref.watch(localAudioAllowedProvider);
    final isBaseline = widget.exerciseTitle == null;
    final audio = state.audio;
    final isRecording = state.phase == AssessmentPhase.recording;

    return AssessmentLayout(
      title: widget.exerciseTitle ?? 'Başlangıç değerlendirmesi',
      step: isBaseline ? 3 : null,
      busy: state.isBusy,
      sections: [
        if (state.error case final error?) ...[
          AssessmentNote(
            icon: Icons.error_outline,
            title: 'İşlem tamamlanamadı',
            message: error,
            isError: true,
          ),
          if (state.settingsRequired)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: _controller.openSettings,
                child: const Text('Uygulama ayarlarını aç'),
              ),
            ),
          const SizedBox(height: 16),
        ],
        if (state.isBusy) ...[
          const AssessmentHeading(
            label: 'BİR AN BEKLE',
            title: 'İşlem sürüyor',
            description: 'Mikrofon ya da sonuç hazırlanıyor.',
          ),
          Semantics(
            liveRegion: true,
            label: 'İşlem sürüyor',
            child: const LinearProgressIndicator(),
          ),
        ] else if (isRecording) ...[
          const AssessmentHeading(
            label: 'KAYIT ALINIYOR',
            title: 'Kendi hızında konuş',
            description:
                'Hazır olduğunda durdur. Kayıt 30 saniye sonra otomatik durur.',
          ),
          _RecordingPrompt(isBaseline: isBaseline),
          const SizedBox(height: 16),
          Text(
            formatAudioDuration(state.elapsed, padMinutes: true),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ] else if (audio != null) ...[
          const AssessmentHeading(
            label: 'KAYIT ÖNİZLEMESİ',
            title: 'Ses örneğini dinle',
            description: 'İstersen kaydını dinle veya yeniden al. Kaydı saklamak zorunda değilsin.',
          ),
          AudioPreview(key: ValueKey(audio.fileName), audio: audio),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: SozColors.error,
              backgroundColor: Colors.white,
              alignment: Alignment.centerLeft,
            ),
            onPressed: _controller.discard,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Kaydı sil'),
          ),
          const SizedBox(height: 16),
          AssessmentNote(
            icon: Icons.info_outline,
            title: 'Kayıt ve gizlilik',
            message: [
              canAnalyze
                  ? 'Bu kayda özel onay vermedikçe ses cihazından çıkmaz.'
                  : 'Ses cihazından çıkmaz; örnek sonuç konuşmanı analiz etmez.',
              canRetain
                  ? 'Sonucu açtığında kayıt cihazında saklanır.'
                  : 'Saklama izni kapalı; önizlemedeki ses geçicidir.',
            ].join(' '),
          ),
        ] else ...[
          AssessmentHeading(
            label: isBaseline ? 'İSTEĞE BAĞLI' : 'KONUŞMA PRATİĞİ',
            title: isBaseline ? 'Kısa bir ses örneği ver' : 'Kısa bir kayıt al',
            description: isBaseline
                ? 'İstersen aşağıdaki cümleyi kendi hızında oku. Kayıt vermeden de örnek sonucu görebilirsin.'
                : 'Kendi hızında oku veya konu hakkında konuş. Hazır hissettiğinde kayda başla.',
          ),
          _RecordingPrompt(isBaseline: isBaseline),
          const SizedBox(height: 16),
          AssessmentNote(
            icon: Icons.lock_outline,
            title: 'Mikrofon ve gizlilik',
            message: canAnalyze
                ? 'İzin yalnızca kayıt başlatırken istenir. Ses ancak bu kayda özel onayınla analiz için gönderilir.'
                : 'İzin yalnızca kayıt başlatırken istenir. Ses cihazında kalır; örnek sonuç konuşmanı analiz etmez.',
          ),
        ],
      ],
      actions: [
        if (isRecording)
          FilledButton.icon(
            onPressed: _controller.stop,
            icon: const Icon(Icons.stop_circle_outlined),
            label: const Text('Kaydı durdur'),
          )
        else if (!state.isBusy && audio != null) ...[
          if (canAnalyze)
            FilledButton.icon(
              onPressed: () => _submit(endpoint: endpoint),
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Gerçek analizi seç'),
            ),
          FilledButton.tonalIcon(
            onPressed: _submit,
            icon: const Icon(Icons.arrow_forward),
            label: const Text('Örnek sonucu gör'),
          ),
          OutlinedButton.icon(
            onPressed: _controller.start,
            icon: const Icon(Icons.replay),
            label: const Text('Yeniden kaydet'),
          ),
        ] else if (!state.isBusy) ...[
          FilledButton.icon(
            onPressed: _controller.start,
            icon: const Icon(Icons.mic_none),
            label: const Text('Kayda başla'),
          ),
          if (isBaseline)
            OutlinedButton(
              onPressed: _submit,
              child: const Text('Kayıt olmadan devam et'),
            ),
        ],
      ],
    );
  }
}

class _RecordingPrompt extends StatelessWidget {
  const _RecordingPrompt({required this.isBaseline});

  final bool isBaseline;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(22),
    child: CustomPaint(
      painter: const _PromptRings(),
      child: Container(
        constraints: const BoxConstraints(minHeight: 180),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: SozColors.green,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Icon(Icons.mic_none, size: 21, color: SozColors.mint),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isBaseline ? 'OKUMA ÖRNEĞİ' : 'KAYIT İPUCU',
              style: const TextStyle(
                color: SozColors.mint,
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isBaseline
                  ? '“Merhaba, yarın için bir randevu almak istiyorum.”'
                  : 'Bir cümleyle başla. Duraklaman sorun değil.',
              style: Theme.of(context).textTheme.headlineMedium
                  ?.copyWith(color: Colors.white, fontSize: 27),
            ),
          ],
        ),
      ),
    ),
  );
}

class _PromptRings extends CustomPainter {
  const _PromptRings();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = SozColors.deep);
    final center = Offset(size.width - 30, 58);
    for (var index = 0; index < 6; index++) {
      final paint = Paint()
        ..color = SozColors.mint.withValues(alpha: .36 - index * .037)
        ..style = PaintingStyle.stroke;
      canvas.drawCircle(center, 20 + index * 14, paint);
    }
  }

  @override
  bool shouldRepaint(_PromptRings oldDelegate) => false;
}
