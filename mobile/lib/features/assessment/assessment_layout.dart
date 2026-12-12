import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

class AssessmentLayout extends StatelessWidget {
  const AssessmentLayout({
    super.key,
    required this.title,
    required this.step,
    required this.children,
    required this.actions,
    this.busy = false,
  });

  final String title;
  final int? step;
  final List<Widget> children;
  final List<Widget> actions;
  final bool busy;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: Scaffold(
      backgroundColor: SozColors.paper,
      appBar: AppBar(
        title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
        automaticallyImplyLeading: false,
        leadingWidth: 68,
        leading: Padding(
          padding: const EdgeInsets.only(left: 20),
          child: IconButton.filled(
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: SozColors.green,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            tooltip: 'Geri',
            onPressed: busy ? null : () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        actions: [
          if (step case final current?)
            Padding(
              padding: const EdgeInsets.only(right: 24),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: SozColors.mint,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 4,
                  ),
                  child: Text(
                    '$current / 4',
                    style: const TextStyle(
                      color: SozColors.green,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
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
              padding: const EdgeInsets.fromLTRB(24, 14, 24, 24),
              children: [
                if (step case final current?) ...[
                  Row(
                    children: [
                      for (var index = 1; index <= 4; index++)
                        Expanded(
                          child: Container(
                            height: 4,
                            margin: EdgeInsets.only(right: index == 4 ? 0 : 6),
                            decoration: BoxDecoration(
                              color: index <= current
                                  ? SozColors.green
                                  : SozColors.line,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                ],
                ...children,
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(24, 4, 24, 12),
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
        label,
        style: const TextStyle(
          color: SozColors.green,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.5,
        ),
      ),
      const SizedBox(height: 7),
      Semantics(
        header: true,
        child: Text(title, style: Theme.of(context).textTheme.displaySmall),
      ),
      const SizedBox(height: 9),
      Text(
        description,
        style: const TextStyle(
          color: SozColors.muted,
          fontSize: 15,
          height: 1.5,
        ),
      ),
      const SizedBox(height: 19),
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
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: SozColors.sand,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 19,
            color: isError ? SozColors.error : SozColors.green,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: SozColors.ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: const TextStyle(
                    color: SozColors.muted,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
