import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';

import '../../application/chat_controller.dart';
import '../../domain/coach_models.dart';
import '../../domain/coach_scenarios.dart';
import 'chat_bubble.dart';
import 'coach_failure_text.dart';
import 'listen_button.dart';
import 'typing_indicator.dart';

/// Scrolling message list with typing indicator and failure banner. Keeps the
/// newest content in view as it arrives.
class CoachTranscript extends StatefulWidget {
  const CoachTranscript({
    super.key,
    required this.state,
    required this.partnerName,
    required this.style,
    required this.onRetry,
    required this.onAllowAi,
    required this.onEnterCode,
    this.voiceConfig,
    this.leading = const [],
    this.trailing = const [],
  });

  final ChatState state;
  final String partnerName;
  final CoachScenarioStyle style;
  final VoidCallback onRetry;

  /// Opens the AI consent sheet and retries; offered when AI was not allowed.
  final VoidCallback onAllowAi;

  /// Opens the practice-code dialog and retries.
  final VoidCallback onEnterCode;

  /// When set, partner replies get a button that reads them aloud.
  final ChatConfig? voiceConfig;

  /// Shown above the first message and below the last item.
  final List<Widget> leading;
  final List<Widget> trailing;

  @override
  State<CoachTranscript> createState() => _CoachTranscriptState();
}

class _CoachTranscriptState extends State<CoachTranscript> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(CoachTranscript oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = oldWidget.state;
    final after = widget.state;
    if (before.entries.length != after.entries.length ||
        before.phase != after.phase) {
      _scrollToEnd(restart: after.entries.length < before.entries.length);
    }
  }

  void _scrollToEnd({required bool restart}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final target = restart ? 0.0 : _scroll.position.maxScrollExtent;
      final duration = context.tokens.motion(
        context,
        context.tokens.motionMedium,
      );
      if (duration == Duration.zero) {
        _scroll.jumpTo(target);
      } else {
        _scroll.animateTo(
          target,
          duration: duration,
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final l10n = context.l10n;
    final lastPartner = state.entries.lastIndexWhere(
      (entry) => entry.role == CoachRole.partner,
    );
    return ListView(
      controller: _scroll,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      children: [
        ...widget.leading,
        for (final (index, entry) in state.entries.indexed)
          ChatBubble(
            entry: entry,
            partnerName: widget.partnerName,
            style: widget.style,
            announce: index == lastPartner && index > 0,
            footer:
                widget.voiceConfig != null &&
                    entry.role == CoachRole.partner &&
                    entry.safety == null
                ? ListenButton(config: widget.voiceConfig!, text: entry.text)
                : null,
          ),
        if (state.phase == ChatPhase.sending)
          TypingIndicator(name: widget.partnerName, style: widget.style),
        if (state.phase == ChatPhase.failed && state.failure != null)
          _FailureBanner(
            message: l10n.coachFailureMessage(state.failure!),
            onRetry: widget.onRetry,
            consentRequired: state.failure is CoachConsentRequiredException,
            codeRequired: state.failure is CoachCodeRequiredException,
            onAllowAi: widget.onAllowAi,
            onEnterCode: widget.onEnterCode,
          ),
        ...widget.trailing,
      ],
    );
  }
}

class _FailureBanner extends StatelessWidget {
  const _FailureBanner({
    required this.message,
    required this.onRetry,
    required this.consentRequired,
    required this.codeRequired,
    required this.onAllowAi,
    required this.onEnterCode,
  });

  final String message;
  final VoidCallback onRetry;
  final bool consentRequired;
  final bool codeRequired;
  final VoidCallback onAllowAi;
  final VoidCallback onEnterCode;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        liveRegion: true,
        container: true,
        child: SozCard(
          color: SozPalette.warningSoft,
          borderColor: SozPalette.warning,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.cloud_off_rounded,
                    color: SozPalette.warning,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(message)),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (consentRequired)
                    FilledButton.icon(
                      onPressed: onAllowAi,
                      icon: const Icon(Icons.auto_awesome_rounded),
                      label: Text(l10n.coachConsentAllow),
                    )
                  else if (codeRequired)
                    FilledButton.icon(
                      onPressed: onEnterCode,
                      icon: const Icon(Icons.key_rounded),
                      label: Text(l10n.coachCodeAction),
                    )
                  else
                    FilledButton.icon(
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(l10n.commonRetry),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
