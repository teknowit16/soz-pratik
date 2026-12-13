import 'package:soz_pratik/features/progress/progress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../../application/practice_providers.dart';
import '../../domain/exercise_run.dart';
import '../../domain/fear_ladder.dart';
import '../widgets/player_layout.dart';

/// Builds, rates and tracks a personal fear ladder (SUDS 0–100). The saved
/// ladder is shared by every ladder exercise, so it is there the next time.
class LadderPlayer extends ConsumerStatefulWidget {
  const LadderPlayer({super.key, required this.run, required this.spec});

  final ExerciseRun run;
  final LadderSpec spec;

  @override
  ConsumerState<LadderPlayer> createState() => _LadderPlayerState();
}

enum _LadderMode { loading, loadFailed, editing, viewing }

class _LadderPlayerState extends ConsumerState<LadderPlayer> {
  _LadderMode _mode = _LadderMode.loading;
  FearLadder? _ladder;
  LadderEditor? _editor;
  bool _saving = false;
  bool _saveFailed = false;
  bool _doneFailed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _editor?.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _mode = _LadderMode.loading);
    try {
      final ladder = await ref.read(ladderRepositoryProvider).load();
      if (!mounted) return;
      setState(() {
        _ladder = ladder;
        if (ladder == null) {
          _startEditing();
        } else {
          _mode = _LadderMode.viewing;
        }
      });
    } on Object {
      if (mounted) setState(() => _mode = _LadderMode.loadFailed);
    }
  }

  void _startEditing() {
    _editor?.dispose();
    _editor = LadderEditor(minSteps: widget.spec.minSteps, existing: _ladder);
    _saveFailed = false;
    _mode = _LadderMode.editing;
  }

  Future<void> _save() async {
    final editor = _editor;
    if (editor == null || !editor.canSave || _saving) return;
    editor.sortBySuds();
    final ladder = editor.toLadder(ref.read(clockProvider)());
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      final saved = await ref.read(ladderRepositoryProvider).save(ladder);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _ladder = saved;
        _mode = _LadderMode.viewing;
      });
    } on Object {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveFailed = true;
        });
      }
    }
  }

  Future<void> _setDone(LadderStep step, bool done) async {
    setState(() => _doneFailed = false);
    try {
      final updated = await ref
          .read(ladderRepositoryProvider)
          .setDone(step.id, done: done);
      if (!mounted) return;
      if (updated == null) {
        setState(() {
          _ladder = null;
          _startEditing();
        });
      } else {
        setState(() => _ladder = updated);
      }
    } on Object {
      if (mounted) setState(() => _doneFailed = true);
    }
  }

  @override
  Widget build(BuildContext context) => switch (_mode) {
    _LadderMode.loading => const LoadingView(),
    _LadderMode.loadFailed => ErrorView(onRetry: _load),
    _LadderMode.editing => _LadderEditorView(
      editor: _editor!,
      spec: widget.spec,
      saving: _saving,
      saveFailed: _saveFailed,
      onSave: _save,
      onCancel: _ladder == null
          ? null
          : () => setState(() => _mode = _LadderMode.viewing),
    ),
    _LadderMode.viewing => _LadderSavedView(
      ladder: _ladder!,
      doneFailed: _doneFailed,
      onToggle: _setDone,
      onEdit: () => setState(_startEditing),
      onFinish: widget.run.finish,
    ),
  };
}

Color sudsColor(int suds) =>
    Color.lerp(SozPalette.mint, SozPalette.coral, suds / 100)!;

class _SudsBadge extends StatelessWidget {
  const _SudsBadge({required this.suds});

  final int? suds;

  @override
  Widget build(BuildContext context) {
    final value = suds;
    final color = value == null ? SozPalette.line : sudsColor(value);
    return Semantics(
      label: value == null
          ? context.l10n.practiceLadderUnrated
          : context.l10n.practiceLadderSuds(value),
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: Text(
              value == null ? '–' : '$value',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: SozPalette.ink),
            ),
          ),
        ),
      ),
    );
  }
}

class _LadderEditorView extends StatefulWidget {
  const _LadderEditorView({
    required this.editor,
    required this.spec,
    required this.saving,
    required this.saveFailed,
    required this.onSave,
    required this.onCancel,
  });

  final LadderEditor editor;
  final LadderSpec spec;
  final bool saving;
  final bool saveFailed;
  final VoidCallback onSave;
  final VoidCallback? onCancel;

  @override
  State<_LadderEditorView> createState() => _LadderEditorViewState();
}

class _LadderEditorViewState extends State<_LadderEditorView> {
  final _input = TextEditingController();
  LadderAddResult? _addIssue;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _addCustom() {
    final result = widget.editor.add(_input.text);
    setState(() => _addIssue = result == LadderAddResult.added ? null : result);
    if (result == LadderAddResult.added) _input.clear();
  }

