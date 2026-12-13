import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';

import '../domain/practice_progress.dart';
import 'progress_dashboard.dart';
import 'progress_notifier.dart';

/// Single-choice list of [PracticeProgress.targets] with a per-day hint.
class WeeklyTargetOptions extends StatelessWidget {
  const WeeklyTargetOptions({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final int selected;
  final ValueChanged<int>? onSelected;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      for (final target in PracticeProgress.targets)
        _TargetOption(
          minutes: target,
          selected: target == selected,
          onTap: onSelected == null ? null : () => onSelected!(target),
        ),
    ],
  );
}

class _TargetOption extends StatelessWidget {
  const _TargetOption({
    required this.minutes,
    required this.selected,
    required this.onTap,
  });

  final int minutes;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(tokens.radiusMd);
    final recommended = minutes == PracticeProgress.defaultTarget;
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.space2),
      child: Semantics(
        key: ValueKey('weekly-target-$minutes'),
        button: true,
        inMutuallyExclusiveGroup: true,
        checked: selected,
        selected: selected,
        child: AnimatedContainer(
          duration: tokens.motion(context, tokens.motionFast),
          decoration: BoxDecoration(
            color: selected ? SozPalette.violetSoft : SozPalette.card,
            borderRadius: radius,
            border: Border.all(
              color: selected ? SozPalette.violet : SozPalette.line,
              width: selected ? 2 : 1.5,
            ),
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: tokens.space4,
                    vertical: tokens.space2,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        selected
                            ? Icons.radio_button_checked_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: selected
                            ? SozPalette.violet
                            : Theme.of(context).colorScheme.outline,
                      ),
                      SizedBox(width: tokens.space3),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.progressTargetValue(minutes),
                              style: text.titleMedium,
                            ),
                            Text(
                              l10n.progressTargetPerDay(
                                dailyMinutesHint(minutes),
                              ),
                              style: text.bodySmall?.copyWith(
                                color: SozPalette.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (recommended) ...[
                        SizedBox(width: tokens.space2),
                        Flexible(
                          child: SozPill(
                            label: l10n.progressTargetRecommended,
                            icon: Icons.thumb_up_alt_rounded,
                            color: SozPalette.success,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Opens the target picker and resolves to the chosen minutes, or `null`.
Future<int?> showWeeklyTargetPicker(BuildContext context, int current) =>
    showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        final tokens = context.tokens;
        final text = Theme.of(context).textTheme;
        return SafeArea(
          top: false,
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.fromLTRB(
              tokens.space5,
              0,
              tokens.space5,
              tokens.space5,
            ),
            children: [
              Semantics(
                header: true,
                child: Text(
                  context.l10n.progressTargetPickerTitle,
                  style: text.headlineSmall,
                ),
              ),
              SizedBox(height: tokens.space2),
              Text(
                context.l10n.progressTargetPickerBody,
                style: text.bodyMedium?.copyWith(color: SozPalette.muted),
              ),
              SizedBox(height: tokens.space4),
              WeeklyTargetOptions(
                selected: current,
                onSelected: (minutes) => Navigator.of(context).pop(minutes),
              ),
            ],
          ),
        );
      },
    );

/// Settings and dashboard entry for the weekly target.
class WeeklyTargetTile extends ConsumerStatefulWidget {
  const WeeklyTargetTile({super.key});

  @override
  ConsumerState<WeeklyTargetTile> createState() => _WeeklyTargetTileState();
}

class _WeeklyTargetTileState extends ConsumerState<WeeklyTargetTile> {
  bool _saving = false;

  Future<void> _edit(int current) async {
    final target = await showWeeklyTargetPicker(context, current);
    if (target == null || target == current || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(progressProvider.notifier).setWeeklyTarget(target);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.progressTargetSaveError)),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final value = ref.watch(progressProvider);
    final target = value.asData?.value.weeklyTarget;
    final failed = value.hasError && target == null;
    return SozCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        key: const ValueKey('weekly-target-tile'),
        minTileHeight: 64,
        leading: const _TileIcon(),
        title: Text(l10n.progressTargetTitle),
        subtitle: Text(
          failed
              ? l10n.progressTargetLoadError
              : target == null
              ? l10n.commonLoading
              : l10n.progressTargetSummary(target, dailyMinutesHint(target)),
        ),
        trailing: _saving
            ? const SizedBox.square(
                dimension: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              )
            : Icon(
                failed ? Icons.refresh_rounded : Icons.chevron_right_rounded,
              ),
        enabled: !_saving && (failed || target != null),
        onTap: failed
            ? () => ref.invalidate(progressProvider)
            : target == null
            ? null
            : () => _edit(target),
      ),
    );
  }
}

class _TileIcon extends StatelessWidget {
  const _TileIcon();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: PlanetPalette.orange.base.withValues(alpha: 0.2),
      shape: BoxShape.circle,
    ),
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Icon(Icons.flag_rounded, color: PlanetPalette.orange.dark),
    ),
  );
}
