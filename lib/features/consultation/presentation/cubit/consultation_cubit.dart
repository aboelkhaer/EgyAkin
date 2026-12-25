import '../../../../exports.dart';

class ConsultationCubit extends SafeCubit<ConsultationState> {
  ConsultationCubit(this._getCurrentDoctorConsultationUsecase,
      this._getReceivedConsultationUsecase)
      : super(const ConsultationState.initial());
  final GetCurrentDoctorConsultationUsecase
      _getCurrentDoctorConsultationUsecase;
  final GetReceivedConsultationUsecase _getReceivedConsultationUsecase;

  /// Signing out closes this cubit while a request may still be running.
  @override
  void emit(ConsultationState state) {
    if (!isClosed) super.emit(state);
  }

  static ConsultationCubit get(context) => BlocProvider.of(context);

  List<GetCurrentDoctorConsultationModelResponse> myConsultations = [];
  List<GetCurrentDoctorConsultationModelResponse> receivedConsultations = [];
  bool isLoadingMy = false;
  bool isLoadingReceived = false;

  /// Why the last load of each list failed; null after one that worked.
  String? myError;
  String? receivedError;

  getCurrentDoctorConsultations() async {
    isLoadingMy = true;
    emit(const ConsultationState.myConsultationsLoading());

    final result =
        await _getCurrentDoctorConsultationUsecase.execute(NoParams());
    result.fold(
      (l) {
        isLoadingMy = false;
        myError = l.message;
        emit(ConsultationState.error(l.message));
      },
      (response) async {
        isLoadingMy = false;
        myError = null;
        myConsultations = response;
        emit(ConsultationState.myConsultationsLoaded(myConsultations));
      },
    );
  }

  getReceivedConsultations() async {
    isLoadingReceived = true;
    emit(const ConsultationState.receivedConsultationsLoading());

    final result = await _getReceivedConsultationUsecase.execute(NoParams());
    result.fold(
      (l) {
        isLoadingReceived = false;
        receivedError = l.message;
        emit(ConsultationState.error(l.message));
      },
      (response) async {
        isLoadingReceived = false;
        receivedError = null;
        receivedConsultations = response;
        emit(ConsultationState.receivedConsultationsLoaded(
          receivedConsultations,
        ));
      },
    );
  }

  /// Opening one of my questions reads its answers: nothing is new there.
  void markAnswersRead(String consultationId) {
    final i = myConsultations.indexWhere(
      (c) => c.id?.toString() == consultationId && (c.newAnswers ?? 0) > 0,
    );
    if (i < 0) return;
    myConsultations = List.of(myConsultations)
      ..[i] = myConsultations[i].copyWith(newAnswers: 0);
    emit(ConsultationState.myConsultationsLoaded(myConsultations));
  }

  void updateConsultationIsOpen(String consultationId, bool isOpen) {
    myConsultations = _withOpen(myConsultations, consultationId, isOpen);
    receivedConsultations =
        _withOpen(receivedConsultations, consultationId, isOpen);
    emit(
      state.maybeMap(
        receivedConsultationsLoading: (_) =>
            ConsultationState.receivedConsultationsLoaded(
          List.of(receivedConsultations),
        ),
        receivedConsultationsLoaded: (_) =>
            ConsultationState.receivedConsultationsLoaded(
          List.of(receivedConsultations),
        ),
        orElse: () => ConsultationState.myConsultationsLoaded(
          List.of(myConsultations),
        ),
      ),
    );
  }

  List<GetCurrentDoctorConsultationModelResponse> _withOpen(
    List<GetCurrentDoctorConsultationModelResponse> list,
    String consultationId,
    bool isOpen,
  ) {
    return [
      for (final consultation in list)
        if (consultation.id?.toString() == consultationId)
          consultation.copyWith(isOpen: isOpen)
        else
          consultation
    ];
  }
}
