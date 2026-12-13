import 'package:flutter/foundation.dart';

enum ThoughtFeeling { anxious, embarrassed, frustrated, sad, angry, tense }

/// One CBT thought record: a situation, the automatic thought it triggered,
/// how it felt, the evidence, a balanced thought and the feeling re-rated.
@immutable
final class ThoughtEntry {
  ThoughtEntry({
    required this.id,
    required this.createdAt,
    required this.situation,
    required this.thought,
    required Iterable<ThoughtFeeling> feelings,
    required this.intensityBefore,
    required this.evidenceFor,
    required this.evidenceAgainst,
    required this.balanced,
    required this.intensityAfter,
  }) : feelings = Set.unmodifiable(feelings);

  static const maxTextLength = 500;
  static const maxEntries = 100;

  final String id;
  final DateTime createdAt;
  final String situation;
  final String thought;
  final Set<ThoughtFeeling> feelings;

  /// Feeling intensity 0–100 before and after the record.
  final int intensityBefore;
  final String evidenceFor;
  final String evidenceAgainst;
  final String balanced;
  final int intensityAfter;

  int get change => intensityAfter - intensityBefore;
}

abstract interface class ThoughtRecordRepository {
  /// Saved entries, newest first; unreadable data loads as an empty list.
  Future<List<ThoughtEntry>> load();

  Future<List<ThoughtEntry>> add(ThoughtEntry entry);

  Future<List<ThoughtEntry>> delete(String id);
}

enum ThoughtStep { situation, thought, feelings, evidence, balanced, rerate }

/// The guided thought-record form, one step at a time. Each step validates
/// before the next opens; [build] produces the entry once all are done.
final class ThoughtRecordForm extends ChangeNotifier {
  ThoughtStep _step = ThoughtStep.situation;
  String _situation = '';
  String _thought = '';
  final _feelings = <ThoughtFeeling>{};
  int _intensityBefore = 60;
  String _evidenceFor = '';
  String _evidenceAgainst = '';
  String _balanced = '';
  int? _intensityAfter;

  ThoughtStep get step => _step;
  int get stepNumber => _step.index + 1;
  static int get stepCount => ThoughtStep.values.length;
  bool get isLastStep => _step == ThoughtStep.values.last;

  String get situation => _situation;
  String get thought => _thought;
  Set<ThoughtFeeling> get feelings => Set.unmodifiable(_feelings);
  int get intensityBefore => _intensityBefore;
  String get evidenceFor => _evidenceFor;
  String get evidenceAgainst => _evidenceAgainst;
  String get balanced => _balanced;

  /// Defaults to the "before" rating until the user moves it.
  int get intensityAfter => _intensityAfter ?? _intensityBefore;

  set situation(String value) => _set(() => _situation = _limit(value));
  set thought(String value) => _set(() => _thought = _limit(value));
  set evidenceFor(String value) => _set(() => _evidenceFor = _limit(value));
  set evidenceAgainst(String value) =>
      _set(() => _evidenceAgainst = _limit(value));
  set balanced(String value) => _set(() => _balanced = _limit(value));
  set intensityBefore(int value) =>
      _set(() => _intensityBefore = value.clamp(0, 100));
  set intensityAfter(int value) =>
      _set(() => _intensityAfter = value.clamp(0, 100));

  void toggleFeeling(ThoughtFeeling feeling) => _set(() {
    if (!_feelings.remove(feeling)) _feelings.add(feeling);
  });

  bool get canAdvance => isStepValid(_step);

  bool isStepValid(ThoughtStep step) => switch (step) {
    ThoughtStep.situation => _situation.trim().isNotEmpty,
    ThoughtStep.thought => _thought.trim().isNotEmpty,
    ThoughtStep.feelings => _feelings.isNotEmpty,
    ThoughtStep.evidence =>
      _evidenceFor.trim().isNotEmpty || _evidenceAgainst.trim().isNotEmpty,
    ThoughtStep.balanced => _balanced.trim().isNotEmpty,
    ThoughtStep.rerate => true,
  };

  bool get isComplete => isLastStep && ThoughtStep.values.every(isStepValid);

  void next() {
    if (!canAdvance || isLastStep) return;
    _step = ThoughtStep.values[_step.index + 1];
    notifyListeners();
  }

  void back() {
    if (_step.index == 0) return;
    _step = ThoughtStep.values[_step.index - 1];
    notifyListeners();
  }

  ThoughtEntry build({required String id, required DateTime now}) {
    if (!isComplete) throw StateError('thought record is incomplete');
    return ThoughtEntry(
      id: id,
      createdAt: now,
      situation: _situation.trim(),
      thought: _thought.trim(),
      feelings: ThoughtFeeling.values.where(_feelings.contains),
      intensityBefore: _intensityBefore,
      evidenceFor: _evidenceFor.trim(),
      evidenceAgainst: _evidenceAgainst.trim(),
      balanced: _balanced.trim(),
      intensityAfter: intensityAfter,
    );
  }

  void _set(VoidCallback change) {
    change();
    notifyListeners();
  }

  static String _limit(String value) =>
      value.length > ThoughtEntry.maxTextLength
      ? value.substring(0, ThoughtEntry.maxTextLength)
      : value;
}
