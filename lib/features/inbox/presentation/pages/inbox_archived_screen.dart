import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/page_trail.dart';
import 'package:egy_akin/features/chat/data/services/chat_realtime_service.dart';
import 'package:egy_akin/features/inbox/presentation/desktop_chat_pane.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/inbox/data/models/inbox_thread.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_cubit.dart';
import 'package:egy_akin/features/inbox/presentation/widgets/desktop/desktop_inbox_list.dart';
import 'package:egy_akin/features/inbox/presentation/widgets/inbox_thread_tiles.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:get_it/get_it.dart';

import '../../../../exports.dart';

/// Archived chats — same realtime row behavior as the main chats list.
class InboxArchivedScreen extends StatefulWidget {
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;

  const InboxArchivedScreen({
    super.key,
    required this.currentDoctorModel,
    required this.homeDataModel,
  });

  @override
  State<InboxArchivedScreen> createState() => _InboxArchivedScreenState();
}

class _InboxArchivedScreenState extends State<InboxArchivedScreen> {
  bool _loading = true;
  InboxCubit? _cubit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _cubit = context.read<InboxCubit>();
      _cubit!.setArchivedScreenActive(true);
      unawaited(_load());
    });
  }

  @override
  void dispose() {
    _cubit?.setArchivedScreenActive(false);
    super.dispose();
  }

  Future<void> _load() async {
    final cubit = _cubit ?? context.read<InboxCubit>();
    setState(() => _loading = true);
    await cubit.loadArchivedThreads();
    if (!mounted) return;
    setState(() => _loading = false);
  }

  /// Near the end of the list: read the next archived chats.
  bool _onListMoved(ScrollMetrics metrics) {
    if (metrics.axis == Axis.vertical &&
        metrics.pixels >= metrics.maxScrollExtent - 240) {
      unawaited(_requireCubit.loadMoreArchivedThreads());
    }
    return false;
  }

  InboxCubit get _requireCubit =>
      _cubit ?? context.read<InboxCubit>();

  void _openThread(InboxThread thread) {
    if (!thread.opensAsChatRoom) return;
    final cubit = _requireCubit;
    if (thread.conversationId != null) {
      cubit.markConversationRead(thread.conversationId!);
    }
    final args = AppRoutesArgs.chatRoomRouteArgs(
      currentDoctorModel: widget.currentDoctorModel,
      homeDataModel: widget.homeDataModel,
      peerDisplayName: thread.title,
      peerInitials: thread.initials,
      peerVerified: thread.isVerified,
      peerIsOnline: thread.isOnline,
      chatType: thread.resolvedChatType,
      contextId: thread.resolvedContextId,
      conversationId: thread.conversationId,
      peerImageUrl: thread.imageUrl,
    );
    if (DesktopChatPane.open(args)) return;
    navigatorKey.currentState
        ?.pushNamed(
      AppRoutes.chatRoom,
      arguments: args,
    )
        .then((_) {
      if (!mounted) return;
      try {
        if (GetIt.I.isRegistered<ChatRealtimeService>()) {
          GetIt.I<ChatRealtimeService>().clearActiveChat();
        }
      } catch (_) {}
      // Soft refresh so unread/presence stay in sync after leaving the room.
      unawaited(cubit.loadArchivedThreads());
    });
  }

  Future<void> _unarchive(InboxThread thread) async {
    final ok = await _requireCubit.unarchiveThread(thread);
    if (!mounted) return;
    if (!ok) {
      customSnackBar(
        context: context,
        message: context.tr(AppStrings.unarchiveFailed),
      );
    }
  }

  Future<void> _toggleRead(InboxThread thread) async {
    final cubit = _requireCubit;
    if (thread.unreadCount > 0) {
      await cubit.markThreadRead(thread);
    } else {
      await cubit.markThreadUnread(thread);
    }
  }

  Future<void> _togglePin(InboxThread thread) async {
    final cubit = _requireCubit;
    final ok = await cubit.pinThread(
      thread,
      pinned: !thread.isPinned,
    );
    if (!mounted || ok) return;
    customSnackBar(
      context: context,
      message: context.tr(AppStrings.pinFailed),
    );
  }

  /// What a swipe does on the phone, as a menu for the mouse.
  Future<void> _openMenu(InboxThread thread, Offset position) async {
    final unread = thread.unreadCount > 0;
    final action = await showAppMenu<String>(
      context: context,
      position: position,
      items: [
        AppMenuItem(
          value: 'unarchive',
          label: context.tr(AppStrings.unarchive),
          icon: Icons.unarchive_outlined,
        ),
        AppMenuItem(
          value: 'read',
          label: context.tr(
            unread ? AppStrings.markAsRead : 'Mark as unread',
          ),
          icon: unread
              ? Icons.mark_chat_read_outlined
              : Icons.mark_chat_unread_outlined,
        ),
      ],
    );
    if (!mounted || action == null) return;
    await (action == 'read' ? _toggleRead(thread) : _unarchive(thread));
  }

  @override
  Widget build(BuildContext context) {
    final cubit = _cubit ?? context.read<InboxCubit>();
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final primary = HomeDashboardColors.primary(isDark);
        final scaffold = HomeDashboardColors.scaffold(isDark);
        final title = HomeDashboardColors.title(isDark);
        final subtitle = HomeDashboardColors.subtitle(isDark);

        return Scaffold(
          backgroundColor: scaffold,
          appBar: !context.isDesktopLayout
              ? NLWineAppBar(
                  title: context.tr(AppStrings.archivedChats),
                  onBack: () => Navigator.maybePop(context),
                )
              : AppBar(
            backgroundColor: scaffold,
            elevation: 0,
            scrolledUnderElevation: 0,
            leading: IconButton(tooltip: MaterialLocalizations.of(context).backButtonTooltip, 
              icon: Icon(Icons.arrow_back_ios_new_rounded, size: 18.sp),
              color: title,
              onPressed: () => Navigator.maybePop(context),
            ),
            title: PageFromLine(
              name: context.tr(AppStrings.archivedChats),
              color: subtitle,
              centered: true,
              child: Text(
                context.tr(AppStrings.archivedChats),
                style: TextStyle(
                  color: title,
                  fontSize: 17.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            centerTitle: true,
          ),
          body: ValueListenableBuilder<int>(
            valueListenable: cubit.archivedRevision,
            builder: (context, _, __) {
              final threads = cubit.archivedThreads;
              if (_loading && threads.isEmpty) {
                return NLSkeleton(
                  kind: NLSkeletonKind.people,
                  count: 6,
                  isDark: isDark,
                );
              }
              return RefreshIndicator(
                color: primary,
                onRefresh: _load,
                child: NotificationListener<ScrollMetricsNotification>(
                  onNotification: (n) => _onListMoved(n.metrics),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (n) => _onListMoved(n.metrics),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
                      children: [
                        if (context.isDesktopLayout && threads.isNotEmpty)
                          for (final thread in threads)
                            DesktopInboxRow(
                              key: ValueKey('archived-row-${thread.id}'),
                              thread: thread,
                              selected: false,
                              menuAlwaysShown: true,
                              onTap: () => _openThread(thread),
                              onMenu: (at) => unawaited(_openMenu(thread, at)),
                            )
                        else
                          InboxGroupedThreadsCard(
                          threads: threads,
                          isDark: isDark,
                          primary: primary,
                          isArchivedList: true,
                          onThreadTap: _openThread,
                          onArchive: _unarchive,
                          onToggleRead: _toggleRead,
                          onTogglePin: _togglePin,
                          emptyPlaceholder: Padding(
                            padding: EdgeInsets.only(top: 120.h),
                            child: Column(
                              children: [
                                if (context.isDesktopLayout)
                                  Icon(
                                    Icons.archive_outlined,
                                    size: 42.sp,
                                    color: subtitle,
                                  )
                                else
                                  Container(
                                    width: 64.r,
                                    height: 64.r,
                                    decoration: BoxDecoration(
                                      color: primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20.r),
                                    ),
                                    child: Icon(
                                      Icons.archive_outlined,
                                      size: 30.sp,
                                      color: primary,
                                    ),
                                  ),
                                SizedBox(height: 12.h),
                                Text(
                                  context.tr(AppStrings.noArchivedChats),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: title,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 6.h),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                                  child: Text(
                                    context.tr(AppStrings.noArchivedChatsSubtitle),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: subtitle,
                                      fontSize: 12.sp,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (cubit.hasMoreArchived)
                          const NLMoreLoading(),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
