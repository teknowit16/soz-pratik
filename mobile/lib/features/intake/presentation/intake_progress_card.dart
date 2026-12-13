import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';

import '../application/intake_controller.dart';
import '../domain/intake_trend.dart';
import 'intake_labels.dart';
import 'intake_screen.dart';

/// Latest intake on the progress tab. Shrinks while storage is still
/// opening so a pending read cannot keep an animation running.
class IntakeProgressCard extends ConsumerWidget {
  const IntakeProgressCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(intakeSnapshotProvider);
    final snapshot = async.asData?.value;
    if (snapshot == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final tokens = context.tokens;
    final latest = snapshot.latest;
    final trend = intakeSeverityTrend([
      for (final item in snapshot.results) item.scores.severity,
    ]);
    return Padding(
      padding: EdgeInsets.only(bottom: tokens.space4),
      child: SozCard(
        key: const ValueKey('intake-progress-card'),
        onTap: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const IntakeScreen())),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.intakeProgressTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: tokens.space1),
            Text(
              latest == null
                  ? l10n.intakeProgressEmpty
                  : latest.scores.severity == null
                  ? l10n.intakeTrendUnrated
                  : l10n.intakeProgressSeverity(latest.scores.severity!),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: SozPalette.muted),
            ),
            if (latest != null) ...[
              SizedBox(height: tokens.space1),
              Text(intakeTrendLabel(l10n, trend)),
            ],
          ],
        ),
      ),
    );
  }
}
