import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

const coachApiPath = '/api/coach';

/// Where coach requests go.
///
/// On the web the app is served by the same Next.js server, so the endpoint is
/// always same-origin and `coachBaseUrl` is ignored. On mobile `coachBaseUrl`
/// must be an `https` origin (or the full endpoint); an empty or invalid value
/// returns null and the app uses the scripted offline coach.
Uri? resolveCoachEndpoint({
  required bool isWeb,
  required Uri webBase,
  required Object? configured,
}) {
  if (isWeb) return webBase.resolve(coachApiPath);
  if (configured is! String || configured.trim().isEmpty) return null;
  final uri = Uri.tryParse(configured.trim());
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment) {
    return null;
  }
  final path = uri.path.endsWith('/')
      ? uri.path.substring(0, uri.path.length - 1)
      : uri.path;
  return uri.replace(
    path: path.endsWith(coachApiPath) ? path : '$path$coachApiPath',
  );
}

Future<Object?> _readConfiguredBaseUrl() async {
  try {
    final config = jsonDecode(
      await rootBundle.loadString('assets/config.json'),
    );
    return config is Map<String, Object?> ? config['coachBaseUrl'] : null;
  } on FlutterError {
    return null;
  } on FormatException {
    return null;
  }
}

final coachEndpointProvider = FutureProvider<Uri?>(
  (ref) async => resolveCoachEndpoint(
    isWeb: kIsWeb,
    webBase: Uri.base,
    configured: kIsWeb ? null : await _readConfiguredBaseUrl(),
  ),
);
