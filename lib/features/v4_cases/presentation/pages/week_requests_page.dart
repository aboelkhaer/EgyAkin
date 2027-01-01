import 'dart:async';

import 'package:egy_akin/app/network/page_reads.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../../v4_patient_api/patient_api_exception.dart';
import '../../data/case_models.dart';
import '../../data/cases_api.dart';
import '../../data/week_store.dart';
import '../widgets/case_card_view.dart';
import '../widgets/case_parts.dart';
import '../widgets/week_poll_view.dart';

/// My cases that were chosen as a case of the week. The doctor reads all
/// that readers will see, the answer included, and agrees or refuses when
/// the server asks; the case can be taken back at any time.
class WeekRequestsPage extends StatefulWidget {
  const WeekRequestsPage({
    super.key,
    required this.api,
    required this.onOpenPost,
  });

  final CasesApi api;
  final ValueChanged<int> onOpenPost;

  @override
  State<WeekRequestsPage> createState() => _WeekRequestsPageState();
}

class _WeekRequestsPageState extends State<WeekRequestsPage>
    with StopsPageReads<WeekRequestsPage> {
  List<WeekRequest>? _requests;
  PatientApiException? _problem;

  /// The request being answered, and what the server said when it failed.
  int? _sending;
  final Map<int, PatientApiException> _failed = {};

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() => _problem = null);
    try {
      final requests = await reading(widget.api.requests);
      if (mounted) setState(() => _requests = requests);
    } on PatientApiException catch (e) {
      if (mounted) setState(() => _problem = e);
    }
  }

  Future<void> _answer(WeekRequest request, {required bool agree}) async {
    if (_sending != null) return;
    if (!agree) {
      final takeBack = !request.canAgree;
      final sure = await askNLQuestion(
        context,
        title: context.tr(
          takeBack ? 'Take your case back?' : 'Refuse to show your case?',
        ),
        message: context.tr(
          takeBack
              ? 'It stops being a case of the week. Your post stays in the community.'
              : 'It will not be a case of the week. Your post stays in the community.',
        ),
        yes: context.tr(takeBack ? 'Take it back' : 'Refuse'),
        yesIcon: takeBack ? Icons.undo_rounded : Icons.block_rounded,
        no: context.tr('Cancel'),
        icon: Icons.warning_amber_rounded,
        destructive: true,
      );
      if (!sure || !mounted) return;
    }
    setState(() {
      _sending = request.id;
      _failed.remove(request.id);
    });
    try {
      final answered = await widget.api.answerRequest(request.id, agree: agree);
      AnsweredRequests.add(request.id);
      unawaited(
        AppAnalytics.track('case_of_week_answered', {
          'type': agree ? 'agreed' : 'refused',
        }),
      );
      if (!mounted) return;
      setState(() {
        _sending = null;
        _requests = [
          for (final r in _requests ?? const <WeekRequest>[])
            r.id == request.id ? answered : r,
        ];
      });
    } on PatientApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = null;
        _failed[request.id] = e;
      });
      // No longer waiting for an answer: show how it stands now.
      if (e.failure == PatientApiFailure.invalid) await _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final requests = _requests;
    return NLPageScaffold(
      title: context.tr('Your cases of the week'),
      maxWidth: 760,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (_problem case final problem?)
            CaseProblem(problem: problem, onRetry: _load)
          else if (requests == null)
            const CaseLoading()
          else if (requests.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Text(
                context.tr('None of your cases was chosen yet'),
                textAlign: TextAlign.center,
                style: context.nlType.label.copyWith(color: context.nl.muted),
              ),
            ),
          for (final request in requests ?? const <WeekRequest>[])
            _Request(
              key: ValueKey('request-${request.id}'),
              request: request,
              sending: _sending == request.id,
              problem: _failed[request.id],
              onAgree: () => _answer(request, agree: true),
              onRefuse: () => _answer(request, agree: false),
              onOpenPost: () => widget.onOpenPost(request.postId),
            ),
        ],
      ),
    );
  }
}

