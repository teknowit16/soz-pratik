import 'package:flutter/foundation.dart';
import 'package:soz_pratik/features/journey/journey.dart';

enum LearnStage { cards, quiz, summary }

enum AnswerState { choosing, correct, incorrect }

/// Cards first, then a one-question-at-a-time quiz. A wrong answer shows the
/// explanation and the question comes back at the end of the round, so the
/// session only ends once every question has been answered correctly.
final class LearnSession extends ChangeNotifier {
  LearnSession(this.spec) {
    _queue.addAll(List.generate(spec.quiz.length, (i) => i));
  }

  final LearnSpec spec;

  LearnStage _stage = LearnStage.cards;
  int _card = 0;
  final _queue = <int>[];
  final _missed = <int>{};
  int? _selected;
  AnswerState _answer = AnswerState.choosing;

  LearnStage get stage => _stage;
  int get cardIndex => _card;
  int get cardCount => spec.cards.length;
  bool get isLastCard => _card >= spec.cards.length - 1;

  int get questionCount => spec.quiz.length;

  /// Index into [LearnSpec.quiz] of the question on screen.
  int? get currentQuestion => _queue.isEmpty ? null : _queue.first;
  int? get selectedOption => _selected;
  AnswerState get answerState => _answer;

  /// Questions answered correctly on the first attempt.
  int get firstTryCorrect => questionCount - _missed.length;

  /// Questions still to be answered correctly, including the current one.
  int get remainingQuestions => _queue.length;

  bool get isRetry => currentQuestion != null && _missed.contains(_queue.first);

  void showCard(int index) {
    if (_stage != LearnStage.cards) return;
    final clamped = index.clamp(0, spec.cards.length - 1);
    if (clamped == _card) return;
    _card = clamped;
    notifyListeners();
  }

  void nextCard() {
    if (_stage != LearnStage.cards) return;
    if (!isLastCard) {
      _card++;
    } else {
      _stage = _queue.isEmpty ? LearnStage.summary : LearnStage.quiz;
    }
    notifyListeners();
  }

  void previousCard() {
    if (_stage == LearnStage.cards && _card > 0) {
      _card--;
      notifyListeners();
    }
  }

  /// Returns to the cards from the quiz, e.g. to re-read before answering.
  void reviewCards() {
    if (_stage != LearnStage.quiz || _answer != AnswerState.choosing) return;
    _stage = LearnStage.cards;
    notifyListeners();
  }

  void select(int option) {
    final question = currentQuestion;
    if (_stage != LearnStage.quiz ||
        question == null ||
        _answer != AnswerState.choosing ||
        option < 0 ||
        option >= spec.quiz[question].options.length) {
      return;
    }
    _selected = option;
    notifyListeners();
  }

  void check() {
    final question = currentQuestion;
    final selected = _selected;
    if (question == null || selected == null) return;
    if (_answer != AnswerState.choosing) return;
    if (selected == spec.quiz[question].answer) {
      _answer = AnswerState.correct;
    } else {
      _answer = AnswerState.incorrect;
      _missed.add(question);
    }
    notifyListeners();
  }

  /// Moves on after feedback; a missed question returns at the end.
  void next() {
    if (_answer == AnswerState.choosing) return;
    final question = _queue.removeAt(0);
    if (_answer == AnswerState.incorrect) _queue.add(question);
    _selected = null;
    _answer = AnswerState.choosing;
    if (_queue.isEmpty) _stage = LearnStage.summary;
    notifyListeners();
  }
}
