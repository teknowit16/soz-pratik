import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../application/intake_controller.dart';
import '../domain/intake_profile.dart';
import 'intake_fields.dart';
import 'intake_flow.dart';
import 'intake_results.dart';

enum IntakeView { home, flow, results }

/// Hub for the optional getting-to-know-you check.
class IntakeScreen extends ConsumerStatefulWidget {
  const IntakeScreen({super.key, this.initialView = IntakeView.home});

  final IntakeView initialView;

  @override
  ConsumerState<IntakeScreen> createState() => _IntakeScreenState();
}

class _IntakeScreenState extends ConsumerState<IntakeScreen> {
  late IntakeView _view = widget.initialView;

  @override
  void initState() {
    super.initState();
    if (widget.initialView == IntakeView.flow) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(intakeSnapshotProvider.notifier).resumeOrStart(_locale);
      });
    }
  }

  String get _locale =>
      intakeProfileLocale(Localizations.localeOf(context).languageCode);

  Future<void> _start() async {
    await ref.read(intakeSnapshotProvider.notifier).resumeOrStart(_locale);
    if (mounted) setState(() => _view = IntakeView.flow);
  }

  Future<void> _retake() async {
    await ref.read(intakeSnapshotProvider.notifier).startNew(_locale);
    if (mounted) setState(() => _view = IntakeView.flow);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(intakeSnapshotProvider);
    final l10n = context.l10n;
    return Scaffold(
      backgroundColor: SozPalette.surface,
      body: SafeArea(
        child: async.when(
          loading: () => Center(child: Text(l10n.intakeLoading)),
          error: (error, stack) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.intakeLoadError),
                const SizedBox(height: 12),
                FilledButton(
                  style: intakeFilledStyle(),
                  onPressed: () => ref.invalidate(intakeSnapshotProvider),
                  child: Text(l10n.commonRetry),
                ),
              ],
            ),
          ),
          data: (snapshot) => switch (_view) {
            IntakeView.home => _Home(
              hasDraft: snapshot.draft != null,
              hasResults: snapshot.completed,
              onStart: _start,
              onResults: () => setState(() => _view = IntakeView.results),
              onRetake: _retake,
              onDiscard: () =>
                  ref.read(intakeSnapshotProvider.notifier).discard(),
            ),
            IntakeView.flow => IntakeFlow(
              onFinished: () => setState(() => _view = IntakeView.results),
              onHome: () => setState(() => _view = IntakeView.home),
            ),
            IntakeView.results => IntakeResults(onRetake: _retake),
          },
        ),
      ),
    );
  }
}

class _Home extends StatelessWidget {
  const _Home({
    required this.hasDraft,
    required this.hasResults,
    required this.onStart,
    required this.onResults,
    required this.onRetake,
    required this.onDiscard,
  });

  final bool hasDraft;
  final bool hasResults;
  final VoidCallback onStart;
  final VoidCallback onResults;
  final VoidCallback onRetake;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return ListView(
      key: const ValueKey('intake-home'),
      padding: EdgeInsets.fromLTRB(
        tokens.space5,
        tokens.space5,
        tokens.space5,
        tokens.space6,
      ),
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.intakeTitle,
            style: Theme.of(context).textTheme.displaySmall,
          ),
        ),
        SizedBox(height: tokens.space2),
        Text(l10n.intakeHomeBody),
        SizedBox(height: tokens.space2),
        Text(
          l10n.intakeHomeDuration,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: SozPalette.muted),
        ),
        SizedBox(height: tokens.space5),
        if (hasDraft)
          FilledButton(
            key: const ValueKey('intake-resume'),
            style: intakeFilledStyle(),
            onPressed: onStart,
            child: Text(l10n.intakeResume),
          )
        else
          FilledButton(
            key: const ValueKey('intake-start'),
            style: intakeFilledStyle(),
            onPressed: onStart,
            child: Text(l10n.intakeStart),
          ),
        if (hasResults) ...[
          SizedBox(height: tokens.space2),
          OutlinedButton(
            key: const ValueKey('intake-view-results'),
            style: intakeOutlinedStyle(),
            onPressed: onResults,
            child: Text(l10n.intakeViewResults),
          ),
          SizedBox(height: tokens.space2),
          OutlinedButton(
            key: const ValueKey('intake-retake'),
            style: intakeOutlinedStyle(),
            onPressed: onRetake,
            child: Text(l10n.intakeRetake),
          ),
        ],
        if (hasDraft) ...[
          SizedBox(height: tokens.space2),
          TextButton(
            key: const ValueKey('intake-discard'),
            onPressed: onDiscard,
            child: Text(l10n.intakeDiscardDraft),
          ),
        ],
        SizedBox(height: tokens.space5),
        Text(
          key: const ValueKey('intake-disclaimer'),
          l10n.intakeDisclaimer,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: SozPalette.muted),
        ),
      ],
    );
  }
}
