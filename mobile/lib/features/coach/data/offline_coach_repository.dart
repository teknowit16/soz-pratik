import 'dart:ui';

import 'package:soz_pratik/l10n/generated/app_localizations.dart';

import '../domain/coach_models.dart';
import '../domain/coach_safety.dart';
import '../domain/coach_scenarios.dart';
import 'coach_repository.dart';

typedef CoachLocalizationsLoader = Future<AppLocalizations> Function(String);

Future<AppLocalizations> loadCoachLocalizations(String languageCode) =>
    AppLocalizations.delegate.load(Locale(languageCode));

/// Scripted, bilingual partner that needs no network and sends nothing
/// anywhere. Used without AI consent, without a server and as a fallback.
class OfflineCoachRepository implements CoachRepository {
  const OfflineCoachRepository({
    this.loadLocalizations = loadCoachLocalizations,
  });

  final CoachLocalizationsLoader loadLocalizations;

  @override
  Future<CoachReply> send(CoachRequest request) async {
    final l10n = await loadLocalizations(request.locale);
    if (request.mode == CoachMode.sceneQuestions) {
      return CoachReply(
        text: l10n.coachOfflineSceneLead,
        source: CoachSource.offline,
        questions: sceneQuestions(l10n, request),
      );
    }
    final latest = request.messages.lastWhere(
      (message) => message.role == CoachRole.user,
      orElse: () => const CoachTurn(CoachRole.user, ''),
    );
    if (detectCoachCrisis(latest.text)) {
      return CoachReply(
        text: l10n.coachCrisisReply,
        source: CoachSource.offline,
        safety: CoachSafety.crisis,
      );
    }
    final lines = request.mode == CoachMode.roleplay
        ? l10n.scenarioOfflineReplies(request.scenario!)
        : l10n.freeChatOfflineReplies;
    final turn = request.userTurns < 1 ? 1 : request.userTurns;
    return CoachReply(
      text: lines[(turn - 1) % lines.length],
      source: CoachSource.offline,
    );
  }

  /// Three scripted questions that avoid the ones the exercise already has.
  static List<String> sceneQuestions(
    AppLocalizations l10n,
    CoachRequest request,
  ) {
    final pool = l10n.sceneOfflineQuestions;
    final existing = request.scenePrompts.map(foldCoachText).toSet();
    final unused = [
      for (final question in pool)
        if (!existing.contains(foldCoachText(question))) question,
    ];
    final choices = unused.length >= 3 ? unused : pool;
    final seed = (request.sceneAlt ?? '').codeUnits.fold<int>(
      0,
      (sum, unit) => (sum * 31 + unit) & 0x7fffffff,
    );
    final start = seed % choices.length;
    return [for (var i = 0; i < 3; i++) choices[(start + i) % choices.length]];
  }
}
