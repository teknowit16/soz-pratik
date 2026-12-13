import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

/// Rounded, softly shadowed surface used for every card in the app.
class SozCard extends StatelessWidget {
  const SozCard({
    super.key,
    required this.child,
    this.padding,
    this.color,
    this.gradient,
    this.borderColor,
    this.radius,
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Color? color;
  final Gradient? gradient;
  final Color? borderColor;
  final double? radius;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final shape = BorderRadius.circular(radius ?? tokens.radiusLg);
    final content = Padding(
      padding: padding ?? EdgeInsets.all(tokens.space4),
      child: child,
    );
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: gradient == null ? (color ?? SozPalette.card) : null,
          gradient: gradient,
          borderRadius: shape,
          border: borderColor == null ? null : Border.all(color: borderColor!),
          boxShadow: tokens.cardShadow,
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: shape,
          clipBehavior: Clip.antiAlias,
          child: onTap == null
              ? content
              : InkWell(onTap: onTap, child: content),
        ),
      ),
    );
  }
}
