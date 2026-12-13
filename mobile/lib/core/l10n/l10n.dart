import 'package:flutter/widgets.dart';
import 'package:soz_pratik/l10n/generated/app_localizations.dart';

export 'package:soz_pratik/l10n/generated/app_localizations.dart';

export 'app_language.dart';
export 'localized_text.dart';

extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
