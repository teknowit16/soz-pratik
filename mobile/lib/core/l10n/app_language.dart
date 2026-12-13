import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/core/data/local_database.dart';

enum AppLanguage {
  system(null),
  tr(Locale('tr')),
  en(Locale('en'));

  const AppLanguage(this.locale);

  /// `null` follows the device language through [resolveAppLocale].
  final Locale? locale;
}

const appLocales = [Locale('tr'), Locale('en')];

/// Turkish and English are supported; any other device language falls back to
/// English, the more widely understood of the two.
Locale resolveAppLocale(List<Locale>? deviceLocales) {
  for (final locale in deviceLocales ?? const <Locale>[]) {
    for (final supported in appLocales) {
      if (supported.languageCode == locale.languageCode) return supported;
    }
  }
  return const Locale('en');
}

final appLanguageProvider =
    AsyncNotifierProvider<AppLanguageNotifier, AppLanguage>(
      AppLanguageNotifier.new,
    );

final class AppLanguageNotifier extends AsyncNotifier<AppLanguage> {
  static const storageKey = 'settings.language';

  @override
  Future<AppLanguage> build() async {
    final stored = await ref.watch(localDatabaseProvider).read(storageKey);
    return AppLanguage.values.asNameMap()[stored] ?? AppLanguage.system;
  }

  Future<void> select(AppLanguage language) async {
    await ref.read(localDatabaseProvider).write(storageKey, language.name);
    if (ref.mounted) state = AsyncData(language);
  }
}
