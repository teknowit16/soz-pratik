import 'package:material_ui/material_ui.dart';
import 'package:soz_pratik/core/l10n/l10n.dart';
import 'package:soz_pratik/core/theme/soz_theme.dart';
import 'package:soz_pratik/core/ui/ui.dart';
import 'package:soz_pratik/features/journey/journey.dart';

import '../../domain/exercise_run.dart';
import '../../domain/learn_session.dart';
import '../widgets/player_layout.dart';

/// Swipeable knowledge cards followed by a one-question-at-a-time quiz.
class LearnPlayer extends StatefulWidget {
  const LearnPlayer({super.key, required this.run, required this.spec});

  final ExerciseRun run;
  final LearnSpec spec;

  @override
  State<LearnPlayer> createState() => _LearnPlayerState();
}

class _LearnPlayerState extends State<LearnPlayer> {
  late final LearnSession _session = LearnSession(widget.spec);
  final _pages = PageController();

  @override
  void initState() {
    super.initState();
    _session.addListener(_syncPage);
  }

  @override
  void dispose() {
    _session.removeListener(_syncPage);
    _session.dispose();
    _pages.dispose();
    super.dispose();
  }

  void _syncPage() {
    if (!_pages.hasClients) return;
    final page = _pages.page?.round() ?? 0;
    if (page == _session.cardIndex) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(_session.cardIndex);
    } else {
      _pages.animateToPage(
        _session.cardIndex,
        duration: context.tokens.motionMedium,
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _session,
    builder: (context, _) => switch (_session.stage) {
      LearnStage.cards => _CardsStage(session: _session, pages: _pages),
      LearnStage.quiz => _QuizStage(session: _session),
      LearnStage.summary => _SummaryStage(
        session: _session,
        onFinish: widget.run.finish,
      ),
    },
  );
}

class _CardsStage extends StatelessWidget {
  const _CardsStage({required this.session, required this.pages});

