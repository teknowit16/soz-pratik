import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/features/progress/progress.dart';

import 'chat_notifier.dart';
import 'coach_script.dart';

class PracticeRoomScreen extends ConsumerStatefulWidget {
  const PracticeRoomScreen({super.key, this.cafe = false});

  final bool cafe;

  @override
  ConsumerState<PracticeRoomScreen> createState() => _PracticeRoomScreenState();
}

class _PracticeRoomScreenState extends ConsumerState<PracticeRoomScreen> {
  final _draft = TextEditingController();
  final _scroll = ScrollController();
  final _elapsed = Stopwatch()..start();
  bool _saving = false;
  bool _saved = false;
  bool _saveFailed = false;
  int _roomRevision = 0;

  CoachScenario get _scenario =>
      widget.cafe ? CoachScenario.cafe : CoachScenario.phone;

  @override
  void didUpdateWidget(covariant PracticeRoomScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.cafe != oldWidget.cafe) _resetRoomUi();
  }

  @override
  void dispose() {
    _draft.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = chatNotifierProvider(_scenario);
    final chat = ref.watch(provider);
    final notifier = ref.read(provider.notifier);
    final remoteAvailable = ref.watch(coachRemoteAvailableProvider);

    ref.listen(provider, (previous, next) {
      if (previous?.messages.length != next.messages.length ||
          previous?.phase != next.phase) {
        _scrollAfterLayout(top: next.messages.length == 1);
      }
    });

    return Scaffold(
      appBar: AppBar(title: const Text('Pratik Odası')),
      body: SafeArea(
        top: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    controller: _scroll,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 18),
                    children: [
                      _RoomHeader(
                        scenario: _scenario,
                        step: chat.stepIndex + 1,
                        remoteEnabled: remoteAvailable && chat.remoteOptIn,
                      ),
                      if (remoteAvailable && chat.phase != ChatPhase.finished)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            value: chat.remoteOptIn,
                            title: const Text('Çevrimiçi yanıt seçimi'),
                            subtitle: const Text(
                              'İsteğe bağlı · Yazdıkların cihazdan çıkmaz.',
                            ),
                            onChanged:
                                chat.phase == ChatPhase.loading &&
                                    !chat.remoteOptIn
                                ? null
                                : (enabled) =>
                                      unawaited(_setRemote(notifier, enabled)),
                          ),
                        ),
                      const SizedBox(height: 22),
                      for (final message in chat.messages)
                        _ChatBubble(
                          message: message,
                          partner: _scenario.partner,
                          live: identical(message, chat.messages.last),
                        ),
                      if (chat.phase == ChatPhase.writing)
                        Text(
                          'Örnek: ${_scenario.steps[chat.stepIndex].example}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: SozColors.muted),
                        ),
                      if (chat.phase == ChatPhase.loading) const _Typing(),
                      if (chat.phase == ChatPhase.remoteError)
                        const _Notice(
                          text:
                              'Çevrimiçi yanıta ulaşılamadı. Yeniden '
                              'deneyebilir ya da cihazdaki hazır yanıtla '
                              'devam edebilirsin.',
                        ),
                      if (chat.phase == ChatPhase.finished)
                        _Notice(
                          text: [
                            'Pratik tamamlandı.',
                            '${chat.completedSteps}/${_scenario.steps.length} '
                                'adıma yanıt verdin.',
                            if (_saving) 'İlerlemen kaydediliyor…',
                            if (_saved) 'İlerlemen kaydedildi.',
                            if (_saveFailed) 'İlerlemen kaydedilemedi.',
                          ].join(' '),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                  child: _footer(chat, notifier),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _footer(ChatState chat, ChatNotifier notifier) => switch (chat.phase) {
    ChatPhase.writing => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _draft,
                minLines: 1,
                maxLines: 2,
                maxLength: coachMaxMessageLength,
                textInputAction: TextInputAction.send,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  hintText: 'Yanıtını yaz…',
                  labelText: 'Mesaj',
                  counterText: '',
                ),
                onSubmitted: (_) => _send(notifier),
              ),
            ),
            const SizedBox(width: 8),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _draft,
              builder: (context, value, child) => IconButton.filled(
                tooltip: 'Gönder',
                onPressed: value.text.trim().isEmpty
                    ? null
                    : () => _send(notifier),
                icon: const Icon(Icons.arrow_upward_rounded),
                style: IconButton.styleFrom(
                  minimumSize: const Size(52, 52),
                  backgroundColor: SozColors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => _advance(notifier, skip: true),
            child: const Text('Bu adımı atla'),
          ),
        ),
      ],
    ),
    ChatPhase.loading => const SizedBox.shrink(),
    ChatPhase.ready => SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: () => _advance(notifier),
        icon: const Icon(Icons.arrow_forward_rounded),
        label: Text(
          chat.stepIndex + 1 == _scenario.steps.length
              ? 'Pratiği bitir'
              : 'Devam et',
        ),
      ),
    ),
    ChatPhase.remoteError => Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        OutlinedButton(
          onPressed: () => unawaited(notifier.retry()),
          child: const Text('Yeniden dene'),
        ),
        FilledButton(
          onPressed: notifier.useOfflineReply,
          child: const Text('Çevrimdışı devam et'),
        ),
      ],
    ),
    ChatPhase.finished => Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        if (_saveFailed)
          OutlinedButton(
            onPressed: () => unawaited(_saveProgress()),
            child: const Text('Kaydı yeniden dene'),
          ),
        FilledButton.icon(
          onPressed: _saving
              ? null
              : () {
                  _resetRoomUi();
                  notifier.restart();
                },
          icon: const Icon(Icons.replay_rounded),
          label: const Text('Yeniden pratik yap'),
        ),
      ],
    ),
  };

  void _send(ChatNotifier notifier) {
    final text = _draft.text.trim();
    if (text.isEmpty || text.characters.length > coachMaxMessageLength) return;
    _draft.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(notifier.send(text));
  }

  void _advance(ChatNotifier notifier, {bool skip = false}) {
    _draft.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    notifier.advance(skip: skip);
    final chat = ref.read(chatNotifierProvider(_scenario));
    if (chat.phase == ChatPhase.finished) {
      _elapsed.stop();
      if (chat.completedSteps > 0) unawaited(_saveProgress());
    }
  }

  Future<void> _saveProgress() async {
    if (_saving || _saved) return;
    final scenario = _scenario;
    final revision = _roomRevision;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    final minutes = math.max(1, (_elapsed.elapsed.inSeconds + 59) ~/ 60);
    var succeeded = false;
    try {
      await ref
          .read(progressProvider.notifier)
          .recordCoachSession(
            scenario: scenario.name,
            activeTime: Duration(minutes: minutes),
          );
      succeeded = true;
    } on Exception {
      // The room still works offline if saving progress fails.
    }
    if (!mounted || revision != _roomRevision) return;
    setState(() {
      _saving = false;
      _saved = succeeded;
      _saveFailed = !succeeded;
    });
    _scrollAfterLayout();
  }

  void _resetRoomUi() {
    _roomRevision++;
    _draft.clear();
    _elapsed
      ..reset()
      ..start();
    _saving = false;
    _saved = false;
    _saveFailed = false;
  }

  Future<void> _setRemote(ChatNotifier notifier, bool enabled) async {
    if (!enabled) {
      notifier.setRemoteOptIn(false);
      return;
    }
    final revision = _roomRevision;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Çevrimiçi seçime izin ver?'),
        content: const Text(
          'Bu oturumda sunucuya yalnızca senaryo adı ve adım numarası '
          'gönderilir. Yazdığın mesaj gönderilmez. Sunucu hazır yanıtlardan '
          'birini seçer. İznini istediğin zaman kapatabilirsin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('İzin ver'),
          ),
        ],
      ),
    );
    if (mounted && revision == _roomRevision && confirmed == true) {
      notifier.setRemoteOptIn(true);
    }
  }

  void _scrollAfterLayout({bool top = false}) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      _scroll.jumpTo(top ? 0 : _scroll.position.maxScrollExtent);
    });
  }
}

