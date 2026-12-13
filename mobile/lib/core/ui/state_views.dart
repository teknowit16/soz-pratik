import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) => Center(
    child: Semantics(
      label: label ?? context.l10n.commonLoading,
      liveRegion: true,
      child: const CircularProgressIndicator(),
    ),
  );
}

/// Friendly full-area message with an optional action, for empty and error
/// states alike.
class MessageView extends StatelessWidget {
  const MessageView({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
    this.color = SozPalette.violet,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(tokens.space5),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Padding(
                  padding: EdgeInsets.all(tokens.space5),
                  child: Icon(icon, size: 40, color: color),
                ),
              ),
              SizedBox(height: tokens.space4),
              Text(title, style: text.titleLarge, textAlign: TextAlign.center),
              if (message != null) ...[
                SizedBox(height: tokens.space2),
                Text(
                  message!,
                  style: text.bodyMedium?.copyWith(color: SozPalette.muted),
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[SizedBox(height: tokens.space5), action!],
            ],
          ),
        ),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, this.title, this.message, this.onRetry});

  final String? title;
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => MessageView(
    icon: Icons.cloud_off_rounded,
    color: SozPalette.coral,
    title: title ?? context.l10n.commonErrorTitle,
    message: message ?? context.l10n.commonErrorBody,
    action: onRetry == null
        ? null
        : FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(context.l10n.commonRetry),
          ),
  );
}

/// Renders an [AsyncValue] with the shared loading and error views.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    this.onRetry,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => switch (value) {
    AsyncData(:final value) => data(value),
    AsyncError() => ErrorView(onRetry: onRetry),
    _ => const LoadingView(),
  };
}
