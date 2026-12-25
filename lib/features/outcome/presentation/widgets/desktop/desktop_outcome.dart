import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/add_patient/presentation/widgets/desktop/desktop_add_patient.dart';

/// Page padding of the desktop outcome page.
const double _gutter = 28;

/// Breadcrumb (Patients / patient / Outcome), the patient line, the title,
/// the status and the voice-fill button when the form offers it.
class DesktopOutcomeHeader extends StatelessWidget {
  const DesktopOutcomeHeader({
    super.key,
    required this.patientName,
    required this.submitted,
    required this.onBack,
    required this.onOpenPatient,
    this.voiceButton,
  });

  /// Already masked when the doctor may not see patient names.
  final String patientName;
  final bool submitted;
  final VoidCallback onBack;
  final VoidCallback onOpenPatient;
  final Widget? voiceButton;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(_gutter, 20, _gutter, 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: AppPageHeader(
              title: context.tr(AppStrings.outcome),
              breadcrumbs: [
                AppBreadcrumb(context.tr(AppStrings.patients), onTap: onBack),
                AppBreadcrumb(patientName, onTap: onOpenPatient),
                AppBreadcrumb(context.tr(AppStrings.outcome)),
              ],
            ),
          ),
          if (voiceButton != null) ...[
            voiceButton!,
            const SizedBox(width: AppSpace.md),
          ],
          submitted
              ? AppStatusPill.submitted(
                  label: context.tr(AppStrings.submittedLabel),
                )
              : AppStatusPill.draft(label: context.tr(AppStrings.notSubmitted)),
        ],
      ),
    );
  }
}

/// The questions card: a title row, the scrolling body and an optional
/// footer that stays at the bottom of the card.
class DesktopOutcomeCard extends StatelessWidget {
  const DesktopOutcomeCard({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.footer,
  });

  final String title;
  final Widget? trailing;
  final Widget child;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(_gutter, 0, _gutter, 24),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: ContentWidth.wide),
          child: Container(
            decoration: BoxDecoration(
              color: t.surface,
              borderRadius: BorderRadius.circular(AppRadius.card),
              border: Border.all(color: t.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppText.cardTitle.copyWith(
                            fontSize: 17,
                            color: t.ink,
                          ),
                        ),
                      ),
                      if (trailing != null) trailing!,
                    ],
                  ),
                ),
                Divider(height: 1, color: t.divider),
                Flexible(child: child),
                if (footer != null) ...[
                  Divider(height: 1, color: t.divider),
                  footer!,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "N of M required answered", recomputed whenever [changes] fires.
class DesktopOutcomeRequiredCounter extends StatelessWidget {
  const DesktopOutcomeRequiredCounter({
    super.key,
    required this.questions,
    required this.formData,
    required this.changes,
  });

  final List<QuestionModel> Function() questions;
  final Map<String, dynamic> formData;
  final Listenable changes;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ListenableBuilder(
      listenable: changes,
      builder: (context, _) {
        var total = 0;
        var filled = 0;
        for (final q in questions()) {
          if (q.mandatory != true) continue;
          total++;
          final id = q.id.toString();
          final answer = formData.containsKey(id) ? formData[id] : q.answer;
          if (addPatientAnswerIsFilled(answer)) filled++;
        }
        if (total == 0) return const SizedBox.shrink();
        return Text(
          '$filled ${context.tr(AppStrings.of)} $total '
          '${context.tr(AppStrings.requiredAnswered)}',
          key: const ValueKey('outcome-required-counter'),
          style: AppText.secondary.copyWith(
            color: filled == total ? t.successText : t.muted,
            fontWeight: FontWeight.w500,
          ),
        );
      },
    );
  }
}

/// Footer of the questions card: Cancel and Submit outcome.
class DesktopOutcomeFooter extends StatelessWidget {
  const DesktopOutcomeFooter({
    super.key,
    required this.isLoading,
    required this.onCancel,
    required this.onSubmit,
  });

  final bool isLoading;
  final VoidCallback onCancel;
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          AppButton.secondary(
            label: context.tr(AppStrings.cancel),
            icon: Icons.close_rounded,
            onPressed: isLoading ? null : onCancel,
          ),
          const SizedBox(width: 10),
          AppButton(
            key: const ValueKey('outcome-submit'),
            label: context.tr(AppStrings.submitOutcome),
            icon: Icons.assignment_turned_in_outlined,
            isLoading: isLoading,
            onPressed: isLoading ? null : onSubmit,
          ),
        ],
      ),
    );
  }
}

/// One submitted answer: the question as a label and the answer under it.
class DesktopOutcomeAnswer extends StatelessWidget {
  const DesktopOutcomeAnswer({
    super.key,
    required this.question,
    required this.answer,
  });

  final String question;
  final String answer;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            question,
            style: AppText.secondary.copyWith(
              color: t.inkSoft,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            constraints: const BoxConstraints(minHeight: AppSize.control),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
            decoration: BoxDecoration(
              color: t.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadius.control),
              border: Border.all(color: t.border),
            ),
            child: SelectableText(
              answer,
              style: AppText.table.copyWith(color: t.ink),
            ),
          ),
        ],
      ),
    );
  }
}