class _RoomHeader extends StatelessWidget {
  const _RoomHeader({
    required this.scenario,
    required this.step,
    required this.remoteEnabled,
  });

  final CoachScenario scenario;
  final int step;
  final bool remoteEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: SozColors.mint,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(
                  scenario == CoachScenario.cafe
                      ? Icons.local_cafe_outlined
                      : Icons.phone_outlined,
                  color: SozColors.deep,
                ),
                Text(
                  'KONUŞMA PROVASI',
                  style: theme.labelMedium?.copyWith(
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w800,
                    color: SozColors.deep,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(scenario.title, style: theme.headlineMedium),
            const SizedBox(height: 10),
            DecoratedBox(
              decoration: BoxDecoration(
                color: SozColors.paper,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                child: Text(
                  remoteEnabled
                      ? 'Çevrimiçi yanıt seçimi açık'
                      : 'Çevrimdışı demo',
                  style: theme.labelMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: SozColors.deep,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Yanıtlar önceden yazılmıştır. Bu bir canlı yapay zekâ sohbeti değil.',
              style: theme.bodySmall?.copyWith(color: SozColors.muted),
            ),
            const SizedBox(height: 16),
            Text(
              'Adım $step / ${scenario.steps.length}',
              style: theme.labelMedium?.copyWith(color: SozColors.deep),
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: step / scenario.steps.length,
              semanticsLabel: 'Senaryo adımı',
              color: SozColors.green,
              backgroundColor: SozColors.paper,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.message,
    required this.partner,
    required this.live,
  });

  final ChatMessage message;
  final String partner;
  final bool live;

  @override
  Widget build(BuildContext context) {
    if (message.speaker == ChatSpeaker.notice) {
      return _Notice(text: message.text);
    }
    final isUser = message.speaker == ChatSpeaker.user;
    final label = isUser ? 'Sen' : partner;
    final color = isUser ? Colors.white : SozColors.ink;
    return Padding(
      padding: EdgeInsets.only(
        bottom: 12,
        left: isUser ? 28 : 0,
        right: isUser ? 0 : 28,
      ),
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: Semantics(
          liveRegion: live && !isUser,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: isUser ? SozColors.green : Colors.white,
              border: isUser ? null : Border.all(color: SozColors.line),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: isUser ? SozColors.mint : SozColors.green,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(message.text, style: TextStyle(color: color)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: SozColors.sand,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(text, style: const TextStyle(color: SozColors.ink)),
    ),
  );
}

class _Typing extends StatelessWidget {
  const _Typing();

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: const Padding(
      padding: EdgeInsets.all(8),
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          Text('Yanıt hazırlanıyor…'),
        ],
      ),
    ),
  );
}
