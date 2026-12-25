import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';

/// "Verify your email" prompt for users who have not verified yet, in the
/// new look. [onVerify] runs after the dialog closes.
Future<void> showVerifyEmailDialog({
  required BuildContext context,
  required VoidCallback onVerify,
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: context.tr(AppStrings.cancel),
    barrierColor: Colors.black.withValues(alpha: .5),
    transitionDuration: NewLookMetrics.tap,
    transitionBuilder: nlDialogTransition,
    pageBuilder: (dialogContext, _, __) => NewLookTheme(
      child: Builder(
        builder: (context) => NLDialog(
          key: const ValueKey('verify-email-dialog'),
          icon: Icons.mark_email_unread_outlined,
          tone: NLDialogTone.info,
          title: context.tr(AppStrings.verifyYourEmail),
          message: context.tr(AppStrings.nlVerifyEmailHint),
          primaryLabel: context.tr(AppStrings.nlVerifyNow),
          primaryLeading: Icons.mark_email_read_outlined,
          primaryKey: const ValueKey('verify-email-now'),
          onPrimary: () {
            Navigator.of(dialogContext).pop();
            onVerify();
          },
          secondaryLabel: context.tr(AppStrings.nlNotNow),
          secondaryLeading: Icons.schedule_rounded,
          secondaryKey: const ValueKey('verify-email-later'),
          onSecondary: () => Navigator.of(dialogContext).pop(),
        ),
      ),
    ),
  );
}