  final LearnSession session;
  final PageController pages;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final spec = session.spec;
    final isLast = session.isLastCard;
    final hasQuiz = session.questionCount > 0;
    return Column(
      children: [
        Expanded(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: playerMaxWidth),
              child: PageView.builder(
                controller: pages,
                itemCount: spec.cards.length,
                onPageChanged: session.showCard,
                itemBuilder: (context, index) => _CardPage(
                  card: spec.cards[index],
                  position: index + 1,
                  total: spec.cards.length,
                ),
              ),
            ),
          ),
        ),
        _PageDots(count: spec.cards.length, current: session.cardIndex),
        SizedBox(height: tokens.space3),
        Padding(
          padding: EdgeInsets.fromLTRB(
            tokens.space4,
            0,
            tokens.space4,
            tokens.space4,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: playerMaxWidth),
            child: Row(
              children: [
                OutlinedButton(
                  onPressed: session.cardIndex == 0
                      ? null
                      : session.previousCard,
                  child: Text(l10n.commonBack),
                ),
                SizedBox(width: tokens.space3),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: FilledButton(
                      key: const ValueKey('learn-next-card'),
                      onPressed: session.nextCard,
                      child: Text(
                        !isLast
                            ? l10n.commonNext
                            : hasQuiz
                            ? l10n.practiceLearnToQuiz
                            : l10n.practiceLearnFinishCards,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CardPage extends StatelessWidget {
  const _CardPage({
    required this.card,
    required this.position,
    required this.total,
  });

  final LearnCard card;
  final int position;
  final int total;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.all(tokens.space4),
      child: SozCard(
        padding: EdgeInsets.zero,
        child: Semantics(
          container: true,
          label: context.l10n.practiceLearnCardPosition(position, total),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(tokens.space5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SozPill(
                  label: context.l10n.practiceLearnCardPosition(
                    position,
                    total,
                  ),
                  icon: Icons.menu_book_rounded,
                ),
                SizedBox(height: tokens.space4),
                Semantics(
                  header: true,
                  child: Text(
                    context.localized(card.title),
                    style: text.headlineSmall,
                  ),
                ),
                SizedBox(height: tokens.space3),
                Text(
                  context.localized(card.body),
                  style: text.bodyLarge?.copyWith(fontSize: 17),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final duration = context.tokens.motion(context, context.tokens.motionFast);
    return ExcludeSemantics(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: duration,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == current ? 22 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == current ? SozPalette.violet : SozPalette.line,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuizStage extends StatelessWidget {
  const _QuizStage({required this.session});

  final LearnSession session;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final text = Theme.of(context).textTheme;
    final index = session.currentQuestion!;
    final question = session.spec.quiz[index];
    final state = session.answerState;
    final answered = state != AnswerState.choosing;
    final answeredRight = state == AnswerState.correct;
    return PlayerLayout(
      footer: ActionBar(
        children: [
          if (!answered)
            OutlinedButton(
              onPressed: session.reviewCards,
              child: Text(l10n.practiceLearnReviewCards),
            ),
          FilledButton(
            key: const ValueKey('learn-quiz-action'),
            onPressed: answered
                ? session.next
                : session.selectedOption == null
                ? null
                : session.check,
            child: Text(
              answered
                  ? (answeredRight && session.remainingQuestions == 1
                        ? l10n.practiceLearnSeeResult
                        : l10n.commonContinue)
                  : l10n.practiceLearnCheck,
            ),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: tokens.space2,
            runSpacing: tokens.space2,
            children: [
              SozPill(
                label: l10n.practiceLearnQuestionPosition(
                  session.questionCount - session.remainingQuestions + 1,
                  session.questionCount,
                ),
                icon: Icons.quiz_rounded,
                color: SozPalette.violetDark,
              ),
              if (session.isRetry)
                SozPill(
                  label: l10n.practiceLearnRetryTag,
                  icon: Icons.replay_rounded,
                  color: SozPalette.warning,
                ),
            ],
          ),
          SizedBox(height: tokens.space4),
          Semantics(
            header: true,
            child: Text(
              context.localized(question.question),
              style: text.headlineSmall,
            ),
          ),
          SizedBox(height: tokens.space4),
          for (final (i, option) in question.options.indexed)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.space3),
              child: _OptionTile(
                label: context.localized(option),
                selected: session.selectedOption == i,
                isAnswer: i == question.answer,
                state: state,
                onTap: answered ? null : () => session.select(i),
              ),
            ),
          if (answered)
            _Feedback(
              correct: answeredRight,
              explanation: context.localized(question.explanation),
            ),
        ],
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.selected,
    required this.isAnswer,
    required this.state,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool isAnswer;
  final AnswerState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final answered = state != AnswerState.choosing;
    final showRight = answered && isAnswer;
    final showWrong = answered && selected && !isAnswer;
    final (Color border, Color fill, IconData icon, Color iconColor) = showRight
        ? (
            SozPalette.success,
            SozPalette.successSoft,
            Icons.check_circle_rounded,
            SozPalette.success,
          )
        : showWrong
        ? (
            SozPalette.danger,
            SozPalette.dangerSoft,
            Icons.cancel_rounded,
            SozPalette.danger,
          )
        : selected
        ? (
            SozPalette.violet,
            SozPalette.violetSoft,
            Icons.radio_button_checked_rounded,
            SozPalette.violet,
          )
        : (
            SozPalette.line,
            SozPalette.card,
            Icons.radio_button_unchecked_rounded,
            SozPalette.muted,
          );
    final tokens = context.tokens;
    return Semantics(
      button: true,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      enabled: onTap != null,
      child: Material(
        color: fill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radiusMd),
          side: BorderSide(color: border, width: 2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(tokens.radiusMd),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.space4,
                vertical: tokens.space3,
              ),
              child: Row(
                children: [
                  Icon(icon, color: iconColor),
                  SizedBox(width: tokens.space3),
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: selected || showRight
                            ? FontWeight.w800
                            : FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Feedback extends StatelessWidget {
  const _Feedback({required this.correct, required this.explanation});

  final bool correct;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final color = correct ? SozPalette.success : SozPalette.danger;
    return Semantics(
      liveRegion: true,
      container: true,
      child: SozCard(
        color: correct ? SozPalette.successSoft : SozPalette.dangerSoft,
        borderColor: color,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  correct ? Icons.celebration_rounded : Icons.lightbulb_rounded,
                  color: color,
                ),
                SizedBox(width: tokens.space2),
                Expanded(
                  child: Text(
                    correct
                        ? l10n.practiceLearnCorrect
                        : l10n.practiceLearnIncorrect,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(color: color),
                  ),
                ),
              ],
            ),
            SizedBox(height: tokens.space2),
            Text(explanation),
            if (!correct) ...[
              SizedBox(height: tokens.space2),
              Text(
                l10n.practiceLearnWillReturn,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: SozPalette.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryStage extends StatelessWidget {
  const _SummaryStage({required this.session, required this.onFinish});

  final LearnSession session;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final hasQuiz = session.questionCount > 0;
    final perfect = session.firstTryCorrect == session.questionCount;
    return PlayerLayout(
      footer: ActionBar(
        children: [
          FilledButton.icon(
            key: const ValueKey('learn-finish'),
            onPressed: onFinish,
            icon: const Icon(Icons.check_rounded),
            label: Text(l10n.commonFinish),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(height: tokens.space5),
          const Icon(
            Icons.emoji_events_rounded,
            size: 72,
            color: SozPalette.sun,
          ),
          SizedBox(height: tokens.space4),
          Semantics(
            header: true,
            liveRegion: true,
            child: Text(
              hasQuiz
                  ? l10n.practiceLearnSummaryScore(
                      session.firstTryCorrect,
                      session.questionCount,
                    )
                  : l10n.practiceLearnSummaryNoQuiz,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          SizedBox(height: tokens.space2),
          Text(
            hasQuiz && !perfect
                ? l10n.practiceLearnSummaryRetried
                : l10n.practiceLearnSummaryKeepGoing,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge
                ?.copyWith(color: SozPalette.muted),
          ),
        ],
      ),
    );
  }
}
