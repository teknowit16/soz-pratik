import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../domain/coach_models.dart';
import 'coach_http_error.dart';
import 'native_origin.dart';

/// Speech to text and text to speech through the söz. server, which forwards
/// to xAI. Failures are always a [CoachException] subtype.
abstract interface class CoachVoiceRepository {
  /// Transcribes a WAV recording spoken in [locale] (`tr` or `en`).
  Future<String> transcribe(Uint8List wav, {required String locale});

  /// Speaks [text] and returns MP3 bytes.
  Future<Uint8List> speak(String text, {required String locale});
}

abstract final class CoachVoiceLimits {
  static const maxAudioBytes = 8 * 1024 * 1024;
  static const maxSpeechChars = 1200;
  static const maxSpeechAudioBytes = 6 * 1024 * 1024;
  static const maxTranscriptChars = 800;
}

class HttpCoachVoiceRepository implements CoachVoiceRepository {
  HttpCoachVoiceRepository({
    required Uri coachEndpoint,
    http.Client Function()? createClient,
    this.readAccessCode,
    this.readSessionToken,
    this.timeout = const Duration(seconds: 45),
  }) : _transcribe = _child(coachEndpoint, 'transcribe'),
       _speak = _child(coachEndpoint, 'speak'),
       _createClient = createClient ?? http.Client.new;

  final Uri _transcribe;
  final Uri _speak;
  final Duration timeout;
  final http.Client Function() _createClient;
  final Future<String?> Function()? readAccessCode;

  /// Optional `X-Soz-Session` from `POST /api/session`. Existing call sites
  /// omit it and keep sending only the practice code.
  final Future<String?> Function()? readSessionToken;

  static const _defaultRetryAfter = Duration(seconds: 30);

  Future<void> _stampAccessCode(Map<String, String> headers) async {
    final code = await readAccessCode?.call();
    if (code != null && code.isNotEmpty) headers['X-Coach-Code'] = code;
    final token = await readSessionToken?.call();
    if (token != null && token.isNotEmpty) headers['X-Soz-Session'] = token;
  }

  static Uri _child(Uri coachEndpoint, String name) {
    final base = coachEndpoint.path.endsWith('/')
        ? coachEndpoint.path.substring(0, coachEndpoint.path.length - 1)
        : coachEndpoint.path;
    return coachEndpoint.replace(path: '$base/$name');
  }

  @override
  Future<String> transcribe(Uint8List wav, {required String locale}) async {
    if (wav.length > CoachVoiceLimits.maxAudioBytes) {
      throw const CoachInvalidException('recording too large');
    }
    final request = http.MultipartRequest('POST', _transcribe)
      ..headers['Accept'] = 'application/json'
      ..fields['locale'] = locale
      ..files.add(
        http.MultipartFile.fromBytes('audio', wav, filename: 'speech.wav'),
      );
    stampNativeOrigin(request.headers, _transcribe);
    await _stampAccessCode(request.headers);
    final bytes = await _run(request, maxBytes: 64 * 1024);
    final Object? json;
    try {
      json = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      throw const CoachInvalidException('response is not JSON');
    }
    final text = json is Map<String, Object?> ? json['text'] : null;
    if (text is! String ||
        text.trim().isEmpty ||
        text.runes.length > CoachVoiceLimits.maxTranscriptChars) {
      throw const CoachInvalidException('invalid transcript');
    }
    return text.trim();
  }

  @override
  Future<Uint8List> speak(String text, {required String locale}) async {
    final clipped = text.runes.length > CoachVoiceLimits.maxSpeechChars
        ? String.fromCharCodes(text.runes.take(CoachVoiceLimits.maxSpeechChars))
        : text;
    final request = http.Request('POST', _speak)
      ..headers['Content-Type'] = 'application/json'
      ..headers['Accept'] = 'audio/mpeg'
      ..bodyBytes = utf8.encode(
        jsonEncode({'text': clipped, 'locale': locale}),
      );
    stampNativeOrigin(request.headers, _speak);
    await _stampAccessCode(request.headers);
    final bytes = await _run(
      request,
      maxBytes: CoachVoiceLimits.maxSpeechAudioBytes,
      expectAudio: true,
    );
    if (bytes.isEmpty) throw const CoachInvalidException('empty audio');
    return bytes;
  }

  Future<Uint8List> _run(
    http.BaseRequest request, {
    required int maxBytes,
    bool expectAudio = false,
  }) async {
    final client = _createClient();
    try {
      return await _exchange(
        client,
        request,
        maxBytes: maxBytes,
        expectAudio: expectAudio,
      ).timeout(timeout);
    } on CoachException {
      rethrow;
    } on TimeoutException catch (error) {
      throw CoachNetworkException(error);
    } on Exception catch (error) {
      throw CoachNetworkException(error);
    } finally {
      client.close();
    }
  }

  Future<Uint8List> _exchange(
    http.Client client,
    http.BaseRequest request, {
    required int maxBytes,
    required bool expectAudio,
  }) async {
    final response = await client.send(request);
    final status = response.statusCode;
    if (status == 429) {
      await response.stream.drain<void>();
      final seconds = int.tryParse(response.headers['retry-after'] ?? '');
      throw CoachRateLimitedException(
        seconds == null || seconds < 1
            ? _defaultRetryAfter
            : Duration(seconds: seconds.clamp(1, 300)),
      );
    }
    if (status == 503 || status == 401) {
      final failure = await coachExceptionForStatus(status, response.stream);
      throw failure ??
          (status == 503
              ? const CoachUnavailableException()
              : CoachInvalidException('HTTP $status'));
    }
    if (status == 422) {
      await response.stream.drain<void>();
      throw const CoachNoSpeechException();
    }
    if (status != 200) {
      await response.stream.drain<void>();
      throw status >= 500
          ? CoachNetworkException('HTTP $status')
          : CoachInvalidException('HTTP $status');
    }
    final type = response.headers['content-type']
        ?.split(';')
        .first
        .trim()
        .toLowerCase();
    final typeOk = expectAudio
        ? (type?.startsWith('audio/') ?? false)
        : type == 'application/json';
    if (!typeOk) {
      await response.stream.drain<void>();
      throw const CoachInvalidException('unexpected content type');
    }
    if ((response.contentLength ?? 0) > maxBytes) {
      await response.stream.drain<void>();
      throw const CoachInvalidException('response too large');
    }
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in response.stream) {
      if (bytes.length + chunk.length > maxBytes) {
        throw const CoachInvalidException('response too large');
      }
      bytes.add(chunk);
    }
    return bytes.takeBytes();
  }
}
