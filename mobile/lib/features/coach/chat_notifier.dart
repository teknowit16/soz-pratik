import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:soz_pratik/features/profile/profile.dart';

import 'coach_guard.dart';
import 'coach_proxy.dart';
import 'coach_script.dart';

const coachMaxMessageLength = 320;

enum ChatPhase { writing, loading, remoteError, ready, finished }

enum ChatSpeaker { partner, user, notice }

@immutable
class ChatMessage {
  const ChatMessage(this.speaker, this.text);

  final ChatSpeaker speaker;
  final String text;
}

@immutable
class ChatState {
  ChatState._({
    required this.stepIndex,
    required this.phase,
    required List<ChatMessage> messages,
    this.remoteOptIn = false,
    this.completedSteps = 0,
  }) : messages = List.unmodifiable(messages);

  final int stepIndex;
  final ChatPhase phase;
  final List<ChatMessage> messages;
  final bool remoteOptIn;
  final int completedSteps;

  ChatState _update({
    int? stepIndex,
    ChatPhase? phase,
    ChatMessage? message,
    bool? remoteOptIn,
    int? completedSteps,
  }) => ChatState._(
    stepIndex: stepIndex ?? this.stepIndex,
    phase: phase ?? this.phase,
    messages: message == null ? messages : [...messages, message],
    remoteOptIn: remoteOptIn ?? this.remoteOptIn,
    completedSteps: completedSteps ?? this.completedSteps,
  );
}

final chatNotifierProvider = NotifierProvider.autoDispose
    .family<ChatNotifier, ChatState, CoachScenario>(ChatNotifier.new);

final coachRemoteAvailableProvider = Provider.autoDispose<bool>(
  (ref) =>
      ref.watch(adultProfileProvider) &&
      ref.watch(coachEndpointProvider).asData?.value != null,
);

final coachReplyDelayProvider = Provider<Duration>(
  (ref) => const Duration(milliseconds: 400),
);

class ChatNotifier extends Notifier<ChatState> {
  ChatNotifier(this.scenario);

  final CoachScenario scenario;

  @override
  ChatState build() {
    ref.listen(coachRemoteAvailableProvider, (_, available) {
      if (!available && state.remoteOptIn) {
        state = state._update(remoteOptIn: false);
      }
    });
    return _initialState();
  }

  ChatState _initialState() => ChatState._(
    stepIndex: 0,
    phase: ChatPhase.writing,
    messages: [ChatMessage(ChatSpeaker.partner, scenario.steps.first.prompt)],
  );

  void setRemoteOptIn(bool enabled) {
    if (enabled &&
        (!ref.read(coachRemoteAvailableProvider) ||
            state.phase == ChatPhase.loading ||
            state.phase == ChatPhase.finished)) {
      return;
    }
    state = state._update(remoteOptIn: enabled);
  }

  Future<void> send(String draft) async {
    final text = draft.trim();
    if (state.phase != ChatPhase.writing ||
        text.isEmpty ||
        text.characters.length > coachMaxMessageLength) {
      return;
    }

    final step = scenario.steps[state.stepIndex];
    final normalized = normalizeCoachText(text);
    final guard = checkCoachGuard(normalized);
    if (guard != CoachGuard.allowed) {
      state = state._update(
        message: ChatMessage(ChatSpeaker.notice, guard.message),
      );
      return;
    }
    if (hasOffTopicRequest(normalized) || !step.accepts(normalized)) {
      state = state._update(
        message: ChatMessage(
          ChatSpeaker.notice,
          'Bu adımı çalışmaya odaklanalım. Örneğin: “${step.example}”',
        ),
      );
      return;
    }

    state = state._update(
      phase: ChatPhase.loading,
      message: ChatMessage(ChatSpeaker.user, text),
    );
    await _reply();
  }

  Future<void> retry() async {
    if (state.phase != ChatPhase.remoteError) return;
    state = state._update(phase: ChatPhase.loading);
    await _reply();
  }

  void useOfflineReply() {
    if (state.phase != ChatPhase.remoteError) return;
    state = state._update(remoteOptIn: false);
    _finishReply(CoachReplyId.standard);
  }

  Future<void> _reply() async {
    final endpoint = state.remoteOptIn && ref.read(coachRemoteAvailableProvider)
        ? ref.read(coachEndpointProvider).asData?.value
        : null;
    if (endpoint == null) {
      await Future<void>.delayed(ref.read(coachReplyDelayProvider));
      if (ref.mounted) _finishReply(CoachReplyId.standard);
      return;
    }

    try {
      final selection = await ref
          .read(coachProxyProvider)
          .selectReply(endpoint, scenario, state.stepIndex + 1);
      if (!ref.mounted) return;
      _finishReply(_remoteStillAllowed ? selection : CoachReplyId.standard);
    } on Exception {
      if (!ref.mounted) return;
      if (!_remoteStillAllowed) {
        _finishReply(CoachReplyId.standard);
        return;
      }
      state = state._update(phase: ChatPhase.remoteError);
    }
  }

  bool get _remoteStillAllowed =>
      state.remoteOptIn && ref.read(coachRemoteAvailableProvider);

  void _finishReply(CoachReplyId selection) {
    final step = scenario.steps[state.stepIndex];
    state = state._update(
      phase: ChatPhase.ready,
      message: ChatMessage(
        ChatSpeaker.partner,
        selection == CoachReplyId.standard ? step.reply : step.alternate,
      ),
    );
  }

  void advance({bool skip = false}) {
    if (skip) {
      if (state.phase != ChatPhase.writing) return;
      state = state._update(
        message: const ChatMessage(ChatSpeaker.notice, 'Bu adımı atladın.'),
      );
    } else if (state.phase != ChatPhase.ready) {
      return;
    }

    final next = state.stepIndex + 1;
    final completedSteps = state.completedSteps + (skip ? 0 : 1);
    if (next == scenario.steps.length) {
      state = state._update(
        phase: ChatPhase.finished,
        remoteOptIn: false,
        completedSteps: completedSteps,
      );
      return;
    }
    state = state._update(
      stepIndex: next,
      phase: ChatPhase.writing,
      message: ChatMessage(ChatSpeaker.partner, scenario.steps[next].prompt),
      completedSteps: completedSteps,
    );
  }

  void restart() {
    if (state.phase == ChatPhase.finished) state = _initialState();
  }
}
