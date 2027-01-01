import 'package:egy_akin/app/network/page_reads.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';
import '../../../v4_patient_file/domain/patient_summary.dart';
import '../../../v4_patient_file/presentation/widgets/summary_cards.dart';
import '../../../v4_patient_api/patient_api_exception.dart';
import '../../../v4_insights/data/insights_api.dart';
import '../../../v4_insights/presentation/insights_widgets.dart';
import '../../domain/completeness.dart';
import '../widgets/completeness_ring.dart';
import '../widgets/discharge_points_card.dart';
import '../widgets/missing_list.dart';
import '../widgets/submitted_sections_card.dart';

/// Review before final submit (spec 1.9, drawn: P1Review). Shows what is
/// missing and the warnings, and never blocks: "Submit anyway" is always
/// there.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({
    super.key,
    required this.load,
    required this.onGoToField,
    required this.onSubmit,
    this.calculated = const [],
    this.onDismissInsight,
    this.onRestoreInsight,
    this.onInsightShown,
    this.onInsightGoToField,
    this.insightsFooter,
    this.loadSections,
    this.loadUnlinkedMedicines,
    this.patientLine,
    this.patientName,
    this.registryName,
    this.canSubmit = true,
  });

  /// Under the title: name · age · registry.
  final String? patientLine;

  /// Who and what is about to be locked, for the question before it.
  final String? patientName;
  final String? registryName;

  /// False for a colleague on the case's team: they fill the case in and its
  /// doctor submits it.
  final bool canSubmit;

  /// Desktop: the sections being submitted. When it fails the review shows
  /// without them.
  final Future<List<SubmittedSection>> Function()? loadSections;

  /// Medicines the rules cannot read. Never holds up or breaks the review.
  final Future<UnlinkedMedicinesNotice?> Function()? loadUnlinkedMedicines;

  /// Insights (4.11): Dismiss with a reason. Null hides Dismiss.
  final Future<bool> Function(
    ReviewWarning insight,
    InsightDismissReason reason,
    String? note,
  )?
  onDismissInsight;

  /// Brings a dismissed one back; null hides Undo.
  final Future<bool> Function(ReviewWarning insight)? onRestoreInsight;
  final ValueChanged<ReviewWarning>? onInsightShown;
  final ValueChanged<ReviewWarning>? onInsightGoToField;
  final String? insightsFooter;

  /// "Calculated for you" (AKI stage, eGFR, Sobh, BMI; read-only). Empty
  /// hides the card.
  final List<CalculatedValue> calculated;

  /// `GET v4/patients/{id}/review`.
  final Future<CompletenessReport> Function() load;
  final void Function(String? sectionId, String questionId) onGoToField;

  /// Final submit; [withMissing] is true when issues were left. What it
  /// throws is shown above the buttons, and the review stays.
  final Future<void> Function({required bool withMissing}) onSubmit;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen>
    with StopsPageReads<ReviewScreen> {
  late Future<CompletenessReport> _report = _load();
  bool _submitting = false;
  String? _submitError;
  List<SubmittedSection> _sections = const [];
  bool _sectionsAsked = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_sectionsAsked && context.isDesktopLayout) {
      _sectionsAsked = true;
      unawaited(_loadSections());
    }
  }

  Future<void> _loadSections() async {
    try {
      final sections = await widget.loadSections?.call() ?? const [];
      if (mounted) setState(() => _sections = sections);
    } catch (_) {
      // The review itself does not need them.
    }
  }

  /// Rules dismissed on this screen, with the reason; hidden at once.
  final Map<String, AlertDismissal> _dismissed = {};

  UnlinkedMedicinesNotice? _unlinked;

  Future<void> _loadUnlinked() async {
    try {
      final notice = await widget.loadUnlinkedMedicines?.call();
      if (mounted && notice != null) setState(() => _unlinked = notice);
    } catch (_) {
      // Only a hint: the review shows without it.
    }
  }

  Future<CompletenessReport> _load() async {
    unawaited(_loadUnlinked());
    final report = await reading(widget.load);
    _dismissed.clear();
    for (final i in report.insights) {
      widget.onInsightShown?.call(i);
    }
    unawaited(
      AppAnalytics.track('review_screen_opened', {
        'missing': report.missingCount,
        'warnings': report.warnings.length,
      }),
    );
    return report;
  }

  void _reload() => setState(() {
    _report = _load();
  });

  /// The submit locks the case for the doctor, so it is always asked first.
  Future<bool> _confirm(CompletenessReport report) async {
    final registry = widget.registryName;
    final missing = report.missingCount;
    final confirmed = await showGeneralDialog<bool>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black54,
      transitionBuilder: nlDialogTransition,
      pageBuilder: (_, _, _) => NewLookTheme(
        child: Builder(
          builder: (dialogContext) {
            final c = dialogContext.nl;
            final type = dialogContext.nlType;
            return NLDialog(
              key: const ValueKey('submit-confirm-dialog'),
              icon: Icons.lock_outline_rounded,
              tone: missing > 0 ? NLDialogTone.warning : NLDialogTone.info,
              title: registry == null
                  ? dialogContext.tr('Submit this case?')
                  : dialogContext
                        .tr('Submit {name}?')
                        .replaceAll('{name}', registry),
              message: dialogContext.tr(
                "After this you can't change the answers. Only the administrator can open the case again.",
              ),
              primaryKey: const ValueKey('submit-confirm'),
              primaryLeading: Icons.lock_outline_rounded,
              primaryLabel: dialogContext.tr('Submit and lock'),
              onPrimary: () => Navigator.of(dialogContext).pop(true),
              secondaryKey: const ValueKey('submit-back'),
              secondaryLabel: dialogContext.tr('Go back'),
              secondaryLeading: Icons.arrow_back_rounded,
              onSecondary: () => Navigator.of(dialogContext).pop(false),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: c.isDark ? c.field : c.background,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.hairline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.patientName case final name?) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: 20,
                            color: c.muted,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: NLOwnText(
                              name,
                              style: type.label.copyWith(color: c.text),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Divider(height: 1, color: c.hairline),
                      ),
                    ],
                    Row(
                      children: [
                        Icon(
                          missing == 0
                              ? Icons.check_circle_outline_rounded
                              : Icons.error_outline_rounded,
                          size: 20,
                          color: missing == 0 ? c.success : c.warning,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            missing == 0
                                ? dialogContext.tr('Nothing missing')
                                : dialogContext
                                      .tr('Missing answers: {n}')
                                      .replaceAll('{n}', '$missing'),
                            key: const ValueKey('submit-confirm-missing'),
                            style: type.label.copyWith(
                              color: missing == 0 ? c.success : c.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
    return confirmed == true;
  }

  bool _asking = false;

  Future<void> _submit(CompletenessReport report) async {
    if (_submitting || _asking) return;
    _asking = true;
    final confirmed = await _confirm(report);
    _asking = false;
    if (!confirmed || !mounted) return;
    setState(() {
      _submitting = true;
      _submitError = null;
    });
    try {
      await widget.onSubmit(withMissing: report.hasMissing);
    } catch (e) {
      if (!mounted) return;
      final offline =
          e is PatientApiException && e.failure == PatientApiFailure.offline;
      setState(() {
        _submitError = offline
            ? context.tr(
                'The case was not submitted. Submitting needs internet.',
              )
            : (e is PatientApiException ? e.message : null) ??
                  context.tr('The case was not submitted. Try again.');
      });
      // The list was read before something went missing: show it.
      if (e is PatientApiException && e.code == 'minimum_case_missing') {
        _reload();
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return NLPageScaffold(
      title: context.tr('Review before final submit'),
      subtitle: widget.patientLine,
      subtitleOnPhone: true,
      maxWidth: 640,
      desktopMaxWidth: ContentWidth.reading,
      child: FutureBuilder<CompletenessReport>(
        future: _report,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                NLNotice(
                  text: context.tr("Couldn't load. Try again."),
                  kind: NLNoticeKind.warning,
                  icon: Icons.warning_amber_rounded,
                ),
                const SizedBox(height: 12),
                NLSecondaryButton(
                  icon: Icons.refresh_rounded,
                  label: context.tr('Retry'),
                  onPressed: () => _reload(),
                ),
              ],
            );
          }
          final report = snapshot.data;
          if (report == null) {
            return const _ReviewSkeleton(key: ValueKey('review-skeleton'));
          }
          return _ReviewBody(
            report: report,
            sections: _sections,
            calculated: widget.calculated,
            canSubmit: widget.canSubmit,
            submitting: _submitting,
            submitError: _submitError,
            onGoToField: widget.onGoToField,
            onSubmit: () => _submit(report),
            insights: ReviewWarning.criticalFirst([
              for (final i in report.insights)
                if (!_dismissed.containsKey(i.rule)) i,
            ]),
            dismissed: [
              for (final i in report.insights)
                if (_dismissed[i.rule] case final why?) i.dismissedWith(why),
              ...report.dismissed,
            ],
            onRestoreInsight: widget.onRestoreInsight == null
                ? null
                : (insight) async {
                    final ok = await widget.onRestoreInsight!(insight);
                    if (ok && mounted) _reload();
                    return ok;
                  },
            insightsFooter: widget.insightsFooter,
            unlinkedMedicines: _unlinked,
            onInsightGoToField: widget.onInsightGoToField,
            onDismissInsight: widget.onDismissInsight == null
                ? null
                : (insight, reason, note) async {
                    final ok = await widget.onDismissInsight!(
                      insight,
                      reason,
                      note,
                    );
                    if (ok && mounted && insight.rule != null) {
                      setState(
                        () => _dismissed[insight.rule!] = AlertDismissal(
                          reason: reason.value,
                          note: note,
                          at: DateTime.now(),
                        ),
                      );
                    }
                    return ok;
                  },
          );
        },
      ),
    );
  }
}

class _ReviewBody extends StatelessWidget {
  const _ReviewBody({
    required this.report,
    required this.sections,
    required this.calculated,
    required this.canSubmit,
    required this.submitting,
    this.submitError,
    required this.onGoToField,
    required this.onSubmit,
    required this.insights,
    this.insightsFooter,
    this.unlinkedMedicines,
    this.onDismissInsight,
    this.onInsightGoToField,
    this.dismissed = const [],
    this.onRestoreInsight,
  });

  final List<ReviewWarning> dismissed;
  final Future<bool> Function(ReviewWarning insight)? onRestoreInsight;
  final List<ReviewWarning> insights;
  final String? insightsFooter;
  final UnlinkedMedicinesNotice? unlinkedMedicines;
  final Future<bool> Function(
    ReviewWarning insight,
    InsightDismissReason reason,
    String? note,
  )?
  onDismissInsight;
  final ValueChanged<ReviewWarning>? onInsightGoToField;
  final CompletenessReport report;
  final List<SubmittedSection> sections;
  final List<CalculatedValue> calculated;
  final bool canSubmit;
  final bool submitting;

  /// Why the last submit did not go through.
  final String? submitError;
  final void Function(String? sectionId, String questionId) onGoToField;
  final VoidCallback onSubmit;

  Widget _insight(int i, ReviewWarning w) => Padding(
    key: ValueKey('review-insight-$i'),
    padding: const EdgeInsets.only(bottom: 8),
    child: InsightTile(
      insight: w,
      onGoToField: w.questionIds.isEmpty
          ? null
          : () {
              onInsightGoToField?.call(w);
              onGoToField(w.sectionId, w.questionIds.first);
            },
      onDismiss: onDismissInsight == null
          ? null
          : (reason, note) => onDismissInsight!(w, reason, note),
    ),
  );

  Widget _warning(ReviewWarning w) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: InsightTile(
      insight: w,
      onGoToField: w.questionIds.isEmpty
          ? null
          : () => onGoToField(w.sectionId, w.questionIds.first),
    ),
  );

  /// What is missing and how many points there are to look at, in words.
  String _headline(BuildContext context) {
    final points = report.warnings.length + insights.length;
    return [
      report.hasMissing
          ? context
                .tr('Required answers missing: {n}.')
                .replaceAll('{n}', '${report.missingCount}')
          : context.tr('All required answers are in.'),
      if (points > 0)
        context.tr('Points to look at: {n}.').replaceAll('{n}', '$points'),
    ].join(' ');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final first = report.firstMissing;
    final firstSection = first == null
        ? null
        : report.sections.firstWhere((s) => s.missing.contains(first));
    final heading = type.label.copyWith(
      fontWeight: FontWeight.w700,
      color: c.text,
    );
    final critical = insights.where((i) => i.isCritical).toList();
    final others = insights.where((i) => !i.isCritical).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            CompletenessRing(percent: report.percent),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                _headline(context),
                key: const ValueKey('review-headline'),
                style: type.label.copyWith(color: c.text),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        // Critical ones stand above everything else.
        for (final (i, w) in critical.indexed) _insight(i, w),
        for (final w in ReviewWarning.criticalFirst(report.warnings))
          _warning(w),
        if (report.sections.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(context.tr('Missing data'), style: heading),
          const SizedBox(height: 8),
          MissingList(sections: report.sections, onGoToField: onGoToField),
        ],
        if (others.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(context.tr('Open insights · you decide'), style: heading),
          const SizedBox(height: 8),
          for (final (i, w) in others.indexed) _insight(critical.length + i, w),
        ],
        if (insights.isNotEmpty)
          Text(
            insightsFooter ??
                context.tr('EgyAkin suggests; the doctor decides.'),
            key: const ValueKey('review-insights-footer'),
            style: type.small.copyWith(color: c.muted),
          ),
        if (dismissed.isNotEmpty)
          DismissedAlertsList(alerts: dismissed, onRestore: onRestoreInsight),
        if (report.dischargePoints.isNotEmpty) ...[
          const SizedBox(height: 16),
          DischargePointsCard(
            points: report.dischargePoints,
            onGoToField: onGoToField,
          ),
        ],
        if (report.afterDischarge.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text(context.tr('After discharge'), style: heading),
          const SizedBox(height: 4),
          Text(
            context.tr(
              'These answers are asked once the patient leaves. They are not counted as missing.',
            ),
            key: const ValueKey('review-after-discharge'),
            style: type.small.copyWith(color: c.muted),
          ),
          const SizedBox(height: 8),
          MissingList(
            sections: report.afterDischarge,
            onGoToField: onGoToField,
            later: true,
          ),
        ],
        if (calculated.isNotEmpty) ...[
          const SizedBox(height: 16),
          CalculatedForYouCard(values: calculated),
        ],
        if (sections.isNotEmpty && context.isDesktopLayout) ...[
          const SizedBox(height: 16),
          SubmittedSectionsCard(sections: sections),
        ],
        if (unlinkedMedicines != null) ...[
          const SizedBox(height: 16),
          UnlinkedMedicinesLine(
            key: const ValueKey('review-unlinked-medicines'),
            notice: unlinkedMedicines!,
          ),
        ],
        const SizedBox(height: 16),
        if (submitError != null) ...[
          NLNotice(
            key: const ValueKey('review-submit-error'),
            text: submitError!,
            kind: NLNoticeKind.danger,
            icon: Icons.error_outline_rounded,
          ),
          const SizedBox(height: 12),
        ],
        if (report.hasMissing && first != null && firstSection != null) ...[
          NLPrimaryButton(
            key: const ValueKey('review-go-to-field'),
            icon: Icons.edit_outlined,
            label: goToQuestionLabel(context, first.question),
            onPressed: () =>
                onGoToField(firstSection.sectionId, first.questionId),
          ),
          const SizedBox(height: 12),
          if (canSubmit)
            NLSecondaryButton(
              key: const ValueKey('review-submit-anyway'),
              icon: Icons.send_outlined,
              label: context.tr('Submit anyway'),
              onPressed: submitting ? null : onSubmit,
            ),
        ] else if (!canSubmit)
          const SizedBox.shrink()
        else if (report.hasMissing)
          NLSecondaryButton(
            key: const ValueKey('review-submit-anyway'),
            icon: Icons.send_outlined,
            label: context.tr('Submit anyway'),
            onPressed: submitting ? null : onSubmit,
          )
        else
          NLPrimaryButton(
            key: const ValueKey('review-final-submit'),
            icon: Icons.task_alt_rounded,
            label: context.tr('Final submit'),
            loading: submitting,
            onPressed: submitting ? null : onSubmit,
          ),
        if (!canSubmit)
          NLNotice(
            key: const ValueKey('review-owner-submits'),
            text: context.tr(
              'Only the case’s doctor submits it. Tell them when it is complete.',
            ),
            kind: NLNoticeKind.info,
            icon: Icons.info_outline_rounded,
          ),
      ],
    );
  }
}

