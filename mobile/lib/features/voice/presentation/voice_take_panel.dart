import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/audio/audio.dart';
import 'package:soz_pratik/features/profile/profile.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import 'level_meter_view.dart';
import 'take_player_bar.dart';

/// Records, plays back and replaces one practice take, identified by
/// [takeId] (normally the exercise id). Handles consent and microphone
/// permission itself and works on web and mobile.
class VoiceTakePanel extends ConsumerStatefulWidget {
  const VoiceTakePanel({
    super.key,
    required this.takeId,
    this.maxDuration = const Duration(minutes: 3),
    this.onTakeChanged,
  });

  final String takeId;
  final Duration maxDuration;

  /// Called with `true` once a take exists and `false` after it is deleted.
  final ValueChanged<bool>? onTakeChanged;

  @override
  ConsumerState<VoiceTakePanel> createState() => _VoiceTakePanelState();
}

enum _Fault { saveFailed, deleteFailed, consentFailed }

class _VoiceTakePanelState extends ConsumerState<VoiceTakePanel> {
  late final TakeStore _store = ref.read(takeStoreProvider);
  late final CaptureController _capture;
  StreamSubscription<void>? _changes;
  TakeInfo? _take;
  bool _loaded = false;
  bool _busy = false;
  _Fault? _fault;

  @override
  void initState() {
    super.initState();
    _capture = CaptureController(
      recorder: ref.read(voiceRecorderFactoryProvider)(),
      focus: ref.read(audioFocusProvider),
      maxDuration: widget.maxDuration,
      onTake: _save,
    )..addListener(_rebuild);
    _changes = _store.changes.listen((_) => unawaited(_refresh()));
    unawaited(_refresh());
  }

