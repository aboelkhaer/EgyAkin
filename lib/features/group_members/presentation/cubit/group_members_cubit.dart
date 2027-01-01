
import 'package:egy_akin/features/group_members/data/models/get_post_likes_model_response.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_cubit.dart';
import 'package:get_it/get_it.dart';

import '../../../../exports.dart';

class GroupMembersCubit extends SafeCubit<GroupMembersState> {
  GroupMembersCubit(
      this._getGroupMembersUsecase,
      this._getPostLikesUsecase,
      this._removeMemberFromGroupUsecase,
      this._acceptOrDeclineMemberInGroupUsecase)
      : super(const GroupMembersState.initial());
  static GroupMembersCubit get(context) => BlocProvider.of(context);
  final GetGroupMembersUsecase _getGroupMembersUsecase;
  final GetPostLikesUsecase _getPostLikesUsecase;
  final RemoveMemberFromGroupUsecase _removeMemberFromGroupUsecase;
  final AcceptOrDeclineMemberInGroupUsecase
      _acceptOrDeclineMemberInGroupUsecase;

  ScrollController? scrollController;
  bool isLoadingMoreForScroll = false;
  bool isLastPage = false;
  int _currentPage = 1;

  getGroupMembers(String groupId) async {
    _currentPage = 1;
    isLastPage = false;
    isLoadingMoreForScroll = false;
    emit(const GroupMembersState.loading());
    final result = await _getGroupMembersUsecase.execute(
        GetGroupMembersUsecaseInput(
            groupId: groupId, pageNumber: _currentPage));

    result.fold((l) {
      emit(GroupMembersState.error(l.message));
    }, (r) async {
      emit(GroupMembersState.loaded(
        '',
        '',
        r,
        false,
        false,
        false,
        false,
        false,
        const GetPostLikesModelResponse(),
      ));
    });
  }

  getPostLikes(String postId) async {
    _currentPage = 1;
    emit(const GroupMembersState.loading());
    final result = await _getPostLikesUsecase.execute(
        GetPostLikesUsecaseInput(postId: postId, pageNumber: _currentPage));

    result.fold((l) {
      emit(GroupMembersState.error(l.message));
    }, (r) async {
      emit(GroupMembersState.loaded(
        '',
        '',
        const GetGroupMembersModelResponse(),
        false,
        false,
        false,
        false,
        false,
        r,
      ));
    });
  }

