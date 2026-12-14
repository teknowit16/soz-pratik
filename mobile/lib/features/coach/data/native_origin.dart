import 'package:flutter/foundation.dart';

/// The phone app is not a browser, so it sends the same site marker a
/// user-agent request would. A bare Origin is not enough: any client can
/// invent one. Browsers set Sec-Fetch-Site themselves and forbid scripts
/// from changing it, so this stamp stays off the web build.
void stampNativeOrigin(Map<String, String> headers, Uri endpoint) {
  if (kIsWeb) return;
  headers['Origin'] = endpoint.origin;
  headers['Sec-Fetch-Site'] = 'none';
}
