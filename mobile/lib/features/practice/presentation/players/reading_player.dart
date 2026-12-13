import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/voice/voice.dart';

import '../../domain/exercise_run.dart';

/// Splits [text] into the lines the reader walks through: paragraphs first,
/// then sentences.
List<String> readingLines(String text) {
  final lines = <String>[];
  for (final paragraph in text.split(RegExp(r'\n+'))) {
    final trimmed = paragraph.trim();
    if (trimmed.isEmpty) continue;
    lines.addAll(
      RegExp(r'[^.!?…]+(?:[.!?…]+["”’)]*|$)')
          .allMatches(trimmed)
          .map((m) => m.group(0)!.trim())
          .where((l) => l.isNotEmpty),
    );
  }
  return lines;
}

/// Comfortable aloud-reading view: adjustable type size, an optional
/// line-by-line highlight the reader advances, and an optional recording.
class ReadingPlayer extends StatefulWidget {
  const ReadingPlayer({super.key, required this.run, required this.spec});

  final ExerciseRun run;
  final ReadingSpec spec;

  @override
  State<ReadingPlayer> createState() => _ReadingPlayerState();
}

class _ReadingPlayerState extends State<ReadingPlayer> {
  static const _sizes = [18.0, 22.0, 26.0, 32.0, 38.0];

  var _sizeIndex = 1;
  var _lineMode = false;
  var _line = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = context.localized(widget.spec.text);
    final lines = readingLines(text);
    final focus = widget.spec.focus;
    final size = _sizes[_sizeIndex];
    final style = Theme.of(context).textTheme.bodyLarge
        ?.copyWith(fontSize: size, height: 1.6);

    return ListView(
      padding: EdgeInsets.all(tokens.space5),
      children: [
        if (focus != null) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: SozPill(
              label: l10n.voiceReadingFocus(context.localized(focus)),
              icon: Icons.center_focus_strong_rounded,
              color: SozPalette.violetDark,
            ),
          ),
          SizedBox(height: tokens.space3),
        ],
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              label: l10n.voiceReadingSmaller,
              button: true,
              excludeSemantics: true,
              child: IconButton.outlined(
                key: const ValueKey('reading-smaller'),
                constraints: const BoxConstraints.tightFor(
                  width: 48,
                  height: 48,
                ),
                onPressed: _sizeIndex == 0
                    ? null
                    : () => setState(() => _sizeIndex--),
                icon: const Icon(Icons.text_decrease_rounded),
              ),
            ),
            Semantics(
              label: l10n.voiceReadingLarger,
              button: true,
              excludeSemantics: true,
              child: IconButton.outlined(
                key: const ValueKey('reading-larger'),
                constraints: const BoxConstraints.tightFor(
                  width: 48,
                  height: 48,
                ),
                onPressed: _sizeIndex == _sizes.length - 1
                    ? null
                    : () => setState(() => _sizeIndex++),
                icon: const Icon(Icons.text_increase_rounded),
              ),
            ),
            if (lines.length > 1)
              FilterChip(
                key: const ValueKey('reading-line-mode'),
                selected: _lineMode,
                label: Text(l10n.voiceReadingLineMode),
                avatar: const Icon(Icons.format_line_spacing_rounded),
                onSelected: (value) => setState(() {
                  _lineMode = value;
                  _line = 0;
                }),
              ),
          ],
        ),
        SizedBox(height: tokens.space4),
        SozCard(
          padding: EdgeInsets.all(tokens.space5),
          child: _lineMode && lines.length > 1
              ? _LineText(lines: lines, current: _line, style: style)
              : Text(text, key: const ValueKey('reading-text'), style: style),
        ),
        if (_lineMode && lines.length > 1) ...[
          SizedBox(height: tokens.space3),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const ValueKey('reading-prev'),
                  onPressed: _line == 0 ? null : () => setState(() => _line--),
                  icon: const Icon(Icons.arrow_upward_rounded),
                  label: Text(l10n.voiceReadingPreviousLine),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  key: const ValueKey('reading-next'),
                  onPressed: _line >= lines.length - 1
                      ? null
                      : () => setState(() => _line++),
                  icon: const Icon(Icons.arrow_downward_rounded),
                  label: Text(l10n.voiceReadingNextLine),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              l10n.voiceReadingLineCounter(_line + 1, lines.length),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: SozPalette.muted),
            ),
          ),
        ],
        if (widget.spec.record) ...[
          SizedBox(height: tokens.space5),
          VoiceTakePanel(takeId: widget.run.exercise.id),
        ],
        SizedBox(height: tokens.space5),
        FilledButton(
          key: const ValueKey('reading-finish'),
          onPressed: widget.run.finish,
          child: Text(l10n.commonFinish),
        ),
      ],
    );
  }
}

class _LineText extends StatelessWidget {
  const _LineText({
    required this.lines,
    required this.current,
    required this.style,
  });

  final List<String> lines;
  final int current;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final (index, line) in lines.indexed)
        AnimatedContainer(
          key: ValueKey('reading-line-$index'),
          duration: context.tokens.motion(context, context.tokens.motionFast),
          margin: const EdgeInsets.symmetric(vertical: 3),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: index == current ? SozPalette.violetSoft : null,
            borderRadius: BorderRadius.circular(context.tokens.radiusSm),
            border: Border(
              left: BorderSide(
                color: index == current
                    ? SozPalette.violet
                    : Colors.transparent,
                width: 4,
              ),
            ),
          ),
          child: Semantics(
            selected: index == current,
            child: Text(
              line,
              style: style?.copyWith(
                color: index == current ? SozPalette.ink : SozPalette.muted,
                fontWeight: index == current ? FontWeight.w800 : null,
              ),
            ),
          ),
        ),
    ],
  );
}