  void loadMoreMembers(String groupId) async {
    final page = ++_currentPage;

    // Show loading more state
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => GroupMembersState.loaded(
        '',
        '',
        value.response,
        true,
        value.isRemoveMemberFromGroupLoading,
        value.isRemoveMemberFromGroupLoaded,
        value.isAcceptLoading,
        value.isDeclineLoading,
        value.postLikesResponse,
      ),
    ));

    final result = await _getGroupMembersUsecase.execute(
      GetGroupMembersUsecaseInput(groupId: groupId, pageNumber: page),
    );
    // The list was read again from its start meanwhile.
    if (page != _currentPage || isClosed) return;
    isLoadingMoreForScroll = false;

    result.fold(
      (l) {
        _currentPage--;
        // The members already read stay. The next scroll asks again.
        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) => value.copyWith(
            snackBarMessage: l.message,
            dialogMessage: '',
            isSeeMore: false,
          ),
        ));
      },
      (loadMoreMembers) {
        final currentState = state;
        currentState.when(
          initial: () {},
          loading: () {},
          error: (_) {},
          loaded: (
            snackBarMessage,
            dialogMessage,
            response,
            isSeeMore,
            isRemoveMemberFromGroupLoading,
            isRemoveMemberFromGroupLoaded,
            isAcceptLoading,
            isDeclineLoading,
            postLikesResponse,
          ) {
            final oldMembers = response.data?.members;
            final newMembers = loadMoreMembers.data?.members;

            final mergedMembers = oldMembers?.copyWith(
              data: [...?oldMembers.data, ...?newMembers?.data],
              currentPage: newMembers?.currentPage ?? _currentPage,
              lastPage: newMembers?.lastPage ?? oldMembers.lastPage,
              nextPageUrl: newMembers?.nextPageUrl,
            );

            final updatedResponse = response.copyWith(
              data: response.data?.copyWith(
                members: mergedMembers,
              ),
            );

            isLastPage =
                _currentPage >= (mergedMembers?.lastPage ?? _currentPage);

            emit(
              GroupMembersState.loaded(
                '', // snackBarMessage
                '', // dialogMessage
                updatedResponse,
                false, // isSeeMore
                false, // isRemoveMemberFromGroupLoading
                false, // isRemoveMemberFromGroupLoaded
                false,
                false,
                const GetPostLikesModelResponse(),
              ),
            );
          },
        );
      },
    );
  }

  String doctorIdForLoading = '';
  void removeMemberFromGroup(String groupId, String doctorId) async {
    // Set loading state for removal
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => GroupMembersState.loaded(
        '',
        '',
        value.response,
        false,
        true,
        false,
        value.isAcceptLoading,
        value.isDeclineLoading,
        value.postLikesResponse,
      ),
    ));

    final result = await _removeMemberFromGroupUsecase.execute(
      RemoveMemberFromGroupUsecaseInput(
        groupId: groupId,
        doctorId: doctorId,
      ),
    );

    result.fold(
      (l) {
        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) => GroupMembersState.loaded(
            l.message,
            '',
            value.response,
            false,
            false,
            false,
            value.isAcceptLoading,
            value.isDeclineLoading,
            value.postLikesResponse,
          ),
        ));
      },
      (r) async {
        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) {
            final currentMembers = value.response.data?.members;

            // Filter out the removed member
            final updatedDoctors = currentMembers?.data
                ?.where((doctor) => doctor.id.toString() != doctorId)
                .toList();

            final previousTotal = currentMembers?.total ??
                currentMembers?.data?.length ??
                0;
            final nextTotal = updatedDoctors?.length ??
                (previousTotal > 0 ? previousTotal - 1 : 0);
            final previousTo = currentMembers?.to;
            final nextTo = previousTo == null
                ? null
                : (previousTo > 0 ? previousTo - 1 : 0);

            // Keep list + counters in sync for the bottom-sheet header/badge.
            final updatedMembers = currentMembers?.copyWith(
              data: updatedDoctors,
              total: nextTotal,
              to: nextTo,
            );

            // Update the full response
            final updatedResponse = value.response.copyWith(
              data: value.response.data?.copyWith(
                members: updatedMembers,
              ),
            );
            sl<GroupDetailsInCommunityCubit>().increaseOrDecreaseMembers(false);

            return GroupMembersState.loaded(
              (r.message?.trim().isNotEmpty ?? false)
                  ? r.message!.trim()
                  : 'Member removed',
              '', // dialogMessage
              updatedResponse,
              false,
              false,
              true, // isRemoveMemberFromGroupLoaded
              value.isAcceptLoading,
              value.isDeclineLoading,
              value.postLikesResponse,
            );
          },
        ));
      },
    );

    doctorIdForLoading = '';
  }

  String doctorIdForAcceptOrDeclineMember = '';
  acceptOrDeclineMemberInGroup({
    required String groupId,
    required int invitationId,
    required String status,
    required String doctorId,
  }) async {
    // First emit loading state
    emit(state.maybeMap(
      orElse: () => state,
      loaded: (value) => GroupMembersState.loaded(
        '',
        '',
        value.response,
        value.isSeeMore,
        value.isRemoveMemberFromGroupLoading,
        value.isRemoveMemberFromGroupLoaded,
        status == AcceptOrDeclineMemberInGroup.accepted.name,
        status == AcceptOrDeclineMemberInGroup.declined.name,
        value.postLikesResponse,
      ),
    ));

    doctorIdForAcceptOrDeclineMember = doctorId;

    final result = await _acceptOrDeclineMemberInGroupUsecase.execute(
      AcceptOrDeclineMemberInGroupUsecaseInput(
          groupId: groupId, status: status, invitationId: invitationId),
    );

    result.fold(
      (failure) {
        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) => GroupMembersState.loaded(
            failure.message,
            '',
            value.response,
            value.isSeeMore,
            value.isRemoveMemberFromGroupLoading,
            value.isRemoveMemberFromGroupLoaded,
            false,
            false,
            value.postLikesResponse,
          ),
        ));
      },
      (success) async {
        // Update the state by moving the doctor between lists
        emit(state.maybeMap(
          orElse: () => state,
          loaded: (value) {
            // Find the doctor in pending invitations
            final pendingDoctor = value.response.data?.pendingInvitations
                ?.where((doc) => doc.id.toString() == doctorId)
                .firstOrNull;

            // Already answered, by a second press or a reload.
            if (pendingDoctor == null) {
              return GroupMembersState.loaded(
                success.message.toString(),
                '',
                value.response,
                value.isSeeMore,
                value.isRemoveMemberFromGroupLoading,
                value.isRemoveMemberFromGroupLoaded,
                false,
                false,
                value.postLikesResponse,
              );
            }

            // Create updated lists
            final updatedPending = List<DoctorModel>.from(
                value.response.data?.pendingInvitations ?? [])
              ..removeWhere((doc) => doc.id.toString() == doctorId);

            final updatedMembers = List<DoctorModel>.from(
                value.response.data?.members?.data ?? []);

            if (status == AcceptOrDeclineMemberInGroup.accepted.name) {
              updatedMembers.add(pendingDoctor);
              sl<GroupDetailsInCommunityCubit>()
                  .increaseOrDecreaseMembers(true);
              // Notify invitee devices so the social group chat appears in Chats.
              final gid = int.tryParse(groupId);
              if (gid != null &&
                  gid > 0 &&
                  GetIt.I.isRegistered<InboxCubit>()) {
                GetIt.I<InboxCubit>().notifySocialGroupJoined(groupId: gid);
              }
            }

            // Create updated response
            final updatedResponse = value.response.copyWith(
              data: value.response.data?.copyWith(
                members: value.response.data?.members?.copyWith(
                  data: updatedMembers,
                ),
                pendingInvitations: updatedPending,
              ),
            );

            // Check if no pending invitations left
            if (updatedPending.isEmpty) {
              // Call the function to update hasPendingInvitations flag
              sl<GroupDetailsInCommunityCubit>().changeIsHasInvitationsValue();
            }

            return GroupMembersState.loaded(
              success.message.toString(),
              '',
              updatedResponse,
              value.isSeeMore,
              value.isRemoveMemberFromGroupLoading,
              value.isRemoveMemberFromGroupLoaded,
              false,
              false,
              value.postLikesResponse,
            );
          },
        ));
      },
    );

    doctorIdForAcceptOrDeclineMember = '';
  }
}
