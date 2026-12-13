import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/voice/voice.dart';

import '../../domain/exercise_run.dart';
import '../rating_labels.dart';
import '../widgets/player_layout.dart';

/// Camperdown 0–8 self-rating with an optional spoken sample first.
class SelfRatingPlayer extends StatefulWidget {
  const SelfRatingPlayer({super.key, required this.run, required this.spec});

  final ExerciseRun run;
  final SelfRatingSpec spec;

  @override
  State<SelfRatingPlayer> createState() => _SelfRatingPlayerState();
}

class _SelfRatingPlayerState extends State<SelfRatingPlayer> {
  int? _score;

  void _submit() {
    final score = _score;
    if (score == null) return;
    widget.run.finish(ExerciseOutcome(selfRating: score));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final score = _score;
    return PlayerLayout(
      footer: ActionBar(
        children: [
          FilledButton.icon(
            key: const ValueKey('rating-submit'),
            onPressed: score == null ? null : _submit,
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.practiceRatingSave),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.spec.record) ...[
            SectionHeader(title: l10n.practiceRatingRecordTitle),
            Text(
              l10n.practiceRatingRecordBody,
              style: text.bodyMedium?.copyWith(color: SozPalette.muted),
            ),
            SizedBox(height: tokens.space3),
            VoiceTakePanel(
              takeId: widget.run.exercise.id,
              maxDuration: const Duration(minutes: 2),
            ),
            SizedBox(height: tokens.space5),
          ],
          Semantics(
            header: true,
            child: Text(
              context.localized(widget.spec.prompt),
              style: text.headlineSmall,
            ),
          ),
          SizedBox(height: tokens.space2),
          Text(
            l10n.practiceRatingScaleHint,
            style: text.bodyMedium?.copyWith(color: SozPalette.muted),
          ),
          SizedBox(height: tokens.space4),
          _ScaleGrid(
            selected: score,
            onSelect: (value) => setState(() => _score = value),
          ),
          SizedBox(height: tokens.space4),
          _SelectionSummary(score: score),
        ],
      ),
    );
  }
}

/// Colour of a score from calm (0) to intense (8).
Color ratingColor(int score) => Color.lerp(
  SozPalette.mint,
  SozPalette.coral,
  score / SelfRatingSpec.maxScore,
)!;

class _ScaleGrid extends StatelessWidget {
  const _ScaleGrid({required this.selected, required this.onSelect});

  final int? selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Wrap(
      spacing: tokens.space3,
      runSpacing: tokens.space3,
      alignment: WrapAlignment.center,
      children: [
        for (
          var value = SelfRatingSpec.minScore;
          value <= SelfRatingSpec.maxScore;
          value++
        )
          _ScaleButton(
            key: ValueKey('rating-score-$value'),
            value: value,
            selected: selected == value,
            onTap: () => onSelect(value),
          ),
      ],
    );
  }
}

class _ScaleButton extends StatelessWidget {
  const _ScaleButton({
    super.key,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  final int value;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = ratingColor(value);
    final onColor =
        ThemeData.estimateBrightnessForColor(color) == Brightness.dark
        ? Colors.white
        : SozPalette.ink;
    final duration = context.tokens.motion(context, context.tokens.motionFast);
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: '$value, ${ratingLabel(context.l10n, value)}',
      excludeSemantics: true,
      onTap: onTap,
      child: AnimatedScale(
        scale: selected ? 1.12 : 1,
        duration: duration,
        child: Material(
          color: selected ? color : color.withValues(alpha: 0.22),
          shape: CircleBorder(
            side: BorderSide(
              color: selected ? SozPalette.ink : color,
              width: selected ? 3 : 2,
            ),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox.square(
              dimension: 64,
              child: Center(
                child: Text(
                  '$value',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(color: selected ? onColor : SozPalette.ink),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectionSummary extends StatelessWidget {
  const _SelectionSummary({required this.score});

  final int? score;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final value = score;
    return Semantics(
      liveRegion: true,
      container: true,
      child: SozCard(
        color: value == null
            ? SozPalette.violetSoft
            : ratingColor(value).withValues(alpha: 0.2),
        borderColor: value == null ? null : ratingColor(value),
        child: Row(
          children: [
            Icon(
              value == null ? Icons.touch_app_rounded : Icons.insights_rounded,
              color: SozPalette.violetDark,
            ),
            SizedBox(width: tokens.space3),
            Expanded(
              child: Text(
                value == null
                    ? l10n.practiceRatingChoose
                    : l10n.practiceRatingSelected(
                        value,
                        ratingLabel(l10n, value),
                      ),
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
