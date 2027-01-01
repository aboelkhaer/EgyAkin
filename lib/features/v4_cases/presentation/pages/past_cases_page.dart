import 'dart:async';

import 'package:egy_akin/app/network/page_reads.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../../v4_patient_api/patient_api_exception.dart';
import '../../../v4_patient_api/patient_api_models.dart' show PageMeta;
import '../../data/case_models.dart';
import '../../data/cases_api.dart';
import '../../data/week_store.dart';
import '../widgets/case_parts.dart';

/// Earlier cases of the week with their answers.
class PastCasesPage extends StatefulWidget {
  const PastCasesPage({
    super.key,
    required this.api,
    required this.doctorId,
    required this.onOpenPost,
  });

  final CasesApi api;
  final int doctorId;
  final ValueChanged<int> onOpenPost;

  @override
  State<PastCasesPage> createState() => _PastCasesPageState();
}

class _PastCasesPageState extends State<PastCasesPage>
    with StopsPageReads<PastCasesPage> {
  List<WeekCase> _cases = const [];
  PageMeta _meta = const PageMeta();
  bool _loading = true;
  PatientApiException? _problem;

  @override
  void initState() {
    super.initState();
    unawaited(_load(1));
  }

  Future<void> _load(int page) async {
    setState(() {
      _loading = true;
      _problem = null;
    });
    try {
      final result = await reading(() => widget.api.pastCases(page));
      if (!mounted) return;
      final known = {for (final c in _cases) c.week.id};
      setState(() {
        _cases = [
          ..._cases,
          ...result.items.where((c) => !known.contains(c.week.id)),
        ];
        _meta = result.meta;
        _loading = false;
      });
    } on PatientApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _problem = e;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final next = _cases.isEmpty ? 1 : _meta.currentPage + 1;
    return NLPageScaffold(
      title: context.tr('Past cases of the week'),
      maxWidth: 760,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          for (final item in _cases)
            _PastCase(
              key: ValueKey('past-case-${item.week.id}'),
              item: item,
              doctorId: widget.doctorId,
              onOpen: () => widget.onOpenPost(item.postId),
            ),
          if (_loading)
            CaseLoading(more: _cases.isNotEmpty)
          else if (_problem case final problem?)
            CaseProblem(problem: problem, onRetry: () => _load(next))
          else if (_cases.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Text(
                context.tr('No past cases yet'),
                textAlign: TextAlign.center,
                style: context.nlType.label.copyWith(color: context.nl.muted),
              ),
            )
          else if (_meta.hasMore)
            NLSecondaryButton(
              key: const ValueKey('past-cases-more'),
              label: context.tr('Show more'),
              icon: Icons.expand_more_rounded,
              onPressed: () => _load(next),
            ),
        ],
      ),
    );
  }
}

class _PastCase extends StatelessWidget {
  const _PastCase({
    super.key,
    required this.item,
    required this.doctorId,
    required this.onOpen,
  });

  final WeekCase item;
  final int doctorId;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final week = item.week;
    final answer = week.answer;
    final poll = week.pollId;
    final options = poll == null
        ? item.options
        : WeekVotes.apply(doctorId, poll, item.options);
    final votes = options.fold(0, (sum, o) => sum + o.votes);
    return Material(
      color: c.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
        side: BorderSide(color: c.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              if (week.weekStart case final start?)
                Text(
                  context
                      .tr('Week of {date}')
                      .replaceAll('{date}', context.nlDates().format(start)),
                  style: type.small.copyWith(color: c.muted),
                ),
              NLOwnText(
                week.question ?? item.content,
                style: type.label.copyWith(color: c.text),
              ),
              if (week.question != null && item.content.isNotEmpty)
                NLOwnText(
                  item.content,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: type.small.copyWith(color: c.muted),
                ),
              if (answer?.option case final option?)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: c.success,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: NLOwnText(
                        option,
                        style: type.small.copyWith(
                          fontWeight: FontWeight.w600,
                          color: c.text,
                        ),
                      ),
                    ),
                  ],
                ),
              Text(
                [
                  ?item.authorName,
                  context.tr('Votes: {n}').replaceAll('{n}', '$votes'),
                  if (answer?.wasRight case final wasRight?)
                    context.tr(
                      wasRight
                          ? 'You chose the right answer.'
                          : 'You chose another answer.',
                    ),
                ].join(' · '),
                style: type.small.copyWith(color: c.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
