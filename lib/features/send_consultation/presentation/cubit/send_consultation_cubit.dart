import 'package:egy_akin/features/community/data/community_api.dart';
import 'package:egy_akin/features/send_consultation/data/models/get_members_for_consultation_model_response.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/add_doctors_for_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/get_members_for_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/invite_external_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/domain/usecases/remove_member_from_consultation_usecase.dart';
import 'package:egy_akin/features/send_consultation/presentation/cubit/send_consultation_state.dart';

import '../../../../exports.dart';
import 'package:egy_akin/features/send_consultation/presentation/widgets/invite_external_doctor_dialog.dart';

class SendConsultationCubit extends SafeCubit<SendConsultationState> {
  SendConsultationCubit(
      this._getConsultationSearchUsecase,
      this._sendConsultationUsecase,
      this._sendGroupInvitationUsecase,
      this._getMembersForConsultationUsecase,
      this._removeMemberFromConsultationUsecase,
      this._addDoctorsForConsultationUsecase,
      this._inviteExternalConsultationUsecase)
      : super(const SendConsultationState.initial());
  final GetConsultationSearchUsecase _getConsultationSearchUsecase;
  final SendConsultationUsecase _sendConsultationUsecase;
  final SendGroupInvitationUsecase _sendGroupInvitationUsecase;
  final GetMembersForConsultationUsecase _getMembersForConsultationUsecase;
  final RemoveMemberFromConsultationUsecase
      _removeMemberFromConsultationUsecase;
  final AddDoctorsForConsultationUsecase _addDoctorsForConsultationUsecase;
  final InviteExternalConsultationUsecase _inviteExternalConsultationUsecase;
  static SendConsultationCubit get(context) => BlocProvider.of(context);
  TextEditingController searchController = TextEditingController();
  final List<DoctorModelInConsultationModelResponse> doctorsChecked = [];
  /// Email invites staged while creating a consultation (no id yet).
  final List<PendingExternalInvite> pendingExternalInvites = [];

  /// The question or note typed for the doctors. It stays until it is sent, so
  /// closing the box or a failed send never loses it.
  String consultMessage = '';

  /// The consultation that [sendConsultation] just made, for the screen to
  /// open.
  String? createdConsultationId;
  ScrollController horizontalScrollController = ScrollController();
  bool isDoctorChecked(DoctorModelInConsultationModelResponse doctor) {
    return doctorsChecked.any((d) => d.id == doctor.id);
  }

  int get totalInviteCount =>
      doctorsChecked.length + pendingExternalInvites.length;

  int _searchRun = 0;

  void clearInputFields() {
    _searchRun++;
    searchController.clear();
    consultMessage = '';
  }

