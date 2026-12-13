import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/profile/profile.dart';

import 'onboarding_screen.dart';

/// Shows first-run onboarding before [child] until it has been completed.
///
/// Withdrawing profile consent or deleting all data brings the onboarding
/// back and closes any page that was open above the gate.
class FirstRunGate extends ConsumerWidget {
  const FirstRunGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(profileStateProvider, (previous, next) {
      final wasDone = previous?.asData?.value.onboardingCompleted ?? false;
      final isDone = next.asData?.value.onboardingCompleted ?? true;
      if (wasDone && !isDone) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            Navigator.of(context).popUntil((route) => route.isFirst);
          }
        });
      }
    });
    final profile = ref.watch(profileStateProvider);
    final l10n = context.l10n;
    return switch (profile) {
      AsyncValue(:final value?) when value.onboardingCompleted => child,
      AsyncValue(hasValue: true) => OnboardingScreen(onDone: () {}),
      AsyncError() => Scaffold(
        body: SafeArea(
          child: ErrorView(
            title: l10n.onboardingLoadErrorTitle,
            message: l10n.onboardingLoadErrorBody,
            onRetry: () => ref.invalidate(profileStateProvider),
          ),
        ),
      ),
      _ => const Scaffold(body: SafeArea(child: LoadingView())),
    };
  }
}
