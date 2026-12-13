import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../../domain/coach_models.dart';

/// Message field with a character counter and a send button that is disabled
/// while the partner is answering.
class ChatInputBar extends StatefulWidget {
  const ChatInputBar({
    super.key,
    required this.enabled,
    required this.onSend,
    this.hint,
    this.onMic,
  });

  /// False while a reply is pending: typing stays possible, sending does not.
  final bool enabled;
  final ValueChanged<String> onSend;
  final String? hint;

  /// Starts a voice message; null hides the microphone button.
  final VoidCallback? onMic;

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final text = _controller.text.trim();
    if (!widget.enabled || text.isEmpty) return;
    _controller.clear();
    widget.onSend(text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            minLines: 1,
            maxLines: 4,
            maxLength: CoachLimits.maxInputChars,
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            textInputAction: TextInputAction.send,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.coachInputLabel,
              hintText: widget.hint ?? l10n.coachInputHint,
              hintMaxLines: 2,
            ),
            buildCounter:
                (
                  context, {
                  required currentLength,
                  required isFocused,
                  required maxLength,
                }) => Semantics(
                  excludeSemantics: true,
                  label: l10n.coachCharCount(currentLength, maxLength ?? 0),
                  child: Text(
                    l10n.coachCharCount(currentLength, maxLength ?? 0),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: currentLength >= (maxLength ?? 1) - 20
                          ? SozPalette.danger
                          : SozPalette.muted,
                    ),
                  ),
                ),
            onSubmitted: (_) => _submit(),
          ),
        ),
        const SizedBox(width: 8),
        if (widget.onMic != null) ...[
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: IconButton.outlined(
              tooltip: l10n.coachVoiceStart,
              onPressed: widget.enabled ? widget.onMic : null,
              icon: const Icon(Icons.mic_rounded),
              style: IconButton.styleFrom(minimumSize: const Size(52, 52)),
            ),
          ),
          const SizedBox(width: 8),
        ],
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) => IconButton.filled(
              tooltip: l10n.coachSend,
              onPressed: widget.enabled && value.text.trim().isNotEmpty
                  ? _submit
                  : null,
              icon: const Icon(Icons.arrow_upward_rounded),
              style: IconButton.styleFrom(minimumSize: const Size(52, 52)),
            ),
          ),
        ),
      ],
    );
  }
}
