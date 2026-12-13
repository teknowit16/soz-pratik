import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

import '../application/engagement_controller.dart';
import '../domain/achievements.dart';
import 'engagement_labels.dart';

/// Shows one new badge, then marks it seen. Reduce-motion skips the fade.
Future<void> showAchievementCelebration(
  BuildContext context,
  AchievementId id,
) {
  final reduced = MediaQuery.disableAnimationsOf(context);
  final tokens = context.tokens;
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: context.l10n.commonClose,
    barrierColor: SozPalette.space.withValues(alpha: 0.72),
    transitionDuration: reduced ? Duration.zero : tokens.motionMedium,
    pageBuilder: (context, _, _) => _Celebration(id: id),
    transitionBuilder: (context, animation, _, child) =>
        reduced ? child : FadeTransition(opacity: animation, child: child),
  );
}

/// Listens for a newly unlocked badge and celebrates it once.
class AchievementCelebrationHost extends ConsumerStatefulWidget {
  const AchievementCelebrationHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AchievementCelebrationHost> createState() =>
      _AchievementCelebrationHostState();
}

class _AchievementCelebrationHostState
    extends ConsumerState<AchievementCelebrationHost> {
  bool _open = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _celebrate();
    });
  }

  void _celebrate() {
    if (_open || !mounted) return;
    final id = ref
        .read(engagementControllerProvider)
        .asData
        ?.value
        .pendingCelebration;
    if (id == null) return;
    _open = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) {
        _open = false;
        return;
      }
      await showAchievementCelebration(context, id);
      if (!mounted) return;
      await ref.read(engagementControllerProvider.notifier).acknowledge(id);
      if (!mounted) return;
      _open = false;
      _celebrate();
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(engagementControllerProvider, (previous, next) {
      final id = next.asData?.value.pendingCelebration;
      final previousId = previous?.asData?.value.pendingCelebration;
      if (id != null && id != previousId) _celebrate();
    });
    return widget.child;
  }
}

class _Celebration extends StatelessWidget {
  const _Celebration({required this.id});

  final AchievementId id;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final title = achievementTitle(l10n, id);
    final body = achievementBody(l10n, id);
    final color = achievementColor(id);
    return SafeArea(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(tokens.space5),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(tokens.radiusLg),
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(tokens.space5),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                        ),
                        child: Padding(
                          padding: EdgeInsets.all(tokens.space4),
                          child: Icon(
                            achievementIcon(id),
                            color: color,
                            size: 40,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: tokens.space4),
                    Semantics(
                      header: true,
                      liveRegion: true,
                      child: Text(
                        l10n.engagementCelebrateHeading,
                        key: const ValueKey('engagement-celebration'),
                        textAlign: TextAlign.center,
                        style: text.headlineSmall,
                      ),
                    ),
                    SizedBox(height: tokens.space2),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: text.titleLarge,
                    ),
                    SizedBox(height: tokens.space2),
                    Text(body, textAlign: TextAlign.center),
                    SizedBox(height: tokens.space5),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const ValueKey('engagement-celebration-keep'),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(l10n.engagementCelebrateAction),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
