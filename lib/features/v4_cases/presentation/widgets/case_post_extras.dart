import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../data/case_models.dart';
import '../../data/cases_api.dart';
import '../../data/week_store.dart';
import '../cases_links.dart';
import 'case_card_view.dart';
import 'week_poll_view.dart';

/// What a case adds to its post, under the text: the card, the case of the
/// week, and for the case's own doctor the request to show it. Draws
/// nothing on any other post.
class CasePostExtras extends StatelessWidget {
  const CasePostExtras({
    super.key,
    required this.feed,
    required this.currentDoctorModel,
    required this.homeDataModel,
    this.whole = false,
    this.api,
  });

  final PostCommunityModel feed;
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;

  /// The post's own page shows the whole card; the feed starts short.
  final bool whole;
  final CasesApi? api;

  /// The week's votes are drawn here, not by the usual poll.
  static bool replacesPoll(PostCommunityModel feed) =>
      (feed.casePost?.week?.isPublic ?? false) && feed.poll != null;

  @override
  Widget build(BuildContext context) {
    final post = feed.casePost;
    final api = this.api ?? CasesLinks.api;
    if (post == null || api == null) return const SizedBox.shrink();
    final links = CasesLinks(doctor: currentDoctorModel, home: homeDataModel);
    final week = post.week;
    final isMine =
        currentDoctorModel.id != null &&
        feed.doctor?.id == currentDoctorModel.id;
    return NewLookTheme(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: 14,
          children: [
            if (post.card case final card?)
              CaseCardView(card: card, collapsible: !whole)
            else if (post.locked)
              CaseCardLocked(
                pending: links.isCardPending,
                onUpload: () => unawaited(links.uploadCard()),
              ),
            if (week != null && replacesPoll(feed))
              WeekPollView(
                key: ValueKey('week-${week.id}'),
                api: api,
                doctorId: currentDoctorModel.id ?? 0,
                week: week,
                locked: post.locked,
                options: [
                  for (final o
                      in feed.poll!.options ??
                          const <PollOptionsModelResponse>[])
                    if (o.id case final id?)
                      WeekOption(
                        id: id,
                        text: o.optionText ?? '',
                        votes: o.votesCount ?? 0,
                        isMine: o.isVoted ?? false,
                      ),
                ],
              ),
            if (week != null && isMine && post.isCase)
              _OwnerLine(
                week: week,
                onOpen: () => unawaited(links.openRequests(api)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Tells the case's doctor that it was chosen, and leads to the request.
class _OwnerLine extends StatelessWidget {
  const _OwnerLine({required this.week, required this.onOpen});

  final CaseOfWeek week;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: AnsweredRequests.ids,
    builder: (context, answered, _) {
      final waits = week.needsMyConsent && !answered.contains(week.id);
      if (!waits) {
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: NLLink(
            key: const ValueKey('week-manage'),
            label: context.tr('Your case of the week'),
            icon: Icons.arrow_forward_rounded,
            onTap: onOpen,
          ),
        );
      }
      return Column(
        key: const ValueKey('week-consent-needed'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 10,
        children: [
          NLNotice(
            text: context.tr(
              'Your case was chosen as a case of the week. It shows only if you agree.',
            ),
            kind: NLNoticeKind.info,
          ),
          NLPrimaryButton(
            key: const ValueKey('week-review-request'),
            label: context.tr('Read it and answer'),
            icon: Icons.arrow_forward_rounded,
            height: 48,
            onPressed: onOpen,
          ),
        ],
      );
    },
  );
}
