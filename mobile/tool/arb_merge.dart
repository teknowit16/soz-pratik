import 'dart:convert';
import 'dart:io';

/// Feature-owned ARB parts live in `lib/l10n/parts/<area>_<locale>.arb` and
/// are merged into the single file per locale that `flutter gen-l10n` reads.
/// Splitting by area keeps parallel feature work free of merge conflicts.
const templateLocale = 'tr';
const supportedLocales = [templateLocale, 'en'];
const partsPath = 'lib/l10n/parts';
const outputPath = 'lib/l10n/arb';

final _partName = RegExp(r'^([a-z][a-z0-9_]*)_([a-z]{2})\.arb$');
final _placeholderUse = RegExp(r'\{\s*([A-Za-z_][A-Za-z0-9_]*)\s*[,}]');

final class ArbMergeResult {
  const ArbMergeResult(this.outputs, this.errors);

  /// File name (for example `app_tr.arb`) to merged JSON text.
  final Map<String, String> outputs;
  final List<String> errors;

  bool get isValid => errors.isEmpty;
}

String areaPrefix(String area) {
  final words = area.split('_');
  return words.first +
      words.skip(1).map((w) => w[0].toUpperCase() + w.substring(1)).join();
}

ArbMergeResult mergeArbParts(Directory partsDir) {
  final errors = <String>[];
  final parts = <String, Map<String, Map<String, Object?>>>{};

  final files = partsDir.listSync().whereType<File>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  for (final file in files) {
    final name = file.uri.pathSegments.last;
    final match = _partName.firstMatch(name);
    if (match == null) {
      errors.add('$name: expected <area>_<locale>.arb');
      continue;
    }
    final area = match.group(1)!;
    final locale = match.group(2)!;
    if (!supportedLocales.contains(locale)) {
      errors.add('$name: unsupported locale "$locale"');
      continue;
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(file.readAsStringSync());
    } on FormatException catch (error) {
      errors.add('$name: invalid JSON (${error.message})');
      continue;
    }
    if (decoded is! Map<String, Object?>) {
      errors.add('$name: root must be a JSON object');
      continue;
    }
    (parts[area] ??= {})[locale] = decoded;
  }

  final merged = {
    for (final locale in supportedLocales) locale: <String, Object?>{},
  };
  final areas = parts.keys.toList()..sort();
  for (final area in areas) {
    final prefix = areaPrefix(area);
    final byLocale = parts[area]!;
    final template = byLocale[templateLocale];
    if (template == null) {
      errors.add('$area: missing ${area}_$templateLocale.arb');
      continue;
    }
    final templateKeys = _messageKeys(template);
    for (final key in template.keys) {
      if (key.startsWith('@@')) {
        errors.add('$area/$templateLocale: remove "$key"; merge adds it');
      }
    }
    for (final key in templateKeys) {
      if (!key.startsWith(prefix) ||
          key.length == prefix.length ||
          key[prefix.length].toUpperCase() != key[prefix.length]) {
        errors.add('$area: key "$key" must start with "$prefix" + Capital');
      }
      final value = template[key];
      if (value is! String || value.trim().isEmpty) {
        errors.add('$area/$templateLocale: "$key" must be a non-empty string');
      }
      final meta = template['@$key'];
      if (meta is! Map<String, Object?> ||
          meta['description'] is! String ||
          (meta['description']! as String).trim().isEmpty) {
        errors.add('$area/$templateLocale: "@$key" needs a description');
      }
    }
    for (final key in template.keys.where((k) => k.startsWith('@'))) {
      if (key.startsWith('@@')) continue;
      if (!template.containsKey(key.substring(1))) {
        errors.add('$area/$templateLocale: orphan metadata "$key"');
      }
    }

    for (final locale in supportedLocales) {
      final messages = byLocale[locale];
      if (messages == null) {
        errors.add('$area: missing ${area}_$locale.arb');
        continue;
      }
      final keys = _messageKeys(messages);
      final missing = templateKeys.difference(keys);
      final extra = keys.difference(templateKeys);
      if (missing.isNotEmpty) {
        errors.add('$area/$locale: missing ${missing.toList()..sort()}');
      }
      if (extra.isNotEmpty) {
        errors.add('$area/$locale: unknown ${extra.toList()..sort()}');
      }
      for (final key in templateKeys.intersection(keys)) {
        final value = messages[key];
        if (value is! String || value.trim().isEmpty) {
          errors.add('$area/$locale: "$key" must be a non-empty string');
          continue;
        }
        final declared = _declaredPlaceholders(template['@$key']);
        final used = _usedPlaceholders(value);
        if (!_sameSet(declared, used)) {
          errors.add(
            '$area/$locale: "$key" uses ${used.toList()..sort()} '
            'but declares ${declared.toList()..sort()}',
          );
        }
      }
      for (final entry in messages.entries) {
        if (entry.key.startsWith('@@')) continue;
        if (entry.key.startsWith('@') && locale != templateLocale) continue;
        if (merged[locale]!.containsKey(entry.key)) {
          errors.add('$area/$locale: duplicate key "${entry.key}"');
        }
        merged[locale]![entry.key] = entry.value;
      }
    }
  }

  const encoder = JsonEncoder.withIndent('  ');
  return ArbMergeResult({
    for (final locale in supportedLocales)
      'app_$locale.arb':
          '${encoder.convert({'@@locale': locale, ...merged[locale]!})}\n',
  }, errors);
}

Set<String> _messageKeys(Map<String, Object?> messages) =>
    messages.keys.where((key) => !key.startsWith('@')).toSet();

Set<String> _declaredPlaceholders(Object? meta) {
  if (meta is! Map<String, Object?>) return const {};
  final placeholders = meta['placeholders'];
  return placeholders is Map<String, Object?>
      ? placeholders.keys.toSet()
      : const {};
}

Set<String> _usedPlaceholders(String message) {
  final used = <String>{};
  var depth = 0;
  for (var i = 0; i < message.length; i++) {
    final char = message[i];
    if (char == '{') {
      // Inside plural/select, `other{...}` opens branch text rather than a
      // placeholder; a selector word or `=n` directly precedes such braces.
      if (depth == 0 || !_precededBySelector(message, i)) {
        final match = _placeholderUse.matchAsPrefix(message, i);
        if (match != null) used.add(match.group(1)!);
      }
      depth++;
    } else if (char == '}') {
      depth--;
    }
  }
  return depth == 0 ? used : {...used, '<unbalanced braces>'};
}

bool _precededBySelector(String message, int index) {
  var i = index - 1;
  while (i >= 0 && message[i].trim().isEmpty) {
    i--;
  }
  return i >= 0 && RegExp('[A-Za-z0-9]').hasMatch(message[i]);
}

bool _sameSet(Set<String> a, Set<String> b) =>
    a.length == b.length && a.containsAll(b);
