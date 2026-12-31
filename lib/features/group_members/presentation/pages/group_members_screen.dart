import 'package:egy_akin/app/shared/widgets/sheet_scroll_controller.dart';
import 'package:egy_akin/app/shared/functions/count_line.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:egy_akin/features/v4_patient_file/presentation/widgets/patient_panel_parts.dart'
    show PatientPanel, panelGlass;

import '../../../../exports.dart';
import '../widgets/desktop/desktop_group_members.dart';
import '../widgets/invited_doctors.dart';

class GroupMembersScreen extends StatefulWidget {
  final String groupId;
  final String postId;
  final String ownerId;
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;
  final bool isPostLikes;

  const GroupMembersScreen({
    super.key,
    required this.groupId,
    required this.currentDoctorModel,
    required this.homeDataModel,
    required this.postId,
    this.isPostLikes = false,
    required this.ownerId,
  });

  @override
  State<GroupMembersScreen> createState() => _GroupMembersScreenState();
}

class _GroupMembersScreenState extends State<GroupMembersScreen> {
  GroupMembersCubit? _cubit;

  @override
  void initState() {
    super.initState();
    if (widget.isPostLikes) {
      context.read<GroupMembersCubit>().getPostLikes(widget.postId);
    } else {
      context.read<GroupMembersCubit>().getGroupMembers(widget.groupId);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cubit = context.read<GroupMembersCubit>();
      if (!_cubit!.isClosed) {
        _cubit!.scrollController = SheetScrollController();
        _cubit!.scrollController!.addListener(_onScroll);
      }
    });
  }

  @override
  void dispose() {
    if (_cubit != null && !_cubit!.isClosed) {
      _cubit!.scrollController?.dispose();
    }
    super.dispose();
  }

  void _onScroll() {
    final cubit = context.read<GroupMembersCubit>();
    if (cubit.isLastPage || cubit.scrollController == null) return;
    if (!cubit.scrollController!.hasClients) return;

    final maxScroll = cubit.scrollController!.position.maxScrollExtent;
    final currentScroll = cubit.scrollController!.position.pixels;
    const threshold = 200.0;
    if (!cubit.isLoadingMoreForScroll &&
        maxScroll - currentScroll <= threshold) {
      cubit.isLoadingMoreForScroll = true;
      if (!widget.isPostLikes) {
        cubit.loadMoreMembers(widget.groupId);
      }
    }
  }

  void _openDoctor(DoctorModel doctor) {
    final doctorId = doctor.id?.toString();
    if (doctorId == null || doctorId.isEmpty) {
      customSnackBar(
        context: context,
        message: context.tr(AppStrings.somethingWentWrong),
      );
      return;
    }

    // Prefer live home payload — sheet args can carry a stale/partial model.
    HomeModelResponse home = widget.homeDataModel;
    DoctorModel current = widget.currentDoctorModel;
    try {
      final live = resolveHomeCubit();
      if (live.homeDataModel.verified != null ||
          (live.homeDataModel.scoreValue?.isNotEmpty ?? false)) {
        home = live.homeDataModel;
      }
      if (live.currentDoctorModel.id != null) {
        current = live.currentDoctorModel;
      }
    } catch (_) {}

    final points = int.tryParse(home.scoreValue?.trim() ?? '') ??
        int.tryParse(widget.homeDataModel.scoreValue?.trim() ?? '') ??
        0;

    navigatorKey.currentState?.pushNamed(
      AppRoutes.doctorInfoView,
      arguments: AppRoutesArgs.doctorInfoViewRouteArgs(
        doctorId: doctorId,
        currentDoctorModel: current,
        isSyndicateCardRequired:
            (home.isSyndicateCardRequired ??
                    widget.homeDataModel.isSyndicateCardRequired ??
                    '')
                .toString(),
        initialIndex: 0,
        accountVerification: home.verified ??
            widget.homeDataModel.verified ??
            false,
        currentDoctorRole:
            (home.role ?? widget.homeDataModel.role ?? '').toString(),
        currentDoctorPoints: points,
        homeDataModel: home,
        isNavigateToTheButtonOfInformationTab: false,
      ),
    );
  }

  bool get _isSystemAdmin {
    final role = (widget.homeDataModel.role ?? '').trim().toLowerCase();
    return role == AppStrings.roleAdmin.toLowerCase();
  }

  bool get _isGroupOwner {
    final owner = widget.ownerId.trim();
    if (owner.isEmpty) return false;
    final me = widget.currentDoctorModel.id?.toString() ??
        (() {
          try {
            return resolveHomeCubit().currentDoctorModel.id?.toString();
          } catch (_) {
            return null;
          }
        })();
    if (me == null || me.isEmpty) return false;
    return me == owner;
  }

  /// Group admin/owner (or system admin / remove permission) can remove members.
  bool get _canModerate =>
      _isGroupOwner ||
      _isSystemAdmin ||
      PermissionHelper.canPermission(AppPermissions.removeGroupMember);

  Future<void> _confirmAndRemove(DoctorModel doctor) async {
    final name = doctorDisplayName(doctor, fallback: context.tr('this member'));
    final confirmed = await askToDelete(
      context,
      title: context
          .tr('Remove {name} from the group?')
          .replaceAll('{name}', name),
      message: context.tr(
        'They will not see the group or its new messages. What they wrote stays.',
      ),
      yes: context.tr(AppStrings.remove),
      yesIcon: Icons.person_remove_outlined,
    );
    if (!confirmed || !mounted) return;
    _remove(doctor);
  }

  void _remove(DoctorModel doctor) {
    final cubit = context.read<GroupMembersCubit>();
    cubit.doctorIdForLoading = doctor.id.toString();
    cubit.removeMemberFromGroup(widget.groupId, doctor.id.toString());
  }

  /// Desktop: the members in the wide dialog. Post likes keep the list below
  /// in their side panel.
  Widget _buildDesktopMembers(GroupMembersCubit cubit) {
    return BlocConsumer<GroupMembersCubit, GroupMembersState>(
      listener: (context, state) {
        final message = state.maybeWhen(
          loaded: (snackBar, dialog, _, __, ___, ____, _____, ______,
                  _______) =>
              snackBar.isNotEmpty ? snackBar : dialog,
          error: (message) => message,
          orElse: () => '',
        );
        if (message.isNotEmpty) {
          customSnackBar(context: context, message: message);
        }
      },
      builder: (context, state) {
        final loaded = state.maybeWhen(
          loaded: (_, __, response, isSeeMore, isRemoving, ___, isAccepting,
                  isDeclining, ____) =>
              (
            data: response.data,
            isSeeMore: isSeeMore,
            isRemoving: isRemoving,
            isAccepting: isAccepting,
            isDeclining: isDeclining,
          ),
          orElse: () => null,
        );
        final page = loaded?.data?.members;
        final members = page?.data ?? const <DoctorModel>[];
        return DesktopGroupMembers(
          pending: loaded?.data?.pendingInvitations ?? const <DoctorModel>[],
          invited: _isGroupOwner
              ? InvitedDoctors(
                  groupId: widget.groupId,
                  onOpen: _openDoctor,
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                )
              : null,
          members: members,
          total: page?.total ?? members.length,
          ownerId: widget.ownerId,
          currentDoctorId: widget.currentDoctorModel.id.toString(),
          canModerate: _canModerate,
          isLoading: state.maybeWhen(
            initial: () => true,
            loading: () => true,
            orElse: () => false,
          ),
          hasError: state.maybeWhen(error: (_) => true, orElse: () => false),
          hasMore: !cubit.isLastPage &&
              (page?.currentPage ?? 1) < (page?.lastPage ?? 1),
          isLoadingMore: loaded?.isSeeMore ?? false,
          acceptingId: loaded?.isAccepting ?? false
              ? cubit.doctorIdForAcceptOrDeclineMember
              : null,
          decliningId: loaded?.isDeclining ?? false
              ? cubit.doctorIdForAcceptOrDeclineMember
              : null,
          removingId:
              loaded?.isRemoving ?? false ? cubit.doctorIdForLoading : null,
          scrollController: cubit.scrollController,
          onRetry: () {
            cubit.isLoadingMoreForScroll = false;
            cubit.getGroupMembers(widget.groupId);
          },
          onLoadMore: () {
            if (cubit.isLoadingMoreForScroll) return;
            cubit.isLoadingMoreForScroll = true;
            cubit.loadMoreMembers(widget.groupId);
          },
          onOpen: _openDoctor,
          onRespond: (doctor, status) => cubit.acceptOrDeclineMemberInGroup(
            groupId: widget.groupId,
            invitationId: doctor.invitationId ?? 0,
            status: status.name,
            doctorId: doctor.id.toString(),
          ),
          onRemove: _confirmAndRemove,
        );
      },
    );
  }

  Widget _memberRow(
    GroupMembersCubit cubit,
    DoctorModel doctor,
    bool isRemoveLoading,
  ) {
    final isOwner = doctor.id.toString() == widget.ownerId;
    final isSelf =
        doctor.id.toString() == widget.currentDoctorModel.id.toString();
    final canRemove = _canModerate && !isSelf && !isOwner;
    final role = isOwner
        ? context.tr(AppStrings.ownerOfGroup)
        : context.tr(AppStrings.memberOfGroup);
    final roleLabel = isSelf
        ? '$role ${context.tr(AppStrings.youInParentheses)}'
        : role;
    return _MemberTile(
      doctor: doctor,
      roleLabel: roleLabel,
      isAdmin: isOwner,
      isRemoving:
          isRemoveLoading && cubit.doctorIdForLoading == doctor.id.toString(),
      onTap: () => _openDoctor(doctor),
      onRemove: canRemove ? () => _confirmAndRemove(doctor) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = GroupMembersCubit.get(context);
    if (context.isDesktopLayout && !widget.isPostLikes) {
      return _buildDesktopMembers(cubit);
    }

    return NewLookTheme(child: _sheet(cubit));
  }

  Widget _sheet(GroupMembersCubit cubit) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final c = isDark ? NewLookColors.dark : NewLookColors.light;
        final primary = c.accent;
        final scaffold = c.background;

        // No nested Scaffold — the host bottom sheet already provides one
        // (with its own ScaffoldMessenger) so snackbars stay on top at the
        // bottom of the sheet instead of under the modal barrier.
        return ColoredBox(
          color: scaffold,
          child: Column(
            children: [
              _MembersHeader(isPostLikes: widget.isPostLikes),
              const SizedBox(height: 12),
              Expanded(
                child: BlocConsumer<GroupMembersCubit, GroupMembersState>(
                  listener: (context, state) {
                    state.maybeWhen(
                      orElse: () {},
                      loaded: (
                        snackBarMessage,
                        dialogMessage,
                        _,
                        __,
                        ___,
                        ____,
                        _____,
                        ______,
                        _______,
                      ) {
                        if (snackBarMessage.isNotEmpty) {
                          customSnackBar(
                            context: context,
                            message: snackBarMessage,
                          );
                        }
                        if (dialogMessage.isNotEmpty) {
                          customSnackBar(
                            context: context,
                            message: dialogMessage,
                          );
                        }
                      },
                      error: (message) {
                        customSnackBar(context: context, message: message);
                      },
                    );
                  },
                  builder: (context, state) {
                    return AnimatedSwitcher(
                      duration: const Duration(milliseconds: 280),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      // Default Stack centers children — short likes lists
                      // were floating mid/bottom. Pin content to the top.
                      layoutBuilder: (currentChild, previousChildren) {
                        return Stack(
                          alignment: Alignment.topCenter,
                          children: <Widget>[
                            ...previousChildren,
                            if (currentChild != null) currentChild,
                          ],
                        );
                      },
                      child: state.maybeWhen(
                        orElse: () => _MembersLoading(key: const ValueKey('loading'), isDark: isDark),
                        error: (_) => DashboardEmptyState(
                          key: const ValueKey('error'),
                          isDark: isDark,
                          icon: Icons.error_outline_rounded,
                          title: context.tr(AppStrings.couldntLoadMembers),
                          subtitle:
                              context.tr(AppStrings.closeAndOpenMembersAgain),
                          hint: context.tr(AppStrings.checkConnectionAndRetry),
                        ),
                        loaded: (
                          _,
                          __,
                          response,
                          isSeeMore,
                          isRemoveLoading,
                          ___,
                          isAcceptLoading,
                          isDeclineLoading,
                          postLikesResponse,
                        ) {
                          if (widget.isPostLikes) {
                            final likes =
                                postLikesResponse.data?.data ?? const [];
                            if (likes.isEmpty) {
                              return DashboardEmptyState(
                                key: const ValueKey('empty-likes'),
                                isDark: isDark,
                                icon: Icons.favorite_border_rounded,
                                title: context.tr(AppStrings.noLikesYet),
                                subtitle: context.tr(
                                  AppStrings.beTheFirstToLikeThisPost,
                                ),
                                hint: context.tr(AppStrings.likesWillAppearHere),
                              );
                            }
                            return ListView(
                              key: const ValueKey('likes-list'),
                              controller: cubit.scrollController,
                              padding:
                                  const EdgeInsets.fromLTRB(16, 4, 16, 24),
                              children: [
                                _MemberGroup(
                                  rows: [
                                    for (final doctor in likes)
                                      _MemberTile(
                                        doctor: doctor,
                                        roleLabel: context
                                            .tr(AppStrings.likedThisPost),
                                        liked: true,
                                        onTap: () => _openDoctor(doctor),
                                      ),
                                  ],
                                ),
                              ],
                            );
                          }

                          final pending =
                              response.data?.pendingInvitations ?? const [];
                          final members =
                              response.data?.members?.data ?? const [];

                          if (pending.isEmpty && members.isEmpty) {
                            return DashboardEmptyState(
                              key: const ValueKey('empty-members'),
                              isDark: isDark,
                              icon: Icons.group_off_rounded,
                              title: context.tr(AppStrings.noMembersYet),
                              subtitle: context.tr(
                                AppStrings.inviteDoctorsToGrowGroup,
                              ),
                              hint: context.tr(
                                AppStrings.useInviteFromGroupHeader,
                              ),
                            );
                          }

                          final items = <Widget>[];

                          if (pending.isNotEmpty) {
                            items.add(
                              _SectionLabel(
                                icon: Icons.hourglass_top_rounded,
                                label: context.tr('Asked to join'),
                                count: pending.length,
                                accent: c.warning,
                              ),
                            );
                            for (final doctor in pending) {
                              items.add(const SizedBox(height: 10));
                              items.add(
                                HomeSurface(
                                  radius: 18,
                                  child: _MemberTile(
                                    doctor: doctor,
                                    roleLabel: context.tr('Asked to join'),
                                    pending: true,
                                    isAcceptLoading: isAcceptLoading &&
                                        cubit.doctorIdForAcceptOrDeclineMember ==
                                            doctor.id.toString(),
                                    isDeclineLoading: isDeclineLoading &&
                                        cubit.doctorIdForAcceptOrDeclineMember ==
                                            doctor.id.toString(),
                                    onTap: () => _openDoctor(doctor),
                                    onAccept: () {
                                      cubit.acceptOrDeclineMemberInGroup(
                                        groupId: widget.groupId,
                                        invitationId:
                                            doctor.invitationId ?? 0,
                                        status: AcceptOrDeclineMemberInGroup
                                            .accepted.name,
                                        doctorId: doctor.id.toString(),
                                      );
                                    },
                                    onDecline: () {
                                      cubit.acceptOrDeclineMemberInGroup(
                                        groupId: widget.groupId,
                                        invitationId:
                                            doctor.invitationId ?? 0,
                                        status: AcceptOrDeclineMemberInGroup
                                            .declined.name,
                                        doctorId: doctor.id.toString(),
                                      );
                                    },
                                  ),
                                ),
                              );
                            }
                            items.add(const SizedBox(height: 18));
                          }

                          if (_isGroupOwner) {
                            items.add(
                              InvitedDoctors(
                                groupId: widget.groupId,
                                onOpen: _openDoctor,
                                padding: const EdgeInsets.only(bottom: 18),
                                raised: true,
                              ),
                            );
                          }

                          if (members.isNotEmpty) {
                            items.add(
                              _SectionLabel(
                                icon: Icons.people_alt_outlined,
                                label: context.tr(AppStrings.members),
                                count: response.data?.members?.total ??
                                    members.length,
                                accent: primary,
                              ),
                            );
                            items.add(const SizedBox(height: 10));
                            items.add(
                              _MemberGroup(
                                rows: [
                                  for (final doctor in members)
                                    _memberRow(cubit, doctor, isRemoveLoading),
                                ],
                              ),
                            );
                          }

                          if (isSeeMore) {
                            items.add(
                              const NLMoreLoading(),
                            );
                          } else {
                            items.add(SizedBox(height: 20.h));
                          }

                          return ListView(
                            key: const ValueKey('members-list'),
                            controller: cubit.scrollController,
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                            children: items,
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The wine head of the members sheet.
class _MembersHeader extends StatelessWidget {
  const _MembersHeader({required this.isPostLikes});

  final bool isPostLikes;

  Widget _subtitle(BuildContext context) {
    final c = context.nl;
    return BlocBuilder<GroupMembersCubit, GroupMembersState>(
      builder: (context, state) {
        final subtitle = state.maybeWhen(
          loaded: (
            _,
            __,
            response,
            ___,
            ____,
            _____,
            ______,
            _______,
            postLikes,
          ) {
            if (isPostLikes) {
              final n =
                  postLikes.data?.data?.length ?? 0;
              final unit = n == 1
                  ? context.tr(AppStrings.likeSingular)
                  : context.tr(AppStrings.likesPlural);
              return '$n $unit';
            }
            final members =
                response.data?.members?.data?.length ??
                    0;
            final pending = response
                    .data?.pendingInvitations?.length ??
                0;
            final total = (response
                    .data?.members?.total ??
                members);
            final membersLine =
                membersCountLine(context, total);
            if (pending > 0) {
              return '$membersLine · ${context.tr('{count} asked to join').replaceAll('{count}', '$pending')}';
            }
            return membersLine;
          },
          orElse: () => isPostLikes
              ? context.tr(AppStrings.loadingLikes)
              : context.tr(AppStrings.loadingMembers),
        );
        return Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.nlType.small.copyWith(
            fontSize: 13,
            color: c.panelMuted,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return PatientPanel(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
      padding: EdgeInsetsDirectional.fromSTEB(
        16,
        context.isDesktopLayout ? 18 : 10,
        14,
        isPostLikes ? 14 : 18,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Drag handle on the phone sheet; the desktop side panel has none.
          if (!context.isDesktopLayout) ...[
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .3),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: panelGlass(radius: 15),
                child: Icon(
                  isPostLikes ? Icons.favorite_rounded : Icons.groups_rounded,
                  size: 23,
                  color: c.panelText,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        isPostLikes
                            ? context.tr(AppStrings.postLikes)
                            : context.tr(AppStrings.groupMembers),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.nlType.heading2.copyWith(
                          fontSize: 19,
                          height: 1.25,
                          color: c.panelText,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    _subtitle(context),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                key: const ValueKey('close-doctors-list'),
                tooltip: context.tr(AppStrings.close),
                onPressed: () => Navigator.of(context).maybePop(),
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(38),
                  minimumSize: const Size.square(38),
                  padding: EdgeInsets.zero,
                  backgroundColor: Colors.white.withValues(alpha: .1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: Icon(Icons.close_rounded, size: 20, color: c.panelText),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Color _inset(NewLookColors c) =>
    c.isDark ? c.text.withValues(alpha: .06) : c.background;

class _SectionLabel extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final Color accent;

  const _SectionLabel({
    required this.icon,
    required this.label,
    required this.count,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: c.isDark ? .18 : .1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 15, color: accent),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Semantics(
            header: true,
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: type.label.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: c.text,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: accent.withValues(alpha: c.isDark ? .18 : .1),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(
            '$count',
            style: type.small.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
        ),
      ],
    );
  }
}

/// Doctors together in one card.
class _MemberGroup extends StatelessWidget {
  const _MemberGroup({required this.rows});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return FadeInUp(
      duration: const Duration(milliseconds: 320),
      from: 12,
      child: HomeSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, row) in rows.indexed) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 70,
                  endIndent: 14,
                  color: c.hairline.withValues(alpha: .8),
                ),
              row,
            ],
          ],
        ),
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  final DoctorModel doctor;
  final String roleLabel;
  final bool pending;
  final bool isAdmin;
  final bool liked;
  final bool isAcceptLoading;
  final bool isDeclineLoading;
  final bool isRemoving;
  final VoidCallback onTap;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;
  final VoidCallback? onRemove;

  const _MemberTile({
    required this.doctor,
    required this.roleLabel,
    required this.onTap,
    this.pending = false,
    this.isAdmin = false,
    this.liked = false,
    this.isAcceptLoading = false,
    this.isDeclineLoading = false,
    this.isRemoving = false,
    this.onAccept,
    this.onDecline,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final name = doctorDisplayName(doctor);
    final verified = doctorIsVerified(doctor);
    final tone = pending
        ? c.warning
        : isAdmin || liked
        ? c.accent
        : c.muted;
    final avatar = DoctorCircleAvatar(
      doctor: doctor,
      primary: pending ? c.warning : (c.isDark ? c.accent : c.primary),
      size: 46,
    );

    return InkWell(
      onTap: onTap,
      onLongPress: onRemove,
      child: Ink(
        color: isAdmin
            ? c.accent.withValues(alpha: c.isDark ? .1 : .05)
            : Colors.transparent,
        padding: const EdgeInsetsDirectional.fromSTEB(12, 11, 12, 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    avatar,
                    if (isAdmin)
                      PositionedDirectional(
                        end: -2,
                        bottom: -2,
                        child: Container(
                          width: 19,
                          height: 19,
                          decoration: BoxDecoration(
                            gradient: c.primaryGradient,
                            shape: BoxShape.circle,
                            border: Border.all(color: c.surface, width: 1.5),
                          ),
                          child: Icon(
                            Icons.workspace_premium_rounded,
                            size: 11,
                            color: c.onPrimary,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: NLOwnText(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: type.label.copyWith(
                                fontSize: 14.5,
                                height: 1.3,
                                fontWeight: FontWeight.w700,
                                color: c.text,
                              ),
                            ),
                          ),
                          if (verified) ...[
                            const SizedBox(width: 4),
                            const VerificationIcon(),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: tone == c.muted
                              ? _inset(c)
                              : tone.withValues(alpha: c.isDark ? .16 : .09),
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              pending
                                  ? Icons.schedule_rounded
                                  : isAdmin
                                  ? Icons.shield_outlined
                                  : liked
                                  ? Icons.favorite_rounded
                                  : Icons.person_outline_rounded,
                              size: 12,
                              color: tone,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                roleLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: type.small.copyWith(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: tone,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (onRemove != null)
                  _RemoveMemberChip(loading: isRemoving, onTap: onRemove!)
                else
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: isAdmin ? c.surface : _inset(c),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: 17,
                      color: c.muted,
                    ),
                  ),
              ],
            ),
            if (pending) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _WordAction(
                      label: context.tr(AppStrings.decline),
                      icon: Icons.close_rounded,
                      color: c.danger,
                      loading: isDeclineLoading,
                      onTap: onDecline,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _WordAction(
                      label: context.tr(AppStrings.acceptLabel),
                      icon: Icons.check_rounded,
                      color: c.success,
                      filled: true,
                      loading: isAcceptLoading,
                      onTap: onAccept,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RemoveMemberChip extends StatelessWidget {
  final bool loading;
  final VoidCallback onTap;

  const _RemoveMemberChip({required this.loading, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final color = c.danger;
    return Material(
      color: color.withValues(alpha: c.isDark ? .16 : .08),
      borderRadius: BorderRadius.circular(11),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: loading ? null : onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 34, minWidth: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9),
              child: Center(
                widthFactor: 1,
                child: loading
                    ? SizedBox.square(
                        dimension: 14,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.8,
                          color: color,
                        ),
                      )
                    : Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.person_remove_outlined,
                            size: 15,
                            color: color,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            context.tr(AppStrings.remove),
                            style: context.nlType.small.copyWith(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A button with its word, under a doctor who asked to join.
class _WordAction extends StatelessWidget {
  const _WordAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.loading,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final Color color;
  final bool loading;
  final VoidCallback? onTap;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final fg = filled ? Colors.white : color;
    return TextButton.icon(
      onPressed: loading ? null : onTap,
      style: TextButton.styleFrom(
        foregroundColor: fg,
        disabledForegroundColor: fg,
        backgroundColor: filled
            ? (c.isDark ? Color.lerp(color, Colors.black, .35) : color)
            : color.withValues(alpha: c.isDark ? .16 : .08),
        minimumSize: const Size(44, 42),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: context.nlType.label.copyWith(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      icon: loading
          ? SizedBox.square(
              dimension: 14,
              child: CircularProgressIndicator(strokeWidth: 2, color: fg),
            )
          : Icon(icon, size: 17),
      label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}

class _MembersLoading extends StatelessWidget {
  final bool isDark;

  const _MembersLoading({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final c = isDark ? NewLookColors.dark : NewLookColors.light;
    final base = isDark ? const Color(0xFF3A3337) : c.segmentTrack;
    final highlight = isDark ? const Color(0xFF463E42) : c.surface;
    Widget bone(double width, double height, {double radius = 6}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
    return ListView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        HomeSurface(
          child: Shimmer.fromColors(
            baseColor: base,
            highlightColor: highlight,
            child: Column(
              children: [
                for (var i = 0; i < 6; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    child: Row(
                      children: [
                        bone(46, 46, radius: 23),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              bone(i.isEven ? 140 : 110, 12),
                              const SizedBox(height: 8),
                              bone(64, 10),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
