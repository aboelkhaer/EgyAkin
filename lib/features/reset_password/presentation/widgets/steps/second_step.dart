import '../../../../../exports.dart';

/// Reset password, step 2: the 4-digit code.
class SecondStep extends StatelessWidget {
  const SecondStep({super.key, this.onEdited, this.onSubmit});

  /// A digit changed: the button under the step may turn on or off.
  final VoidCallback? onEdited;

  /// All four digits are in, or Enter was pressed.
  final VoidCallback? onSubmit;

  void _syncOtpDone(ResetPasswordCubit cubit) {
    cubit.isOTPDone = [
      cubit.pin1,
      cubit.pin2,
      cubit.pin3,
      cubit.pin4,
    ].every((pin) => pin != null && pin.isNotEmpty);
    onEdited?.call();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = ResetPasswordCubit.get(context);
    return OTPRow(
      newLook: true,
      onDone: onSubmit,
      formKey: cubit.secondStepFormKey,
      firstOTPFocusNode: cubit.firstOTPFocusNode,
      secondOTPFocusNode: cubit.secondOTPFocusNode,
      thirdOTPFocusNode: cubit.thirdOTPFocusNode,
      fourthOTPFocusNode: cubit.fourthOTPFocusNode,
      firstOTPOnChanged: (value) {
        cubit.pin1 = value;
        _syncOtpDone(cubit);
      },
      secondOTPOnChanged: (value) {
        cubit.pin2 = value;
        _syncOtpDone(cubit);
      },
      thirdOTPOnChanged: (value) {
        cubit.pin3 = value;
        _syncOtpDone(cubit);
      },
      fourthOTPOnChanged: (value) {
        cubit.pin4 = value;
        _syncOtpDone(cubit);
      },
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
