import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/app/shared/widgets/load_error_view.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/notification/presentation/widgets/check_notification_type.dart';
import 'package:egy_akin/features/notification/presentation/widgets/notification_category.dart';

import '../../../../../exports.dart';

/// Desktop notifications page (≥ 900px): title with the unread count, then
/// one card with filter pills and the Today / Recent groups; on wide pages
/// the filters stand in their own column beside the list. The pills filter
/// the notifications already loaded; Load more fetches the next page.
class DesktopNotificationsView extends StatefulWidget {
  const DesktopNotificationsView({
    super.key,
    required this.currentDoctorModel,
    required this.accountVerification,
    required this.isSyndicateCardRequired,
    required this.currentDoctorRole,
    required this.currentDoctorPoints,
    required this.homeDataModel,
    this.scrollController,
    this.onBack,
  });

  final DoctorModel currentDoctorModel;
  final bool accountVerification;
  final String isSyndicateCardRequired;
  final String currentDoctorRole;
  final int currentDoctorPoints;
  final HomeModelResponse homeDataModel;

  /// The cubit's controller, so scrolling to the end still loads more.
  final ScrollController? scrollController;

  /// Shown when this page was pushed full-screen (no sidebar).
  final VoidCallback? onBack;

  @override
  State<DesktopNotificationsView> createState() =>
      _DesktopNotificationsViewState();
}

class _DesktopNotificationsViewState extends State<DesktopNotificationsView> {
  bool _unreadOnly = false;
  NotificationCategory? _category;

  /// A community account gets no notice about patients or consultations.
  static List<NotificationCategory> get _pillCategories => [
    if (!signedInIsCommunityOnly()) ...[
      NotificationCategory.patients,
      NotificationCategory.consultations,
    ],
    NotificationCategory.community,
    NotificationCategory.groups,
    NotificationCategory.achievements,
  ];

  /// Only types the app knows how to show.
  static List<NotificationsModel> _known(List<NotificationsModel> list) =>
      list.where((n) => NotificationCategory.of(n.type) != null).toList();

  bool _matches(NotificationsModel n) {
    if (_unreadOnly && n.read != false) return false;
    if (_category != null && NotificationCategory.of(n.type) != _category) {
      return false;
    }
    return true;
  }

