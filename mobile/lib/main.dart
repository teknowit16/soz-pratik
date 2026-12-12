import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/assessment/assessment.dart';
import 'package:soz_pratik/features/auth/auth.dart';
import 'package:soz_pratik/features/coach/coach.dart';
import 'package:soz_pratik/features/curriculum/curriculum.dart';
import 'package:soz_pratik/features/daily/daily.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/progress/progress.dart';
import 'package:soz_pratik/routes/recordings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    final license = await rootBundle.loadString(
      'assets/fonts/Fraunces-OFL.txt',
    );
    yield LicenseEntryWithLineBreaks(const ['Fraunces'], license);
  });
  runApp(const ProviderScope(child: SozApp()));
}

class SozApp extends StatelessWidget {
  const SozApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'söz.',
    debugShowCheckedModeBanner: false,
    locale: const Locale('tr'),
    supportedLocales: const [Locale('tr')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: sozTheme(),
    home: const _SozShell(),
  );
}

class _SozShell extends ConsumerStatefulWidget {
  const _SozShell();

  @override
  ConsumerState<_SozShell> createState() => _SozShellState();
}

class _SozShellState extends ConsumerState<_SozShell> {
  int _tab = 0;

  void _goTo(int tab) => setState(() => _tab = tab);

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(guestSessionProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: switch (_tab) {
              0 => DailyScreen(
                openPath: () => _goTo(1),
                openLesson: (lesson) =>
                    _open(LessonDetailScreen(lesson: lesson)),
                openCafe: () => _open(const PracticeRoomScreen(cafe: true)),
                openRecorder: () => _open(const RecorderScreen()),
                openCoach: () => _open(const PracticeRoomScreen()),
              ),
              1 => const LearningPathScreen(),
              2 => ProgressScreen(onOpenDaily: () => _goTo(0)),
              _ => _SettingsScreen(
                openProfile: () => _open(
                  Scaffold(
                    appBar: AppBar(title: const Text('Ayarlar')),
                    body: const ProfileSettingsScreen(),
                  ),
                ),
                openOnboarding: () => _open(
                  GuestOnboardingScreen(
                    onDone: () {
                      Navigator.of(context).pop();
                      _goTo(0);
                    },
                  ),
                ),
                openAssessment: () => _open(const RecordingsScreen()),
              ),
            },
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: _goTo,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Günlük',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            label: 'Öğrenme Yolu',
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            label: 'Geçmiş',
          ),
          NavigationDestination(icon: Icon(Icons.tune), label: 'Ayarlar'),
        ],
      ),
    );
  }
}

class _SettingsScreen extends StatelessWidget {
  const _SettingsScreen({
    required this.openProfile,
    required this.openOnboarding,
    required this.openAssessment,
  });

  final VoidCallback openProfile;
  final VoidCallback openOnboarding;
  final VoidCallback openAssessment;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(24),
    children: [
      Text('Ayarlar', style: Theme.of(context).textTheme.displaySmall),
      const SizedBox(height: 8),
      const Text('Pratiğini ve gizlilik tercihlerini yönet.'),
      const SizedBox(height: 16),
      const WeeklyTargetTile(),
      ListTile(
        leading: const Icon(Icons.person_outline),
        title: const Text('Profil ve gizlilik'),
        subtitle: const Text('Bilgilerin, KVKK metni ve izinler'),
        trailing: const Icon(Icons.chevron_right),
        onTap: openProfile,
      ),
      ListTile(
        leading: const Icon(Icons.flag_outlined),
        title: const Text('Başlangıç tercihleri'),
        subtitle: const Text('Yaş grubu ve konuşma hedefi'),
        trailing: const Icon(Icons.chevron_right),
        onTap: openOnboarding,
      ),
      ListTile(
        leading: const Icon(Icons.mic_none),
        title: const Text('Ses kayıtları'),
        subtitle: const Text('Başlangıç kaydı ve değerlendirme'),
        trailing: const Icon(Icons.chevron_right),
        onTap: openAssessment,
      ),
      const SizedBox(height: 14),
      const Text(
        'Misafir olarak, hesap açmadan kullanıyorsun.',
        style: TextStyle(color: SozColors.muted),
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: TextButton(
          onPressed: () =>
              showLicensePage(context: context, applicationName: 'söz.'),
          child: const Text('Açık kaynak lisansları'),
        ),
      ),
    ],
  );
}