  String? _addMessage(AppLocalizations l10n) => switch (_addIssue) {
    null || LadderAddResult.added => null,
    LadderAddResult.empty => l10n.practiceLadderAddEmpty,
    LadderAddResult.tooLong => l10n.practiceLadderAddTooLong(
      LadderStep.maxTextLength,
    ),
    LadderAddResult.duplicate => l10n.practiceLadderAddDuplicate,
    LadderAddResult.full => l10n.practiceLadderAddFull(FearLadder.maxSteps),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: widget.editor,
      builder: (context, _) {
        final editor = widget.editor;
        final issue = editor.issue;
        return PlayerLayout(
          footer: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.saveFailed)
                Padding(
                  padding: EdgeInsets.only(bottom: tokens.space2),
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      l10n.practiceLadderSaveFailed,
                      style: text.bodyMedium?.copyWith(
                        color: SozPalette.danger,
                      ),
                    ),
                  ),
                ),
              if (issue != null)
                Padding(
                  padding: EdgeInsets.only(bottom: tokens.space2),
                  child: Text(
                    issue == LadderIssue.tooFewSteps
                        ? l10n.practiceLadderNeedMore(
                            widget.spec.minSteps - editor.length,
                          )
                        : l10n.practiceLadderNeedRatings(editor.unratedCount),
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(color: SozPalette.muted),
                  ),
                ),
              ActionBar(
                children: [
                  if (widget.onCancel != null)
                    OutlinedButton(
                      onPressed: widget.onCancel,
                      child: Text(l10n.commonCancel),
                    ),
                  FilledButton.icon(
                    key: const ValueKey('ladder-save'),
                    onPressed: editor.canSave && !widget.saving
                        ? widget.onSave
                        : null,
                    icon: widget.saving
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            widget.saveFailed
                                ? Icons.refresh_rounded
                                : Icons.save_rounded,
                          ),
                    label: Text(
                      widget.saveFailed
                          ? l10n.commonRetry
                          : l10n.practiceLadderSave,
                    ),
                  ),
                ],
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.practiceLadderIntro, style: text.bodyLarge),
              SizedBox(height: tokens.space4),
              SectionHeader(title: l10n.practiceLadderSuggestions),
              Wrap(
                spacing: tokens.space2,
                runSpacing: tokens.space2,
                children: [
                  for (final suggestion in widget.spec.suggestions)
                    Builder(
                      builder: (context) {
                        final label = context.localized(suggestion);
                        final chosen = editor.contains(label);
                        return FilterChip(
                          label: Text(label),
                          selected: chosen,
                          onSelected: (on) {
                            if (on) {
                              final result = editor.add(label);
                              setState(
                                () =>
                                    _addIssue = result == LadderAddResult.added
                                    ? null
                                    : result,
                              );
                            } else {
                              editor.removeText(label);
                            }
                          },
                        );
                      },
                    ),
                ],
              ),
              SizedBox(height: tokens.space4),
              SectionHeader(title: l10n.practiceLadderCustom),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextField(
                      key: const ValueKey('ladder-input'),
                      controller: _input,
                      maxLength: LadderStep.maxTextLength,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _addCustom(),
                      decoration: InputDecoration(
                        hintText: l10n.practiceLadderCustomHint,
                        errorText: _addMessage(l10n),
                      ),
                    ),
                  ),
                  SizedBox(width: tokens.space2),
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: IconButton.filled(
                      key: const ValueKey('ladder-add'),
                      tooltip: l10n.practiceLadderAdd,
                      onPressed: _addCustom,
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ),
                ],
              ),
              SizedBox(height: tokens.space4),
              SectionHeader(
                title: l10n.practiceLadderYourSteps(
                  editor.length,
                  widget.spec.minSteps,
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: editor.length < 2 ? null : editor.sortBySuds,
                  icon: const Icon(Icons.sort_rounded),
                  label: Text(l10n.practiceLadderSort),
                ),
              ),
              if (editor.steps.isEmpty)
                SozCard(
                  color: SozPalette.violetSoft,
                  child: Text(l10n.practiceLadderEmpty),
                )
              else
                for (final (index, step) in editor.steps.indexed)
                  Padding(
                    padding: EdgeInsets.only(bottom: tokens.space3),
                    child: _StepEditorCard(
                      key: ValueKey('ladder-step-${step.id}'),
                      step: step,
                      index: index,
                      count: editor.length,
                      editor: editor,
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}

class _StepEditorCard extends StatelessWidget {
  const _StepEditorCard({
    super.key,
    required this.step,
    required this.index,
    required this.count,
    required this.editor,
  });

  final LadderDraftStep step;
  final int index;
  final int count;
  final LadderEditor editor;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final suds = step.suds;
    return SozCard(
      padding: EdgeInsets.all(tokens.space3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _SudsBadge(suds: suds),
              SizedBox(width: tokens.space3),
              Expanded(
                child: Text(
                  step.text,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          Semantics(
            container: true,
            label: l10n.practiceLadderRateStep(step.text),
            child: Slider(
              key: ValueKey('ladder-slider-${step.id}'),
              value: (suds ?? 50).toDouble(),
              max: 100,
              divisions: 20,
              label: suds == null ? null : '$suds',
              activeColor: suds == null ? SozPalette.line : sudsColor(suds),
              inactiveColor: SozPalette.violetSoft,
              semanticFormatterCallback: (v) =>
                  l10n.practiceLadderSuds(v.round()),
              onChanged: (v) => editor.rate(step.id, v.round()),
              onChangeEnd: (_) => editor.sortBySuds(),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (suds == null)
                SozPill(
                  label: l10n.practiceLadderRateMe,
                  icon: Icons.tune_rounded,
                  color: SozPalette.warning,
                )
              else
                Text(
                  l10n.practiceLadderSudsScale,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: SozPalette.muted),
                ),
              IconButton(
                tooltip: l10n.practiceLadderMoveUp,
                onPressed: index == 0 ? null : () => editor.move(step.id, -1),
                icon: const Icon(Icons.arrow_upward_rounded),
              ),
              IconButton(
                tooltip: l10n.practiceLadderMoveDown,
                onPressed: index == count - 1
                    ? null
                    : () => editor.move(step.id, 1),
                icon: const Icon(Icons.arrow_downward_rounded),
              ),
              IconButton(
                tooltip: l10n.commonDelete,
                onPressed: () => editor.remove(step.id),
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LadderSavedView extends StatelessWidget {
  const _LadderSavedView({
    required this.ladder,
    required this.doneFailed,
    required this.onToggle,
    required this.onEdit,
    required this.onFinish,
  });

  final FearLadder ladder;
  final bool doneFailed;
  final void Function(LadderStep step, bool done) onToggle;
  final VoidCallback onEdit;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final next = ladder.nextStep;
    return PlayerLayout(
      footer: ActionBar(
        children: [
          OutlinedButton.icon(
            key: const ValueKey('ladder-edit'),
            onPressed: onEdit,
            icon: const Icon(Icons.edit_rounded),
            label: Text(l10n.practiceLadderEdit),
          ),
          FilledButton.icon(
            key: const ValueKey('ladder-finish'),
            onPressed: onFinish,
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.commonFinish),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l10n.practiceLadderSavedTitle,
                    style: text.headlineSmall,
                  ),
                ),
              ),
              SozPill(
                label: l10n.practiceLadderDoneCount(
                  ladder.doneCount,
                  ladder.steps.length,
                ),
                icon: Icons.flag_rounded,
                color: SozPalette.success,
              ),
            ],
          ),
          SizedBox(height: tokens.space2),
          Text(
            next == null
                ? l10n.practiceLadderAllDone
                : l10n.practiceLadderSavedBody,
            style: text.bodyMedium?.copyWith(color: SozPalette.muted),
          ),
          if (doneFailed) ...[
            SizedBox(height: tokens.space2),
            Semantics(
              liveRegion: true,
              child: Text(
                l10n.practiceLadderDoneFailed,
                style: text.bodyMedium?.copyWith(color: SozPalette.danger),
              ),
            ),
          ],
          SizedBox(height: tokens.space4),
          for (final step in ladder.steps)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.space3),
              child: _SavedStepTile(
                key: ValueKey('ladder-saved-${step.id}'),
                step: step,
                isNext: step.id == next?.id,
                onToggle: (done) => onToggle(step, done),
              ),
            ),
        ],
      ),
    );
  }
}

