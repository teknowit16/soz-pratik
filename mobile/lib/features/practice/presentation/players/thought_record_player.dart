import 'package:soz_pratik/features/progress/progress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../../application/practice_providers.dart';
import '../../domain/exercise_run.dart';
import '../../domain/thought_record.dart';
import '../thought_labels.dart';
import '../widgets/player_layout.dart';

/// A CBT thought record: worked example, a six-step guided form and the
/// journal of earlier records (stored on this device only).
class ThoughtRecordPlayer extends ConsumerStatefulWidget {
  const ThoughtRecordPlayer({super.key, required this.run, required this.spec});

  final ExerciseRun run;
  final ThoughtRecordSpec spec;

  @override
  ConsumerState<ThoughtRecordPlayer> createState() =>
      _ThoughtRecordPlayerState();
}

enum _ThoughtView { example, form, history }

class _ThoughtRecordPlayerState extends ConsumerState<ThoughtRecordPlayer> {
  _ThoughtView _view = _ThoughtView.example;
  List<ThoughtEntry> _entries = const [];
  bool _loaded = false;
  bool _loadFailed = false;
  bool _savedThisSession = false;
  bool _saving = false;
  bool _saveFailed = false;
  bool _deleteFailed = false;
  ThoughtRecordForm _form = ThoughtRecordForm();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _form.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loaded = false;
      _loadFailed = false;
    });
    try {
      final entries = await ref.read(thoughtRecordRepositoryProvider).load();
      if (mounted) {
        setState(() {
          _entries = entries;
          _loaded = true;
        });
      }
    } on Object {
      if (mounted) {
        setState(() {
          _loaded = true;
          _loadFailed = true;
        });
      }
    }
  }

  void _newRecord() {
    _form.dispose();
    setState(() {
      _form = ThoughtRecordForm();
      _saveFailed = false;
      _view = _ThoughtView.form;
    });
  }

  Future<void> _save() async {
    if (_saving || !_form.isComplete) return;
    final entry = _form.build(
      id: ref.read(practiceIdProvider)(),
      now: ref.read(clockProvider)(),
    );
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      final entries = await ref
          .read(thoughtRecordRepositoryProvider)
          .add(entry);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _entries = entries;
        _savedThisSession = true;
        _view = _ThoughtView.history;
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

  Future<void> _delete(ThoughtEntry entry) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.practiceThoughtDeleteTitle),
        content: Text(l10n.practiceThoughtDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            key: const ValueKey('thought-delete-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _deleteFailed = false);
    try {
      final entries = await ref
          .read(thoughtRecordRepositoryProvider)
          .delete(entry.id);
      if (mounted) setState(() => _entries = entries);
    } on Object {
      if (mounted) setState(() => _deleteFailed = true);
    }
  }

  @override
  Widget build(BuildContext context) => switch (_view) {
    _ThoughtView.example => _ExampleView(
      example: widget.spec.example,
      entryCount: _entries.length,
      loaded: _loaded,
      loadFailed: _loadFailed,
      onRetry: _load,
      onStart: _newRecord,
      onHistory: () => setState(() => _view = _ThoughtView.history),
    ),
    _ThoughtView.form => _FormView(
      form: _form,
      saving: _saving,
      saveFailed: _saveFailed,
      onSave: _save,
      onExit: () => setState(
        () => _view = _savedThisSession
            ? _ThoughtView.history
            : _ThoughtView.example,
      ),
    ),
    _ThoughtView.history => _HistoryView(
      entries: _entries,
      deleteFailed: _deleteFailed,
      canFinish: _savedThisSession,
      onDelete: _delete,
      onNew: _newRecord,
      onBack: () => setState(() => _view = _ThoughtView.example),
      onFinish: widget.run.finish,
    ),
  };
}

class _ExampleView extends StatelessWidget {
  const _ExampleView({
    required this.example,
    required this.entryCount,
    required this.loaded,
    required this.loadFailed,
    required this.onRetry,
    required this.onStart,
    required this.onHistory,
  });

