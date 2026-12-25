import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/authentication/presentation/widgets/new_look/nl_auth_parts.dart';
import 'package:egy_akin/features/authentication/presentation/widgets/new_look/nl_auth_shell.dart';

import '../../../../exports.dart';

/// What the page gives back to the sign-in page.
class ResetPasswordResult {
  const ResetPasswordResult(this.email, {required this.changed});

  final String email;

  /// A new password was set.
  final bool changed;
}

/// Back to the sign-in page, which is not there when the browser was opened
/// or refreshed on this one.
void _backToSignIn(BuildContext context, ResetPasswordResult result) {
  final navigator = Navigator.of(context);
  if (navigator.canPop()) {
    navigator.pop(result);
  } else {
    navigator.pushReplacementNamed(AppRoutes.signIn, arguments: result.email);
  }
}

/// Reset password in three steps (email, code, new password), in the new
/// look. Same cubit calls as before; only the screen changed.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  /// Last server error, shown above the button. Kept here because the
  /// countdown replaces the error state every second.
  String? _error;

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = ResetPasswordCubit.get(context);
    // The language button is on this page.
    context.watch<LocalizationBloc>();
    return NewLookTheme(
      child: BlocConsumer<ResetPasswordCubit, ResetPasswordState>(
        listener: (context, state) {
          state.maybeWhen(
            passwordChagedSuccessfully: () {
              customSnackBar(
                message: context.tr(AppStrings.passwordUpdatedSuccessfully),
                context: context,
              );
              _backToSignIn(
                context,
                ResetPasswordResult(cubit.email.trim(), changed: true),
              );
            },
            error: (message) => setState(() => _error = context.tr(message)),
            orElse: () {},
          );
        },
        builder: (context, state) {
          final isLoading = state.maybeWhen(
            loading: () => true,
            orElse: () => false,
          );
          final remainingSeconds = state.maybeWhen(
            countDownInProgress: (seconds) => seconds,
            orElse: () => cubit.countdown,
          );
          final canResend = state.maybeWhen(
            countDownInProgress: (_) => false,
            orElse: () => cubit.isResendBottonShow && !isLoading,
          );
          return NLAuthShell(
            kind: NLAuthKind.resetPassword,
            form: _ResetForm(
              cubit: cubit,
              loading: isLoading,
              canResend: canResend,
              formattedTime: cubit.getFormattedTime(remainingSeconds),
              error: _error,
              clearError: _clearError,
              onEdited: () => setState(() {}),
            ),
          );
        },
      ),
    );
  }
}

class _ResetForm extends StatelessWidget {
  const _ResetForm({
    required this.cubit,
    required this.loading,
    required this.canResend,
    required this.formattedTime,
    required this.error,
    required this.clearError,
    required this.onEdited,
  });

  final ResetPasswordCubit cubit;
  final bool loading;
  final bool canResend;
  final String formattedTime;
  final String? error;
  final VoidCallback clearError;

  /// A step's field changed, so the button is checked again.
  final VoidCallback onEdited;