class _SavedStepTile extends StatelessWidget {
  const _SavedStepTile({
    super.key,
    required this.step,
    required this.isNext,
    required this.onToggle,
  });

  final LadderStep step;
  final bool isNext;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return SozCard(
      padding: EdgeInsets.all(tokens.space3),
      borderColor: isNext ? SozPalette.violet : null,
      color: step.done ? SozPalette.successSoft : null,
      child: Row(
        children: [
          _SudsBadge(suds: step.suds),
          SizedBox(width: tokens.space3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.text,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    decoration: step.done ? TextDecoration.lineThrough : null,
                  ),
                ),
                if (isNext)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: SozPill(
                      label: l10n.practiceLadderNextStep,
                      icon: Icons.north_east_rounded,
                      color: SozPalette.violetDark,
                    ),
                  ),
              ],
            ),
          ),
          Semantics(
            checked: step.done,
            label: l10n.practiceLadderMarkDone(step.text),
            excludeSemantics: true,
            onTap: () => onToggle(!step.done),
            child: IconButton(
              key: ValueKey('ladder-done-${step.id}'),
              tooltip: step.done
                  ? l10n.practiceLadderMarkUndone
                  : l10n.practiceLadderMarkDoneShort,
              onPressed: () => onToggle(!step.done),
              icon: Icon(
                step.done
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: step.done ? SozPalette.success : SozPalette.muted,
                size: 30,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
