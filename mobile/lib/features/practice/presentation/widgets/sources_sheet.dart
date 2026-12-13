import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/journey/journey.dart';

/// Lists the references behind an exercise in a bottom sheet.
Future<void> showSourcesSheet(BuildContext context, List<SourceRef> sources) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _SourcesSheet(sources: sources),
    );

class _SourcesSheet extends StatelessWidget {
  const _SourcesSheet({required this.sources});

  final List<SourceRef> sources;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.65,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: EdgeInsets.fromLTRB(
          tokens.space4,
          0,
          tokens.space4,
          tokens.space5,
        ),
        children: [
          Semantics(
            header: true,
            child: Text(l10n.commonSourcesTitle, style: text.titleLarge),
          ),
          SizedBox(height: tokens.space1),
          Text(
            l10n.practiceRunnerSourcesNote,
            style: text.bodyMedium?.copyWith(color: SozPalette.muted),
          ),
          SizedBox(height: tokens.space3),
          for (final source in sources)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.space3),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: SozPalette.card,
                  borderRadius: BorderRadius.circular(tokens.radiusMd),
                  border: Border.all(color: SozPalette.line),
                ),
                child: Padding(
                  padding: EdgeInsets.all(tokens.space3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(source.title, style: text.titleSmall),
                      SizedBox(height: tokens.space1),
                      Text(
                        source.publisher,
                        style: text.bodyMedium?.copyWith(
                          color: SozPalette.muted,
                        ),
                      ),
                      SizedBox(height: tokens.space1),
                      SelectableText(
                        source.url.toString(),
                        style: text.bodySmall?.copyWith(
                          color: SozPalette.violetDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
