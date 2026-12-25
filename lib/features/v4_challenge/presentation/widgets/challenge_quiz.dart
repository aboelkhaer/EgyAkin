import 'dart:async';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../../v4_doctor_profile/presentation/widgets/profile_parts.dart';
import '../../data/challenge_models.dart';
import 'challenge_parts.dart';

/// The questions, one at a time; a question can be skipped and returned to
/// before the answers are sent.
class ChallengeQuiz extends StatefulWidget {
  const ChallengeQuiz({
    super.key,
    required this.questions,
    required this.answers,
    required this.onAnswer,
    required this.onSend,
    this.startedAt,
    this.sending = false,
    this.error,
  });

  final List<ChallengeQuestion> questions;

  /// Question id → chosen option; kept by the page.
  final Map<int, int> answers;
  final void Function(int questionId, int option) onAnswer;
  final VoidCallback onSend;

  /// The time is counted from here; null shows no time.
  final DateTime? startedAt;
  final bool sending;
  final String? error;

  @override
  State<ChallengeQuiz> createState() => _ChallengeQuizState();
}

class _ChallengeQuizState extends State<ChallengeQuiz> {
  /// Coming back continues at the first question without an answer.
  late int _index = _firstOpen() ?? widget.questions.length - 1;

  int? _firstOpen() {
    final i = widget.questions.indexWhere(
      (q) => !widget.answers.containsKey(q.id),
    );
    return i < 0 ? null : i;
  }

  Future<void> _send() async {
    final open = widget.questions
        .where((q) => !widget.answers.containsKey(q.id))
        .length;
    if (open > 0) {
      final send = await askNLQuestion(
        context,
        title: context
            .tr('Questions without an answer: {count}')
            .replaceAll('{count}', '$open'),
        message: context.tr(
          'They count as wrong, and you can send your answers only once.',
        ),
        yes: context.tr('Send anyway'),
        yesIcon: Icons.send_rounded,
        icon: Icons.warning_amber_rounded,
        no: context.tr('Go back'),
        noIcon: Icons.arrow_back_rounded,
      );
      if (!mounted) return;
      if (!send) {
        setState(() => _index = _firstOpen() ?? _index);
        return;
      }
    }
    widget.onSend();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final lang = profileLanguage(context);
    final total = widget.questions.length;
    final question = widget.questions[_index];
    final chosen = widget.answers[question.id];
    final last = _index == total - 1;
    final answered = widget.questions
        .where((q) => widget.answers.containsKey(q.id))
        .length;
    return Column(
      key: ValueKey('challenge-question-${question.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NLStepIndicator(
          step: _index + 1,
          total: total,
          // A skipped question is not done.
          done: {
            for (final (i, q) in widget.questions.indexed)
              if (widget.answers.containsKey(q.id)) i + 1,
          },
          label: context
              .tr('Question {n} of {total}, {answered} answered')
              .replaceAll('{n}', '${_index + 1}')
              .replaceAll('{total}', '$total')
              .replaceAll('{answered}', '$answered'),
        ),
        if (widget.startedAt case final startedAt?) ...[
          const SizedBox(height: 4),
          _Clock(startedAt: startedAt),
        ],
        const SizedBox(height: 16),
        if (question.isEnglishIn(lang)) ...[
          const QuestionsInEnglish(),
          const SizedBox(height: 8),
        ],
        Semantics(
          header: true,
          child: NLOwnText(
            question.textFor(lang),
            style: context.nlType.heading2.copyWith(color: c.text),
          ),
        ),
        const SizedBox(height: 16),
        for (final (i, option) in question.optionsFor(lang).indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ChallengeOption(
              key: ValueKey('challenge-option-$i'),
              text: option,
              mark: chosen == i
                  ? ChallengeOptionMark.chosen
                  : ChallengeOptionMark.none,
              onTap: widget.sending
                  ? () {}
                  : () => widget.onAnswer(question.id, i),
            ),
          ),
        if (widget.error != null) ...[
          const SizedBox(height: 4),
          NLNotice(
            key: const ValueKey('challenge-send-problem'),
            icon: Icons.warning_amber_rounded,
            text: widget.error!,
          ),
        ],
        const SizedBox(height: 16),
        Row(
          children: [
            if (_index > 0) ...[
              Expanded(
                child: NLSecondaryButton(
                  key: const ValueKey('challenge-back'),
                  label: context.tr('Back'),
                  icon: Icons.arrow_back_rounded,
                  height: NewLookMetrics.buttonHeight,
                  onPressed: widget.sending
                      ? null
                      : () => setState(() => _index--),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              flex: last || chosen != null ? 2 : 1,
              child: last
                  ? NLPrimaryButton(
                      key: const ValueKey('challenge-send'),
                      label: context.tr('Send my answers'),
                      icon: Icons.send_rounded,
                      arrow: false,
                      loading: widget.sending,
                      onPressed: _send,
                    )
                  : chosen == null
                  ? NLSecondaryButton(
                      key: const ValueKey('challenge-next'),
                      icon: Icons.skip_next_rounded,
                      label: context.tr('Skip'),
                      height: NewLookMetrics.buttonHeight,
                      onPressed: () => setState(() => _index++),
                    )
                  : NLPrimaryButton(
                      key: const ValueKey('challenge-next'),
                      label: context.tr('Next'),
                      icon: Icons.arrow_forward_rounded,
                      onPressed: () => setState(() => _index++),
                    ),
            ),
          ],
        ),
      ],
    );
  }
}

/// How long the questions have been open. It goes on while the page is
/// closed, as the server counts it.
class _Clock extends StatefulWidget {
  const _Clock({required this.startedAt});

  final DateTime startedAt;

  @override
  State<_Clock> createState() => _ClockState();
}

class _ClockState extends State<_Clock> {
  late final Timer _tick = Timer.periodic(
    const Duration(seconds: 1),
    (_) => setState(() {}),
  );

  @override
  void initState() {
    super.initState();
    _tick;
  }

  @override
  void dispose() {
    _tick.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final seconds = DateTime.now().difference(widget.startedAt).inSeconds;
    return Row(
      key: const ValueKey('challenge-clock'),
      children: [
        Icon(Icons.timer_outlined, size: 16, color: c.muted),
        const SizedBox(width: 6),
        Text(
          context
              .tr('Time: {time}')
              .replaceAll('{time}', challengeTime(seconds < 0 ? 0 : seconds)),
          style: context.nlType.small.copyWith(color: c.muted),
        ),
      ],
    );
  }
}