/// "Go to Weight"; a question too long for a button is not named.
String goToQuestionLabel(BuildContext context, String question) {
  final q = question.trim();
  return q.isEmpty || q.length > 32
      ? context.tr('Go to the first missing answer')
      : context.tr('Go to {question}').replaceAll('{question}', q);
}

class _ReviewSkeleton extends StatelessWidget {
  const _ReviewSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const NLSkeletonBlocks([54, 72, 120, 120]);
  }
}

/// After final submit (spec 1.3, drawn: P1Submitted): success banner, ring,
/// what is still missing, the follow-up date.
class SubmitSummaryScreen extends StatefulWidget {
  const SubmitSummaryScreen({
    super.key,
    required this.report,
    required this.onAddMissing,
    required this.onDone,
    this.lockedMissing = 0,
    this.patientLine,
  });

  /// What can still be answered: the submit closed the rest.
  final CompletenessReport report;

  /// Answers left empty in the sections the submit closed.
  final int lockedMissing;

  /// Under the title: name · age · registry.
  final String? patientLine;
  final void Function(String sectionId, String questionId) onAddMissing;
  final VoidCallback onDone;

  @override
  State<SubmitSummaryScreen> createState() => _SubmitSummaryScreenState();
}

class _SubmitSummaryScreenState extends State<SubmitSummaryScreen> {
  @override
  void initState() {
    super.initState();
    unawaited(
      AppAnalytics.track('submit_summary_viewed', {
        'percent': widget.report.percent,
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final report = widget.report;
    final first = report.firstMissing;
    final followUp = report.followUpDate;
    final missing = report.missingCount + widget.lockedMissing;
    return NLPageScaffold(
      title: context.tr('Case submitted'),
      subtitle: widget.patientLine,
      subtitleOnPhone: true,
      maxWidth: 640,
      desktopMaxWidth: ContentWidth.reading,
      onBack: widget.onDone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NLNotice(
            text: context.tr('Final submit done.'),
            kind: NLNoticeKind.success,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              CompletenessRing(percent: report.percent),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  missing == 0
                      ? context.tr('All required answers are filled in.')
                      : context.tr('{n} missing').replaceAll('{n}', '$missing'),
                  style: type.label.copyWith(color: c.text),
                ),
              ),
            ],
          ),
          if (widget.lockedMissing > 0) ...[
            const SizedBox(height: 16),
            NLNotice(
              key: const ValueKey('summary-locked-missing'),
              text: context
                  .tr(
                    'Locked without an answer: {n}. To add them, ask the administrator from the patient file to reopen the case.',
                  )
                  .replaceAll('{n}', '${widget.lockedMissing}'),
              kind: NLNoticeKind.info,
              icon: Icons.lock_outline_rounded,
            ),
          ],
          if (followUp != null) ...[
            const SizedBox(height: 16),
            NLCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.event_rounded, color: c.accent),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      context.tr('3-month follow-up'),
                      style: type.label.copyWith(color: c.text),
                    ),
                  ),
                  Text(
                    context.nlDates().format(followUp),
                    key: const ValueKey('summary-follow-up-date'),
                    textDirection: TextDirection.ltr,
                    style: type.small.copyWith(color: c.muted),
                  ),
                ],
              ),
            ),
          ],
          if (report.sections.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              context.tr('You can still add'),
              style: type.label.copyWith(
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
            const SizedBox(height: 8),
            MissingList(
              sections: report.sections,
              onGoToField: widget.onAddMissing,
            ),
          ],
          const SizedBox(height: 16),
          if (first != null) ...[
            NLPrimaryButton(
              icon: Icons.edit_note_rounded,
              label: context.tr('Add missing now'),
              onPressed: () {
                final section = report.sections.firstWhere(
                  (s) => s.missing.contains(first),
                );
                widget.onAddMissing(section.sectionId, first.questionId);
              },
            ),
            const SizedBox(height: 12),
            NLSecondaryButton(
              icon: Icons.check_rounded,
              label: context.tr('Done'),
              onPressed: widget.onDone,
            ),
          ] else
            NLPrimaryButton(
              icon: Icons.check_rounded,
              label: context.tr('Done'),
              onPressed: widget.onDone,
            ),
        ],
      ),
    );
  }
}
