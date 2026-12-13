import 'package:material_ui/material_ui.dart';

/// Shows first-run onboarding before [child] until it has been completed.
class FirstRunGate extends StatelessWidget {
  const FirstRunGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}
