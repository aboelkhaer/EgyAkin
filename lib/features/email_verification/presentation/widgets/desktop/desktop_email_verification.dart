import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';

import '../../../../../exports.dart';

/// Desktop email verification (opened from Settings, Home, comments and
/// consultations, so no breadcrumb): one card with the email the code went to,
/// the code boxes, Confirm and the resend countdown.
class DesktopEmailVerification extends StatelessWidget {
  const DesktopEmailVerification({
    super.key,
    required this.email,
    required this.codeField,
    required this.isSendingCode,
    required this.isConfirming,
    required this.canResend,
    required this.isBusy,
    required this.formattedTime,
    required this.onChangeEmail,
    required this.onConfirm,
    required this.onResend,
  });

  final String email;

  /// The four code boxes, as on the phone.
  final Widget codeField;
  final bool isSendingCode;
  final bool isConfirming;
  final bool canResend;

  /// A request is running; Resend waits for it.
  final bool isBusy;
  final String formattedTime;
  final VoidCallback onChangeEmail;
  final VoidCallback onConfirm;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final title = context.tr(AppStrings.emailVerification);
    return AppPageBody(
      title: title,
      maxWidth: ContentWidth.form,
      child: AppCard(
        key: const ValueKey('email-verification-card'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.tr(AppStrings.verifyYourEmail),
              textAlign: TextAlign.center,
              style: AppText.cardTitle.copyWith(color: t.ink),
            ),
            const SizedBox(height: AppSpace.sm),
            Text(
              isSendingCode
                  ? context.tr(AppStrings.sendingVerificationCode)
                  : context.tr(AppStrings.weHaveSentTheCodeVerificationTo),
              textAlign: TextAlign.center,
              style: AppText.secondary.copyWith(color: t.muted),
            ),
            if (email.isNotEmpty) ...[
              const SizedBox(height: AppSpace.xs),
              Text(
                email,
                textAlign: TextAlign.center,
                style: AppText.table.copyWith(
                  color: t.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            Center(
              child: TextButton(
                key: const ValueKey('change-email'),
                onPressed: onChangeEmail,
                child: Text(
                  context.tr(AppStrings.changeYourEmail),
                  style: AppText.secondary.copyWith(color: t.primaryText),
                ),
              ),
            ),
            const SizedBox(height: AppSpace.md),
            Text(
              context.tr(AppStrings.enterThe4DigitCode),
              textAlign: TextAlign.center,
              style: AppText.caption.copyWith(
                color: t.inkSoft,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppSpace.md),
            codeField,
            const SizedBox(height: AppSpace.lg),
            AppButton(
              key: const ValueKey('email-verification-confirm'),
              label: context.tr(AppStrings.confirm),
              isLoading: isConfirming,
              expand: true,
              onPressed: isConfirming ? null : onConfirm,
            ),
            const SizedBox(height: AppSpace.md),
            if (canResend)
              Center(
                child: TextButton.icon(
                  key: const ValueKey('email-verification-resend'),
                  onPressed: isBusy ? null : onResend,
                  style: TextButton.styleFrom(foregroundColor: t.primaryText),
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: Text(context.tr(AppStrings.resend)),
                ),
              )
            else
              Text.rich(
                TextSpan(
                  text: '${context.tr(AppStrings.resendCodeAfter)} ',
                  children: [
                    TextSpan(
                      text: formattedTime,
                      style: TextStyle(
                        color: t.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
                style: AppText.secondary.copyWith(color: t.muted),
              ),
          ],
        ),
      ),
    );
  }
}
