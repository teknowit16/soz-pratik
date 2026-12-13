import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/features/progress/presentation/progress_notifier.dart';

import '../domain/ranks.dart';
import 'engagement_labels.dart';

/// Compact rank under the journey stats. XP stays in the existing header.
class RankLine extends ConsumerWidget {
  const RankLine({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final xp = ref.watch(progressProvider).value?.totalXp ?? 0;
    return RankCaption(rank: RankProgress(xp), onDark: true);
  }
}

class RankCaption extends StatelessWidget {
  const RankCaption({super.key, required this.rank, required this.onDark});

  final RankProgress rank;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final name = rankName(l10n, rank.rank);
    final next = rank.next;
    final detail = next == null
        ? l10n.engagementRankMax
        : l10n.engagementRankNext(rankName(l10n, next), rank.xpRemaining ?? 0);
    final primary = onDark ? Colors.white : null;
    final secondary = onDark ? Colors.white70 : null;
    return Semantics(
      container: true,
      label: '${l10n.engagementRankSemantics(name)}. $detail',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: onDark
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        children: [
          Text(
            name,
            textAlign: onDark ? TextAlign.center : TextAlign.start,
            style: Theme.of(context).textTheme.titleSmall
                ?.copyWith(color: primary, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            detail,
            textAlign: onDark ? TextAlign.center : TextAlign.start,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: secondary),
          ),
        ],
      ),
    );
  }
}
