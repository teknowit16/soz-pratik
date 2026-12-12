import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'coach_script.dart';

enum CoachReplyId { standard, alternate }

Uri? parseCoachEndpoint(Object? value) {
  if (value is! String || value.trim().isEmpty) return null;
  final uri = Uri.tryParse(value.trim());
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.host.isEmpty ||
      uri.authority.contains('@') ||
      uri.hasQuery ||
      uri.hasFragment) {
    return null;
  }
  return uri;
}

final coachEndpointProvider = FutureProvider.autoDispose<Uri?>((ref) async {
  try {
    final config = jsonDecode(
      await rootBundle.loadString('assets/config.json'),
    );
    return config is Map<String, Object?>
        ? parseCoachEndpoint(config['coachBaseUrl'])
        : null;
  } on FlutterError {
    return null;
  } on FormatException {
    return null;
  }
});

final coachProxyProvider = Provider.autoDispose<CoachProxy>(
  (ref) => CoachProxy(),
);

/// Optionally picks between two prewritten, scenario-specific replies.
///
/// The request contract contains only the scenario and the one-based step.
/// The only supported reply JSON is {"replyId":"standard"} or
/// {"replyId":"alternate"}. No returned text becomes a chat message.
class CoachProxy {
  CoachProxy({
    http.Client Function()? createClient,
    this.timeout = const Duration(seconds: 5),
  }) : _createClient = createClient ?? http.Client.new;

  static const _responseLimit = 1024;
  final http.Client Function() _createClient;
  final Duration timeout;

  Future<CoachReplyId> selectReply(
    Uri endpoint,
    CoachScenario scenario,
    int step,
  ) async {
    if (parseCoachEndpoint(endpoint.toString()) == null ||
        step < 1 ||
        step > scenario.steps.length) {
      throw const FormatException('Geçersiz koç isteği.');
    }

    final client = _createClient();
    try {
      return await _select(client, endpoint, scenario, step).timeout(timeout);
    } finally {
      client.close();
    }
  }

  Future<CoachReplyId> _select(
    http.Client client,
    Uri endpoint,
    CoachScenario scenario,
    int step,
  ) async {
    final request = http.Request('POST', endpoint)
      ..followRedirects = false
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'application/json'
      ..body = jsonEncode({'scenario': scenario.name, 'step': step});
    final response = await client.send(request);
    if (response.statusCode != 200 ||
        response.headers['content-type']
                ?.split(';')
                .first
                .trim()
                .toLowerCase() !=
            'application/json' ||
        (response.contentLength ?? 0) > _responseLimit) {
      throw const FormatException('Geçersiz koç yanıtı.');
    }

    final bytes = <int>[];
    await for (final chunk in response.stream) {
      if (bytes.length + chunk.length > _responseLimit) {
        throw const FormatException('Koç yanıtı çok uzun.');
      }
      bytes.addAll(chunk);
    }
    final body = jsonDecode(utf8.decode(bytes));
    if (body is! Map<String, Object?> || body.length != 1) {
      throw const FormatException('Geçersiz koç yanıtı.');
    }

    return switch (body['replyId']) {
      'standard' => CoachReplyId.standard,
      'alternate' => CoachReplyId.alternate,
      _ => throw const FormatException('Tanımsız koç yanıtı.'),
    };
  }
}
