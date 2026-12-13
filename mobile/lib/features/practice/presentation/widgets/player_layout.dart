import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

/// Widest readable column for a player; wider screens centre it.
const playerMaxWidth = 560.0;

/// Scrollable, centred player body with an optional pinned action bar. The
/// scroll view keeps large text sizes and short screens free of overflow.
class PlayerLayout extends StatelessWidget {
  const PlayerLayout({
    super.key,
    required this.child,
    this.footer,
    this.padding,
    this.scrollController,
  });

  final Widget child;
  final Widget? footer;
  final EdgeInsetsGeometry? padding;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: playerMaxWidth),
              child: SingleChildScrollView(
                controller: scrollController,
                padding:
                    padding ??
                    EdgeInsets.fromLTRB(
                      tokens.space4,
                      tokens.space4,
                      tokens.space4,
                      tokens.space5,
                    ),
                child: child,
              ),
            ),
          ),
        ),
        if (footer != null)
          DecoratedBox(
            decoration: const BoxDecoration(
              color: SozPalette.card,
              border: Border(top: BorderSide(color: SozPalette.line)),
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: playerMaxWidth),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    tokens.space4,
                    tokens.space3,
                    tokens.space4,
                    tokens.space3,
                  ),
                  child: footer,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A row of equally weighted actions that wraps under large text.
class ActionBar extends StatelessWidget {
  const ActionBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: context.tokens.space3,
    runSpacing: context.tokens.space2,
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );
}
