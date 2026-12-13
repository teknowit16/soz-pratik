import 'package:flutter/foundation.dart';

/// The phone app has no `Sec-Fetch-Site` header, so it names its own origin.
/// Browsers forbid setting `Origin` from script and already send the header.
void stampNativeOrigin(Map<String, String> headers, Uri endpoint) {
  if (kIsWeb) return;
  headers['Origin'] = endpoint.origin;
}
