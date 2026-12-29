import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/chat/data/mappers/chat_mappers.dart';
import 'package:egy_akin/features/chat/data/models/chat_api_models.dart';
import 'package:egy_akin/features/chat/data/services/chat_block_service.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:get_it/get_it.dart';

import '../../../../exports.dart';

class BlockedUsersScreen extends StatefulWidget {
  const BlockedUsersScreen({super.key});

  @override
  State<BlockedUsersScreen> createState() => _BlockedUsersScreenState();
}

class _BlockedUsersScreenState extends State<BlockedUsersScreen> {
  bool _loading = true;
  String? _error;
  final Set<int> _unblockingIds = {};

  ChatBlockService get _service => GetIt.I<ChatBlockService>();

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final result = await _service.refresh();
    if (!mounted) return;
    result.fold(
      (f) => setState(() {
        _loading = false;
        _error = f.message;
      }),
      (_) => setState(() => _loading = false),
    );
  }

  Future<void> _unblock(ChatUserModel user) async {
    final id = user.id;
    if (id == null || _unblockingIds.contains(id)) return;
    setState(() => _unblockingIds.add(id));
    final result = await _service.unblockUser(id);
    if (!mounted) return;
    setState(() => _unblockingIds.remove(id));
    result.fold(
      (_) => customSnackBar(
        context: context,
        message: context.tr(AppStrings.unblockFailed),
      ),
      (_) {},
    );
  }

  /// Desktop: one card of rows under the page title.
  Widget _buildDesktop(BuildContext context) {
    final t = context.tokens;
    final Widget body;
    if (_loading) {
      body = const NLSkeleton(
        kind: NLSkeletonKind.people,
        count: 5,
        padding: EdgeInsets.zero,
      );
    } else if (_error != null) {
      body = AppEmptyState(
        message: _error!,
        actionLabel: context.tr(AppStrings.tryAgain),
        onAction: _refresh,
      );
    } else {
      body = ValueListenableBuilder<int>(
        valueListenable: _service.revision,
        builder: (context, _, __) {
          final users = _service.blockedUsers;
          if (users.isEmpty) {
            return AppEmptyState(
              message: '${context.tr(AppStrings.noBlockedUsers)}. '
                  '${context.tr(AppStrings.noBlockedUsersHint)}',
            );
          }
          return AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < users.length; i++) ...[
                  if (i > 0) Divider(height: 1, color: t.border),
                  _desktopRow(context, users[i]),
                ],
              ],
            ),
          );
        },
      );
    }
    return AppPageBody(
      title: context.tr(AppStrings.blockedUsers),
      breadcrumbs: [
        AppBreadcrumb(
          context.tr(AppStrings.settingsAndMore),
          onTap: () => Navigator.of(context).maybePop(),
        ),
        AppBreadcrumb(context.tr(AppStrings.blockedUsers)),
      ],
      maxWidth: ContentWidth.compose,
      child: body,
    );
  }

  Widget _desktopRow(BuildContext context, ChatUserModel user) {
    final t = context.tokens;
    final image = user.image ?? '';
    final specialty = (user.specialty ?? '').trim();
    final busy = user.id != null && _unblockingIds.contains(user.id);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpace.lg,
        vertical: AppSpace.md,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: t.primarySoft,
            backgroundImage: image.isNotEmpty ? NetworkImage(image) : null,
            child: image.isEmpty
                ? Text(
                    ChatMappers.userInitials(user),
                    style: AppText.caption.copyWith(
                      color: t.primaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                : null,
          ),
          const SizedBox(width: AppSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ChatMappers.userDisplayName(user),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.table.copyWith(
                    color: t.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (specialty.isNotEmpty)
                  Text(
                    specialty,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.caption.copyWith(color: t.muted),
                  ),
              ],
            ),
          ),
          AppButton.secondary(
            key: ValueKey('unblock-${user.id}'),
            label: context.tr(AppStrings.unblock),
            icon: Icons.lock_open_rounded,
            size: AppButtonSize.small,
            isLoading: busy,
            onPressed: busy ? null : () => _unblock(user),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (context.isDesktopLayout) return _buildDesktop(context);
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final primary = HomeDashboardColors.primary(isDark);
        final scaffold = HomeDashboardColors.scaffold(isDark);
        final title = HomeDashboardColors.title(isDark);
        final sub = HomeDashboardColors.subtitle(isDark);

        return Scaffold(
          backgroundColor: scaffold,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              NLWineHeader(
                title: context.tr(AppStrings.blockedUsers),
                backIcon: Icons.arrow_back_ios_new_rounded,
                backTooltip: MaterialLocalizations.of(context).backButtonTooltip,
                onBack: () => Navigator.of(context).maybePop(),
              ),
              Expanded(
                child: _loading
                  ? NLSkeleton(
                      kind: NLSkeletonKind.people,
                      count: 6,
                      isDark: isDark,
                    )
                  : _error != null
                      ? Center(
                          child: Padding(
                            padding: EdgeInsets.all(24.w),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _error!,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: sub, fontSize: 13.sp),
                                ),
                                SizedBox(height: 12.h),
                                TextButton(
                                  onPressed: _refresh,
                                  child: NLIconLabel(icon: Icons.refresh_rounded, child: Text(context.tr(AppStrings.tryAgain))),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ValueListenableBuilder<int>(
                          valueListenable: _service.revision,
                          builder: (context, _, __) {
                            final users = _service.blockedUsers;
                            if (users.isEmpty) {
                              return Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 32.w),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 64.r,
                                        height: 64.r,
                                        decoration: BoxDecoration(
                                          color: primary.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(20.r),
                                        ),
                                        child: Icon(
                                          Icons.block_rounded,
                                          size: 30.sp,
                                          color: primary,
                                        ),
                                      ),
                                      SizedBox(height: 12.h),
                                      Text(
                                        context.tr(AppStrings.noBlockedUsers),
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontWeight: FontWeight.w700,
                                          color: title,
                                        ),
                                      ),
                                      SizedBox(height: 6.h),
                                      Text(
                                        context.tr(AppStrings.noBlockedUsersHint),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: sub,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                            return RefreshIndicator(
                              color: primary,
                              onRefresh: _refresh,
                              child: ListView.separated(
                                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
                                itemCount: users.length,
                                separatorBuilder: (_, __) => SizedBox(height: 8.h),
                                itemBuilder: (context, index) {
                                  final user = users[index];
                                  final name = ChatMappers.userDisplayName(user);
                                  final initials = ChatMappers.userInitials(user);
                                  final busy = user.id != null &&
                                      _unblockingIds.contains(user.id);
                                  return Container(
                                    decoration: HomeDashboardDecor.card(isDark),
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12.w,
                                      vertical: 10.h,
                                    ),
                                    child: Row(
                                      children: [
                                        CircleAvatar(
                                          radius: 20.r,
                                          backgroundColor:
                                              primary.withOpacity(0.12),
                                          backgroundImage:
                                              (user.image ?? '').isNotEmpty
                                                  ? NetworkImage(user.image!)
                                                  : null,
                                          child: (user.image ?? '').isEmpty
                                              ? Text(
                                                  initials,
                                                  style: TextStyle(
                                                    fontSize: 12.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: primary,
                                                  ),
                                                )
                                              : null,
                                        ),
                                        SizedBox(width: 10.w),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 13.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color: title,
                                                ),
                                              ),
                                              if ((user.specialty ?? '')
                                                  .trim()
                                                  .isNotEmpty)
                                                Text(
                                                  user.specialty!,
                                                  maxLines: 1,
                                                  overflow: TextOverflow.ellipsis,
                                                  style: TextStyle(
                                                    fontSize: 11.sp,
                                                    color: sub,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        TextButton(
                                          style: TextButton.styleFrom(
                                            backgroundColor: primary.withOpacity(0.08),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(12.r),
                                            ),
                                          ),
                                          onPressed:
                                              busy ? null : () => _unblock(user),
                                          child: busy
                                              ? SizedBox(
                                                  width: 16.w,
                                                  height: 16.w,
                                                  child:
                                                      const CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                  ),
                                                )
                                              : NLIconLabel(icon: Icons.lock_open_rounded, child: Text(
                                                  context.tr(AppStrings.unblock),
                                                  style: TextStyle(
                                                    color: primary,
                                                    fontWeight: FontWeight.w700,
                                                    fontSize: 12.sp,
                                                  ),
                                                )),
                                        ),
                                      ],
                                    ),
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