  final ThoughtExample example;
  final int entryCount;
  final bool loaded;
  final bool loadFailed;
  final VoidCallback onRetry;
  final VoidCallback onStart;
  final VoidCallback onHistory;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return PlayerLayout(
      footer: ActionBar(
        children: [
          if (loaded && !loadFailed && entryCount > 0)
            OutlinedButton.icon(
              key: const ValueKey('thought-history'),
              onPressed: onHistory,
              icon: const Icon(Icons.history_rounded),
              label: Text(l10n.practiceThoughtHistoryButton(entryCount)),
            ),
          FilledButton.icon(
            key: const ValueKey('thought-start'),
            onPressed: onStart,
            icon: const Icon(Icons.edit_note_rounded),
            label: Text(l10n.practiceThoughtStart),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.practiceThoughtExampleTitle,
              style: text.headlineSmall,
            ),
          ),
          SizedBox(height: tokens.space2),
          Text(
            l10n.practiceThoughtExampleIntro,
            style: text.bodyMedium?.copyWith(color: SozPalette.muted),
          ),
          SizedBox(height: tokens.space4),
          _ExampleBubble(
            icon: Icons.place_rounded,
            label: l10n.practiceThoughtSituation,
            body: context.localized(example.situation),
            color: SozPalette.sky,
          ),
          _ExampleBubble(
            icon: Icons.psychology_alt_rounded,
            label: l10n.practiceThoughtAutomatic,
            body: context.localized(example.thought),
            color: SozPalette.coral,
          ),
          _ExampleBubble(
            icon: Icons.balance_rounded,
            label: l10n.practiceThoughtBalanced,
            body: context.localized(example.balanced),
            color: SozPalette.mint,
          ),
          if (loadFailed) ...[
            SizedBox(height: tokens.space3),
            SozCard(
              color: SozPalette.warningSoft,
              child: Row(
                children: [
                  Expanded(child: Text(l10n.practiceThoughtLoadFailed)),
                  TextButton(onPressed: onRetry, child: Text(l10n.commonRetry)),
                ],
              ),
            ),
          ],
          SizedBox(height: tokens.space3),
          Text(
            l10n.practiceThoughtPrivacy,
            style: text.bodySmall?.copyWith(color: SozPalette.muted),
          ),
        ],
      ),
    );
  }
}

class _ExampleBubble extends StatelessWidget {
  const _ExampleBubble({
    required this.icon,
    required this.label,
    required this.body,
    required this.color,
  });