  @override
  void dispose() {
    unawaited(_changes?.cancel());
    _capture
      ..removeListener(_rebuild)
      ..dispose();
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  Future<void> _refresh() async {
    TakeInfo? take;
    try {
      take = await _store.find(widget.takeId);
    } catch (_) {
      take = null;
    }
    if (!mounted) return;
    _setTake(take);
  }

  /// Single place where the take changes, so the owner hears about the
  /// presence of a take exactly once per change.
  void _setTake(TakeInfo? take) {
    final changed = (take == null) != (_take == null);
    setState(() {
      _take = take;
      _loaded = true;
    });
    if (changed) widget.onTakeChanged?.call(take != null);
  }

  Future<void> _save(RecordedTake take) async {
    if (mounted) setState(() => _fault = null);
    try {
      final saved = await _store.save(widget.takeId, take.wav);
      if (!mounted) return;
      _setTake(saved);
      unawaited(
        ref
            .read(progressProvider.notifier)
            .recordRecording(length: take.duration)
            .catchError((Object _) {}),
      );
    } catch (_) {
      if (mounted) setState(() => _fault = _Fault.saveFailed);
    }
  }

  Future<void> _delete() async {
    final l10n = context.l10n;
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.voiceDeleteTitle),
        content: Text(l10n.voiceDeleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            key: const ValueKey('voice-delete-confirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (!mounted || approved != true) return;
    setState(() {
      _busy = true;
      _fault = null;
    });
    try {
      await _store.delete(widget.takeId);
      if (!mounted) return;
      _setTake(null);
    } catch (_) {
      if (mounted) setState(() => _fault = _Fault.deleteFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _enableLocalAudio() async {
    setState(() {
      _busy = true;
      _fault = null;
    });
    try {
      await ref.read(profileStateProvider.notifier).setLocalAudioAllowed(true);
    } catch (_) {
      if (mounted) setState(() => _fault = _Fault.consentFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final allowed = ref.watch(localAudioAllowedProvider);
    final adult = ref.watch(adultProfileProvider);
    final capture = _capture.state;
    final take = _take;
    final recording = capture.isRecording;
    final working = capture.isBusy || _busy;

    final Widget body;
    if (!_loaded) {
      body = const Center(child: CircularProgressIndicator());
    } else if (recording) {
      body = _RecordingView(capture: _capture, maxDuration: widget.maxDuration);
    } else if (take != null) {
      body = _ReadyView(
        store: _store,
        take: take,
        allowed: allowed,
        working: working,
        onRecordAgain: _capture.start,
        onDelete: _delete,
      );
    } else if (!allowed) {
      body = _ConsentView(
        adult: adult,
        working: _busy,
        onEnable: _enableLocalAudio,
      );
    } else {
      body = _IdleView(
        requesting: capture.phase == CapturePhase.requesting,
        saving: capture.phase == CapturePhase.finishing,
        maxDuration: widget.maxDuration,
        onRecord: _capture.start,
      );
    }

    final issue = _issueMessage(l10n, capture.issue, _fault);
    return SozCard(
      semanticLabel: l10n.voiceTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.mic_rounded, color: SozPalette.violet),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.voiceTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (issue != null) ...[
            _IssueBanner(
              message: issue,
              showSettings: capture.issue == CaptureIssue.blocked,
              onSettings: _capture.openSettings,
              onDismiss: capture.issue == null ? null : _capture.dismissIssue,
            ),
            const SizedBox(height: 12),
          ],
          AnimatedSwitcher(
            duration: context.tokens.motion(
              context,
              context.tokens.motionMedium,
            ),
            child: KeyedSubtree(
              key: ValueKey(
                recording
                    ? 'recording'
                    : take != null
                    ? 'ready'
                    : 'idle',
              ),
              child: body,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _store.keepsTakesAfterSession
                ? l10n.voiceStoredOnDevice
                : l10n.voiceStoredInTab,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: SozPalette.muted),
          ),
        ],
      ),
    );
  }

  static String? _issueMessage(
    AppLocalizations l10n,
    CaptureIssue? issue,
    _Fault? fault,
  ) {
    if (issue != null) {
      return switch (issue) {
        CaptureIssue.denied => l10n.voiceIssueDenied,
        CaptureIssue.blocked => l10n.voiceIssueBlocked,
        CaptureIssue.unsupported => l10n.voiceIssueUnsupported,
        CaptureIssue.startFailed => l10n.voiceIssueStartFailed,
        CaptureIssue.captureFailed => l10n.voiceIssueCaptureFailed,
        CaptureIssue.tooShort => l10n.voiceIssueTooShort,
      };
    }
    return switch (fault) {
      _Fault.saveFailed => l10n.voiceSaveFailed,
      _Fault.deleteFailed => l10n.voiceDeleteFailed,
      _Fault.consentFailed => l10n.voiceConsentFailed,
      null => null,
    };
  }
}

class _IssueBanner extends StatelessWidget {
  const _IssueBanner({
    required this.message,
    required this.showSettings,
    required this.onSettings,
    required this.onDismiss,
  });

  final String message;
  final bool showSettings;
  final VoidCallback onSettings;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      liveRegion: true,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: SozPalette.dangerSoft,
          borderRadius: BorderRadius.circular(context.tokens.radiusSm),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 20,
                    color: SozPalette.danger,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(message)),
                ],
              ),
              if (showSettings || onDismiss != null)
                Wrap(
                  spacing: 8,
                  children: [
                    if (showSettings)
                      TextButton(
                        key: const ValueKey('voice-open-settings'),
                        onPressed: onSettings,
                        child: Text(l10n.voiceOpenSettings),
                      ),
                    if (onDismiss != null)
                      TextButton(
                        key: const ValueKey('voice-dismiss-issue'),
                        onPressed: onDismiss,
                        child: Text(l10n.commonClose),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConsentView extends StatelessWidget {
  const _ConsentView({
    required this.adult,
    required this.working,
    required this.onEnable,
  });

  final bool adult;
  final bool working;
  final VoidCallback onEnable;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          adult ? l10n.voiceConsentTitle : l10n.voiceMinorTitle,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 6),
        Text(adult ? l10n.voiceConsentBody : l10n.voiceMinorBody),
        const SizedBox(height: 12),
        if (adult)
          FilledButton.icon(
            key: const ValueKey('voice-enable-audio'),
            onPressed: working ? null : onEnable,
            icon: const Icon(Icons.shield_outlined),
            label: Text(l10n.voiceConsentEnable),
          )
        else
          FilledButton.icon(
            key: const ValueKey('voice-record-disabled'),
            onPressed: null,
            icon: const Icon(Icons.mic_off_rounded),
            label: Text(l10n.voiceRecordStart),
          ),
      ],
    );
  }
}

class _IdleView extends StatelessWidget {
  const _IdleView({
    required this.requesting,
    required this.saving,
    required this.maxDuration,
    required this.onRecord,
  });

