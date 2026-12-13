import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

/// Selectable card for one answer in a single-choice onboarding question.
class OnboardingChoiceCard extends StatelessWidget {
  const OnboardingChoiceCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.icon,
    this.badge,
    this.color = SozPalette.violet,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;

  /// Short text shown in a coloured bubble instead of [icon] (e.g. "TR").
  final String? badge;
  final bool selected;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.radiusMd);
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.space3),
      child: Semantics(
        button: true,
        inMutuallyExclusiveGroup: true,
        checked: selected,
        selected: selected,
        child: AnimatedContainer(
          duration: tokens.motion(context, tokens.motionFast),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.1) : SozPalette.card,
            borderRadius: radius,
            border: Border.all(
              color: selected ? color : SozPalette.line,
              width: selected ? 2 : 1.5,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 64),
                child: Padding(
                  padding: EdgeInsets.all(tokens.space3),
                  child: Row(
                    children: [
                      if (icon != null || badge != null) ...[
                        _Bubble(icon: icon, badge: badge, color: color),
                        SizedBox(width: tokens.space3),
                      ],
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title, style: text.titleMedium),
                            if (subtitle != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                subtitle!,
                                style: text.bodyMedium?.copyWith(
                                  color: SozPalette.muted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(width: tokens.space2),
                      Icon(
                        selected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: selected
                            ? color
                            : Theme.of(context).colorScheme.outline,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.color, this.icon, this.badge});

  final IconData? icon;
  final String? badge;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.15),
      shape: BoxShape.circle,
    ),
    child: SizedBox.square(
      dimension: 44,
      child: Center(
        child: badge != null
            ? Text(
                badge!,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: SozPalette.ink,
                  fontWeight: FontWeight.w900,
                ),
              )
            : Icon(icon, color: color, size: 24),
      ),
    ),
  );
}
