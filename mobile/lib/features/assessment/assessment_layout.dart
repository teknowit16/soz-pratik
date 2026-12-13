import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

/// Number of screens in the baseline assessment flow.
const assessmentSteps = 4;

class AssessmentLayout extends StatelessWidget {
  const AssessmentLayout({
    super.key,
    required this.title,
    required this.step,
    required this.sections,
    required this.actions,
    this.busy = false,
  });

  final String title;
  final int? step;
  final List<Widget> sections;
  final List<Widget> actions;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        appBar: AppBar(
          title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
          leading: IconButton(
            tooltip: l10n.commonBack,
            onPressed: busy ? null : () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          actions: [
            if (step case final current?)
              Padding(
                padding: EdgeInsets.only(right: tokens.space4),
                child: Center(
                  child: Semantics(
                    label: l10n.assessmentStepLabel(current, assessmentSteps),
                    excludeSemantics: true,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: SozPalette.violetSoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 5,
                        ),
                        child: Text(
                          '$current / $assessmentSteps',
                          style: const TextStyle(
                            color: SozPalette.violetDark,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 540),
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  tokens.space5,
                  tokens.space2,
                  tokens.space5,
                  tokens.space5,
                ),
                children: [
                  if (step case final current?) ...[
                    ExcludeSemantics(
                      child: Row(
                        children: [
                          for (var index = 1; index <= assessmentSteps; index++)
                            Expanded(
                              child: Container(
                                height: 6,
                                margin: EdgeInsets.only(
                                  right: index == assessmentSteps ? 0 : 6,
                                ),
                                decoration: BoxDecoration(
                                  color: index <= current
                                      ? SozPalette.violet
                                      : SozPalette.line,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(height: tokens.space4),
                  ],
                  ...sections,
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          minimum: EdgeInsets.fromLTRB(
            tokens.space5,
            tokens.space1,
            tokens.space5,
            tokens.space3,
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 492),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var index = 0; index < actions.length; index++) ...[
                    if (index != 0) const SizedBox(height: 8),
                    actions[index],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AssessmentHeading extends StatelessWidget {
  const AssessmentHeading({
    super.key,
    required this.label,
    required this.title,
    required this.description,
  });

  final String label;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label.toUpperCase(),
        style: const TextStyle(
          color: SozPalette.violet,
          fontSize: 12,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.4,
        ),
      ),
      const SizedBox(height: 6),
      Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
      ),
      const SizedBox(height: 8),
      Text(
        description,
        style: Theme.of(context).textTheme.bodyLarge
            ?.copyWith(color: SozPalette.muted),
      ),
      const SizedBox(height: 20),
    ],
  );
}

class AssessmentNote extends StatelessWidget {
  const AssessmentNote({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.isError = false,
  });

  final IconData icon;
  final String title;
  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: isError,
    container: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: isError ? SozPalette.dangerSoft : SozPalette.violetSoft,
        borderRadius: BorderRadius.circular(context.tokens.radiusMd),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              icon,
              size: 22,
              color: isError ? SozPalette.danger : SozPalette.violet,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 3),
                  Text(
                    message,
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: SozPalette.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
