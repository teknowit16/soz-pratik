import 'package:flutter/foundation.dart';

/// One rung of a desensitisation hierarchy, rated in SUDS (subjective units
/// of distress, 0–100).
@immutable
final class LadderStep {
  const LadderStep({
    required this.id,
    required this.text,
    required this.suds,
    this.done = false,
  });

  static const minSuds = 0;
  static const maxSuds = 100;
  static const maxTextLength = 80;

  final String id;
  final String text;
  final int suds;
  final bool done;

  LadderStep copyWith({String? text, int? suds, bool? done}) => LadderStep(
    id: id,
    text: text ?? this.text,
    suds: suds ?? this.suds,
    done: done ?? this.done,
  );

  @override
  bool operator ==(Object other) =>
      other is LadderStep &&
      other.id == id &&
      other.text == text &&
      other.suds == suds &&
      other.done == done;

  @override
  int get hashCode => Object.hash(id, text, suds, done);
}

/// A saved fear ladder, always ordered from the easiest step to the hardest.
@immutable
final class FearLadder {
  FearLadder({required List<LadderStep> steps, required this.updatedAt})
    : steps = List.unmodifiable(sortBySuds(steps));

  static const maxSteps = 15;

  final List<LadderStep> steps;
  final DateTime updatedAt;

  int get doneCount => steps.where((s) => s.done).length;

  /// The easiest step not yet done: the one to practise next.
  LadderStep? get nextStep {
    for (final step in steps) {
      if (!step.done) return step;
    }
    return null;
  }

  FearLadder withDone(String stepId, bool done, DateTime now) => FearLadder(
    steps: [
      for (final step in steps)
        step.id == stepId ? step.copyWith(done: done) : step,
    ],
    updatedAt: now,
  );

  /// Stable ascending sort: equal ratings keep the order the user chose.
  static List<LadderStep> sortBySuds(Iterable<LadderStep> steps) {
    final indexed = steps.indexed.toList()
      ..sort((a, b) {
        final bySuds = a.$2.suds.compareTo(b.$2.suds);
        return bySuds != 0 ? bySuds : a.$1.compareTo(b.$1);
      });
    return [for (final (_, step) in indexed) step];
  }
}

abstract interface class LadderRepository {
  /// The saved ladder, or `null` when none exists or it cannot be read.
  Future<FearLadder?> load();

  Future<FearLadder> save(FearLadder ladder);

  /// Marks one step done or not done against the stored ladder. Returns
  /// `null` when the ladder no longer exists (for example after local data
  /// was cleared).
  Future<FearLadder?> setDone(String stepId, {required bool done});
}

enum LadderAddResult { added, empty, tooLong, duplicate, full }

enum LadderIssue { tooFewSteps, unrated }

/// A draft step; [suds] stays `null` until the user rates it.
@immutable
final class LadderDraftStep {
  const LadderDraftStep({
    required this.id,
    required this.text,
    this.suds,
    this.done = false,
  });

  final String id;
  final String text;
  final int? suds;
  final bool done;

  bool get isRated => suds != null;
}

/// Builds or edits a ladder: add suggested or custom steps, rate each in
/// SUDS, reorder, then save as a ladder sorted from easiest to hardest.
final class LadderEditor extends ChangeNotifier {
  LadderEditor({required this.minSteps, FearLadder? existing}) {
    if (existing != null) {
      for (final step in existing.steps) {
        _steps.add(
          LadderDraftStep(
            id: step.id,
            text: step.text,
            suds: step.suds,
            done: step.done,
          ),
        );
      }
    }
  }

  final int minSteps;
  final _steps = <LadderDraftStep>[];
  int _sequence = 0;

  List<LadderDraftStep> get steps => List.unmodifiable(_steps);
  int get length => _steps.length;
  bool get isFull => _steps.length >= FearLadder.maxSteps;

  bool contains(String text) {
    final key = _normalise(text);
    return _steps.any((s) => _normalise(s.text) == key);
  }

  LadderAddResult add(String text) {
    final trimmed = text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (trimmed.isEmpty) return LadderAddResult.empty;
    if (trimmed.length > LadderStep.maxTextLength) {
      return LadderAddResult.tooLong;
    }
    if (contains(trimmed)) return LadderAddResult.duplicate;
    if (isFull) return LadderAddResult.full;
    _steps.add(LadderDraftStep(id: _nextId(), text: trimmed));
    notifyListeners();
    return LadderAddResult.added;
  }

  void remove(String id) {
    final before = _steps.length;
    _steps.removeWhere((s) => s.id == id);
    if (_steps.length != before) notifyListeners();
  }

  /// Removes the step whose text matches [text]; used to untoggle a
  /// suggestion chip.
  void removeText(String text) {
    final key = _normalise(text);
    final before = _steps.length;
    _steps.removeWhere((s) => _normalise(s.text) == key);
    if (_steps.length != before) notifyListeners();
  }

  void rate(String id, int suds) {
    final value = suds.clamp(LadderStep.minSuds, LadderStep.maxSuds);
    final index = _steps.indexWhere((s) => s.id == id);
    if (index < 0 || _steps[index].suds == value) return;
    final step = _steps[index];
    _steps[index] = LadderDraftStep(
      id: step.id,
      text: step.text,
      suds: value,
      done: step.done,
    );
    notifyListeners();
  }

  void move(String id, int offset) {
    final from = _steps.indexWhere((s) => s.id == id);
    final to = from + offset;
    if (from < 0 || to < 0 || to >= _steps.length) return;
    final step = _steps.removeAt(from);
    _steps.insert(to, step);
    notifyListeners();
  }

  /// Orders rated steps from easiest to hardest; unrated steps stay last.
  void sortBySuds() {
    final indexed = _steps.indexed.toList()
      ..sort((a, b) {
        final sa = a.$2.suds ?? LadderStep.maxSuds + 1;
        final sb = b.$2.suds ?? LadderStep.maxSuds + 1;
        return sa != sb ? sa.compareTo(sb) : a.$1.compareTo(b.$1);
      });
    final sorted = [for (final (_, step) in indexed) step];
    if (listEquals(sorted, _steps)) return;
    _steps
      ..clear()
      ..addAll(sorted);
    notifyListeners();
  }

  int get unratedCount => _steps.where((s) => !s.isRated).length;

  LadderIssue? get issue {
    if (_steps.length < minSteps) return LadderIssue.tooFewSteps;
    if (unratedCount > 0) return LadderIssue.unrated;
    return null;
  }

  bool get canSave => issue == null;

  FearLadder toLadder(DateTime now) {
    if (!canSave) throw StateError('ladder is not ready: $issue');
    return FearLadder(
      steps: [
        for (final s in _steps)
          LadderStep(id: s.id, text: s.text, suds: s.suds!, done: s.done),
      ],
      updatedAt: now,
    );
  }

  String _nextId() {
    String id;
    do {
      id = 'step-${++_sequence}';
    } while (_steps.any((s) => s.id == id));
    return id;
  }

  static String _normalise(String text) =>
      text.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase();
}
