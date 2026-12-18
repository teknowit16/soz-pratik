import 'package:flutter/foundation.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import 'learner_profile.dart';

enum CoachMode { roleplay, freeChat, sceneQuestions, sessionReview }

enum CoachSource {
  /// Written by the Grok model on the server.
  grok,

  /// A fixed safety message (crisis support or a refusal) that never went
  /// through the model.
  safety,
}

enum CoachSafety { crisis, offTopic }

enum CoachRole { user, partner }

/// One chat message as sent to the coach API.
@immutable
final class CoachTurn {
  const CoachTurn(this.role, this.text);

  final CoachRole role;
  final String text;

  Map<String, String> toJson() => {
    'role': role == CoachRole.user ? 'user' : 'assistant',
    'text': text,
  };
}

/// Limits mirrored from the server schema (`lib/coach/schema.ts`).
abstract final class CoachLimits {
  static const maxMessages = 24;
  static const maxMessageChars = 800;
  static const maxConversationChars = 9000;
  static const maxContextChars = 200;

  /// What the text field accepts; well below the server's limit.
  static const maxInputChars = 300;
  static const maxRequestBytes = 30 * 1024;
  static const maxResponseBytes = 16 * 1024;
}

@immutable
final class CoachRequest {
  CoachRequest({
    required this.locale,
    required this.mode,
    this.scenario,
    this.goal,
    this.focus,
    this.sceneAlt,
    this.profile,
    this.journey,
    this.person,
    List<String> scenePrompts = const [],
    List<CoachTurn> messages = const [],
  }) : scenePrompts = List.unmodifiable(scenePrompts),
       messages = List.unmodifiable(messages);

  /// `tr` or `en`.
  final String locale;
  final CoachMode mode;
  final RoleplayScenario? scenario;
  final String? goal;
  final String? focus;
  final String? sceneAlt;
  final LearnerProfile? profile;
  final JourneyContext? journey;
  final PersonContext? person;
  final List<String> scenePrompts;
  final List<CoachTurn> messages;

  CoachRequest withLearner(LearnerContext context) => CoachRequest(
    locale: locale,
    mode: mode,
    scenario: scenario,
    goal: goal,
    focus: focus,
    sceneAlt: sceneAlt,
    scenePrompts: scenePrompts,
    messages: messages,
    profile: context.profile,
    journey: context.journey,
    person: context.person,
  );

  int get userTurns => messages.where((m) => m.role == CoachRole.user).length;

  Map<String, Object?> toJson() {
    final context = <String, Object?>{
      if (goal case final goal? when goal.trim().isNotEmpty) 'goal': goal,
      if (focus case final focus? when focus.trim().isNotEmpty) 'focus': focus,
    };
    final learner = <String, Object?>{
      if (profile != null) 'profile': profile!.toJson(),
      if (journey != null) 'journey': journey!.toJson(),
      if (person != null && !person!.isEmpty) 'person': person!.toJson(),
    };
    return switch (mode) {
      CoachMode.roleplay => {
        'locale': locale,
        'mode': 'roleplay',
        'scenario': scenario!.name,
        ...context,
        ...learner,
        'messages': [for (final m in messages) m.toJson()],
      },
      CoachMode.freeChat => {
        'locale': locale,
        'mode': 'freeChat',
        if (context['focus'] != null) 'focus': context['focus'],
        ...learner,
        'messages': [for (final m in messages) m.toJson()],
      },
      CoachMode.sceneQuestions => {
        'locale': locale,
        'mode': 'sceneQuestions',
        'scene': {'alt': sceneAlt, 'prompts': scenePrompts},
        ...learner,
        'messages': const <Object?>[],
      },
      CoachMode.sessionReview => {
        'locale': locale,
        'mode': 'sessionReview',
        ...learner,
        'messages': [for (final m in messages) m.toJson()],
      },
    };
  }
}

@immutable
final class CoachReply {
  CoachReply({
    required this.text,
    required this.source,
    this.safety,
    List<String> questions = const [],
  }) : questions = List.unmodifiable(questions);

  final String text;
  final CoachSource source;
  final CoachSafety? safety;
  final List<String> questions;
}

/// Base type of every failure the coach layer reports to the UI.
sealed class CoachException implements Exception {
  const CoachException();
}

/// The server could not be reached, timed out or failed (5xx).
final class CoachNetworkException extends CoachException {
  const CoachNetworkException([this.cause]);

  final Object? cause;

  @override
  String toString() => 'CoachNetworkException($cause)';
}

final class CoachRateLimitedException extends CoachException {
  const CoachRateLimitedException(this.retryAfter);

  final Duration retryAfter;

  @override
  String toString() => 'CoachRateLimitedException($retryAfter)';
}

/// The request was rejected or the response did not match the contract.
final class CoachInvalidException extends CoachException {
  const CoachInvalidException(this.message);

  final String message;

  @override
  String toString() => 'CoachInvalidException($message)';
}

/// The server answered but the AI could not produce a reply or transcript
/// (not configured, upstream failure). Nothing is faked in that case.
final class CoachUnavailableException extends CoachException {
  const CoachUnavailableException();

  @override
  String toString() => 'CoachUnavailableException()';
}

/// The user has not allowed AI replies, so nothing was sent.
final class CoachConsentRequiredException extends CoachException {
  const CoachConsentRequiredException();

  @override
  String toString() => 'CoachConsentRequiredException()';
}

/// The shared minute ceiling or the daily budget is used up.
final class CoachBusyException extends CoachException {
  const CoachBusyException(this.retryAfter);

  final Duration retryAfter;

  @override
  String toString() => 'CoachBusyException($retryAfter)';
}

/// The signed session was missing, forged or expired, even after one remint.
final class CoachSessionInvalidException extends CoachException {
  const CoachSessionInvalidException();

  @override
  String toString() => 'CoachSessionInvalidException()';
}

/// A voice message contained no recognisable speech.
final class CoachNoSpeechException extends CoachException {
  const CoachNoSpeechException();

  @override
  String toString() => 'CoachNoSpeechException()';
}