  final IconData icon;
  final String label;
  final String body;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.space3),
      child: SozCard(
        color: color.withValues(alpha: 0.14),
        borderColor: color,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: SozPalette.ink),
            SizedBox(width: tokens.space3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelLarge
                        ?.copyWith(color: SozPalette.muted),
                  ),
                  SizedBox(height: tokens.space1),
                  Text(
                    body,
                    style: Theme.of(context).textTheme.bodyLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FormView extends StatefulWidget {
  const _FormView({
    required this.form,
    required this.saving,
    required this.saveFailed,
    required this.onSave,
    required this.onExit,
  });

  final ThoughtRecordForm form;
  final bool saving;
  final bool saveFailed;
  final VoidCallback onSave;
  final VoidCallback onExit;

  @override
  State<_FormView> createState() => _FormViewState();
}

class _FormViewState extends State<_FormView> {
  late final _situation = TextEditingController(text: widget.form.situation);
  late final _thought = TextEditingController(text: widget.form.thought);
  late final _evidenceFor = TextEditingController(
    text: widget.form.evidenceFor,
  );
  late final _evidenceAgainst = TextEditingController(
    text: widget.form.evidenceAgainst,
  );
  late final _balanced = TextEditingController(text: widget.form.balanced);

  @override
  void dispose() {
    for (final c in [
      _situation,
      _thought,
      _evidenceFor,
      _evidenceAgainst,
      _balanced,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _field({
    required Key key,
    required TextEditingController controller,
    required String label,
    required String hint,
    required ValueChanged<String> onChanged,
  }) => TextField(
    key: key,
    controller: controller,
    onChanged: onChanged,
    minLines: 3,
    maxLines: 6,
    maxLength: ThoughtEntry.maxTextLength,
    textCapitalization: TextCapitalization.sentences,
    keyboardType: TextInputType.multiline,
    decoration: InputDecoration(labelText: label, hintText: hint),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final form = widget.form;
    return ListenableBuilder(
      listenable: form,
      builder: (context, _) {
        final step = form.step;
        final last = form.isLastStep;
        final (title, hint) = switch (step) {
          ThoughtStep.situation => (
            l10n.practiceThoughtStepSituation,
            l10n.practiceThoughtHintSituation,
          ),
          ThoughtStep.thought => (
            l10n.practiceThoughtStepThought,
            l10n.practiceThoughtHintThought,
          ),
          ThoughtStep.feelings => (
            l10n.practiceThoughtStepFeelings,
            l10n.practiceThoughtHintFeelings,
          ),
          ThoughtStep.evidence => (
            l10n.practiceThoughtStepEvidence,
            l10n.practiceThoughtHintEvidence,
          ),
          ThoughtStep.balanced => (
            l10n.practiceThoughtStepBalanced,
            l10n.practiceThoughtHintBalanced,
          ),
          ThoughtStep.rerate => (
            l10n.practiceThoughtStepRerate,
            l10n.practiceThoughtHintRerate,
          ),
        };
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
                      l10n.practiceThoughtSaveFailed,
                      style: text.bodyMedium?.copyWith(
                        color: SozPalette.danger,
                      ),
                    ),
                  ),
                ),
              ActionBar(
                children: [
                  OutlinedButton(
                    key: const ValueKey('thought-back'),
                    onPressed: step == ThoughtStep.situation
                        ? widget.onExit
                        : form.back,
                    child: Text(
                      step == ThoughtStep.situation
                          ? l10n.commonCancel
                          : l10n.commonBack,
                    ),
                  ),
                  FilledButton(
                    key: const ValueKey('thought-next'),
                    onPressed: !form.canAdvance || widget.saving
                        ? null
                        : last
                        ? widget.onSave
                        : form.next,
                    child: widget.saving
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            last
                                ? (widget.saveFailed
                                      ? l10n.commonRetry
                                      : l10n.commonSave)
                                : l10n.commonNext,
                          ),
                  ),
                ],
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                label: l10n.practiceThoughtStepPosition(
                  form.stepNumber,
                  ThoughtRecordForm.stepCount,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: form.stepNumber / ThoughtRecordForm.stepCount,
                    minHeight: 8,
                  ),
                ),
              ),
              SizedBox(height: tokens.space3),
              SozPill(
                label: l10n.practiceThoughtStepPosition(
                  form.stepNumber,
                  ThoughtRecordForm.stepCount,
                ),
                icon: Icons.edit_note_rounded,
                color: SozPalette.violetDark,
              ),
              SizedBox(height: tokens.space3),
              Semantics(
                header: true,
                liveRegion: true,
                child: Text(title, style: text.headlineSmall),
              ),
              SizedBox(height: tokens.space2),
              Text(
                hint,
                style: text.bodyMedium?.copyWith(color: SozPalette.muted),
              ),
              SizedBox(height: tokens.space4),
              switch (step) {
                ThoughtStep.situation => _field(
                  key: const ValueKey('thought-situation'),
                  controller: _situation,
                  label: l10n.practiceThoughtSituation,
                  hint: l10n.practiceThoughtPlaceholderSituation,
                  onChanged: (v) => form.situation = v,
                ),
                ThoughtStep.thought => _field(
                  key: const ValueKey('thought-thought'),
                  controller: _thought,
                  label: l10n.practiceThoughtAutomatic,
                  hint: l10n.practiceThoughtPlaceholderThought,
                  onChanged: (v) => form.thought = v,
                ),
                ThoughtStep.feelings => _FeelingsStep(form: form),
                ThoughtStep.evidence => Column(
                  children: [
                    _field(
                      key: const ValueKey('thought-evidence-for'),
                      controller: _evidenceFor,
                      label: l10n.practiceThoughtEvidenceFor,
                      hint: l10n.practiceThoughtPlaceholderEvidenceFor,
                      onChanged: (v) => form.evidenceFor = v,
                    ),
                    SizedBox(height: tokens.space3),
                    _field(
                      key: const ValueKey('thought-evidence-against'),
                      controller: _evidenceAgainst,
                      label: l10n.practiceThoughtEvidenceAgainst,
                      hint: l10n.practiceThoughtPlaceholderEvidenceAgainst,
                      onChanged: (v) => form.evidenceAgainst = v,
                    ),
                  ],
                ),
                ThoughtStep.balanced => _field(
                  key: const ValueKey('thought-balanced'),
                  controller: _balanced,
                  label: l10n.practiceThoughtBalanced,
                  hint: l10n.practiceThoughtPlaceholderBalanced,
                  onChanged: (v) => form.balanced = v,
                ),
                ThoughtStep.rerate => _RerateStep(form: form),
              },
            ],
          ),
        );
      },
    );
  }
}

