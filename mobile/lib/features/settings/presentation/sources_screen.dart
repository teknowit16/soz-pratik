import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/profile/profile.dart';

import '../application/external_link.dart';

/// Evidence approach plus every source behind the curriculum, grouped by
/// type, each with an action that opens it in the browser.
class SourcesScreen extends ConsumerWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final catalog = ref.watch(journeyCatalogProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsSourcesTitle)),
      body: SafeArea(
        child: switch (catalog) {
          AsyncData(:final value) => _SourcesList(
            sources: value.sources.values.toList(),
          ),
          AsyncError() => ErrorView(
            title: l10n.settingsSourcesLoadErrorTitle,
            onRetry: () => ref.invalidate(journeyCatalogProvider),
          ),
          _ => const LoadingView(),
        },
      ),
    );
  }
}

class _SourcesList extends StatelessWidget {
  const _SourcesList({required this.sources});

  final List<SourceRef> sources;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: EdgeInsets.all(tokens.space5),
          children: [
            const _MethodCard(),
            SizedBox(height: tokens.space5),
            if (sources.isEmpty)
              Text(l10n.settingsSourcesEmpty, style: text.bodyLarge),
            for (final type in SourceType.values)
              if (sources.where((s) => s.type == type).toList() case final group
                  when group.isNotEmpty) ...[
                SectionHeader(
                  title: _typeLabel(l10n, type),
                  trailing: Text(
                    l10n.settingsSourcesCount(group.length),
                    style: text.labelMedium?.copyWith(color: SozPalette.muted),
                  ),
                ),
                for (final source in group) _SourceTile(source: source),
                SizedBox(height: tokens.space4),
              ],
          ],
        ),
      ),
    );
  }

  static String _typeLabel(AppLocalizations l10n, SourceType type) =>
      switch (type) {
        SourceType.guideline => l10n.settingsSourceTypeGuideline,
        SourceType.research => l10n.settingsSourceTypeResearch,
        SourceType.organization => l10n.settingsSourceTypeOrganization,
        SourceType.clinic => l10n.settingsSourceTypeClinic,
        SourceType.article => l10n.settingsSourceTypeArticle,
      };
}

class _MethodCard extends StatelessWidget {
  const _MethodCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return SozCard(
      key: const ValueKey('sources-method'),
      padding: EdgeInsets.all(tokens.space5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l10n.settingsSourcesIntroTitle, style: text.titleLarge),
          ),
          SizedBox(height: tokens.space2),
          Text(
            l10n.settingsSourcesIntroLead,
            style: text.bodyMedium?.copyWith(color: SozPalette.muted),
          ),
          SizedBox(height: tokens.space4),
          InfoRow(
            icon: Icons.autorenew_rounded,
            color: SozPalette.violet,
            title: l10n.settingsMethodRestructuringTitle,
            body: l10n.settingsMethodRestructuringBody,
          ),
          InfoRow(
            icon: Icons.tune_rounded,
            color: SozPalette.coral,
            title: l10n.settingsMethodModificationTitle,
            body: l10n.settingsMethodModificationBody,
          ),
          InfoRow(
            icon: Icons.psychology_rounded,
            color: SozPalette.teal,
            title: l10n.settingsMethodCbtTitle,
            body: l10n.settingsMethodCbtBody,
          ),
          InfoRow(
            icon: Icons.do_not_disturb_on_rounded,
            color: SozPalette.orange,
            title: l10n.settingsMethodExcludedTitle,
            body: l10n.settingsMethodExcludedBody,
          ),
          InfoRow(
            icon: Icons.show_chart_rounded,
            color: SozPalette.sky,
            title: l10n.settingsMethodMeasureTitle,
            body: l10n.settingsMethodMeasureBody,
          ),
        ],
      ),
    );
  }
}

class _SourceTile extends ConsumerWidget {
  const _SourceTile({required this.source});

  final SourceRef source;

  Future<void> _open(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.settingsSourceOpenError;
    final opened = await ref
        .read(externalLinkLauncherProvider)
        .open(source.url);
    if (!opened) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final language = switch (source.language) {
      'tr' => l10n.commonLanguageTurkish,
      'en' => l10n.commonLanguageEnglish,
      final other => other.toUpperCase(),
    };
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.space3),
      child: SozCard(
        key: ValueKey('source-${source.id}'),
        padding: EdgeInsets.all(tokens.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(source.title, style: text.titleSmall),
            SizedBox(height: tokens.space1),
            Text(
              source.publisher,
              style: text.bodySmall?.copyWith(color: SozPalette.muted),
            ),
            SizedBox(height: tokens.space3),
            Row(
              children: [
                SozPill(
                  icon: Icons.translate_rounded,
                  label: language,
                  color: source.language == 'tr'
                      ? SozPalette.coral
                      : SozPalette.violetDark,
                ),
                const Spacer(),
                Semantics(
                  label: l10n.settingsSourceOpenLabel(source.title),
                  button: true,
                  excludeSemantics: true,
                  child: TextButton.icon(
                    key: ValueKey('source-open-${source.id}'),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () => _open(context, ref),
                    icon: const Icon(Icons.open_in_new_rounded, size: 20),
                    label: Text(l10n.settingsSourceOpen),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
