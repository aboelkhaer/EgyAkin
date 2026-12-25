import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';

/// Same rule as the red star on the phone form.
bool addPatientQuestionIsRequired(QuestionModel question) =>
    question.mandatory == true || question.question == AppStrings.nationalID;

/// Whether a `formData` answer counts as filled: text that is not blank, or
/// a select / multiple answer map with a non-empty `answers`.
bool addPatientAnswerIsFilled(Object? answer) {
  if (answer == null) return false;
  if (answer is String) return answer.trim().isNotEmpty;
  if (answer is Iterable) return answer.isNotEmpty;
  if (answer is Map) {
    if (answer.containsKey('answers')) {
      return addPatientAnswerIsFilled(answer['answers']);
    }
    return answer.values.any(addPatientAnswerIsFilled);
  }
  return answer.toString().trim().isNotEmpty;
}

/// Breadcrumb, title, one line of help and the voice-fill button.
class DesktopAddPatientHeader extends StatelessWidget {
  const DesktopAddPatientHeader({
    super.key,
    required this.onBack,
    required this.onVoice,
  });

  final VoidCallback onBack;
  final VoidCallback onVoice;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final muted = AppText.secondary.copyWith(color: t.muted);
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppLink(label: context.tr(AppStrings.patients), onTap: onBack),
              Text('  /  ', style: muted),
              Text(context.tr(AppStrings.newPatientTitle), style: muted),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr(AppStrings.newPatientTitle),
                      style: AppText.pageTitle.copyWith(color: t.ink),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      context.tr(AppStrings.patientHistoryFirst),
                      style: AppText.table.copyWith(color: t.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpace.lg),
              AppButton.tinted(
                label: context.tr(AppStrings.fillByVoice),
                icon: Icons.mic_none_rounded,
                onPressed: onVoice,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Steps card, the questions card and the required-fields card side by
/// side. The right card moves under the steps when the page is narrow.
class DesktopAddPatientFrame extends StatelessWidget {
  const DesktopAddPatientFrame({
    super.key,
    required this.form,
    required this.requiredCard,
  });

  final Widget form;
  final Widget requiredCard;

  /// From this content width the required-fields card gets its own column.
  static const double threeColumnWidth = 1100;

  /// Room left under the questions for the footer bar.
  static const double footerHeight = 76;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= threeColumnWidth;
        final questions = Container(
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: t.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: form,
        );
        return Align(
          alignment: AlignmentDirectional.topStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: ContentWidth.dashboard),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 0, 28, footerHeight + 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 260,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _StepsCard(),
                        if (!wide) ...[
                          const SizedBox(height: AppSpace.lg),
                          requiredCard,
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpace.xl),
                  Expanded(child: questions),
                  if (wide) ...[
                    const SizedBox(width: AppSpace.xl),
                    SizedBox(width: 280, child: requiredCard),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StepsCard extends StatelessWidget {
  const _StepsCard();

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            decoration: BoxDecoration(
              color: t.primarySoft,
              borderRadius: BorderRadius.circular(AppRadius.control),
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: t.primary,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '1',
                    style: AppText.caption.copyWith(
                      color: t.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr(AppStrings.patientHistoryStep),
                        style: AppText.table.copyWith(
                          color: t.primaryText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        context.tr(AppStrings.fillingNow),
                        style: AppText.caption.copyWith(color: t.primaryText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
            child: Text(
              context.tr(AppStrings.otherSectionsAfterCreating),
              style: AppText.caption.copyWith(color: t.muted),
            ),
          ),
        ],
      ),
    );
  }
}

/// "N of M filled" over the required questions, with a link to the first
/// one still empty. Recomputed whenever [changes] fires.
class DesktopRequiredFieldsCard extends StatelessWidget {
  const DesktopRequiredFieldsCard({
    super.key,
    required this.questions,
    required this.formData,
    required this.changes,
    required this.onJump,
  });

  final List<QuestionModel> questions;
  final Map<String, dynamic> formData;
  final Listenable changes;
  final void Function(QuestionModel question, int index) onJump;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ListenableBuilder(
      listenable: changes,
      builder: (context, _) {
        var total = 0;
        var filled = 0;
        (QuestionModel, int)? missing;
        for (var i = 0; i < questions.length; i++) {
          final q = questions[i];
          if (!addPatientQuestionIsRequired(q)) continue;
          total++;
          if (addPatientAnswerIsFilled(formData[q.id.toString()])) {
            filled++;
          } else {
            missing ??= (q, i);
          }
        }
        final first = missing;
        return AppCard(
          padding: const EdgeInsets.all(AppSpace.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.tr(AppStrings.requiredFields),
                style: AppText.cardTitle.copyWith(fontSize: 16, color: t.ink),
              ),
              const SizedBox(height: 6),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$filled ',
                      style: AppText.kpi.copyWith(color: t.ink),
                    ),
                    TextSpan(
                      text:
                          '${context.tr(AppStrings.of)} $total '
                          '${context.tr(AppStrings.filledLabel)}',
                      style: AppText.table.copyWith(color: t.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpace.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                child: LinearProgressIndicator(
                  value: total == 0 ? 1 : filled / total,
                  minHeight: 8,
                  backgroundColor: t.primarySoft,
                  color: t.primary,
                ),
              ),
              if (first != null) ...[
                const SizedBox(height: 10),
                AppLink(
                  icon: Icons.arrow_forward_rounded,
                  label:
                      '${context.tr(AppStrings.missingLabel)}: '
                      '${first.$1.question ?? ''}',
                  onTap: () => onJump(first.$1, first.$2),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Bottom bar: a muted note, Cancel and the create button.
class DesktopAddPatientFooter extends StatelessWidget {
  const DesktopAddPatientFooter({
    super.key,
    required this.isLoading,
    required this.onCancel,
    required this.onSubmit,
  });

  final bool isLoading;
  final VoidCallback onCancel;

  /// `null` while the form is still loading.
  final VoidCallback? onSubmit;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      height: DesktopAddPatientFrame.footerHeight,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: BoxDecoration(
        color: t.surface,
        border: Border(top: BorderSide(color: t.border)),
      ),
      child: Row(
        children: [
          Icon(Icons.shield_outlined, size: 16, color: t.muted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              context.tr(AppStrings.encryptedVisibleOnlyToAssignedDoctors),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.secondary.copyWith(color: t.muted),
            ),
          ),
          const SizedBox(width: AppSpace.lg),
          AppButton.secondary(
            label: context.tr(AppStrings.cancel),
            icon: Icons.close_rounded,
            onPressed: isLoading ? null : onCancel,
          ),
          const SizedBox(width: 10),
          AppButton(
            label: context.tr(AppStrings.createPatientAndContinue),
            icon: Icons.arrow_forward_rounded,
            isLoading: isLoading,
            onPressed: onSubmit,
          ),
        ],
      ),
    );
  }
}
