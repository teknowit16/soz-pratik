import 'intake_ids.dart';

/// The model's narrative. Local scores stay beside it and are not overwritten.
final class IntakeNarrative {
  const IntakeNarrative({
    required this.summary,
    required this.strengths,
    required this.priorities,
    required this.startLevel,
    required this.techniques,
    required this.situations,
    required this.weeklyTarget,
    required this.flags,
    required this.disclaimer,
  });

  final String summary;
  final List<String> strengths;
  final List<String> priorities;
  final int startLevel;
  final List<IntakeTechnique> techniques;
  final List<IntakeSituation> situations;
  final int weeklyTarget;
  final List<IntakeFlagNote> flags;
  final String disclaimer;

  Map<String, Object?> toJson() => {
    'summary': summary,
    'strengths': strengths,
    'priorities': priorities,
    'startLevel': startLevel,
    'techniques': [for (final item in techniques) item.name],
    'situations': [for (final item in situations) item.name],
    'weeklyTarget': weeklyTarget,
    'flags': [for (final flag in flags) flag.toJson()],
    'disclaimer': disclaimer,
  };

  /// Null when the payload would have to be invented to look complete.
  static IntakeNarrative? tryParse(Object? json) {
    if (json is! Map) return null;
    final map = json.cast<Object?, Object?>();
    final summary = _line(map['summary'], 600);
    final disclaimer = _line(map['disclaimer'], 400);
    final strengths = _lines(map['strengths'], 4, 240);
    final priorities = _lines(map['priorities'], 4, 240);
    final level = map['startLevel'];
    final target = map['weeklyTarget'];
    if (summary == null ||
        summary.length < 20 ||
        disclaimer == null ||
        disclaimer.length < 10 ||
        strengths.isEmpty ||
        priorities.isEmpty ||
        level is! num ||
        target is! num) {
      return null;
    }
    final startLevel = level.toInt();
    final weeklyTarget = target.toInt();
    if (startLevel < intakeMinLevel ||
        startLevel > intakeMaxLevel ||
        !intakeWeeklyTargets.contains(weeklyTarget)) {
      return null;
    }
    final flags = _flags(map['flags']);
    if (flags == null) return null;
    return IntakeNarrative(
      summary: summary,
      strengths: strengths,
      priorities: priorities,
      startLevel: startLevel,
      techniques: _enums(
        IntakeTechnique.values,
        map['techniques'],
        intakeMaxTechniques,
      ),
      situations: _enums(
        IntakeSituation.values,
        map['situations'],
        intakeMaxSituations,
      ),
      weeklyTarget: weeklyTarget,
      flags: flags,
      disclaimer: disclaimer,
    );
  }
}

final class IntakeFlagNote {
  const IntakeFlagNote({required this.id, required this.reason});

  final IntakeFlag id;
  final String reason;

  Map<String, Object?> toJson() => {'id': id.name, 'reason': reason};
}

String? _line(Object? raw, int maxChars) {
  if (raw is! String) return null;
  final cleaned = raw
      .replaceAll(RegExp(r'[\u0000-\u001F\u007F]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (cleaned.isEmpty) return null;
  final chars = cleaned.runes.toList();
  if (chars.length <= maxChars) return cleaned;
  return String.fromCharCodes(chars.take(maxChars));
}

List<String> _lines(Object? raw, int maxItems, int maxChars) {
  if (raw is! List) return const [];
  final lines = <String>[];
  for (final item in raw) {
    final line = _line(item, maxChars);
    if (line == null || line.length < 2 || lines.contains(line)) continue;
    lines.add(line);
    if (lines.length == maxItems) break;
  }
  return lines;
}

List<T> _enums<T extends Enum>(List<T> values, Object? raw, int max) {
  if (raw is! List) return const [];
  final parsed = <T>[];
  for (final item in raw) {
    if (item is! String) continue;
    for (final value in values) {
      if (value.name == item && !parsed.contains(value)) {
        parsed.add(value);
        break;
      }
    }
    if (parsed.length == max) break;
  }
  return parsed;
}

List<IntakeFlagNote>? _flags(Object? raw) {
  if (raw == null) return const [];
  if (raw is! List) return null;
  final notes = <IntakeFlagNote>[];
  for (final item in raw) {
    if (item is! Map) return null;
    final id = item['id'];
    final reason = _line(item['reason'], 240);
    IntakeFlag? flag;
    if (id is String) {
      for (final value in IntakeFlag.values) {
        if (value.name == id) flag = value;
      }
    }
    if (flag == null || reason == null || reason.length < 2) return null;
    if (notes.any((note) => note.id == flag)) continue;
    notes.add(IntakeFlagNote(id: flag, reason: reason));
    if (notes.length == intakeMaxFlags) break;
  }
  return notes;
}
