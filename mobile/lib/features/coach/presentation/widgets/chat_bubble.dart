import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';

import '../../application/chat_controller.dart';
import '../../domain/coach_models.dart';
import 'coach_avatar.dart';
import '../../domain/coach_scenarios.dart';
import 'crisis_card.dart';

/// One message in the transcript. Partner replies carry an AI label and a
/// source badge when they were generated.
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.entry,
    required this.partnerName,
    required this.style,
    this.announce = false,
  });

  final ChatEntry entry;
  final String partnerName;
  final CoachScenarioStyle style;

  /// Marks the newest partner reply as a live region for screen readers.
  final bool announce;

  @override
  Widget build(BuildContext context) {
    if (entry.safety == CoachSafety.crisis) {
      return CrisisCard(text: entry.text, announce: announce);
    }
    final l10n = context.l10n;
    final isUser = entry.role == CoachRole.user;
    final label = isUser
        ? l10n.coachBubbleYouSays(entry.text)
        : l10n.coachBubblePartnerSays(partnerName, entry.text);
    final text = Theme.of(context).textTheme;
    final tokens = context.tokens;

    final bubble = DecoratedBox(
      decoration: BoxDecoration(
        color: isUser ? SozPalette.violet : Colors.white,
        border: isUser ? null : Border.all(color: SozPalette.line),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(tokens.radiusMd),
          topRight: Radius.circular(tokens.radiusMd),
          bottomLeft: Radius.circular(isUser ? tokens.radiusMd : 4),
          bottomRight: Radius.circular(isUser ? 4 : tokens.radiusMd),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isUser ? l10n.coachYou : partnerName,
              style: text.labelSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: isUser ? Colors.white70 : SozPalette.violetDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              entry.text,
              style: text.bodyLarge?.copyWith(
                color: isUser ? Colors.white : SozPalette.ink,
              ),
            ),
            if (!isUser && entry.source != null) ...[
              const SizedBox(height: 8),
              _SourceLine(source: entry.source!),
            ],
          ],
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        container: true,
        liveRegion: announce && !isUser,
        label: label,
        child: ExcludeSemantics(
          child: Row(
            mainAxisAlignment: isUser
                ? MainAxisAlignment.end
                : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (!isUser) ...[
                CoachAvatar(style: style, size: 32),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * 0.8,
                  ),
                  child: bubble,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SourceLine extends StatelessWidget {
  const _SourceLine({required this.source});

  final CoachSource source;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (label, color) = switch (source) {
      CoachSource.grok => (l10n.coachSourceGrok, SozPalette.violetDark),
      CoachSource.mock => (l10n.coachSourceDemo, SozPalette.warning),
      CoachSource.offline => (l10n.coachSourceOffline, SozPalette.muted),
    };
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SozPill(label: label, icon: Icons.auto_awesome_rounded, color: color),
        if (source != CoachSource.offline)
          Text(
            l10n.coachAiLabel,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: SozPalette.muted),
          ),
      ],
    );
  }
}
