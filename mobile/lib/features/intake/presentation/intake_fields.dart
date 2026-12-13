import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

/// A full-width choice. At least 48 px tall.
class IntakeOption extends StatelessWidget {
  const IntakeOption({
    super.key,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.space2),
      child: Semantics(
        selected: selected,
        button: true,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(48),
            alignment: Alignment.centerLeft,
            backgroundColor: selected
                ? SozPalette.teal.withValues(alpha: 0.14)
                : SozPalette.card,
            side: BorderSide(
              color: selected ? SozPalette.teal : SozPalette.line,
            ),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

class IntakePrompt extends StatelessWidget {
  const IntakePrompt(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.only(top: tokens.space4, bottom: tokens.space2),
      child: Text(text, style: Theme.of(context).textTheme.titleSmall),
    );
  }
}

/// 0–3 is a vertical list. 0–8 is a wrap of 48 px targets, because nine
/// buttons do not fit on one row at 360 px.
class IntakeScale extends StatelessWidget {
  const IntakeScale({
    super.key,
    required this.value,
    required this.onChanged,
    required this.labelFor,
    this.max = 3,
    this.keyPrefix = 'intake-scale',
  });

  final int? value;
  final ValueChanged<int> onChanged;
  final String Function(int value) labelFor;
  final int max;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    if (max <= 3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var n = 0; n <= max; n++)
            IntakeOption(
              key: ValueKey('$keyPrefix-$n'),
              label: labelFor(n),
              selected: value == n,
              onPressed: () => onChanged(n),
            ),
        ],
      );
    }
    final tokens = context.tokens;
    return Wrap(
      spacing: tokens.space2,
      runSpacing: tokens.space2,
      children: [
        for (var n = 0; n <= max; n++)
          SizedBox(
            width: 48,
            height: 48,
            child: FilledButton(
              key: ValueKey('$keyPrefix-$n'),
              onPressed: () => onChanged(n),
              style: FilledButton.styleFrom(
                padding: EdgeInsets.zero,
                backgroundColor: value == n ? SozPalette.teal : SozPalette.card,
                foregroundColor: value == n ? Colors.white : SozPalette.ink,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(tokens.radiusMd),
                  side: BorderSide(
                    color: value == n ? SozPalette.teal : SozPalette.line,
                  ),
                ),
              ),
              child: Text('$n'),
            ),
          ),
      ],
    );
  }
}

class IntakeNoteField extends StatefulWidget {
  const IntakeNoteField({
    super.key,
    required this.value,
    required this.label,
    required this.hint,
    required this.onChanged,
    this.maxLength = 600,
  });

  final String value;
  final String label;
  final String hint;
  final ValueChanged<String> onChanged;
  final int maxLength;

  @override
  State<IntakeNoteField> createState() => _IntakeNoteFieldState();
}

class _IntakeNoteFieldState extends State<IntakeNoteField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value,
  );

  @override
  void didUpdateWidget(IntakeNoteField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != _controller.text) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      minLines: 2,
      maxLines: 5,
      maxLength: widget.maxLength,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        alignLabelWithHint: true,
      ),
      onChanged: widget.onChanged,
    );
  }
}

class IntakeMeter extends StatelessWidget {
  const IntakeMeter({super.key, required this.percent});

  final int? percent;

  @override
  Widget build(BuildContext context) {
    final fraction = percent == null ? 0.0 : (percent!.clamp(0, 100) / 100);
    return Semantics(
      value: percent == null ? null : '$percent%',
      child: SizedBox(
        height: 8,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: SozPalette.line,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: fraction,
              heightFactor: 1,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: SozPalette.teal,
                  borderRadius: BorderRadius.all(Radius.circular(99)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

ButtonStyle intakeFilledStyle() =>
    FilledButton.styleFrom(minimumSize: const Size.fromHeight(48));

ButtonStyle intakeOutlinedStyle() =>
    OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48));
