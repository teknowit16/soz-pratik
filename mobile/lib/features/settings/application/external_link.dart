import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens web pages outside the app. Defined as an interface so tests (and
/// platforms without a browser) can substitute it.
abstract interface class ExternalLinkLauncher {
  /// Returns whether [url] was opened. Never throws.
  Future<bool> open(Uri url);
}

/// Only absolute https links with a host may leave the app.
bool isSafeExternalUrl(Uri url) =>
    url.isScheme('https') && url.host.isNotEmpty && url.userInfo.isEmpty;

final class SystemLinkLauncher implements ExternalLinkLauncher {
  const SystemLinkLauncher();

  @override
  Future<bool> open(Uri url) async {
    if (!isSafeExternalUrl(url)) return false;
    try {
      return await launchUrl(url, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}

final externalLinkLauncherProvider = Provider<ExternalLinkLauncher>(
  (ref) => const SystemLinkLauncher(),
);
