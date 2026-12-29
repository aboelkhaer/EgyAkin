import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/email_verification/presentation/widgets/desktop/desktop_email_verification.dart';
import 'package:egy_akin/features/email_verification/presentation/widgets/nl_email_verification_form.dart';

import '../../../../exports.dart';

/// Email verification in the new look: a plain page on phone and tablet,
/// a card in the app shell on desktop. Same cubit calls as before.
class EmailVerifciationScreen extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  const EmailVerifciationScreen({super.key, required this.currentDoctorModel});

  @override
  State<EmailVerifciationScreen> createState() =>
      _EmailVerifciationScreenState();
}

class _EmailVerifciationScreenState extends State<EmailVerifciationScreen> {
  /// Last server error, shown above Confirm. Kept here because the cubit
  /// moves on to the countdown right after an error.
  String? _error;

  late String _email = widget.currentDoctorModel.email ?? '';

  @override
  void initState() {
    super.initState();
    context.read<EmailVerificationCubit>().initializeLifecycleObserver();
    context.read<EmailVerificationCubit>().sendEmailForVerification();
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  void _updatePin(EmailVerificationCubit cubit, int index, String value) {
    switch (index) {
      case 1:
        cubit.pin1 = value;
        break;
      case 2:
        cubit.pin2 = value;
        break;
      case 3:
        cubit.pin3 = value;
        break;
      case 4:
        cubit.pin4 = value;
        break;
    }
    cubit.isOTPDone = [
      cubit.pin1,
      cubit.pin2,
      cubit.pin3,
      cubit.pin4,
    ].every((pin) => pin != null && pin.isNotEmpty);
  }

  Future<String?> _saveEmail(EmailVerificationCubit cubit, String email) async {
    _clearError();
    final reason = await cubit.changeEmail(email);
    if (mounted && reason == null) setState(() => _email = email);
    return reason;
  }

  void _onState(BuildContext context, EmailVerificationState state) {
    state.maybeWhen(
      orElse: () {},
      emailVerificationSuccess: () {
        customSnackBar(
          message: context.tr(AppStrings.emailVerifiedSuccessfully),
          context: context,
        );
      },
      emailVerificationComplete: () {
        navigatorKey.currentState
            ?.pushReplacementNamed(AppRoutes.home, arguments: 0);
        customSnackBar(
          message: context.tr(AppStrings.emailVerifiedSuccessfully),
          context: context,
        );
      },
      error: (message) => setState(() => _error = context.tr(message)),
    );
  }

  Widget _form(
    BuildContext context,
    EmailVerificationCubit cubit,
    EmailVerificationState state,
  ) {
    final isLoading = state.maybeWhen(
      loading: () => true,
      orElse: () => false,
    );
    final remainingSeconds = state.maybeWhen(
      countDownInProgress: (seconds) => seconds,
      orElse: () => cubit.countdown,
    );
    return NLEmailVerificationForm(
      showTitle: context.isDesktopLayout,
      email: _email,
      codeField: _CodeFields(
        cubit: cubit,
        onPinChanged: (i, v) => setState(() {
          _error = null;
          _updatePin(cubit, i, v);
        }),
        onDone: () {
          if (isLoading || cubit.isConfirmingOtp) return;
          _clearError();
          cubit.sendOTPForEmailVerification();
        },
      ),
      codeComplete: cubit.isOTPDone,
      codeNotSent: cubit.codeNotSent,
      isSendingCode: isLoading && !cubit.isConfirmingOtp && !cubit.isOTPDone,
      isConfirming: cubit.isConfirmingOtp || (isLoading && cubit.isOTPDone),
      canResend: state.maybeWhen(
        countDownInProgress: (_) => false,
        orElse: () => !isLoading && !cubit.isConfirmingOtp,
      ),
      isBusy: isLoading || cubit.isConfirmingOtp,
      formattedTime: cubit.getFormattedTime(remainingSeconds),
      error: _error,
      onSaveEmail: (email) => _saveEmail(cubit, email),
      onConfirm: () {
        _clearError();
        cubit.sendOTPForEmailVerification();
      },
      onResend: () {
        _clearError();
        cubit.resendOtp();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = EmailVerificationCubit.get(context);
    if (context.isDesktopLayout) {
      return BlocConsumer<EmailVerificationCubit, EmailVerificationState>(
        listener: _onState,
        builder: (context, state) => DesktopEmailVerification(
          child: _form(context, cubit, state),
        ),
      );
    }
    return NewLookTheme(
      child: Builder(
        builder: (context) => NLPageScaffold(
          title: context.tr(AppStrings.verifyYourEmail),
          child: HomeSurface(
            padding: const EdgeInsets.all(16),
            child: BlocConsumer<EmailVerificationCubit, EmailVerificationState>(
              listener: _onState,
              builder: (context, state) => _form(context, cubit, state),
            ),
          ),
        ),
      ),
    );
  }
}

/// The four code boxes.
class _CodeFields extends StatelessWidget {
  const _CodeFields({
    required this.cubit,
    required this.onPinChanged,
    required this.onDone,
  });

  final EmailVerificationCubit cubit;
  final void Function(int index, String value) onPinChanged;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    return OTPRow(
      newLook: true,
      onDone: onDone,
      formKey: cubit.emailVerificationOTPFormKey,
      firstOTPFocusNode: cubit.firstOTPFocusNode,
      firstOTPOnChanged: (value) => onPinChanged(1, value),
      secondOTPOnChanged: (value) => onPinChanged(2, value),
      thirdOTPOnChanged: (value) => onPinChanged(3, value),
      fourthOTPOnChanged: (value) => onPinChanged(4, value),
      firstOTPValidator: (value) =>
          AppValidators.fieldsIsEmptyValidation(value!),
      secondOTPValidator: (value) =>
          AppValidators.fieldsIsEmptyValidation(value!),
      thirdOTPValidator: (value) =>
          AppValidators.fieldsIsEmptyValidation(value!),
      fourthOTPValidator: (value) =>
          AppValidators.fieldsIsEmptyValidation(value!),
    );
  }
}