  final bool requesting;
  final bool saving;
  final Duration maxDuration;
  final VoidCallback onRecord;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final busy = requesting || saving;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.voiceIdleHint(formatClock(maxDuration))),
        const SizedBox(height: 12),
        if (busy)
          Semantics(
            liveRegion: true,
            child: Row(
              children: [
                const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(saving ? l10n.voiceSaving : l10n.voiceRequesting),
                ),
              ],
            ),
          )
        else
          FilledButton.icon(
            key: const ValueKey('voice-record'),
            style: FilledButton.styleFrom(
              backgroundColor: SozPalette.coral,
              foregroundColor: SozPalette.ink,
              minimumSize: const Size.fromHeight(56),
            ),
            onPressed: onRecord,
            icon: const Icon(Icons.fiber_manual_record_rounded),
            label: Text(l10n.voiceRecordStart),
          ),
      ],
    );
  }
}

class _RecordingView extends StatelessWidget {
  const _RecordingView({required this.capture, required this.maxDuration});

  final CaptureController capture;
  final Duration maxDuration;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListenableBuilder(
      listenable: capture,
      builder: (context, _) {
        final elapsed = capture.state.elapsed;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              liveRegion: true,
              label: l10n.voiceRecordingStatus(elapsed.inSeconds),
              excludeSemantics: true,
              child: Row(
                children: [
                  const _PulseDot(),
                  const SizedBox(width: 10),
                  Text(
                    formatClock(elapsed),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '/ ${formatClock(maxDuration)}',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: SozPalette.muted),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            LevelMeterView(level: capture.level, label: l10n.voiceMeterLabel),
            const SizedBox(height: 12),
            FilledButton.icon(
              key: const ValueKey('voice-stop'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: capture.stop,
              icon: const Icon(Icons.stop_rounded),
              label: Text(l10n.voiceRecordStop),
            ),
          ],
        );
      },
    );
  }
}

class _ReadyView extends StatelessWidget {
  const _ReadyView({
    required this.store,
    required this.take,
    required this.allowed,
    required this.working,
    required this.onRecordAgain,
    required this.onDelete,
  });

  final TakeStore store;
  final TakeInfo take;
  final bool allowed;
  final bool working;
  final VoidCallback onRecordAgain;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.voiceReadyTitle,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 10),
        TakePlayerBar(
          store: store,
          takeId: take.takeId,
          duration: take.duration,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (allowed)
              OutlinedButton.icon(
                key: const ValueKey('voice-rerecord'),
                onPressed: working ? null : onRecordAgain,
                icon: const Icon(Icons.replay_rounded),
                label: Text(l10n.voiceRecordAgain),
              ),
            OutlinedButton.icon(
              key: const ValueKey('voice-delete'),
              style: OutlinedButton.styleFrom(
                foregroundColor: SozPalette.danger,
              ),
              onPressed: working ? null : onDelete,
              icon: const Icon(Icons.delete_outline_rounded),
              label: Text(l10n.voiceDelete),
            ),
          ],
        ),
      ],
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      unawaited(_controller.repeat(reverse: true));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: FadeTransition(
      opacity: Tween(begin: 0.45, end: 1.0).animate(_controller),
      child: const Icon(
        Icons.fiber_manual_record_rounded,
        color: SozPalette.coral,
        size: 22,
      ),
    ),
  );
}
