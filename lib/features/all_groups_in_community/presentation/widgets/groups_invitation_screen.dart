import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/all_groups_in_community/presentation/cubit/groups_invitations_cubit/groups_invitations_state.dart';
import 'package:egy_akin/features/all_groups_in_community/presentation/widgets/groups_list_card.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../../exports.dart';

class GroupsInvitationScreen extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;
  const GroupsInvitationScreen({
    super.key,
    required this.currentDoctorModel,
    required this.homeDataModel,
  });

  @override
  State<GroupsInvitationScreen> createState() => _GroupsInvitationScreenState();
}

class _GroupsInvitationScreenState extends State<GroupsInvitationScreen> {
  static const _accents = <Color>[
    Color(0xFF2E8F5A),
    Color(0xFFC96A12),
    Color(0xFFD2566A),
    Color(0xFF3B78E0),
    Color(0xFFD23A4E),
    Color(0xFFD2566A),
  ];

  @override
  void initState() {
    if (context.read<GroupsInvitationsCubit>().callGroupsInvitations == 0) {
      context.read<GroupsInvitationsCubit>().getGroupsInvitations(
            widget.currentDoctorModel.id.toString(),
          );
      context.read<GroupsInvitationsCubit>().callGroupsInvitations++;
    }
    super.initState();
  }

  void _openGroup(GroupModel group) {
    if (group.id == null) return;
    navigatorKey.currentState?.pushNamed(
      AppRoutes.groupDetailsInCommunity,
      arguments: AppRoutesArgs.groupDetailsInCommunityRouteArgs(
        currentDoctorModel: widget.currentDoctorModel,
        homeDataModel: widget.homeDataModel,
        groupId: group.id.toString(),
      ),
    );
  }

  bool _canJoin(GroupModel group) {
    final status = group.userStatus;
    return status != GroupInviteStatus.invited.name &&
        status != GroupInviteStatus.joined.name &&
        status != GroupInviteStatus.accepted.name &&
        status != GroupInviteStatus.pending.name;
  }

  Widget _inviteActions({
    required GroupModel group,
    required GroupsInvitationsCubit cubit,
    required bool isDark,
    required Color primary,
    required bool isAcceptLoading,
    required bool isDeclineLoading,
  }) {
    final invited = group.userStatus == GroupInviteStatus.invited.name;
    final isThisGroup =
        group.id.toString() == cubit.groupIdForAcceptOrDeclineMember;

    if (invited) {
      return Wrap(
        spacing: 8,
        runSpacing: 6,
        children: [
          AppButton(
            key: ValueKey('invitation-accepted-${group.id}'),
            label: context.tr(AppStrings.acceptLabel),
            icon: Icons.check_rounded,
            size: AppButtonSize.small,
            isLoading: isAcceptLoading && isThisGroup,
            onPressed: () => cubit.acceptOrDeclineMemberInGroup(
              groupId: group.id.toString(),
              invitationId: group.invitationId ?? 0,
              status: AcceptOrDeclineMemberInGroup.accepted.name,
            ),
          ),
          AppButton.secondary(
            key: ValueKey('invitation-declined-${group.id}'),
            label: context.tr(AppStrings.decline),
            icon: Icons.close_rounded,
            size: AppButtonSize.small,
            isLoading: isDeclineLoading && isThisGroup,
            onPressed: () => cubit.acceptOrDeclineMemberInGroup(
              groupId: group.id.toString(),
              invitationId: group.invitationId ?? 0,
              status: AcceptOrDeclineMemberInGroup.declined.name,
            ),
          ),
        ],
      );
    }

    return GroupsJoinChip(
      isDark: isDark,
      primary: primary,
      label: translateGroupStatus(
        group.userStatus.toString(),
        context,
        private: group.privacy == GroupStatus.private.name,
      ),
      enabled: _canJoin(group),
      onTap: () => cubit.joinGroup(group.id.toString()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = GroupsInvitationsCubit.get(context);
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final primary = HomeDashboardColors.primary(isDark);

        return RefreshIndicator(
          color: primary,
          onRefresh: () => cubit
              .getGroupsInvitations(widget.currentDoctorModel.id.toString()),
          child: BlocBuilder<GroupsInvitationsCubit, GroupsInvitationsState>(
            builder: (context, state) {
              return state.maybeWhen(
                orElse: () => GroupsListLoading(isDark: isDark),
                error: (message) => LoadErrorView(
                  message: message,
                  onRetry: () => cubit.getGroupsInvitations(
                      widget.currentDoctorModel.id.toString(),
                    ),
                ),
                loaded: (
                  response,
                  snackBarMessage,
                  dialogMessage,
                  isSeeMore,
                  isAcceptLoading,
                  isDeclineLoading,
                ) {
                  final groups = response.data?.data ?? [];
                  if (groups.isEmpty) {
                    return ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(height: 80.h),
                        DashboardEmptyState(
                          isDark: isDark,
                          icon: Icons.mail_outline_rounded,
                          title: context.tr(AppStrings.noInvitations),
                          subtitle: context.tr(
                              AppStrings.whenSomeoneInvitesYouToGroup),
                          hint: context.tr(AppStrings.pullToRefresh),
                          hintIcon: Icons.sync_rounded,
                        ),
                      ],
                    );
                  }

                  return ListView.separated(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                    itemCount: groups.length,
                    separatorBuilder: (_, __) => SizedBox(height: 10.h),
                    itemBuilder: (context, index) {
                      final group = groups[index];
                      final invited =
                          group.userStatus == GroupInviteStatus.invited.name;
                      final actions = _inviteActions(
                        group: group,
                        cubit: cubit,
                        isDark: isDark,
                        primary: primary,
                        isAcceptLoading: isAcceptLoading,
                        isDeclineLoading: isDeclineLoading,
                      );
                      return FadeInUp(
                        from: 10,
                        duration: const Duration(milliseconds: 380),
                        delay: Duration(
                          milliseconds: (index.clamp(0, 8) * 40),
                        ),
                        child: GroupsListCard(
                          group: group,
                          isDark: isDark,
                          primary: primary,
                          accent: _accents[
                              (group.id ?? 0).abs() % _accents.length],
                          onTap: () => _openGroup(group),
                          note: group.invitedBy == null
                              ? null
                              : context
                                  .tr('{name} invited you')
                                  .replaceAll(
                                    '{name}',
                                    doctorDisplayName(group.invitedBy),
                                  ),
                          trailing: invited ? null : actions,
                          actions: invited
                              ? Padding(
                                  padding: EdgeInsets.only(top: 8.h),
                                  child: actions,
                                )
                              : null,
                        ),
                      );
                    },
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
