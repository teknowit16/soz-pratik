import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/voice/voice.dart';

import '../../domain/exercise_run.dart';

/// Shows the technique's steps, lets the user tick off each practice item and
/// optionally records the practice for listening back.
class TechniquePlayer extends StatefulWidget {
  const TechniquePlayer({super.key, required this.run, required this.spec});

  final ExerciseRun run;
  final TechniqueSpec spec;

  @override
  State<TechniquePlayer> createState() => _TechniquePlayerState();
}

class _TechniquePlayerState extends State<TechniquePlayer> {
  late final _practised = List.filled(widget.spec.items.length, false);

  int get _count => _practised.where((done) => done).length;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final spec = widget.spec;
    final total = spec.items.length;
    return ListView(
      padding: EdgeInsets.all(tokens.space5),
      children: [
        SozCard(
          color: SozPalette.violetSoft,
          borderColor: Colors.transparent,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.voiceTechniqueSteps,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              SizedBox(height: tokens.space3),
              for (final (index, step) in spec.steps.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: SozPalette.violet,
                        foregroundColor: Colors.white,
                        child: Text(
                          '${index + 1}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            context.localized(step),
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        SizedBox(height: tokens.space5),
        SectionHeader(
          title: l10n.voiceTechniquePractise,
          trailing: Semantics(
            liveRegion: true,
            child: Text(
              l10n.voiceTechniqueProgress(_count, total),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ),
        for (final (index, item) in spec.items.indexed)
          Padding(
            padding: EdgeInsets.only(bottom: tokens.space2),
            child: SozCard(
              padding: EdgeInsets.zero,
              borderColor: _practised[index]
                  ? SozPalette.success
                  : SozPalette.line,
              child: CheckboxListTile(
                key: ValueKey('technique-item-$index'),
                value: _practised[index],
                onChanged: (value) =>
                    setState(() => _practised[index] = value ?? false),
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(
                  context.localized(item),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(l10n.voiceTechniqueMark),
                minTileHeight: 56,
              ),
            ),
          ),
        if (spec.record) ...[
          SizedBox(height: tokens.space4),
          VoiceTakePanel(takeId: widget.run.exercise.id),
        ],
        SizedBox(height: tokens.space5),
        FilledButton(
          key: const ValueKey('technique-finish'),
          onPressed: widget.run.finish,
          child: Text(l10n.commonFinish),
        ),
      ],
    );
  }
}
