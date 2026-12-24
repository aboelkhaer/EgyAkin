import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';

/// Asks before the account type is saved, both ways: what closes or opens,
/// that the files stay, and how to come back. True to go on.
Future<bool> confirmAccountTypeChange(
  BuildContext context, {
  required bool toDoctor,
  required String? cardStatus,
}) async {
  final approved = isVerifiedUser(cardStatus);
  final pending = cardStatus == VerificationBySyndicateCard.Pending.name;
  final lines = toDoctor
      ? [
          context.tr(
            'Home, Patients, registries and consultations open for you.',
          ),
          context.tr(
            approved
                ? 'Your syndicate card is approved, so your patients open right away.'
                : 'You will need your syndicate card: patients open after it is approved.',
          ),
        ]
      : [
          context.tr(
            'Home, Patients, consultations and research close for you at once. You keep the community, the challenge and the calculators.',
          ),
          context.tr('Nothing is deleted: your patients’ files stay safe.'),
          if (pending)
            context.tr('The syndicate card you sent is taken out of review.'),
          context.tr(
            'To come back, choose “I follow patients” here. Your patients open again with an approved syndicate card.',
          ),
        ];

  final answer = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    transitionBuilder: nlDialogTransition,
    pageBuilder: (dialogContext, _, __) => NewLookTheme(
      child: Builder(
        builder: (context) => NLDialog(
          icon: toDoctor
              ? Icons.medical_information_outlined
              : Icons.forum_outlined,
          tone: toDoctor ? NLDialogTone.info : NLDialogTone.warning,
          title: context.tr(
            toDoctor
                ? 'Switch to a doctor account?'
                : 'Switch to community only?',
          ),
          message: lines.join('\n\n'),
          primaryKey: const ValueKey('account-type-confirm'),
          primaryLeading: Icons.swap_horiz_rounded,
          primaryLabel: context.tr(
            toDoctor ? 'Yes, I follow patients' : 'Yes, community only',
          ),
          onPrimary: () => Navigator.of(dialogContext).pop(true),
          secondaryKey: const ValueKey('account-type-cancel'),
          secondaryLeading: Icons.undo_rounded,
          secondaryLabel: context.tr('Keep my account as it is'),
          onSecondary: () => Navigator.of(dialogContext).pop(false),
        ),
      ),
    ),
  );
  return answer == true;
}
