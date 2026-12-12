import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/profile/profile.dart';

import 'onboarding_notifier.dart';

class GuestOnboardingScreen extends ConsumerStatefulWidget {
  const GuestOnboardingScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  ConsumerState<GuestOnboardingScreen> createState() =>
      _GuestOnboardingScreenState();
}

class _GuestOnboardingScreenState extends ConsumerState<GuestOnboardingScreen> {
  bool _saving = false;
  String? _saveError;

  OnboardingNotifier get _notifier =>
      ref.read(onboardingDraftProvider.notifier);

  void _back(OnboardingStep step) {
    if (_saving) return;
    if (step == OnboardingStep.age) {
      Navigator.of(context).maybePop();
    } else {
      _notifier.back();
      if (_saveError != null) setState(() => _saveError = null);
    }
  }

  Future<void> _continue() async {
    final draft = ref.read(onboardingDraftProvider);
    if (!draft.canContinue || _saving) return;
    if (draft.step != OnboardingStep.privacy) {
      _notifier.advance();
      return;
    }

    setState(() {
      _saving = true;
      _saveError = null;
    });
    try {
      await _notifier.save();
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
    final draft = profile.hasValue ? ref.watch(onboardingDraftProvider) : null;
    final step = draft?.step ?? OnboardingStep.age;
    final canGoBack =
        step != OnboardingStep.age || Navigator.of(context).canPop();
    return PopScope(
      canPop: step == OnboardingStep.age && !_saving,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && step != OnboardingStep.age) _back(step);
      },
      child: Scaffold(
        backgroundColor: SozColors.paper,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          leading: canGoBack
              ? IconButton(
                  tooltip: 'Geri',
                  onPressed: _saving ? null : () => _back(step),
                  icon: const Icon(Icons.arrow_back_rounded),
                )
              : null,
          title: Text(
            profile.asData?.value.onboardingCompleted ?? false
                ? 'Başlangıç tercihleri'
                : 'Misafir kurulumu',
          ),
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
                data: (user) =>
                    _buildStep(context, draft!, user.onboardingCompleted),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(
    BuildContext context,
    OnboardingDraft draft,
    bool isEditing,
  ) {
    final step = draft.step;
    final (title, description) = switch (step) {
      OnboardingStep.age => (
        'Kendi hızında başla.',
        'Hesap açmana gerek yok. Sana uygun pratikleri göstermek için yalnızca '
            'yaş grubunu seç.',
      ),
      OnboardingStep.goal => (
        'Neyi prova etmek istersin?',
        'Günlük hayatından bir konuşma durumu seç. Bu seçim ilk pratiğine yön verir.',
      ),
      OnboardingStep.privacy => (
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
            key: ValueKey(step),
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
            children: [
              _StepIndicator(
                step: step.index,
                count: OnboardingStep.values.length,
              ),
              const SizedBox(height: 24),
              Text(title, style: Theme.of(context).textTheme.headlineMedium),
              const SizedBox(height: 10),
              Text(description, style: const TextStyle(color: SozColors.muted)),
              const SizedBox(height: 24),
              switch (step) {
                OnboardingStep.age => _ageChoices(draft),
                OnboardingStep.goal => _goalChoices(draft),
                OnboardingStep.privacy => _privacyChoices(context, draft),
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
                onPressed: !draft.canContinue || _saving ? null : _continue,
                child: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          semanticsLabel: 'Kaydediliyor',
                        ),
                      )
                    : Text(
                        step == OnboardingStep.privacy
                            ? (isEditing
                                  ? 'Tercihleri kaydet'
                                  : 'Misafir olarak başla')
                            : 'Devam et',
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ageChoices(OnboardingDraft draft) => RadioGroup<AgeGroup>(
    groupValue: draft.ageGroup,
    onChanged: _notifier.selectAge,
    child: Column(
      children: [
        for (final age in AgeGroup.values)
          _Choice(
            value: age,
            selected: draft.ageGroup == age,
            title: age.label,
            description: age == AgeGroup.minor
                ? 'Yaşına uygun yazılı pratikler'
                : 'Yazılı ve izin verdiğin sesli pratikler',
          ),
      ],
    ),
  );

  Widget _goalChoices(OnboardingDraft draft) => RadioGroup<PracticeGoal>(
    groupValue: draft.goal,
    onChanged: _notifier.selectGoal,
    child: Column(
      children: [
        for (final goal in PracticeGoal.values)
          _Choice(
            value: goal,
            selected: draft.goal == goal,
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

  Widget _privacyChoices(BuildContext context, OnboardingDraft draft) => Column(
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
          value: draft.acceptLocalProfile,
          onChanged: _saving ? null : _notifier.setProfileConsent,
        ),
      ),
      const SizedBox(height: 20),
      Text(
        'İsteğe bağlı ses izinleri',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 8),
      PrivacyControls(
        isAdult: draft.ageGroup == AgeGroup.adult,
        localAudioAllowed: draft.allowLocalAudio,
        speechAnalysisAllowed: draft.allowSpeechAnalysis,
        onLocalAudioChanged: _saving ? null : _notifier.setLocalAudio,
        onSpeechAnalysisChanged: _saving ? null : _notifier.setSpeechAnalysis,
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
