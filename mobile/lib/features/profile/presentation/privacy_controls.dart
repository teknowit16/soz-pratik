import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

class PrivacyControls extends StatelessWidget {
  const PrivacyControls({
    super.key,
    required this.isAdult,
    required this.localAudioAllowed,
    required this.speechAnalysisAllowed,
    required this.onLocalAudioChanged,
    required this.onSpeechAnalysisChanged,
  });

  final bool isAdult;
  final bool localAudioAllowed;
  final bool speechAnalysisAllowed;
  final ValueChanged<bool>? onLocalAudioChanged;
  final ValueChanged<bool>? onSpeechAnalysisChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (!isAdult) ...[
        const _Notice(
          icon: Icons.shield_outlined,
          text:
              '18 yaş altında ses saklama ve konuşma analizi kapalıdır. '
              'Yazılı provaları kullanabilirsin.',
        ),
        const SizedBox(height: 12),
      ],
      Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: SozColors.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            SwitchListTile(
              key: const ValueKey('privacy-local-audio'),
              title: const Text('Sesi cihazda sakla'),
              subtitle: const Text(
                'Seçtiğinde ses kayıtlarını daha sonra dinleyebilirsin.',
              ),
              value: isAdult && localAudioAllowed,
              onChanged: isAdult ? onLocalAudioChanged : null,
            ),
            const Divider(height: 1, color: SozColors.line),
            SwitchListTile(
              key: const ValueKey('privacy-analysis'),
              title: const Text('Konuşma analizine izin ver'),
              subtitle: const Text(
                'Sesli provanın analiz edilmesine ayrıca izin verir.',
              ),
              value: isAdult && speechAnalysisAllowed,
              onChanged: isAdult ? onSpeechAnalysisChanged : null,
            ),
            const Divider(height: 1, color: SozColors.line),
            const SwitchListTile(
              key: ValueKey('privacy-cloud'),
              title: Text('Bulutta ses sakla'),
              subtitle: Text(
                'Kullanılamıyor · Bulut depolama yapılandırılmadı.',
              ),
              value: false,
              onChanged: null,
            ),
            const Divider(height: 1, color: SozColors.line),
            const SwitchListTile(
              key: ValueKey('privacy-usage-logs'),
              title: Text('Kullanım günlükleri'),
              subtitle: Text(
                'Bu sürüm kullanım günlüğü veya analitik toplamaz.',
              ),
              value: false,
              onChanged: null,
            ),
          ],
        ),
      ),
    ],
  );
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: SozColors.mint,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: SozColors.green),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    ),
  );
}

Future<void> showPrivacyNotice(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      backgroundColor: SozColors.paper,
      builder: (context) => const FractionallySizedBox(
        heightFactor: 0.85,
        child: SafeArea(top: false, child: _PrivacyNoticeContents()),
      ),
    );

class _PrivacyNoticeContents extends StatelessWidget {
  const _PrivacyNoticeContents();

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
    children: [
      Text(
        'KVKK ve gizlilik',
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 12),
      const Text('Misafir kurulumu sırasında veri tercihlerin şöyle işler.'),
      const SizedBox(height: 20),
      const _PolicySection(
        title: 'Cihazdaki misafir profili',
        description:
            'Söz, rastgele bir misafir kimliği oluşturur. Seçtiğin yaş grubu, '
            'pratik hedefi ve izin kararların bu profilde cihazında saklanır. '
            'Ayarlara eklersen adın ya da takma adın da cihazında saklanır. '
            'Hesap, iletişim bilgisi veya doğum tarihi istenmez.',
      ),
      const _PolicySection(
        title: 'Ses tercihleri',
        description:
            'Ses kaydını cihazda saklama ve konuşma analizi birbirinden ayrı '
            've isteğe bağlıdır. Bunları açmadan yazılı pratik yapabilirsin. '
            'Buluta ses kaydı yükleme bu sürümde yoktur.',
      ),
      const _PolicySection(
        title: 'Kararlarını değiştirme',
        description:
            'İzinleri ve profil onayını Ayarlar’dan geri alabilirsin. '
            'Profil onayını geri aldığında adın, yaş grubun ve hedefin silinir; '
            'mevcut ses kayıtlarını Ses kayıtları bölümünden ayrıca silebilirsin. '
            'İzin kararları yalnızca cihazında kaydedilir. Bu sürüm kullanım '
            'günlüğü veya analitik toplamaz.',
      ),
      const SizedBox(height: 8),
      FilledButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Kapat'),
      ),
    ],
  );
}

class _PolicySection extends StatelessWidget {
  const _PolicySection({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(description),
      ],
    ),
  );
}