  bool queuePendingExternalInvite({
    required String email,
    String? inviteMessage,
  }) {
    final normalized = email.trim().toLowerCase();
    if (pendingExternalInvites
        .any((e) => e.email.toLowerCase() == normalized)) {
      return false;
    }
    pendingExternalInvites.add(
      PendingExternalInvite(email: email.trim(), inviteMessage: inviteMessage),
    );
    _searchRun++;
    searchController.clear();
    counterChanges += 1;
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => SendConsultationState.loaded(
        false,
        false,
        '',
        value.response?.copyWith(data: []),
        counterChanges,
        false,
        false,
        value.membersForConsultation,
        false,
        false,
      ),
    ));
    return true;
  }

  void removePendingExternalInvite(String email) {
    pendingExternalInvites.removeWhere(
      (e) => e.email.toLowerCase() == email.trim().toLowerCase(),
    );
    updateScreen();
  }

  /// Doctors asked before, then those of the same hospital: what the page
  /// shows before a name is typed.
  List<DoctorModelInConsultationModelResponse> colleagues = const [];

  Future<void> loadColleagues({String? aboutPatientId}) async {
    if (!sl.isRegistered<CommunityApi>()) return;
    try {
      colleagues = await sl<CommunityApi>().colleagues(
        aboutPatientId: aboutPatientId,
      );
    } catch (_) {
      // Searching by name still works.
      return;
    }
    if (!isClosed && colleagues.isNotEmpty) updateScreen();
  }

  int counterChanges = 0;
  updateScreen() {
    counterChanges += 1;
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => SendConsultationState.loaded(
        value.isSearching,
        value.isSearched,
        '',
        value.response,
        counterChanges,
        false,
        false,
        value.membersForConsultation,
        false,
        false,
      ),
    ));
  }

  /// [groupId] is passed while inviting into a group; leave it null for
  /// consultation search. [aboutPatientId] marks the doctors who already have
  /// an open consultation about that patient.
  getConsultationSearch({String? groupId, String? aboutPatientId}) async {
    // Only the answer of the newest search is shown.
    final run = ++_searchRun;
    if (searchController.text.trim().isNotEmpty) {
      emit(state.maybeMap(
        orElse: () => state,
        loaded: (value) => SendConsultationState.loaded(
          true,
          false,
          '',
          null,
          counterChanges,
          false,
          false,
          value.membersForConsultation,
          false,
          false,
        ),
      ));

      final result = await _getConsultationSearchUsecase.execute(
        GetConsultationSearchUsecaseInput(
          searchContent: searchController.text,
          groupId: groupId,
          aboutPatientId: aboutPatientId,
        ),
      );
      if (isClosed || run != _searchRun) return;
      // searchController.clear();
      result.fold(
        (l) {
          emit(state.maybeMap(
            orElse: () => state,
            loaded: (value) => SendConsultationState.loaded(
              false,
              false,
              l.message,
              null,
              counterChanges,
              false,
              false,
              value.membersForConsultation,
              false,
              false,
            ),
          ));
        },
        (r) {
          emit(state.maybeMap(
            orElse: () => state,
            loaded: (value) => SendConsultationState.loaded(
              false,
              true,
              '',
              r,
              counterChanges,
              false,
              false,
              value.membersForConsultation,
              false,
              false,
            ),
          ));
        },
      );
    }
  }

  sendConsultation(String patientId) async {
    final question = consultMessage;
    createdConsultationId = null;
    List<String> doctorsIDS =
        doctorsChecked.map((doctor) => doctor.id.toString()).toList();
    final stagedInvites = List<PendingExternalInvite>.from(
      pendingExternalInvites,
    );

    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => SendConsultationState.loaded(
        value.isSearching,
        value.isSearched,
        '',
        value.response,
        value.counterChanges,
        true,
        false,
        null,
        false,
        false,
      ),
    ));
    final result = await _sendConsultationUsecase.execute(
      SendConsultationUsecaseInput(
        patientId: patientId,
        message: consultMessage,
        doctorsIDS: doctorsIDS,
      ),
    );

    await result.fold<Future<void>>(
      (l) async {
        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) => SendConsultationState.loaded(
            value.isSearching,
            value.isSearched,
            l.message,
            value.response,
            value.counterChanges,
            false,
            false,
            null,
            false,
            false,
          ),
        ));
      },
      (r) async {
        doctorsChecked.clear();
        pendingExternalInvites.clear();
        clearInputFields();

        var successMessage = r.message?.toString().isNotEmpty == true
            ? r.message!
            : AppStrings.invitationSentSuccessfully;

        final consultationId = r.resolvedConsultationId;
        createdConsultationId = consultationId;
        if (stagedInvites.isNotEmpty) {
          if (consultationId == null || consultationId.isEmpty) {
            successMessage = AppStrings.emailInvitesCouldNotAutoSend;
          } else {
            final failed = await _flushPendingExternalInvites(
              consultationId: consultationId,
              invites: stagedInvites,
              note: question,
            );
            if (failed.isNotEmpty) {
              successMessage = _notInvitedMessage(
                AppStrings.consultationSentInvitesFailed,
                failed,
              );
            }
          }
        }

        emit(
          state.maybeMap(
            orElse: () => state,
            loaded: (value) => SendConsultationState.loaded(
              false,
              false,
              successMessage,
              value.response?.copyWith(data: []),
              value.counterChanges,
              false,
              true,
              null,
              false,
              false,
            ),
          ),
        );
      },
    );
  }

  /// [text] with the e-mails that were not invited and why (the first
  /// reason; it is nearly always the same one).
  String _notInvitedMessage(
    String text,
    List<({PendingExternalInvite invite, Failure failure})> failed,
  ) {
    final words = LocalizationService.instance;
    return words
        .translate(text)
        .replaceAll('{emails}', failed.map((f) => f.invite.email).join(', '))
        .replaceAll(
          '{reason}',
          words.translate(_friendlyInviteError(failed.first.failure)),
        );
  }

  /// Returns the invites that did not reach their doctor. [note] goes in each
  /// e-mail; [noteIsIn] when the consultation has it already.
  Future<List<({PendingExternalInvite invite, Failure failure})>>
      _flushPendingExternalInvites({
    required String consultationId,
    required List<PendingExternalInvite> invites,
    required String note,
    bool noteIsIn = true,
  }) async {
    final failed = <({PendingExternalInvite invite, Failure failure})>[];
    for (final invite in invites) {
      final result = await _inviteExternalConsultationUsecase.execute(
        InviteExternalConsultationUsecaseInput(
          consultationId: consultationId,
          email: invite.email,
          inviteMessage: invite.inviteMessage ?? note,
        ),
      );

      await result.fold<Future<void>>(
        (l) async {
          final existingUserId = _existingUserIdFromFailure(l);
          if (l.code == 409 && existingUserId != null) {
            // The others already have the question or the note.
            final added = await _addDoctorsForConsultationUsecase.execute(
              AddDoctorsForConsultationUsecaseInput(
                consultationId: consultationId,
                message: noteIsIn ? '' : note,
                doctorsIDS: [existingUserId.toString()],
              ),
            );
            added.fold(
              (l) => failed.add((invite: invite, failure: l)),
              (_) => noteIsIn = true,
            );
            return;
          }
          failed.add((invite: invite, failure: l));
        },
        (_) async => noteIsIn = true,
      );
    }
    return failed;
  }

  sendGroupInvitation(String groupId) async {
    List<String> doctorsIDS =
        doctorsChecked.map((doctor) => doctor.id.toString()).toList();

    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => SendConsultationState.loaded(
        value.isSearching,
        value.isSearched,
        '',
        value.response,
        value.counterChanges,
        true,
        false,
        null,
        false,
        false,
      ),
    ));
    final result = await _sendGroupInvitationUsecase.execute(
      SendGroupInvitationUsecaseInput(
        groupId: groupId,
        message: consultMessage,
        doctorsIDS: doctorsIDS,
      ),
    );

    result.fold(
      (l) {
        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) => SendConsultationState.loaded(
            value.isSearching,
            value.isSearched,
            l.message,
            value.response,
            value.counterChanges,
            false,
            false,
            null,
            false,
            false,
          ),
        ));
      },
      (r) {
        doctorsChecked.clear();
        _searchRun++;
        searchController.clear();
        consultMessage = '';

        emit(
          state.maybeMap(
            orElse: () => state,
            loaded: (value) => SendConsultationState.loaded(
              false,
              false,
              r.message.toString(),
              value.response?.copyWith(data: []),
              value.counterChanges,
              false,
              true,
              null,
              false,
              false,
            ),
          ),
        );
      },
    );
  }

  emitLoadedIfNotForMembers() {
    emit(const SendConsultationState.loaded(
      false,
      false,
      '',
      null,
      0,
      false,
      false,
      null,
      false,
      false,
    ));
  }

  getMembersForConsultation(String consultationId) async {
    emit(const SendConsultationState.loading());
    final result =
        await _getMembersForConsultationUsecase.execute(consultationId);
    result.fold(
      (l) {
        emit(SendConsultationState.error(l.message));
      },
      (r) {
        emit(
          SendConsultationState.loaded(
            false,
            false,
            '',
            const GetConsultationSearchModelResponse(),
            counterChanges,
            false,
            false,
            r,
            false,
            false,
          ),
        );
      },
    );
  }

  /// Members whose removal is still on its way to the server.
  final Set<int> _removing = {};

  Future<void> removeMemberFromConsultation(
      String consultationId, String doctorId) async {
    final id = int.parse(doctorId);
    final before = _members;
    _removing.add(id);
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => SendConsultationState.loaded(
        value.isSearching,
        value.isSearched,
        '',
        value.response,
        counterChanges,
        false,
        false,
        value.membersForConsultation?.copyWith(
            data: value.membersForConsultation?.data
                ?.where((element) => element.id != id)
                .toList()),
        false,
        false,
      ),
    ));
    final result = await _removeMemberFromConsultationUsecase.execute(
        RemoveMemberFromConsultationUsecaseInput(
            consultationId: consultationId, doctorId: doctorId));
    final failure = result.fold((l) => l, (r) => null);
    if (failure == null) {
      _removing.remove(id);
      return;
    }
    // The server decides who is still a member: the answer to a removal that
    // worked may have been lost. Without it, the doctor is put back.
    final reread = await _getMembersForConsultationUsecase
        .execute(consultationId);
    _removing.remove(id);
    final onServer = reread.fold((l) => null, (r) => r.data);
    final members = onServer == null
        ? _withMemberBack(before, id)
        : before?.copyWith(data: [
            for (final member in onServer)
              if (!_removing.contains(member.id)) member,
          ]);
    final isStillMember =
        members?.data?.any((member) => member.id == id) ?? true;
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => SendConsultationState.loaded(
        value.isSearching,
        value.isSearched,
        isStillMember ? failure.message : '',
        value.response,
        value.counterChanges,
        false,
        false,
        members,
        false,
        false,
      ),
    ));
  }

  GetMembersForConsultationModelResponse? get _members => state.maybeMap(
        loaded: (value) => value.membersForConsultation,
        orElse: () => null,
      );

  /// The members on screen now, with [doctorId] at the place it had [before].
  GetMembersForConsultationModelResponse? _withMemberBack(
      GetMembersForConsultationModelResponse? before, int doctorId) {
    final shown = _members?.data ?? const [];
    final kept = {doctorId, for (final member in shown) member.id};
    return before?.copyWith(data: [
      for (final member in before.data ?? const [])
        if (kept.contains(member.id)) member,
    ]);
  }

  addDoctorsForConsultation(
      String consultationId, List<String> doctorsIDS) async {
    final note = consultMessage;
    final stagedInvites = List<PendingExternalInvite>.from(
      pendingExternalInvites,
    );

    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => SendConsultationState.loaded(
        value.isSearching,
        value.isSearched,
        '',
        value.response,
        value.counterChanges,
        true,
        false,
        value.membersForConsultation,
        false,
        false,
      ),
    ));

    if (doctorsIDS.isNotEmpty) {
      final result = await _addDoctorsForConsultationUsecase.execute(
        AddDoctorsForConsultationUsecaseInput(
          consultationId: consultationId,
          message: consultMessage,
          doctorsIDS: doctorsIDS,
        ),
      );

      final failed = await result.fold<Future<bool>>(
        (l) async {
          emit(state.maybeMap(
            orElse: () => state,
            loaded: (value) => SendConsultationState.loaded(
              value.isSearching,
              value.isSearched,
              l.message,
              value.response,
              value.counterChanges,
              false,
              false,
              value.membersForConsultation,
              false,
              false,
            ),
          ));
          return true;
        },
        (_) async => false,
      );
      if (failed) return;
    }

    doctorsChecked.clear();
    pendingExternalInvites.clear();
    clearInputFields();

    final failed = await _flushPendingExternalInvites(
      consultationId: consultationId,
      invites: stagedInvites,
      note: note,
      noteIsIn: doctorsIDS.isNotEmpty,
    );
    // Still in the list with the note, so the doctor can send them again.
    pendingExternalInvites.addAll(failed.map((f) => f.invite));
    if (failed.isNotEmpty) consultMessage = note;

    // Refresh the members list to show the updated consultation members
    await getMembersForConsultation(consultationId);
    if (failed.isEmpty || isClosed) return;
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => value.copyWith(
        message: _notInvitedMessage(AppStrings.emailInvitesFailed, failed),
      ),
    ));
  }

  /// Invite a doctor by email. On 409 with `existing_user_id`, falls back to
  /// [addDoctorsForConsultation] so registered doctors join normally.
  Future<void> inviteExternalDoctor({
    required String consultationId,
    required String email,
    String? inviteMessage,
  }) async {
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => SendConsultationState.loaded(
        value.isSearching,
        value.isSearched,
        '',
        value.response,
        value.counterChanges,
        true,
        false,
        value.membersForConsultation,
        false,
        false,
      ),
    ));

    final result = await _inviteExternalConsultationUsecase.execute(
      InviteExternalConsultationUsecaseInput(
        consultationId: consultationId,
        email: email,
        inviteMessage: inviteMessage,
      ),
    );

    await result.fold<Future<void>>(
      (l) async {
        final existingUserId = _existingUserIdFromFailure(l);
        if (l.code == 409 && existingUserId != null) {
          await addDoctorsForConsultation(
            consultationId,
            [existingUserId.toString()],
          );
          return;
        }

        final friendly = _friendlyInviteError(l);
        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) => SendConsultationState.loaded(
            value.isSearching,
            value.isSearched,
            friendly,
            value.response,
            value.counterChanges,
            false,
            false,
            value.membersForConsultation,
            false,
            false,
          ),
        ));
      },
      (r) async {
        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) => SendConsultationState.loaded(
            value.isSearching,
            value.isSearched,
            r.message?.toString().isNotEmpty == true
                ? r.message!
                : AppStrings.invitationSentSuccessfully,
            value.response,
            value.counterChanges,
            false,
            true,
            value.membersForConsultation,
            false,
            false,
          ),
        ));
      },
    );
  }

  int? _existingUserIdFromFailure(Failure failure) {
    final data = failure.data;
    if (data == null) return null;
    final nested = data['data'];
    if (nested is Map) {
      final id = nested['existing_user_id'];
      if (id is int) return id;
      return int.tryParse(id?.toString() ?? '');
    }
    final id = data['existing_user_id'];
    if (id is int) return id;
    return int.tryParse(id?.toString() ?? '');
  }

  String _friendlyInviteError(Failure failure) {
    final key = failure.message;
    switch (key) {
      case 'cannot_invite_closed_consultation':
        return AppStrings.cannotInviteClosedConsultation;
      case 'invite_daily_limit_reached':
        return AppStrings.inviteDailyLimitReached;
      case 'invite_email_failed':
        return AppStrings.inviteEmailFailed;
      case 'invite_already_accepted':
        return AppStrings.inviteAlreadyAccepted;
      default:
        return key.isNotEmpty ? key : AppStrings.defaultError;
    }
  }
}
