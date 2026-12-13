import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';

import '../application/coach_code_controller.dart';
import '../data/coach_code_repository.dart';

/// Asks for the practice code and stores it on this device.
///
/// Returns whether a code was saved. The code is not the xAI key; it only
/// unlocks the paid coach routes.
Future<bool> showCoachCodeDialog(BuildContext context, WidgetRef ref) async {
  final saved = await showDialog<String>(
    context: context,
    builder: (context) => const _CoachCodeDialog(),
  );
  if (saved == null) return false;
  await ref.read(coachCodeProvider.notifier).save(saved);
  return true;
}

class _CoachCodeDialog extends StatefulWidget {
  const _CoachCodeDialog();

  @override
  State<_CoachCodeDialog> createState() => _CoachCodeDialogState();
}

class _CoachCodeDialogState extends State<_CoachCodeDialog> {
  final _controller = TextEditingController();
  var _short = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final code = _controller.text.trim();
    if (code.length < LocalCoachCodeRepository.minLength ||
        code.length > LocalCoachCodeRepository.maxLength) {
      setState(() => _short = true);
      return;
    }
    Navigator.of(context).pop(code);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.coachCodeTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.coachCodeBody),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: l10n.coachCodeHint,
              errorText: _short ? l10n.coachCodeTooShort : null,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.coachCodeSave)),
      ],
    );
  }
}