class _Request extends StatelessWidget {
  const _Request({
    super.key,
    required this.request,
    required this.sending,
    required this.onAgree,
    required this.onRefuse,
    required this.onOpenPost,
    this.problem,
  });

  final WeekRequest request;
  final bool sending;
  final PatientApiException? problem;
  final VoidCallback onAgree;
  final VoidCallback onRefuse;
  final VoidCallback onOpenPost;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final r = request;
    final (status, kind) = switch (r.status) {
      WeekStatus.draft => (
        r.canAgree ? 'Waiting for your answer' : 'Being prepared',
        NLNoticeKind.warning,
      ),
      WeekStatus.scheduled => (
        r.agreed
            ? 'You agreed. It shows in its week.'
            : 'Your case was chosen. It shows in its week, and you can take it back at any time.',
        NLNoticeKind.success,
      ),
      WeekStatus.live => ('It is showing this week.', NLNoticeKind.success),
      WeekStatus.revealed => ('The answer is out.', NLNoticeKind.info),
      WeekStatus.declined => ('You refused.', NLNoticeKind.info),
      WeekStatus.withdrawn => ('You took it back.', NLNoticeKind.info),
    };
    Widget title(String text) => Semantics(
      header: true,
      child: Text(
        context.tr(text),
        style: type.small.copyWith(fontWeight: FontWeight.w700, color: c.muted),
      ),
    );
    return NLCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          NLNotice(
            text: context.tr(status),
            kind: kind,
            icon: kind == NLNoticeKind.warning
                ? Icons.hourglass_empty_rounded
                : null,
          ),
          if (r.weekStart case final start?)
            Text(
              [
                context
                    .tr('Week of {date}')
                    .replaceAll('{date}', context.nlDates().format(start)),
                if (r.revealAt case final reveal?
                    when r.status != WeekStatus.revealed)
                  context
                      .tr('The answer shows on {date}.')
                      .replaceAll('{date}', weekMoment(context, reveal)),
              ].join(' · '),
              style: type.small.copyWith(color: c.muted),
            ),
          title('Your post'),
          NLOwnText(r.content, style: type.body.copyWith(color: c.text)),
          if (r.card case final card?) CaseCardView(card: card),
          if (r.question case final question?) ...[
            title('The question'),
            NLOwnText(question, style: type.label.copyWith(color: c.text)),
          ],
          for (final option in r.options)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (option == r.answer)
                  Icon(Icons.check_circle_rounded, size: 18, color: c.success)
                else
                  const NLRadioMark(selected: false, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: NLOwnText(
                    option,
                    style: type.small.copyWith(
                      color: c.text,
                      fontWeight: option == r.answer ? FontWeight.w700 : null,
                    ),
                  ),
                ),
              ],
            ),
          if (r.answer != null || r.explanation != null) ...[
            title('The answer readers see'),
            NLOwnText(
              [?r.answer, ?r.explanation].join('\n'),
              style: type.small.copyWith(color: c.text),
            ),
          ],
          if (problem case final problem?) CaseProblem(problem: problem),
          if (r.canAgree) ...[
            Text(
              context.tr(
                'If you agree, everyone in the community sees this post at the top of the feed for a week. You can take it back at any time.',
              ),
              style: type.small.copyWith(color: c.muted),
            ),
            NLPrimaryButton(
              key: ValueKey('agree-${r.id}'),
              label: context.tr('Agree'),
              icon: Icons.check_rounded,
              arrow: false,
              loading: sending,
              onPressed: sending ? null : onAgree,
            ),
          ],
          if (r.canRefuse)
            NLSecondaryButton(
              key: ValueKey('refuse-${r.id}'),
              label: context.tr(r.canAgree ? 'Refuse' : 'Take it back'),
              icon: r.canAgree ? Icons.close_rounded : Icons.undo_rounded,
              onPressed: sending ? null : onRefuse,
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: NLLink(
              label: context.tr('Open the post'),
              icon: Icons.open_in_new_rounded,
              onTap: onOpenPost,
            ),
          ),
        ],
      ),
    );
  }
}
