import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../domain/user_model.dart';
import 'privacy_controls.dart';
import 'profile_labels.dart';
import 'profile_state.dart';

class ProfileSettingsScreen extends ConsumerWidget {
  const ProfileSettingsScreen({super.key, this.onOpenOnboarding});

  final VoidCallback? onOpenOnboarding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileStateProvider);
    final theme = Theme.of(context);
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
            children: [
              Text(
                'KENDİ RİTMİN',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: SozColors.green,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              Text('Profil ve ayarlar', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 8),
              const Text(
                'Misafir profilini ve gizlilik tercihlerini yönet.',
                style: TextStyle(color: SozColors.muted),
              ),
              const SizedBox(height: 24),
              profile.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(
                    semanticsLabel: 'Yükleniyor',
                  ),
                ),
                error: (_, _) => _SettingsCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Profil açılamadı.'),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () => ref.invalidate(profileStateProvider),
                        child: const Text('Tekrar dene'),
                      ),
                    ],
                  ),
                ),
                data: (user) => user.onboardingCompleted
                    ? _ProfileEditor(key: ValueKey(user.id), user: user)
                    : _SettingsCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Misafir profilin',
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Hesap açmadan pratik yapabilirsin. Profil ve ses '
                              'tercihlerini yönetmek için misafir kurulumunu '
                              'tamamla. Şu an ses saklama ve analiz kapalı.',
                            ),
                            if (onOpenOnboarding != null) ...[
                              const SizedBox(height: 12),
                              OutlinedButton(
                                onPressed: onOpenOnboarding,
                                child: const Text('Misafir kurulumunu aç'),
                              ),
                            ],
                          ],
                        ),
                      ),
              ),
              const SizedBox(height: 18),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => showPrivacyNotice(context),
                  icon: const Icon(Icons.info_outline_rounded, size: 18),
                  label: const Text('KVKK ve gizlilik metnini oku'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileEditor extends ConsumerStatefulWidget {
  const _ProfileEditor({super.key, required this.user});

  final UserModel user;

  @override
  ConsumerState<_ProfileEditor> createState() => _ProfileEditorState();
}

class _ProfileEditorState extends ConsumerState<_ProfileEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user.displayName);
  bool _saving = false;
  String? _message;
  bool _error = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _saveName() async {
    if (_saving || !(_form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    await _save(
      (state) => state.updateName(_name.text),
      success: 'Adın kaydedildi.',
      failure: 'Adın kaydedilemedi. Yeniden deneyebilirsin.',
    );
  }

  Future<void> _confirmWithdrawal() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Profil onayı geri alınsın mı?'),
        content: const Text(
          'Adın, yaş grubun ve pratik hedefin silinir; ses saklama ve analiz '
          'izinlerin kapanır. Hesapsız pratik yapmaya devam edebilirsin. '
          'Mevcut ses kayıtların kalır; bunları Ses kayıtları bölümünden '
          'ayrıca silebilirsin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Onayı geri al'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _save(
      (state) => state.withdrawProfileConsent(),
      success: 'Profil onayı geri alındı.',
      failure: 'Profil onayı geri alınamadı. Yeniden deneyebilirsin.',
    );
  }

  Future<void> _save(
    Future<void> Function(ProfileState) update, {
    required String success,
    required String failure,
  }) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _message = null;
      _error = false;
    });
    try {
      await update(ref.read(profileStateProvider.notifier));
      if (mounted) setState(() => _message = success);
    } catch (_) {
      if (mounted) {
        setState(() {
          _message = failure;
          _error = true;
        });
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _SettingsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Misafir profili',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text('Yaş grubu: ${widget.user.ageGroup!.label}'),
            Text('Pratik hedefi: ${widget.user.goal!.label}'),
            const SizedBox(height: 20),
            Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    key: const ValueKey('profile-name'),
                    controller: _name,
                    validator: validateDisplayName,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _saveName(),
                    decoration: const InputDecoration(
                      labelText: 'Ad ya da takma ad',
                      helperText: 'İstersen bir takma ad ekleyebilirsin.',
                      helperMaxLines: 2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _saving ? null : _saveName,
                    child: const Text('Adı kaydet'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      Text(
        'Gizlilik tercihleri',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      const SizedBox(height: 8),
      const Text('İsteğe bağlı izinleri istediğin zaman kapatabilirsin.'),
      const SizedBox(height: 12),
      PrivacyControls(
        isAdult: widget.user.ageGroup == AgeGroup.adult,
        localAudioAllowed: widget.user.localAudioAllowed,
        speechAnalysisAllowed: widget.user.speechAnalysisAllowed,
        onLocalAudioChanged: _saving
            ? null
            : (allowed) => _save(
                (state) => state.setLocalAudioAllowed(allowed),
                success: 'Ses saklama tercihin güncellendi.',
                failure: 'Ses saklama tercihin güncellenemedi.',
              ),
        onSpeechAnalysisChanged: _saving
            ? null
            : (allowed) => _save(
                (state) => state.setSpeechAnalysisAllowed(allowed),
                success: 'Konuşma analizi tercihin güncellendi.',
                failure: 'Konuşma analizi tercihin güncellenemedi.',
              ),
      ),
      const SizedBox(height: 12),
      OutlinedButton(
        onPressed: _saving ? null : _confirmWithdrawal,
        child: const Text('Profil onayını geri al'),
      ),
      if (_message case final message?) ...[
        const SizedBox(height: 12),
        Semantics(
          liveRegion: true,
          child: Text(
            message,
            style: TextStyle(
              color: _error
                  ? Theme.of(context).colorScheme.error
                  : SozColors.green,
            ),
          ),
        ),
      ],
    ],
  );
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: SozColors.line),
    ),
    padding: const EdgeInsets.all(18),
    child: child,
  );
}
