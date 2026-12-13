import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../../domain/coach_scenarios.dart';
import 'coach_avatar.dart';

/// "Partner is typing" row with three softly pulsing dots. Static when the
/// platform asks to reduce motion.
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key, required this.name, required this.style});

  final String name;
  final CoachScenarioStyle style;

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.disableAnimationsOf(context);
    if (reduce) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final label = context.l10n.coachPartnerTyping(widget.name);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Semantics(
        liveRegion: true,
        label: label,
        child: ExcludeSemantics(
          child: Row(
            children: [
              CoachAvatar(style: widget.style, size: 32),
              const SizedBox(width: 8),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: SozPalette.line),
                  borderRadius: BorderRadius.circular(context.tokens.radiusMd),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (var i = 0; i < 3; i++) _Dot(phase: _phase(i)),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(color: SozPalette.muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _phase(int index) {
    if (!_controller.isAnimating) return 0.6;
    final t = (_controller.value - index * 0.18) % 1;
    return t < 0.5 ? t * 2 : (1 - t) * 2;
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.phase});

  final double phase;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 2),
    child: Opacity(
      opacity: 0.35 + 0.65 * phase,
      child: const DecoratedBox(
        decoration: BoxDecoration(
          color: SozPalette.violet,
          shape: BoxShape.circle,
        ),
        child: SizedBox.square(dimension: 8),
      ),
    ),
  );
}
