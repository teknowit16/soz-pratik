import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/domain/exercise_spec.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import '../application/chat_controller.dart';
import '../domain/coach_models.dart';
import '../domain/coach_safety.dart';
import '../domain/coach_scenarios.dart';
import 'coach_code_dialog.dart';
import 'consent_sheet.dart';
import 'widgets/coach_composer.dart';
import 'widgets/coach_avatar.dart';
import 'widgets/coach_transcript.dart';

/// Language code the coach API understands; anything but Turkish is English.
String coachLocaleCode(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'tr' ? 'tr' : 'en';

/// Open-ended chat with the partner for one scenario (or free chat).
class CoachRoom extends ConsumerStatefulWidget {
  const CoachRoom({super.key, required this.scenario, required this.onExit});

  /// Null starts a free chat.
  final RoleplayScenario? scenario;
  final VoidCallback onExit;

  @override
  ConsumerState<CoachRoom> createState() => _CoachRoomState();
}

enum _RoomAction { clear, finish }

enum _LeaveChoice { save, discard, stay }

class _CoachRoomState extends ConsumerState<CoachRoom> {
  late final DateTime _startedAt = ref.read(clockProvider)();
  bool _saving = false;

  ChatConfig _config(BuildContext context) {
    final l10n = context.l10n;
    final scenario = widget.scenario;
    return ChatConfig(
      locale: coachLocaleCode(context),
      mode: scenario == null ? CoachMode.freeChat : CoachMode.roleplay,
      scenario: scenario,
      opening: scenario == null
          ? l10n.coachFreeChatOpening
          : l10n.scenarioOpening(scenario),
      goal: scenario == null ? null : l10n.scenarioGoal(scenario),
    );
  }

  Future<void> _send(ChatController controller, String text) async {
    if (!detectCoachCrisis(text)) {
      await ensureCoachConsent(context, ref);
      if (!mounted) return;
    }
    await controller.send(text);
  }

  Future<void> _allowAi(ChatController controller) async {
    if (!await ensureCoachConsent(context, ref, askAgain: true) || !mounted) {
      return;
    }
    await controller.retry();
  }

  Future<void> _enterCode(ChatController controller) async {
    if (!await showCoachCodeDialog(context, ref) || !mounted) return;
    await controller.retry();
  }

  Future<void> _confirmClear(ChatController controller) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.coachClearTitle),
        content: Text(l10n.coachClearBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.coachClear),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) controller.clear();
  }

  Future<void> _requestLeave(ChatState state, {bool finishOnly = false}) async {
    if (state.completedTurns == 0) {
      if (!finishOnly) widget.onExit();
      return;
    }
    final l10n = context.l10n;
    final choice = await showDialog<_LeaveChoice>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.coachFinishTitle),
        content: Text(l10n.coachFinishBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, _LeaveChoice.stay),
            child: Text(l10n.coachKeepGoing),
          ),
          if (!finishOnly)
            TextButton(
              onPressed: () => Navigator.pop(context, _LeaveChoice.discard),
              child: Text(l10n.coachFinishDiscard),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(context, _LeaveChoice.save),
            child: Text(l10n.coachFinishSave),
          ),
        ],
      ),
    );
    if (!mounted) return;
    switch (choice) {
      case _LeaveChoice.save:
        await _save();
      case _LeaveChoice.discard:
        widget.onExit();
      case _LeaveChoice.stay || null:
        break;
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.maybeOf(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(progressProvider.notifier)
          .recordCoachSession(
            scenario: widget.scenario?.name ?? 'freeChat',
            activeTime: ref.read(clockProvider)().difference(_startedAt),
          );
    } on Exception {
      if (mounted) setState(() => _saving = false);
      messenger?.showSnackBar(
        SnackBar(content: Text(l10n.coachSessionSaveFailed)),
      );
      return;
    }
    messenger?.showSnackBar(SnackBar(content: Text(l10n.coachSessionSaved)));
    if (mounted) widget.onExit();
  }

  Future<void> _pickFocus(ChatController controller, String? current) async {
    final l10n = context.l10n;
    final options = [
      l10n.coachFocusEasyOnset,
      l10n.coachFocusSlowPace,
      l10n.coachFocusPausing,
      l10n.coachFocusLightContact,
    ];
    final picked = await showModalBottomSheet<(String?,)>(
      context: context,
      useSafeArea: true,
      builder: (context) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.coachFocusPickerTitle,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            for (final option in [null, ...options])
              ListTile(
                minTileHeight: 56,
                title: Text(option ?? l10n.coachFocusNone),
                trailing: option == current
                    ? const Icon(Icons.check_rounded, color: SozPalette.violet)
                    : null,
                onTap: () => Navigator.pop(context, (option,)),
              ),
          ],
        ),
      ),
    );
    if (picked != null && mounted) controller.setFocus(picked.$1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final config = _config(context);
    final provider = chatControllerProvider(config);
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final scenario = widget.scenario;
    final style = scenario?.style ?? freeChatStyle;
    final title = scenario == null
        ? l10n.coachFreeChatTitle
        : l10n.scenarioTitle(scenario);
    final partner = scenario == null
        ? l10n.coachFreeChatPartner
        : l10n.scenarioPartner(scenario);
    final text = Theme.of(context).textTheme;

    return Material(
      color: Colors.transparent,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Row(
              children: [
                IconButton(
                  tooltip: l10n.coachBack,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: _saving ? null : () => _requestLeave(state),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                CoachAvatar(style: style, size: 40),
                const SizedBox(width: 10),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: text.titleMedium,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          partner,
                          style: text.bodySmall?.copyWith(
                            color: SozPalette.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                PopupMenuButton<_RoomAction>(
                  tooltip: l10n.coachMenu,
                  enabled: !_saving,
                  onSelected: (action) => switch (action) {
                    _RoomAction.clear => _confirmClear(controller),
                    _RoomAction.finish => _requestLeave(
                      state,
                      finishOnly: true,
                    ),
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: _RoomAction.clear,
                      child: Text(l10n.coachClear),
                    ),
                    PopupMenuItem(
                      value: _RoomAction.finish,
                      enabled: state.completedTurns > 0,
                      child: Text(l10n.coachFinishSession),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  SozPill(
                    label: l10n.coachAiLabel,
                    icon: Icons.auto_awesome_rounded,
                    color: SozPalette.violetDark,
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.tune_rounded, size: 18),
                    label: Text(
                      state.focus == null
                          ? l10n.coachFocusChipNone
                          : l10n.coachFocusChipLabel(state.focus!),
                    ),
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    onPressed: () => _pickFocus(controller, state.focus),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: CoachTranscript(
              state: state,
              partnerName: partner,
              style: style,
              onRetry: () => controller.retry(),
              onAllowAi: () => _allowAi(controller),
              onEnterCode: () => _enterCode(controller),
              voiceConfig: config,
              trailing: [
                if (state.completedTurns == 0 && state.canType)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: SozCard(
                      color: SozPalette.violetSoft,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.record_voice_over_rounded,
                            color: SozPalette.violetDark,
                          ),
                          const SizedBox(width: 10),
                          Expanded(child: Text(l10n.coachSpeakAloudTip)),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: CoachComposer(
                config: config,
                enabled: state.canType && !_saving,
                onSend: (text) => _send(controller, text),
                ensureConsent: () =>
                    ensureCoachConsent(context, ref, askAgain: true),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
