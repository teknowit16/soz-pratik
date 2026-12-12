import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/profile/profile.dart';

class GuestOnboardingScreen extends ConsumerStatefulWidget {
  const GuestOnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  ConsumerState<GuestOnboardingScreen> createState() =>
      _GuestOnboardingScreenState();
}

class _GuestOnboardingScreenState extends ConsumerState<GuestOnboardingScreen> {
  static const _stepCount = 3;
  int _step = 0;
  AgeGroup? _ageGroup;
  PracticeGoal? _goal;
  bool _acceptLocalProfile = false;
  bool _allowLocalAudio = false;
  bool _allowSpeechAnalysis = false;
  bool _saving = false;
  String? _saveError;

  bool get _canContinue => switch (_step) {
    0 => _ageGroup != null,
    1 => _goal != null,
    _ => _acceptLocalProfile,
  };

  void _back() {
    if (_saving) return;
    if (_step == 0) {
      Navigator.of(context).maybePop();
    } else {
      setState(() {
        _step--;
        _saveError = null;
      });
    }
  }

  Future<void> _continue() async {
    if (!_canContinue || _saving) return;
    if (_step < _stepCount - 1) {
      setState(() => _step++);
      return;
    }

    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await ref
          .read(profileStateProvider.notifier)
          .completeOnboarding(
            ageGroup: _ageGroup!,
            goal: _goal!,
            acceptLocalProfile: _acceptLocalProfile,
            allowLocalAudio: _allowLocalAudio,
            allowSpeechAnalysis: _allowSpeechAnalysis,
          );
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveError = 'Tercihlerin kaydedilemedi. Yeniden deneyebilirsin.';
        });
      }
      return;
    }

    if (!mounted) return;
    setState(() => _saving = false);
    widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileStateProvider);
    final canGoBack = _step > 0 || Navigator.of(context).canPop();
    return PopScope(
      canPop: _step == 0 && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _step > 0) _back();
      },
      child: Scaffold(
        backgroundColor: SozColors.paper,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: canGoBack
              ? IconButton(
                  tooltip: 'Geri',
                  onPressed: _saving ? null : _back,
                  icon: const Icon(Icons.arrow_back_rounded),
                )
              : null,
          title: const Text('Misafir kurulumu'),
        ),
        body: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: profile.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: 'Yükleniyor',
                  ),
                ),
                error: (_, _) => Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Misafir profili açılamadı.'),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () => ref.invalidate(profileStateProvider),
                        child: const Text('Tekrar dene'),
                      ),
                    ],
                  ),
                ),
                data: (user) => user.onboardingCompleted && !_saving
                    ? FilledButton(
                        onPressed: widget.onDone,
                        child: const Text('Pratiğe dön'),
                      )
                    : _buildStep(context),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(BuildContext context) {
    final (title, description) = switch (_step) {
      0 => (
        'Kendi hızında başla.',
        'Hesap açmana gerek yok. Sana uygun pratikleri göstermek için yalnızca '
            'yaş grubunu seç.',
      ),
      1 => (
        'Neyi prova etmek istersin?',
        'Günlük hayatından bir konuşma durumu seç. Bu seçim ilk pratiğine yön verir.',
      ),
      _ => (
        'Verilerin, senin kararın.',
        'Misafir profili cihazında saklanır. Sesle ilgili tercihler birbirinden '
            'ayrıdır ve tamamen isteğe bağlıdır.',
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            key: ValueKey(_step),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
            children: [
              _StepIndicator(step: _step, count: _stepCount),
              const SizedBox(height: 24),
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 10),
              Text(description, style: const TextStyle(color: SozColors.muted)),
              const SizedBox(height: 24),
              switch (_step) {
                0 => _ageChoices(),
                1 => _goalChoices(),
                _ => _privacyChoices(context),
              },
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_saveError case final error?) ...[
                Semantics(
                  liveRegion: true,
                  child: Text(
                    error,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
              FilledButton(
                key: const ValueKey('onboarding-continue'),
                onPressed: !_canContinue || _saving ? null : _continue,
                child: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: 'Kaydediliyor',
                        ),
                      )
                    : Text(
                        _step == _stepCount - 1
                            ? 'Misafir olarak başla'
                            : 'Devam et',
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ageChoices() => RadioGroup<AgeGroup>(
    groupValue: _ageGroup,
    onChanged: (value) => setState(() {
      _ageGroup = value;
      if (value != AgeGroup.adult) {
        _allowLocalAudio = false;
        _allowSpeechAnalysis = false;
      }
    }),
    child: Column(
      children: [
        for (final age in AgeGroup.values)
          _Choice(
            value: age,
            selected: _ageGroup == age,
            title: age.label,
            description: age == AgeGroup.minor
                ? 'Yaşına uygun yazılı pratikler'
                : 'Yazılı ve izin verdiğin sesli pratikler',
          ),
      ],
    ),
  );

  Widget _goalChoices() => RadioGroup<PracticeGoal>(
    groupValue: _goal,
    onChanged: (value) => setState(() => _goal = value),
    child: Column(
      children: [
        for (final goal in PracticeGoal.values)
          _Choice(
            value: goal,
            selected: _goal == goal,
            title: goal.label,
            description: switch (goal) {
              PracticeGoal.phone => 'Aramak veya gelen çağrıyı yanıtlamak',
              PracticeGoal.work => 'Toplantıda söz almak veya fikir paylaşmak',
              PracticeGoal.daily => 'Tanışmak veya sohbet başlatmak',
            },
          ),
      ],
    ),
  );

  Widget _privacyChoices(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton.icon(
          onPressed: () => showPrivacyNotice(context),
          icon: const Icon(Icons.info_outline_rounded, size: 18),
          label: const Text('KVKK ve gizlilik metnini oku'),
        ),
      ),
      Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: SozColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: CheckboxListTile(
          key: const ValueKey('onboarding-local-profile-consent'),
          title: const Text(
            'Misafir profilinin cihazda saklanmasını onaylıyorum',
          ),
          subtitle: const Text(
            'Kurulumu tamamlamak için gerekli. Ses izinlerini kapsamaz.',
          ),
          controlAffinity: ListTileControlAffinity.leading,
          value: _acceptLocalProfile,
          onChanged: _saving
              ? null
              : (value) => setState(() => _acceptLocalProfile = value ?? false),
        ),
      ),
      const SizedBox(height: 20),
      Text(
        'İsteğe bağlı ses izinleri',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 8),
      PrivacyControls(
        isAdult: _ageGroup == AgeGroup.adult,
        localAudioAllowed: _allowLocalAudio,
        speechAnalysisAllowed: _allowSpeechAnalysis,
        onLocalAudioChanged: _saving
            ? null
            : (value) => setState(() => _allowLocalAudio = value),
        onSpeechAnalysisChanged: _saving
            ? null
            : (value) => setState(() => _allowSpeechAnalysis = value),
      ),
    ],
  );
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step, required this.count});

  final int step;
  final int count;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'ADIM ${step + 1} / $count',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
          color: SozColors.green,
        ),
      ),
      const SizedBox(height: 8),
      Row(
        spacing: 6,
        children: [
          for (var index = 0; index < count; index++)
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: index <= step ? SozColors.green : SozColors.line,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const SizedBox(height: 4),
              ),
            ),
        ],
      ),
    ],
  );
}

class _Choice<T> extends StatelessWidget {
  const _Choice({
    required this.value,
    required this.selected,
    required this.title,
    required this.description,
  });

  final T value;
  final bool selected;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: RadioListTile<T>(
      value: value,
      selected: selected,
      tileColor: Colors.white,
      selectedTileColor: SozColors.mint,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: selected ? SozColors.green : SozColors.line),
      ),
      title: Text(title),
      subtitle: Text(description),
    ),
  );
}
