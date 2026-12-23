import 'package:egy_akin/app/shared/functions/animate_to_bottom_of_screen.dart';
import '../../../../exports.dart';

/// The comment is on the server, but the list could not be read again.
const commentSentNotShownMessage =
    'Your comment was sent. Open the discussion again to see it.';

class PatientCommentsCubit extends SafeCubit<PatientCommentsState> {
  PatientCommentsCubit(this._getPatientCommentsUsecase,
      this._addPatientCommentsUsecase, this._deletePatientCommentsUsecase)
      : super(const PatientCommentsState.initial());
  final GetPatientCommentsUsecase _getPatientCommentsUsecase;
  final AddPatientCommentsUsecase _addPatientCommentsUsecase;
  final DeletePatientCommentsUsecase _deletePatientCommentsUsecase;
  static PatientCommentsCubit get(context) => BlocProvider.of(context);
  String newComment = '';
  ScrollController patientCommentsScrollController = ScrollController();

  getPatientComments(String patientId) async {
    emit(const PatientCommentsState.loading());
    final result = await _getPatientCommentsUsecase.execute(patientId);

    result.fold(
      (l) {
        emit(PatientCommentsState.error(l.message));
      },
      (response) async {
        emit(PatientCommentsState.loaded(response.data!, '', false, false, ''));
      },
    );
  }

  addPatientComments({required String patientId}) async {
    final previousComments = state.maybeWhen(
      loaded: (comments, _, __, ___, ____) => comments,
      orElse: () => <CommentModel>[],
    );
    final previousDraft = newComment;

    emit(PatientCommentsState.loaded(
      previousComments,
      previousDraft,
      true,
      false,
      '',
    ));

    final result = await _addPatientCommentsUsecase.execute(
        AddCommentUseCaseInput(patientId: patientId, content: newComment));

    result.fold(
      (l) {
        // Not sent: the discussion and the typed comment stay.
        emit(PatientCommentsState.loaded(
          previousComments,
          newComment,
          false,
          false,
          l.message,
        ));
      },
      (result) async {
        newComment = '';
        final getCommentsResult =
            await _getPatientCommentsUsecase.execute(patientId);
        getCommentsResult.fold(
          (l) {
            emit(PatientCommentsState.loaded(
              previousComments,
              '',
              false,
              false,
              commentSentNotShownMessage,
            ));
          },
          (r) async {
            emit(PatientCommentsState.loaded(r.data!, '', false, false, ''));
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (patientCommentsScrollController.hasClients &&
                  patientCommentsScrollController.positions.length == 1) {
                animateToBottomOfScreen(patientCommentsScrollController);
              }
            });
          },
        );
      },
    );
  }

  newCommentValueChanged(String newCommentValue) {
    emit(
      state.maybeMap(
        orElse: () => state,
        loaded: (value) => PatientCommentsState.loaded(
            value.comments, newCommentValue, false, false, ''),
      ),
    );
  }

  /// Says why nothing changed; the list and the typed comment stay.
  void _emitMessage(String message) => emit(
        state.maybeMap(
          orElse: () => state,
          loaded: (value) => value.copyWith(message: message),
        ),
      );

  void deletePatientComment(String commentId) async {
    // The same reason twice must be said twice.
    _emitMessage('');
    final result = await _deletePatientCommentsUsecase.execute(commentId);

    result.fold(
      (l) => _emitMessage(l.message),
      (result) async {
        state.maybeMap(
          loaded: (value) {
            final updatedComments = value.comments
                .where((comment) => comment.id.toString() != commentId)
                .toList();
            emit(PatientCommentsState.loaded(
                updatedComments, value.newComment, value.isLoading, false, ''));
          },
          orElse: () => state,
        );
      },
    );
  }
}
