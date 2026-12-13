import 'package:flutter/widgets.dart';

/// Bilingual content text shipped in JSON assets (`{"tr": "...", "en": "..."}`).
///
/// UI strings belong in ARB files; this type is only for curriculum content,
/// which is authored per exercise and validated when the catalog loads.
@immutable
final class LocalizedText {
  const LocalizedText({required this.tr, required this.en});

  factory LocalizedText.fromJson(Object? json, String path) {
    if (json is! Map<String, Object?>) {
      throw ContentFormatException(path, 'expected {"tr", "en"} object');
    }
    String read(String code) {
      final value = json[code];
      if (value is! String || value.trim().isEmpty) {
        throw ContentFormatException('$path.$code', 'expected non-empty text');
      }
      return value;
    }

    final unknown = json.keys.where((key) => key != 'tr' && key != 'en');
    if (unknown.isNotEmpty) {
      throw ContentFormatException(path, 'unknown keys ${unknown.toList()}');
    }
    return LocalizedText(tr: read('tr'), en: read('en'));
  }

  final String tr;
  final String en;

  String resolve(Locale locale) => locale.languageCode == 'en' ? en : tr;

  Map<String, String> toJson() => {'tr': tr, 'en': en};

  @override
  bool operator ==(Object other) =>
      other is LocalizedText && other.tr == tr && other.en == en;

  @override
  int get hashCode => Object.hash(tr, en);

  @override
  String toString() => tr;
}

/// Raised when bundled content does not match its schema. [path] is a
/// JSON-path-like location such as `galaxies[2].levels[0].exercises[1].id`.
final class ContentFormatException implements Exception {
  const ContentFormatException(this.path, this.message);

  final String path;
  final String message;

  @override
  String toString() => 'ContentFormatException($path): $message';
}

extension LocalizedTextContext on BuildContext {
  /// Resolves bundled content text for the active app locale.
  String localized(LocalizedText text) =>
      text.resolve(Localizations.localeOf(this));
}
