import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/assessment/assessment.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/journey/journey.dart';
import 'package:soz_pratik/features/voice/voice.dart';

final _sessionsProvider = FutureProvider.autoDispose<List<SessionRecord>>(
  (ref) => ref.watch(sessionRepositoryProvider).list(),
);

/// One row of the list: an assessment result, a practice take, or both.
final class _Entry {
  const _Entry({
    required this.id,
    required this.createdAt,
    this.session,
    this.take,
  });

  final String id;
  final DateTime createdAt;
  final SessionRecord? session;
  final TakeInfo? take;
}

List<_Entry> _entries(List<SessionRecord> sessions, List<TakeInfo> takes) {
  final takesById = {for (final take in takes) take.takeId: take};
  final claimed = <String>{};
  final entries = <_Entry>[];
  for (final session in sessions) {
    final audio = session.audio;
    final take = audio == null ? null : takesById[audio.takeId];
    if (take != null) claimed.add(take.takeId);
    entries.add(
      _Entry(
        id: 'session-${session.id}',
        createdAt: session.createdAt,
        session: session,
        take: take,
      ),
    );
  }
  for (final take in takes) {
    if (claimed.contains(take.takeId)) continue;
    entries.add(
      _Entry(id: 'take-${take.takeId}', createdAt: take.createdAt, take: take),
    );
  }
  return entries..sort((a, b) => b.createdAt.compareTo(a.createdAt));
}

class RecordingsScreen extends ConsumerWidget {
  const RecordingsScreen({super.key});

  Future<void> _record(
    BuildContext context,
    WidgetRef ref, {
    String? exerciseTitle,
  }) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => RecorderScreen(exerciseTitle: exerciseTitle),
      ),
    );
    if (context.mounted) ref.invalidate(_sessionsProvider);
  }

  Future<bool> _confirm(
    BuildContext context, {
    required String title,
    required String body,
  }) async {
    final l10n = context.l10n;
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            key: const ValueKey('recordings-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    return approved ?? false;
  }

  Future<void> _guard(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final message = context.l10n.recordingsDeleteFailed;
    try {
      await action();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final sessions = ref.watch(_sessionsProvider);
    final takes = ref.watch(takeListProvider);
    final store = ref.watch(takeStoreProvider);
    final catalog = ref.watch(journeyCatalogProvider).asData?.value;
    final value = switch ((sessions, takes)) {
      (AsyncData(value: final s), AsyncData(value: final t)) => AsyncData(
        _entries(s, t),
      ),
      (AsyncError(:final error, :final stackTrace), _) ||
      (
        _,
        AsyncError(:final error, :final stackTrace),
      ) => AsyncError<List<_Entry>>(error, stackTrace),
      _ => const AsyncLoading<List<_Entry>>(),
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.recordingsTitle),
        actions: [
          if (value.asData?.value.isNotEmpty ?? false)
            TextButton.icon(
              key: const ValueKey('recordings-delete-all'),
              onPressed: () async {
                if (!await _confirm(
                  context,
                  title: l10n.recordingsDeleteAllTitle,
                  body: l10n.recordingsDeleteAllBody,
                )) {
                  return;
                }
                if (!context.mounted) return;
                await _guard(context, () async {
                  await ref.read(sessionRepositoryProvider).deleteAll();
                  await ref.read(deleteAllTakesProvider)();
                  ref.invalidate(_sessionsProvider);
                });
              },
              icon: const Icon(Icons.delete_sweep_outlined),
              label: Text(l10n.recordingsDeleteAll),
            ),
        ],
      ),
      body: AsyncValueView<List<_Entry>>(
        value: value,
        onRetry: () {
          ref
            ..invalidate(_sessionsProvider)
            ..invalidate(takeListProvider);
        },
        data: (entries) => ListView(
          padding: EdgeInsets.all(tokens.space5),
          children: [
            Text(
              l10n.recordingsHeading,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            SizedBox(height: tokens.space2),
            Text(l10n.recordingsIntro),
            if (!store.keepsTakesAfterSession) ...[
              SizedBox(height: tokens.space3),
              SozCard(
                key: const ValueKey('recordings-web-notice'),
                color: SozPalette.warningSoft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.hourglass_top_rounded,
                      color: SozPalette.warning,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(l10n.recordingsWebNotice)),
                  ],
                ),
              ),
            ],
            SizedBox(height: tokens.space4),
            if (entries.isEmpty)
              SizedBox(
                height: 320,
                child: MessageView(
                  icon: Icons.mic_none_rounded,
                  title: l10n.recordingsEmptyTitle,
                  message: l10n.recordingsEmptyBody,
                ),
              ),
            for (final entry in entries)
              Padding(
                padding: EdgeInsets.only(bottom: tokens.space3),
                child: _EntryCard(
                  key: ValueKey(entry.id),
                  entry: entry,
                  store: store,
                  title: _title(context, entry, catalog),
                  onOpen: entry.session == null
                      ? null
                      : () async {
                          final result = await Navigator.of(context)
                              .push<AssessmentResultAction>(
                                MaterialPageRoute(
                                  builder: (_) => AnalysisResultScreen(
                                    record: entry.session!,
                                  ),
                                ),
                              );
                          if (!context.mounted) return;
                          if (result == AssessmentResultAction.repeat) {
                            await _record(
                              context,
                              ref,
                              exerciseTitle: entry.session!.exerciseTitle,
                            );
                          } else {
                            ref.invalidate(_sessionsProvider);
                          }
                        },
                  onDelete: () async {
                    if (!await _confirm(
                      context,
                      title: l10n.recordingsDeleteTitle,
                      body: l10n.recordingsDeleteBody,
                    )) {
                      return;
                    }
                    if (!context.mounted) return;
                    await _guard(context, () async {
                      final session = entry.session;
                      if (session != null) {
                        await ref
                            .read(sessionRepositoryProvider)
                            .delete(session.id);
                      } else {
                        await store.delete(entry.take!.takeId);
                      }
                      ref.invalidate(_sessionsProvider);
                    });
                  },
                ),
              ),
            SizedBox(height: tokens.space3),
            FilledButton(
              onPressed: () => _record(context, ref),
              child: Text(l10n.recordingsNewBaseline),
            ),
          ],
        ),
      ),
    );
  }

  String _title(BuildContext context, _Entry entry, JourneyCatalog? catalog) {
    final l10n = context.l10n;
    final session = entry.session;
    if (session != null) {
      return session.exerciseTitle ?? l10n.assessmentBaselineTitle;
    }
    final exercise = catalog?.exercise(entry.take!.takeId);
    return exercise == null
        ? l10n.recordingsGenericTake
        : context.localized(exercise.title);
  }
}

