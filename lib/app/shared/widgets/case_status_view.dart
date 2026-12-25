import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';

/// Where a patient's file stands, in one set of words for Home, the lists,
/// the search and the profile. The server decides it; an older server sends
/// only whether the sections were submitted.
enum CaseStatus {
  draft('Draft', AppStatusTone.warning, Icons.edit_note_rounded),
  submitted('Submitted', AppStatusTone.success, Icons.check_circle_rounded),
  followUpDue(
    'Follow-up due',
    AppStatusTone.primary,
    Icons.event_repeat_rounded,
  );

  const CaseStatus(this.label, this.tone, this.icon);

  /// Translation key.
  final String label;
  final AppStatusTone tone;
  final IconData icon;

  static CaseStatus parse(String? value, {bool submitted = false}) =>
      switch (value) {
        'draft' => CaseStatus.draft,
        'submitted' => CaseStatus.submitted,
        'follow_up_due' => CaseStatus.followUpDue,
        _ => submitted ? CaseStatus.submitted : CaseStatus.draft,
      };

  static CaseStatus of(SectionHomeDataModel? sections) => parse(
    sections?.caseStatus,
    submitted: sections?.submitStatus == true,
  );
}

/// The status as a pill, with "Outcome missing" under it when the case was
/// submitted without its outcome.
class CaseStatusPill extends StatelessWidget {
  const CaseStatusPill({
    super.key,
    required this.sections,
    this.alignEnd = false,
  });

  final SectionHomeDataModel? sections;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final status = CaseStatus.of(sections);
    final pill = AppStatusPill(
      key: ValueKey('case-status-${status.name}'),
      label: context.tr(status.label),
      tone: status.tone,
    );
    if (sections?.outcomeMissing != true) return pill;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        pill,
        const SizedBox(height: 2),
        Text(
          context.tr('Outcome missing'),
          key: const ValueKey('case-outcome-missing'),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppText.caption.copyWith(
            color: t.danger,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