  int _unreadCount(GetAllNotificationsModelResponse data) {
    final fromApi = int.tryParse(data.unreadCount ?? '') ?? 0;
    if (fromApi > 0) return fromApi;
    return [
      ...?data.todayRecords,
      ...?data.recentRecords?.data,
    ].where((n) => n.read == false).length;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final cubit = context.read<NotificationCubit>();
    return BlocConsumer<NotificationCubit, NotificationState>(
      listener: (context, state) {
        state.maybeWhen(
          orElse: () {},
          loaded: (_, __) =>
              context.read<HomeCubit>().removeNotificationCount(),
        );
      },
      builder: (context, state) {
        final data = state.maybeWhen(
          loaded: (data, _) => data,
          orElse: () => null,
        );
        final loadError = state.maybeWhen(
          error: (message) => message,
          orElse: () => null,
        );
        final isLoadingMore = state.maybeWhen(
          loaded: (_, isSeeMore) => isSeeMore,
          orElse: () => false,
        );
        final unread = data == null ? 0 : _unreadCount(data);

        return Material(
          color: t.page,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final gutter = constraints.maxWidth >= 1000
                  ? AppSpace.xxl
                  : AppSpace.lg;
              // Room for a filter column beside a full list.
              final twoColumns = constraints.maxWidth - 2 * gutter >= 1000;
              final list = AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (!twoColumns) _buildPills(context, data),
                    if (loadError != null)
                      LoadErrorView(
                        message: loadError,
                        onRetry: cubit.getAllNotifications,
                      )
                    else if (data == null)
                      const Padding(
                        padding: EdgeInsets.all(48),
                        child: Center(
                          child: CircularProgressIndicator(strokeWidth: 2.4),
                        ),
                      )
                    else
                      ..._buildGroups(context, data),
                    _buildFooter(context, cubit, data, isLoadingMore),
                  ],
                ),
              );
              return SingleChildScrollView(
                controller: widget.scrollController,
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  AppSpace.xl,
                  gutter,
                  AppSpace.xxl,
                ),
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: twoColumns ? ContentWidth.wide : 920,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppPageHeader(
                          title: context.tr(AppStrings.notification),
                          overline: unread > 0
                              ? '$unread ${context.tr(AppStrings.unread)}'
                              : null,
                          breadcrumbs: [
                            if (widget.onBack != null) ...[
                              AppBreadcrumb(
                                context.tr(AppStrings.back),
                                onTap: widget.onBack,
                              ),
                              AppBreadcrumb(
                                context.tr(AppStrings.notification),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: AppSpace.lg),
                        if (twoColumns)
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 240,
                                child: AppCard(
                                  key: const ValueKey('notifications-filters'),
                                  padding: EdgeInsets.zero,
                                  child: _buildPills(
                                    context,
                                    data,
                                    vertical: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpace.lg),
                              Expanded(child: list),
                            ],
                          )
                        else
                          list,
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

  Widget _buildPills(
    BuildContext context,
    GetAllNotificationsModelResponse? data, {
    bool vertical = false,
  }) {
    final all = data == null
        ? const <NotificationsModel>[]
        : _known([...?data.todayRecords, ...?data.recentRecords?.data]);
    final unread = all.where((n) => n.read == false).length;
    Widget layout(List<Widget> pills) => vertical
        ? Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final p in pills) ...[
                  p,
                  if (p != pills.last) const SizedBox(height: AppSpace.sm),
                ],
              ],
            ),
          )
        : Container(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: context.tokens.divider)),
            ),
            child: Wrap(
              spacing: AppSpace.sm,
              runSpacing: AppSpace.sm,
              children: pills,
            ),
          );
    return layout([
      AppFilterPill(
        label: context.tr(AppStrings.all),
        selected: !_unreadOnly && _category == null,
        onTap: () => setState(() {
          _unreadOnly = false;
          _category = null;
        }),
      ),
      AppFilterPill(
        label: unread > 0
            ? '${context.tr(AppStrings.markAsUnread)} $unread'
            : context.tr(AppStrings.markAsUnread),
        selected: _unreadOnly,
        onTap: () => setState(() {
          _unreadOnly = true;
          _category = null;
        }),
      ),
      for (final c in _pillCategories)
        AppFilterPill(
          label: context.tr(c.filterLabel!),
          selected: _category == c,
          onTap: () => setState(() {
            _unreadOnly = false;
            _category = c;
          }),
        ),
    ]);
  }

  List<Widget> _buildGroups(
    BuildContext context,
    GetAllNotificationsModelResponse data,
  ) {
    final today = _known(data.todayRecords ?? []).where(_matches).toList();
    final recent = _known(
      data.recentRecords?.data ?? [],
    ).where(_matches).toList();
    if (today.isEmpty && recent.isEmpty) {
      final nothingAtAll = _known([
        ...?data.todayRecords,
        ...?data.recentRecords?.data,
      ]).isEmpty;
      return [
        Padding(
          padding: const EdgeInsets.all(18),
          child: AppEmptyState(
            message: context.tr(
              nothingAtAll
                  ? AppStrings.youreAllCaughtUp
                  : AppStrings.noResultsFound,
            ),
          ),
        ),
      ];
    }
    return [
      if (today.isNotEmpty) ...[
        _GroupLabel(context.tr(AppStrings.todayUpper), showDivider: false),
        for (var i = 0; i < today.length; i++) _row(today[i]),
      ],
      if (recent.isNotEmpty) ...[
        _GroupLabel(
          context.tr(AppStrings.recentUpper),
          showDivider: today.isNotEmpty,
        ),
        for (var i = 0; i < recent.length; i++) _row(recent[i]),
      ],
    ];
  }

  Widget _row(NotificationsModel n) {
    return CheckNotificationType(
      key: ValueKey('notification-${n.id}-${n.type}'),
      notificationModel: n,
      currentDoctorModel: widget.currentDoctorModel,
      accountVerification: widget.accountVerification,
      isSyndicateCardRequired: widget.isSyndicateCardRequired,
      currentDoctorRole: widget.currentDoctorRole,
      currentDoctorPoints: widget.currentDoctorPoints,
      homeDataModel: widget.homeDataModel,
      isDarkMode: Theme.of(context).brightness == Brightness.dark,
    );
  }

  Widget _buildFooter(
    BuildContext context,
    NotificationCubit cubit,
    GetAllNotificationsModelResponse? data,
    bool isLoadingMore,
  ) {
    final lastPage = data?.recentRecords?.lastPage ?? 1;
    final hasMore = data != null && cubit.currentPage < lastPage;
    if (!hasMore && !isLoadingMore) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.tokens.divider)),
      ),
      alignment: Alignment.center,
      child: AppButton.tinted(
        label: context.tr(
          cubit.moreFailed ? "Couldn't load. Try again." : AppStrings.loadMore,
        ),
        size: AppButtonSize.small,
        isLoading: isLoadingMore,
        onPressed: () {
          if (cubit.isLoadingMoreForScroll) return;
          cubit.loadMoreNotifications();
        },
      ),
    );
  }
}

class _GroupLabel extends StatelessWidget {
  const _GroupLabel(this.label, {this.showDivider = true});

  final String label;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
      decoration: BoxDecoration(
        border: showDivider ? Border(top: BorderSide(color: t.divider)) : null,
      ),
      child: Text(
        label,
        style: AppText.caption.copyWith(
          color: t.muted,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}