class _EntryCard extends StatelessWidget {
  const _EntryCard({
    super.key,
    required this.entry,
    required this.store,
    required this.title,
    required this.onOpen,
    required this.onDelete,
  });

  final _Entry entry;
  final TakeStore store;
  final String title;
  final VoidCallback? onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final when = DateFormat.yMMMd(locale)
        .add_Hm()
        .format(entry.createdAt.toLocal());
    final session = entry.session;
    final take = entry.take;
    final kind = session == null
        ? null
        : session.report.isExample
        ? l10n.recordingsKindExample
        : l10n.recordingsKindAnalysis;
    return SozCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                take == null ? Icons.assignment_outlined : Icons.mic_rounded,
                color: SozPalette.violet,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    Text(
                      [when, ?kind].join(' · '),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: SozPalette.muted),
                    ),
                  ],
                ),
              ),
              if (onOpen != null)
                IconButton(
                  key: const ValueKey('recordings-open'),
                  tooltip: l10n.recordingsOpenResult,
                  constraints: const BoxConstraints.tightFor(
                    width: 48,
                    height: 48,
                  ),
                  onPressed: onOpen,
                  icon: const Icon(Icons.chevron_right_rounded),
                ),
              IconButton(
                key: const ValueKey('recordings-delete'),
                tooltip: l10n.recordingsDeleteOne,
                constraints: const BoxConstraints.tightFor(
                  width: 48,
                  height: 48,
                ),
                color: SozPalette.danger,
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          if (take != null) ...[
            const SizedBox(height: 12),
            TakePlayerBar(
              store: store,
              takeId: take.takeId,
              duration: take.duration,
            ),
          ],
        ],
      ),
    );
  }
}
