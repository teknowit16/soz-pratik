import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../domain/coach_models.dart';
import '../domain/coach_safety.dart';
import '../domain/speaking_situation.dart';
import 'coach_insight_controller.dart';
import 'coach_providers.dart';
import 'session_review_controller.dart';

/// Identifies one conversation. Two screens with equal configs share state.
@immutable
final class ChatConfig {
  const ChatConfig({
    required this.locale,
    required this.mode,
    required this.opening,
    this.scenario,
    this.goal,
    this.focus,
    this.turns,
  }) : assert(
         (mode == CoachMode.roleplay) == (scenario != null),
         'roleplay needs a scenario; free chat must not have one',
       ),
       assert(mode != CoachMode.sceneQuestions, 'not a chat mode');

  /// `tr` or `en`.
  final String locale;
  final CoachMode mode;
  final RoleplayScenario? scenario;

  /// The partner's scripted first line.
  final String opening;
  final String? goal;

  /// The technique the user starts with; can be changed with
  /// [ChatController.setFocus].
  final String? focus;

  /// User turns after which the conversation counts as finished; null means
  /// open-ended.
  final int? turns;

  @override
  bool operator ==(Object other) =>
      other is ChatConfig &&
      other.locale == locale &&
      other.mode == mode &&
      other.scenario == scenario &&
      other.opening == opening &&
      other.goal == goal &&
      other.focus == focus &&
      other.turns == turns;

  @override
  int get hashCode =>
      Object.hash(locale, mode, scenario, opening, goal, focus, turns);
}

@immutable
final class ChatEntry {
  const ChatEntry({
    required this.role,
    required this.text,
    this.source,
    this.safety,
    this.inContext = true,
    this.viaVoice = false,
  });

  final CoachRole role;
  final String text;

  /// Who wrote a partner reply; null for the scripted opening and user text.
  final CoachSource? source;
  final CoachSafety? safety;

  /// Whether the entry is part of the history sent with later requests.
  /// Crisis exchanges are kept visible but never forwarded.
  final bool inContext;

  /// The user's text came from a voice message.
  final bool viaVoice;
}

enum ChatPhase { idle, sending, failed, finished }

@immutable
final class ChatState {
  ChatState({
    required List<ChatEntry> entries,
    required this.phase,
    required this.completedTurns,
    this.focus,
    this.failure,
  }) : entries = List.unmodifiable(entries);

  final List<ChatEntry> entries;
  final ChatPhase phase;

  /// User turns the partner has answered (crisis and off-topic excluded).
  final int completedTurns;
  final String? focus;
  final CoachException? failure;

  bool get canType => phase == ChatPhase.idle;

  ChatState copyWith({
    List<ChatEntry>? entries,
    ChatPhase? phase,
    int? completedTurns,
    String? Function()? focus,
    CoachException? Function()? failure,
  }) => ChatState(
    entries: entries ?? this.entries,
    phase: phase ?? this.phase,
    completedTurns: completedTurns ?? this.completedTurns,
    focus: focus == null ? this.focus : focus(),
    failure: failure == null ? this.failure : failure(),
  );
}

final chatControllerProvider = NotifierProvider.autoDispose
    .family<ChatController, ChatState, ChatConfig>(ChatController.new);

class ChatController extends Notifier<ChatState> {
  ChatController(this.config);

  final ChatConfig config;

  /// Incremented when the conversation restarts so late replies are dropped.
  int _generation = 0;
  bool _reviewed = false;

  @override
  ChatState build() => _initial();

  ChatState _initial() => ChatState(
    entries: [ChatEntry(role: CoachRole.partner, text: config.opening)],
    phase: ChatPhase.idle,
    completedTurns: 0,
    focus: config.focus,
  );

  void setFocus(String? focus) {
    state = state.copyWith(focus: () => focus);
  }

  /// Starts over from the opening line.
  void clear() {
    _generation++;
    _reviewed = false;
    state = _initial().copyWith(focus: () => state.focus);
  }

  Future<void> send(String draft, {bool viaVoice = false}) async {
    final text = draft.trim();
    final limit = viaVoice
        ? CoachLimits.maxMessageChars
        : CoachLimits.maxInputChars;
    if (!state.canType || text.isEmpty || text.runes.length > limit) {
      return;
    }

    if (detectCoachCrisis(text)) {
      await _answerCrisis(text, viaVoice: viaVoice);
      return;
    }
    state = state.copyWith(
      entries: [
        ...state.entries,
        ChatEntry(role: CoachRole.user, text: text, viaVoice: viaVoice),
      ],
      phase: ChatPhase.sending,
      failure: () => null,
    );
    await _requestReply();
  }

  /// Sends the last user message again after a failure.
  Future<void> retry() async {
    if (state.phase != ChatPhase.failed) return;
    state = state.copyWith(phase: ChatPhase.sending, failure: () => null);
    await _requestReply();
  }

