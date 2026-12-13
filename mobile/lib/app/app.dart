import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/auth/auth.dart';

import 'home_shell.dart';

class SozApp extends ConsumerWidget {
  const SozApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(appLanguageProvider).value ?? AppLanguage.system;
    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.commonAppName,
      debugShowCheckedModeBanner: false,
      locale: language.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      localeListResolutionCallback: (locales, _) => resolveAppLocale(locales),
      theme: sozTheme(),
      home: const FirstRunGate(child: HomeShell()),
    );
  }
}