  void _submit(BuildContext context) {
    if (loading) return;
    clearError();
    switch (cubit.currentStep) {
      case 0:
        cubit.sendEmailForResetPassword();
      case 1:
        cubit.verifyOTP();
      default:
        cubit.changePassword(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final step = cubit.currentStep.clamp(0, 2);
    final split = MediaQuery.sizeOf(context).width >= Breakpoints.expanded;
    final reduceMotion = NewLookMetrics.reduceMotion(context);

    final (stepLabel, title, button, loadingLabel) = switch (step) {
      1 => (
          AppStrings.nlStep2Of3Code,
          AppStrings.nlEnterTheCode,
          AppStrings.confirm,
          AppStrings.nlCheckingCode,
        ),
      2 => (
          AppStrings.nlStep3Of3Password,
          AppStrings.resetPasswordSetNewTitle,
          AppStrings.save,
          AppStrings.nlSaving,
        ),
      _ => (
          AppStrings.nlStep1Of3Email,
          AppStrings.nlResetPasswordTitle,
          AppStrings.continueText,
          AppStrings.nlSendingCode,
        ),
    };

    final Widget intro = step == 1
        ? NLCodeSentTo(
            key: const ValueKey('nl-reset-sent-to'),
            prefix: context.tr(AppStrings.nlCodeSentTo),
            email: cubit.email,
            changeLabel: context.tr(AppStrings.nlChange),
            changeKey: const ValueKey('nl-reset-change-email'),
            onChange: () {
              clearError();
              cubit.backToSetEmail();
            },
          )
        : Text(
            context.tr(
              step == 2
                  ? AppStrings.nlNewPasswordHint
                  : AppStrings.nlResetEmailHint,
            ),
            style: type.body.copyWith(color: c.muted),
          );

    final Widget stepBody = switch (step) {
      1 => SecondStep(
        onEdited: () {
          clearError();
          onEdited();
        },
        onSubmit: () => _submit(context),
      ),
      2 => ThirdStep(onSubmit: () => _submit(context)),
      _ => FirstStep(onSubmit: () => _submit(context), onEdited: onEdited),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: split ? 0 : 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: _BackLink(
            label: context.tr(AppStrings.nlBackToSignIn),
            onTap: () => _backToSignIn(
              context,
              ResetPasswordResult(cubit.email.trim(), changed: false),
            ),
          ),
        ),
        const SizedBox(height: 12),
        NLStepIndicator(
          step: step + 1,
          total: 3,
          label: context.tr(stepLabel),
        ),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Text(
            context.tr(title),
            style: type.heading1.copyWith(
              fontSize: split ? 30 : null,
              color: c.text,
            ),
          ),
        ),
        const SizedBox(height: 8),
        intro,
        if (step == 1) ...[const SizedBox(height: 10), const NLCodeHint()],
        const SizedBox(height: 20),
        const NLOfflineLine(),
        AnimatedSwitcher(
          duration: reduceMotion ? Duration.zero : NewLookMetrics.page,
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          child: KeyedSubtree(key: ValueKey(step), child: stepBody),
        ),
        if (error != null && error!.isNotEmpty)
          NLFieldMessage(
            key: const ValueKey('nl-reset-error'),
            text: error!,
            icon: Icons.warning_amber_rounded,
          )
        else
          const NLFieldMessageSpace(),
        const SizedBox(height: 4),
        ListenableBuilder(
          listenable: cubit.newPasswordController,
          builder: (context, _) => NLPrimaryButton(
            key: const ValueKey('nl-reset-button'),
            label: context.tr(button),
            icon: step == 0 ? null : Icons.check_rounded,
            keepLine: true,
            loadingLabel: context.tr(loadingLabel),
            loading: loading,
            missing: [
              if (step == 0 && cubit.email.trim().isEmpty)
                context.tr(AppStrings.email),
              if (step == 1 && !cubit.isOTPDone) context.tr('Code'),
              if (step == 2 && cubit.newPasswordController.text.isEmpty)
                context.tr(AppStrings.nlNewPassword),
            ],
            onPressed: () => _submit(context),
          ),
        ),
        if (step == 1) ...[
          const SizedBox(height: 8),
          NLResendRow(
            canResend: canResend,
            busy: loading,
            waitLabel: context.tr(AppStrings.nlResendCodeIn),
            time: formattedTime,
            resendLabel: context.tr(AppStrings.nlResendCode),
            resendKey: const ValueKey('nl-reset-resend'),
            onResend: () {
              clearError();
              cubit.resendOtp(context);
            },
          ),
        ],
        const SizedBox(height: 8),
      ],
    );
  }
}

/// "← Back to sign in": a 44px tap target with a direction-aware arrow.
class _BackLink extends StatelessWidget {
  const _BackLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        key: const ValueKey('nl-reset-back'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: NewLookMetrics.minTap),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.arrow_back_rounded, size: 20, color: c.muted),
              const SizedBox(width: 8),
              Text(
                label,
                style: context.nlType.label.copyWith(
                  fontWeight: FontWeight.w500,
                  color: c.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