  Future<void> _answerCrisis(String text, {bool viaVoice = false}) async {
    final generation = _generation;
    final l10n = await ref.read(coachLocalizationsLoaderProvider)(
      config.locale,
    );
    if (!ref.mounted || generation != _generation) return;
    state = state.copyWith(
      entries: [
        ...state.entries,
        ChatEntry(
          role: CoachRole.user,
          text: text,
          inContext: false,
          viaVoice: viaVoice,
        ),
        ChatEntry(
          role: CoachRole.partner,
          text: l10n.coachCrisisReply,
          source: CoachSource.safety,
          safety: CoachSafety.crisis,
          inContext: false,
        ),
      ],
    );
  }

  Future<void> _requestReply() async {
    final generation = _generation;
    final learner = await ref.read(learnerContextLoaderProvider)();
    if (!ref.mounted || generation != _generation) return;
    final request = _buildRequest().withLearner(learner);
    try {
      final reply = await ref.read(coachGatewayProvider).ask(request);
      if (!ref.mounted || generation != _generation) return;
      await _accept(reply);
    } on CoachException catch (failure) {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(phase: ChatPhase.failed, failure: () => failure);
    } on Exception catch (error) {
      if (!ref.mounted || generation != _generation) return;
      state = state.copyWith(
        phase: ChatPhase.failed,
        failure: () => CoachNetworkException(error),
      );
    }
  }

  Future<void> _accept(CoachReply reply) async {
    final isCrisis = reply.safety == CoachSafety.crisis;
    var entries = state.entries;
    if (isCrisis) {
      // The server flagged the user's last message: keep it out of context.
      entries = [
        ...entries.sublist(0, entries.length - 1),
        ChatEntry(
          role: CoachRole.user,
          text: entries.last.text,
          inContext: false,
          viaVoice: entries.last.viaVoice,
        ),
      ];
    }
    final counts = reply.safety == null;
    final completed = state.completedTurns + (counts ? 1 : 0);
    final turns = config.turns;
    state = state.copyWith(
      entries: [
        ...entries,
        ChatEntry(
          role: CoachRole.partner,
          text: reply.text,
          source: reply.source,
          safety: reply.safety,
          inContext: !isCrisis,
        ),
      ],
      completedTurns: completed,
      phase: turns != null && completed >= turns
          ? ChatPhase.finished
          : ChatPhase.idle,
      failure: () => null,
    );
    if (reply.source == CoachSource.grok && reply.safety == null) {
      await _noteSituation();
    }
    if (completed >= 3) {
      unawaited(captureReview());
    }
  }

  /// Stores one session note. A failure leaves the conversation alone, and a
  /// later finish can try again.
  Future<void> captureReview() async {
    if (_reviewed || state.completedTurns < 1) return;
    _reviewed = true;
    final generation = _generation;
    try {
      final learner = await ref.read(learnerContextLoaderProvider)();
      if (!ref.mounted || generation != _generation) return;
      final history = [
        for (final entry in state.entries)
          if (entry.inContext) CoachTurn(entry.role, entry.text),
      ];
      if (!history.any((turn) => turn.role == CoachRole.user)) return;
      final review = await ref
          .read(coachGatewayProvider)
          .review(
            CoachRequest(
              locale: config.locale,
              mode: CoachMode.sessionReview,
              messages: _trimHistory(history),
              profile: learner.profile,
              journey: learner.journey,
              person: learner.person,
            ),
          );
      if (!ref.mounted || generation != _generation) return;
      await ref.read(sessionReviewsProvider.notifier).add(review);
    } on Object {
      if (generation == _generation) _reviewed = false;
    }
  }

  /// A failed note never blocks the conversation, and the note stores no text.
  Future<void> _noteSituation() async {
    final situation = classifySpeakingSituation([
      for (final entry in state.entries)
        if (entry.role == CoachRole.user && entry.inContext) entry.text,
    ]);
    if (situation == null || !ref.mounted) return;
    try {
      await ref
          .read(coachInsightsProvider.notifier)
          .record(
            situation: situation,
            place: config.scenario?.name ?? 'freeChat',
            focus: state.focus,
          );
    } on Exception {
      // The reply is already on screen; the progress note is optional.
    }
  }

  CoachRequest _buildRequest() {
    final history = [
      for (final entry in state.entries)
        if (entry.inContext) CoachTurn(entry.role, entry.text),
    ];
    return CoachRequest(
      locale: config.locale,
      mode: config.mode,
      scenario: config.scenario,
      goal: _clip(config.goal),
      focus: _clip(state.focus),
      messages: _trimHistory(history),
    );
  }

  static String? _clip(String? text) {
    final value = text?.trim();
    if (value == null || value.isEmpty) return null;
    final runes = value.runes.toList();
    return runes.length <= CoachLimits.maxContextChars
        ? value
        : String.fromCharCodes(runes.take(CoachLimits.maxContextChars));
  }

  /// Keeps the newest messages within the server's count and size limits.
  static List<CoachTurn> _trimHistory(List<CoachTurn> history) {
    var kept = history.length > CoachLimits.maxMessages
        ? history.sublist(history.length - CoachLimits.maxMessages)
        : history;
    int size(List<CoachTurn> turns) =>
        turns.fold(0, (sum, turn) => sum + turn.text.runes.length);
    while (kept.length > 1 && size(kept) > CoachLimits.maxConversationChars) {
      kept = kept.sublist(1);
    }
    return kept;
  }
}
