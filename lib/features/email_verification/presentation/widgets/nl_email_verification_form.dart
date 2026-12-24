import 'package:egy_akin/app/theme/new_look/new_look.dart';

import '../../../../exports.dart';

/// Email verification content in the new look, shared by the phone page
/// and the desktop card: where the code went, the four boxes, Confirm and
/// the resend countdown. Only draws; the page wires the cubit.
class NLEmailVerificationForm extends StatelessWidget {
  const NLEmailVerificationForm({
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
    this.error,
    this.codeComplete = true,
  });

  final String email;
  final Widget codeField;
  final bool isSendingCode;
  final bool isConfirming;
  final bool canResend;
  final bool isBusy;
  final String formattedTime;
  final VoidCallback onChangeEmail;
  final VoidCallback onConfirm;
  final VoidCallback onResend;

  /// All four digits are in; Confirm waits for them.
  final bool codeComplete;

  /// Last server error, shown above Confirm.
  final String? error;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            context.tr(AppStrings.verifyYourEmail),
            style: type.heading1.copyWith(color: c.text),
          ),
        ),
        const SizedBox(height: 8),
        NLCodeSentTo(
          prefix: context.tr(
            isSendingCode ? AppStrings.nlSendingCode : AppStrings.nlCodeSentTo,
          ),
          email: email,
          changeLabel: context.tr(AppStrings.nlChange),
          changeKey: const ValueKey('change-email'),
          onChange: onChangeEmail,
        ),
        const SizedBox(height: 24),
        NLFieldLabel(context.tr(AppStrings.nlEnterTheCode), required: true),
        const SizedBox(height: 10),
        codeField,
        if (error != null && error!.isNotEmpty)
          NLFieldMessage(
            key: const ValueKey('email-verification-error'),
            text: error!,
            icon: Icons.warning_amber_rounded,
          ),
        const SizedBox(height: 24),
        NLPrimaryButton(
          key: const ValueKey('email-verification-confirm'),
          label: context.tr(AppStrings.confirm),
          loadingLabel: context.tr(AppStrings.nlCheckingCode),
          loading: isConfirming,
          missing: [if (!codeComplete) context.tr('Code')],
          onPressed: onConfirm,
        ),
        const SizedBox(height: 8),
        NLResendRow(
          canResend: canResend,
          busy: isBusy,
          waitLabel: context.tr(AppStrings.nlResendCodeIn),
          time: formattedTime,
          resendLabel: context.tr(AppStrings.nlResendCode),
          resendKey: const ValueKey('email-verification-resend'),
          onResend: onResend,
        ),
      ],
    );
  }
}
