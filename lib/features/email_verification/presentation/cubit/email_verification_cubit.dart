import '../../../../exports.dart';

class EmailVerificationCubit extends SafeCubit<EmailVerificationState>
    with WidgetsBindingObserver {
  EmailVerificationCubit(
    this._sendEmailForVerificationUsecase,
    this._sendOTPForEmailVerificationUsecase,
  ) : super(const EmailVerificationState.initial());
  static EmailVerificationCubit get(context) => BlocProvider.of(context);
  final SendEmailForVerificationUsecase _sendEmailForVerificationUsecase;
  final SendOTPForEmailVerificationUsecase _sendOTPForEmailVerificationUsecase;
  String? pin1, pin2, pin3, pin4;
  bool isResendBottonShow = false;
  GlobalKey<FormState> emailVerificationOTPFormKey = GlobalKey<FormState>();
  FocusNode firstOTPFocusNode = FocusNode();

  Timer? _timer;
  int countdown = AppStrings.resendTimer;
  bool isOTPDone = false;
  /// True while Confirm is waiting on the verify-OTP API.
  bool isConfirmingOtp = false;

  /// The last code could not be sent, so the page doesn't say it was.
  bool codeNotSent = false;
  DateTime? _backgroundTime;
  bool _isTimerActive = false;

  @override
  Future<void> close() {
    if (_timer != null && _timer!.isActive) {
      _timer!.cancel();
    }
    WidgetsBinding.instance.removeObserver(this);
    firstOTPFocusNode.dispose();
    return super.close();
  }

  void initializeLifecycleObserver() {
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive) {
      // App went to background
      if (_isTimerActive && _timer != null && _timer!.isActive) {
        _backgroundTime = DateTime.now();
        _timer!.cancel();
      }
    } else if (state == AppLifecycleState.resumed) {
      // App came back to foreground
      if (_isTimerActive && _backgroundTime != null) {
        final timeInBackground =
            DateTime.now().difference(_backgroundTime!).inSeconds;
        countdown =
            (countdown - timeInBackground).clamp(0, AppStrings.resendTimer);

        if (countdown <= 0) {
          emit(const EmailVerificationState.countDowncompleted());
          _isTimerActive = false;
        } else {
          startCountdown();
        }
        _backgroundTime = null;
      }
    }
  }

  void startCountdown() {
    _isTimerActive = true;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      countdown--;
      if (countdown <= 0) {
        _timer!.cancel();
        _isTimerActive = false;
        if (!isConfirmingOtp) {
          emit(const EmailVerificationState.countDowncompleted());
        }
      } else if (!isConfirmingOtp) {
        // Don't wipe Confirm loading while OTP is in flight.
        emit(EmailVerificationState.countDownInProgress(countdown));
      }
    });
    if (!isConfirmingOtp) {
      emit(EmailVerificationState.countDownInProgress(countdown));
    }
  }

  String getFormattedTime(int countDownState) {
    int minutes = countDownState ~/ 60;
    int seconds = countDownState % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  void resendOtp() async {
    countdown = AppStrings.resendTimer;
    codeNotSent = false;
    startCountdown();
    final result = await _sendEmailForVerificationUsecase.execute(NoParams());
    result.fold(
      (l) {
        // Nothing was sent, so there is nothing to wait for.
        _timer?.cancel();
        _isTimerActive = false;
        codeNotSent = true;
        emit(EmailVerificationState.error(l.message));
      },
      (r) {
        emit(const EmailVerificationState.loaded());
      },
    );
  }

  sendEmailForVerification() async {
    codeNotSent = false;
    emit(const EmailVerificationState.loading());

    final result = await _sendEmailForVerificationUsecase.execute(NoParams());
    result.fold(
      (l) {
        codeNotSent = true;
        emit(EmailVerificationState.error(l.message));
      },
      (r) {
        emit(const EmailVerificationState.loaded());
        startCountdown();
      },
    );
  }

  /// Puts the account's e-mail right from this page and sends a code to the
  /// new one. Answers the reason when it can't, null when it did.
  Future<String?> changeEmail(String email) async {
    try {
      final response = await sl<ApiServices>().updateProfile({'email': email});
      if (response.value == false) {
        return response.message ?? AppStrings.somethingWentWrong;
      }
    } catch (error) {
      return ErrorHandler.handle(error).failure.message;
    }
    if (sl.isRegistered<HomeCubit>()) {
      unawaited(sl<HomeCubit>().refreshAccountState());
    }
    resendOtp();
    return null;
  }

  sendOTPForEmailVerification() async {
    if (isConfirmingOtp) return;
    isConfirmingOtp = true;
    emit(const EmailVerificationState.loading());

    final result = await _sendOTPForEmailVerificationUsecase
        .execute('${pin1 ?? ''}${pin2 ?? ''}${pin3 ?? ''}${pin4 ?? ''}');
    result.fold(
      (l) {
        isConfirmingOtp = false;
        // Show error snackbar and return to previous state
        emit(EmailVerificationState.error(l.message));
        // Restore the previous countdown state
        if (_isTimerActive) {
          emit(EmailVerificationState.countDownInProgress(countdown));
        } else {
          emit(const EmailVerificationState.loaded());
        }
      },
      (r) {
        isConfirmingOtp = false;
        emit(const EmailVerificationState.emailVerificationComplete());
      },
    );
  }
}