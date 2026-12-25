import 'package:egy_akin/features/consultation_details/domain/usecases/lock_or_unlock_consultation_usecase.dart';
import 'package:egy_akin/features/consultation_details/presentation/cubit/consultation_details_state.dart';

import '../../../../exports.dart';

void _syncConsultationOpen(String consultationId, bool isOpen) {
  if (!sl.isRegistered<ConsultationCubit>()) return;
  final cubit = resolveConsultationCubit();
  if (cubit.isClosed) return;
  cubit.updateConsultationIsOpen(consultationId, isOpen);
}

class ConsultationDetailsCubit extends SafeCubit<ConsultationDetailsState> {
  ConsultationDetailsCubit(this._getConsultationDetailsUsecase,
      this._addConsultationReplyUsecase, this._lockOrUnlockConsultationUsecase)
      : super(const ConsultationDetailsState.initial());
  final GetConsultationDetailsUsecase _getConsultationDetailsUsecase;
  final AddConsultationReplyUsecase _addConsultationReplyUsecase;
  final LockOrUnlockConsultationUsecase _lockOrUnlockConsultationUsecase;
  static ConsultationDetailsCubit get(context) => BlocProvider.of(context);
  String newConsultation = '';

  /// The consultation was deleted, or this doctor was taken off it.
  bool refused = false;

  /// The reply that is not in yet and the id it goes with. A second try with
  /// the same text keeps the id, so a reply whose answer was lost on the way
  /// is not posted twice.
  String? _unsentReply;
  String? _unsentReplyId;

  getConsultationDetails(String consultationId) async {
    emit(const ConsultationDetailsState.loading());

    final result = await _getConsultationDetailsUsecase.execute(consultationId);
    result.fold(
      (l) {
        // Trying again helps only where the consultation is still there.
        refused = l.code == 403 || l.code == 404;
        emit(ConsultationDetailsState.error(l.message));
      },
      (r) async {
        // Determine initial lock status based on isOpen field
        bool initialIsLocked = !(r.isOpen ?? true); // Default to unlocked if isOpen is null
        emit(ConsultationDetailsState.loaded(
            r, '', false, false, '', false, initialIsLocked));
      },
    );
  }

  newConsultationValueChanged(String newConsultationValue) {
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => ConsultationDetailsState.loaded(
            value.consultDetails,
            newConsultationValue,
            value.isSendingConsultation,
            value.isSendedConsultation,
            '',
            value.isLocking,
            value.isLocked),
      ),
    );
  }

  addConsultationReply(
      {required String consultationId, required String reply}) async {
    if (_unsentReply != reply) {
      _unsentReply = reply;
      _unsentReplyId = 'reply_${DateTime.now().microsecondsSinceEpoch}';
    }
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => ConsultationDetailsState.loaded(
            value.consultDetails,
            value.newCommentValue,
            true,
            false,
            '',
            value.isLocking,
            value.isLocked),
      ),
    );

    final result = await _addConsultationReplyUsecase.execute(
        AddConsultationReplyUsecaseInput(
            consultationId: consultationId,
            reply: reply,
            clientId: _unsentReplyId));
    result.fold(
      (l) {
        emit(
          state.maybeMap(
            orElse: () => state,
            loaded: (value) => ConsultationDetailsState.loaded(
                value.consultDetails,
                value.newCommentValue,
                false,
                false,
                l.message,
                value.isLocking,
                value.isLocked),
          ),
        );
      },
      (r) async {
        _unsentReply = null;
        // The consultation no longer waits on Home.
        if (sl.isRegistered<HomeCubit>()) {
          unawaited(sl<HomeCubit>().getHome(showLoading: false));
        }
        emit(
          state.maybeMap(
            orElse: () => state,
            loaded: (value) => ConsultationDetailsState.loaded(
                value.consultDetails,
                value.newCommentValue,
                false,
                true,
                r.message.toString(),
                value.isLocking,
                value.isLocked),
          ),
        );
      },
    );
  }

  lockOrUnlockConsultation(String consultationId, bool isOpen) async {
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => ConsultationDetailsState.loaded(
        value.consultDetails,
        value.newCommentValue,
        value.isSendingConsultation,
        value.isSendedConsultation,
        '',
        true,
        value.isLocked,
      ),
    ));
    final result = await _lockOrUnlockConsultationUsecase.execute(
      LockOrUnlockConsultationUsecaseInput(
        consultationId: consultationId,
        isOpen: isOpen,
      ),
    );
    result.fold(
      (l) {
        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) => ConsultationDetailsState.loaded(
            value.consultDetails,
            value.newCommentValue,
            value.isSendingConsultation,
            value.isSendedConsultation,
            l.message,
            false,
            value.isLocked,
          ),
        ));
      },
      (r) {
        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) => ConsultationDetailsState.loaded(
            value.consultDetails.copyWith(isOpen: isOpen),
            value.newCommentValue,
            value.isSendingConsultation,
            value.isSendedConsultation,
            isOpen
                ? AppStrings.consultationUnlocked
                : AppStrings.consultationLocked,
            false,
            !isOpen,
          ),
        ));
        _syncConsultationOpen(consultationId, isOpen);
      },
    );
  }
}
