import 'dart:async';

import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../../community/presentation/widgets/poll_option_tile.dart';
import '../../../v4_patient_api/patient_api_exception.dart';
import '../../data/case_models.dart';
import '../../data/cases_api.dart';
import '../../data/week_store.dart';
import 'case_parts.dart';

/// "Thursday 11 Feb, 8:00 PM", in the phone's time.
String weekMoment(BuildContext context, DateTime moment) =>
    context.nlDates('EEE d MMM, h:mm a').format(moment);

/// The question of the case of the week with its votes, then its answer.
/// Counts stay hidden until the doctor votes, so nobody votes with the
/// crowd.
class WeekPollView extends StatefulWidget {
  const WeekPollView({
    super.key,
    required this.api,
    required this.doctorId,
    required this.week,
    required this.options,
    this.locked = false,
  });

  final CasesApi api;

  /// The signed-in doctor.
  final int doctorId;
  final CaseOfWeek week;

  /// With the counts the server sent.
  final List<WeekOption> options;

  /// This doctor can't see the case, so can't vote on it.
  final bool locked;

  /// With fewer votes than this one vote moves the percentages too much, so
  /// only the number of voters shows (MEDICAL-DECISIONS, D8).
  static const int votesForPercentages = 5;

  @override
  State<WeekPollView> createState() => _WeekPollViewState();
}

class _WeekPollViewState extends State<WeekPollView> {
  /// The server closed the vote after this page was loaded.
  bool _closed = false;
  PatientApiException? _problem;

  CaseOfWeek get _week => widget.week;

  bool get _open =>
      !_closed &&
      _week.votingOpen &&
      _week.status == WeekStatus.live &&
      (_week.revealAt?.isAfter(DateTime.now()) ?? true);

  Future<void> _vote(WeekOption option, List<WeekOption> options) async {
    final poll = _week.pollId;
    if (poll == null) return;
    setState(() => _problem = null);
    try {
      await WeekVotes.vote(
        widget.api,
        doctorId: widget.doctorId,
        pollId: poll,
        optionId: option.id,
        current: options.where((o) => o.isMine).firstOrNull?.id,
      );
      unawaited(AppAnalytics.track('case_of_week_voted'));
    } on PatientApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _problem = e;
        _closed = e.failure == PatientApiFailure.invalid;
      });
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: WeekVotes.changes,
    builder: (context, _, _) {
      final c = context.nl;
      final poll = _week.pollId;
      final options = poll == null
          ? widget.options
          : WeekVotes.apply(widget.doctorId, poll, widget.options);
      final voted = options.any((o) => o.isMine);
      final answer = _week.answer;
      final counts = voted || !_open;
      final total = options.fold(0, (sum, o) => sum + o.votes);
      return Column(
        key: const ValueKey('week-poll'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.emoji_events_outlined, size: 18, color: c.accent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  context.tr('Case of the week'),
                  style: context.nlType.small.copyWith(
                    fontWeight: FontWeight.w700,
                    color: c.accent,
                  ),
                ),
              ),
            ],
          ),
          if (_week.question case final question?) ...[
            const SizedBox(height: 8),
            NLOwnText(
              question,
              style: context.nlType.label.copyWith(color: c.text),
            ),
          ],
          const SizedBox(height: 10),
          for (final option in options)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: PollOptionTile(
                key: ValueKey('week-option-${option.id}'),
                text: option.text,
                isMine: option.isMine,
                share: counts && total >= WeekPollView.votesForPercentages
                    ? option.votes / total
                    : null,
                right: answer != null && answer.optionId == option.id,
                onTap:
                    _open &&
                        !widget.locked &&
                        poll != null &&
                        !WeekVotes.isSending(widget.doctorId, poll)
                    ? () => unawaited(_vote(option, options))
                    : null,
              ),
            ),
          if (counts || total > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                (total == 1
                        ? context.tr('1 vote so far')
                        : context.tr('{count} votes so far'))
                    .replaceAll('{count}', '$total'),
                key: const ValueKey('week-voters'),
                style: context.nlType.small.copyWith(color: c.muted),
              ),
            ),
          if (_problem case final problem?)
            NLFieldMessage(text: caseProblemText(context, problem)),
          if (answer != null)
            _Answer(answer: answer)
          else
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                _status(context, voted: voted),
                key: const ValueKey('week-status'),
                style: context.nlType.small.copyWith(color: c.muted),
              ),
            ),
        ],
      );
    },
  );

  String _status(BuildContext context, {required bool voted}) {
    if (!_open) {
      return context.tr('Voting is closed. The answer shows here soon.');
    }
    final reveal = _week.revealAt;
    return [
      if (widget.locked)
        context.tr('Only doctors who can see the case can vote.')
      else if (!voted)
        context.tr('Vote to see how others voted.'),
      if (reveal != null)
        context
            .tr('The answer shows on {date}.')
            .replaceAll('{date}', weekMoment(context, reveal)),
    ].join(' ');
  }
}

class _Answer extends StatelessWidget {
  const _Answer({required this.answer});

  final WeekAnswer answer;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Container(
      key: const ValueKey('week-answer'),
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.successFill,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            context.tr('The answer'),
            style: type.small.copyWith(
              fontWeight: FontWeight.w700,
              color: c.success,
            ),
          ),
          if (answer.option case final option?) ...[
            const SizedBox(height: 4),
            NLOwnText(option, style: type.label.copyWith(color: c.text)),
          ],
          if (answer.explanation case final explanation?) ...[
            const SizedBox(height: 4),
            NLOwnText(explanation, style: type.small.copyWith(color: c.text)),
          ],
          if (answer.wasRight case final wasRight?) ...[
            const SizedBox(height: 8),
            Text(
              context.tr(
                wasRight
                    ? 'You chose the right answer.'
                    : 'You chose another answer.',
              ),
              style: type.small.copyWith(
                fontWeight: FontWeight.w600,
                color: c.text,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