class _IntensitySlider extends StatelessWidget {
  const _IntensitySlider({
    required this.sliderKey,
    required this.value,
    required this.label,
    required this.onChanged,
  });

  final Key sliderKey;
  final int value;
  final String label;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final color = Color.lerp(SozPalette.mint, SozPalette.coral, value / 100)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(label, style: Theme.of(context).textTheme.titleSmall),
            ),
            SozPill(
              label: '$value / 100',
              color: SozPalette.ink,
              background: color,
            ),
          ],
        ),
        Semantics(
          container: true,
          label: label,
          child: Slider(
            key: sliderKey,
            value: value.toDouble(),
            max: 100,
            divisions: 20,
            label: '$value',
            activeColor: color,
            semanticFormatterCallback: (v) =>
                l10n.practiceThoughtIntensityValue(v.round()),
            onChanged: (v) => onChanged(v.round()),
          ),
        ),
      ],
    );
  }
}

class _FeelingsStep extends StatelessWidget {
  const _FeelingsStep({required this.form});

  final ThoughtRecordForm form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: tokens.space2,
          runSpacing: tokens.space2,
          children: [
            for (final feeling in ThoughtFeeling.values)
              FilterChip(
                key: ValueKey('thought-feeling-${feeling.name}'),
                label: Text(thoughtFeelingLabel(l10n, feeling)),
                selected: form.feelings.contains(feeling),
                onSelected: (_) => form.toggleFeeling(feeling),
              ),
          ],
        ),
        SizedBox(height: tokens.space4),
        _IntensitySlider(
          sliderKey: const ValueKey('thought-intensity-before'),
          value: form.intensityBefore,
          label: l10n.practiceThoughtIntensityBefore,
          onChanged: (v) => form.intensityBefore = v,
        ),
      ],
    );
  }
}

class _RerateStep extends StatelessWidget {
  const _RerateStep({required this.form});

  final ThoughtRecordForm form;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final change = form.intensityAfter - form.intensityBefore;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SozCard(
          color: SozPalette.violetSoft,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.practiceThoughtBalanced,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              SizedBox(height: tokens.space1),
              Text(form.balanced, style: Theme.of(context).textTheme.bodyLarge),
              SizedBox(height: tokens.space3),
              Text(
                l10n.practiceThoughtWasIntensity(form.intensityBefore),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.space4),
        _IntensitySlider(
          sliderKey: const ValueKey('thought-intensity-after'),
          value: form.intensityAfter,
          label: l10n.practiceThoughtIntensityAfter,
          onChanged: (v) => form.intensityAfter = v,
        ),
        SizedBox(height: tokens.space2),
        Semantics(
          liveRegion: true,
          child: Text(
            change < 0
                ? l10n.practiceThoughtLower(-change)
                : change == 0
                ? l10n.practiceThoughtSame
                : l10n.practiceThoughtHigher(change),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: SozPalette.muted),
          ),
        ),
      ],
    );
  }
}

