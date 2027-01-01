import '../../../../exports.dart';

class ResetPasswordCubit extends SafeCubit<ResetPasswordState> {
  ResetPasswordCubit(
      this._sendEmailForResetPasswordUsecase,
      this._verifyOTPForResetPasswordUsecase,
      this._changePasswordForResetPasswordUsecase)
      : super(const ResetPasswordState.initial());
  final SendEmailForResetPasswordUsecase _sendEmailForResetPasswordUsecase;
  final VerifyOTPForResetPasswordUsecase _verifyOTPForResetPasswordUsecase;
  final ChangePasswordForResetPasswordUsecase
      _changePasswordForResetPasswordUsecase;
  static ResetPasswordCubit get(context) => BlocProvider.of(context);
  GlobalKey<FormState> firstStepFormKey = GlobalKey<FormState>();
  GlobalKey<FormState> secondStepFormKey = GlobalKey<FormState>();
  GlobalKey<FormState> thirdStepFormKey = GlobalKey<FormState>();
  String? pin1, pin2, pin3, pin4;
  bool isResendBottonShow = false;
  bool isOTPDone = false;
  // bool isVerifyOTP = false;
  FocusNode firstOTPFocusNode = FocusNode();
  FocusNode secondOTPFocusNode = FocusNode();
  FocusNode thirdOTPFocusNode = FocusNode();
  FocusNode fourthOTPFocusNode = FocusNode();

  /// From the answer to the right code: shows the server that the new password
  /// comes from the phone that typed it.
  String? _resetToken;

  String email = '';
  int currentStep = 0;
  TextEditingController newPasswordController = TextEditingController();

  Timer? _timer;
  int countdown = AppStrings.resendTimer;

  void startCountdown() {
    // Cancel existing timer if any
    if (_timer?.isActive == true) {
      _timer?.cancel();
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      countdown--;
      if (countdown <= 0) {
        _timer?.cancel();
        isResendBottonShow = true;
        emit(const ResetPasswordState.countDowncompleted());
      } else {
        isResendBottonShow = false;
        emit(ResetPasswordState.countDownInProgress(countdown));
      }
    });
    isResendBottonShow = false;
    emit(ResetPasswordState.countDownInProgress(countdown));
  }

  @override
  Future<void> close() {
    if (_timer?.isActive == true) {
      _timer?.cancel();
    }
    newPasswordController.dispose();
    firstOTPFocusNode.dispose();
    secondOTPFocusNode.dispose();
    thirdOTPFocusNode.dispose();
    fourthOTPFocusNode.dispose();
    return super.close();
  }

  String getFormattedTime(int countDownState) {
    int minutes = countDownState ~/ 60;
    int seconds = countDownState % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  void resendOtp(context) async {
    _resetToken = null;
    isResendBottonShow = false;
    countdown = AppStrings.resendTimer;
    startCountdown();
    final result = await _sendEmailForResetPasswordUsecase.execute(email.trim());
    result.fold(
      (l) => emit(ResetPasswordState.error(l.message)),
      (r) {
        emit(const ResetPasswordState.loaded());
      },
    );
  }

  sendEmailForResetPassword() async {
    if (firstStepFormKey.currentState!.validate()) {
      _resetToken = null;
      emit(const ResetPasswordState.loading());

      final result = await _sendEmailForResetPasswordUsecase.execute(email.trim());
      result.fold(
        (l) => emit(ResetPasswordState.error(l.message)),
        (r) {
          currentStep += 1;
          emit(const ResetPasswordState.loaded());
          startCountdown();
        },
      );
    }
  }

  backToSetEmail() {
    currentStep = 0;
    // The code boxes start empty the next time.
    pin1 = pin2 = pin3 = pin4 = null;
    isOTPDone = false;
    _resetToken = null;
    emit(const ResetPasswordState.initial());
  }

  /// The fourth digit and the button can both ask; one question is enough.
  bool _verifying = false;

  verifyOTP() async {
    if (_verifying) return;
    if (secondStepFormKey.currentState?.validate() ?? false) {
      _verifying = true;
      // Pause timer during verification to prevent it from overriding loading state
      if (_timer?.isActive == true) {
        _timer?.cancel();
      }

      emit(const ResetPasswordState.loading());

      final result = await _verifyOTPForResetPasswordUsecase.execute(
        VerifyOTPForResetPasswordUseCaseInput(
          email: email.trim(),
          otp: '$pin1$pin2$pin3$pin4',
        ),
      );
      _verifying = false;
      result.fold(
        (l) {
          // If verification fails, restart the timer with current countdown
          startCountdown();
          emit(ResetPasswordState.error(l.message));
        },
        (r) {
          // Cancel timer only on successful verification
          if (_timer?.isActive == true) {
            _timer?.cancel();
          }
          _resetToken = r.resetToken;
          currentStep += 1;
          emit(const ResetPasswordState.loaded());
        },
      );
    }
  }

  changePassword(context) async {
    // A press can fall on the button before the page has its boxes.
    if (thirdStepFormKey.currentState?.validate() ?? false) {
      emit(const ResetPasswordState.loading());

      final result = await _changePasswordForResetPasswordUsecase.execute(
        ChangePasswordForResetPasswordUseCaseInput(
          email: email.trim(),
          password: newPasswordController.text,
          resetToken: _resetToken,
        ),
      );
      result.fold(
        (l) => emit(ResetPasswordState.error(l.message)),
        (r) => emit(const ResetPasswordState.passwordChagedSuccessfully()),
      );
    }
  }
}