class _HistoryView extends StatelessWidget {
  const _HistoryView({
    required this.entries,
    required this.deleteFailed,
    required this.canFinish,
    required this.onDelete,
    required this.onNew,
    required this.onBack,
    required this.onFinish,
  });

  final List<ThoughtEntry> entries;
  final bool deleteFailed;
  final bool canFinish;
  final ValueChanged<ThoughtEntry> onDelete;
  final VoidCallback onNew;
  final VoidCallback onBack;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return PlayerLayout(
      footer: ActionBar(
        children: [
          if (!canFinish)
            OutlinedButton(onPressed: onBack, child: Text(l10n.commonBack)),
          OutlinedButton.icon(
            key: const ValueKey('thought-new'),
            onPressed: onNew,
            icon: const Icon(Icons.add_rounded),
            label: Text(l10n.practiceThoughtNew),
          ),
          if (canFinish)
            FilledButton.icon(
              key: const ValueKey('thought-finish'),
              onPressed: onFinish,
              icon: const Icon(Icons.check_rounded),
              label: Text(l10n.commonFinish),
            ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (canFinish) ...[
            Semantics(
              liveRegion: true,
              child: SozCard(
                color: SozPalette.successSoft,
                borderColor: SozPalette.success,
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      color: SozPalette.success,
                    ),
                    SizedBox(width: tokens.space3),
                    Expanded(child: Text(l10n.practiceThoughtSaved)),
                  ],
                ),
              ),
            ),
            SizedBox(height: tokens.space4),
          ],
          SectionHeader(title: l10n.practiceThoughtHistoryTitle),
          if (deleteFailed)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.space2),
              child: Semantics(
                liveRegion: true,
                child: Text(
                  l10n.practiceThoughtDeleteFailed,
                  style: text.bodyMedium?.copyWith(color: SozPalette.danger),
                ),
              ),
            ),
          if (entries.isEmpty)
            SozCard(
              color: SozPalette.violetSoft,
              child: Text(l10n.practiceThoughtHistoryEmpty),
            )
          else
            for (final entry in entries)
              Padding(
                padding: EdgeInsets.only(bottom: tokens.space3),
                child: _EntryCard(
                  key: ValueKey('thought-entry-${entry.id}'),
                  entry: entry,
                  onDelete: () => onDelete(entry),
                ),
              ),
        ],
      ),
    );
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({super.key, required this.entry, required this.onDelete});

  final ThoughtEntry entry;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(entry.createdAt.toLocal());
    return SozCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  date,
                  style: text.labelLarge?.copyWith(color: SozPalette.muted),
                ),
              ),
              SozPill(
                label: l10n.practiceThoughtIntensityChange(
                  entry.intensityBefore,
                  entry.intensityAfter,
                ),
                icon: entry.change < 0
                    ? Icons.trending_down_rounded
                    : Icons.trending_flat_rounded,
                color: entry.change < 0 ? SozPalette.success : SozPalette.muted,
              ),
              IconButton(
                key: ValueKey('thought-delete-${entry.id}'),
                tooltip: l10n.commonDelete,
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          Text(entry.situation, style: text.titleSmall),
          SizedBox(height: tokens.space2),
          _Line(
            icon: Icons.psychology_alt_rounded,
            color: SozPalette.coral,
            body: entry.thought,
          ),
          _Line(
            icon: Icons.balance_rounded,
            color: SozPalette.mint,
            body: entry.balanced,
          ),
          SizedBox(height: tokens.space2),
          Wrap(
            spacing: tokens.space2,
            runSpacing: tokens.space1,
            children: [
              for (final feeling in entry.feelings)
                SozPill(
                  label: thoughtFeelingLabel(l10n, feeling),
                  color: SozPalette.violetDark,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.color, required this.body});

  final IconData icon;
  final Color color;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Expanded(child: Text(body)),
      ],
    ),
  );
}
