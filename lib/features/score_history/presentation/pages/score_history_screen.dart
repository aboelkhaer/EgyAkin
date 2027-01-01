import 'package:egy_akin/app/shared/widgets/sheet_scroll_controller.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/load_error_view.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/score_history/presentation/cubit/score_history_state.dart';
import 'package:egy_akin/features/score_history/presentation/signed_points.dart';
import 'package:egy_akin/features/score_history/presentation/widgets/desktop/desktop_score_history.dart';
import 'package:egy_akin/features/v4_account/presentation/points_guide_sheet.dart';
import '../../../../exports.dart';

class ScoreHistoryScreen extends StatefulWidget {
  final String doctorId;
  const ScoreHistoryScreen({super.key, required this.doctorId});

  @override
  State<ScoreHistoryScreen> createState() => _ScoreHistoryScreenState();
}

class _ScoreHistoryScreenState extends State<ScoreHistoryScreen> {
  ScoreHistoryCubit? _cubit;

  @override
  void initState() {
    super.initState();
    context.read<ScoreHistoryCubit>().getScoreHistory(widget.doctorId);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cubit = context.read<ScoreHistoryCubit>();
      if (!_cubit!.isClosed) {
        _cubit!.scrollController = SheetScrollController();
        _cubit!.scrollController!.addListener(_onScroll);
      }
    });
  }

  @override
  void dispose() {
    if (_cubit != null && !_cubit!.isClosed) {
      _cubit!.scrollController!.dispose();
    }
    super.dispose();
  }

  void _onScroll() {
    final cubit = context.read<ScoreHistoryCubit>();
    if (cubit.isLastPage) return;

    final maxScroll = cubit.scrollController!.position.maxScrollExtent;
    final currentScroll = cubit.scrollController!.position.pixels;
    const threshold = 200.0;
    if (!cubit.isLoadingMoreForScroll &&
        maxScroll - currentScroll <= threshold) {
      cubit.isLoadingMoreForScroll = true;
      cubit.loadMorePatients(widget.doctorId);
    }
  }

  void _loadMore(ScoreHistoryCubit cubit) {
    if (cubit.isLastPage || cubit.isLoadingMoreForScroll) return;
    cubit.isLoadingMoreForScroll = true;
    cubit.loadMorePatients(widget.doctorId);
  }

  Widget _buildDesktop(ScoreHistoryCubit cubit) {
    return BlocBuilder<ScoreHistoryCubit, ScoreHistoryState>(
      builder: (context, state) => DesktopScoreHistory(
        state: state,
        hasMore: !cubit.isLastPage &&
            state.maybeWhen(
              loaded: (history, _) => (history.lastPage ?? 1) > 1,
              orElse: () => false,
            ),
        scrollController: cubit.scrollController,
        onLoadMore: () => _loadMore(cubit),
        onRetry: () {
          // A failed page leaves this set.
          cubit.isLoadingMoreForScroll = false;
          cubit.getScoreHistory(widget.doctorId);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cubit = ScoreHistoryCubit.get(context);
    if (context.isDesktopLayout) return _buildDesktop(cubit);

    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
        final primary = HomeDashboardColors.primary(isDark);
        final titleColor = HomeDashboardColors.title(isDark);
        final muted = HomeDashboardColors.subtitle(isDark);
        final scaffold = HomeDashboardColors.scaffold(isDark);

        return ColoredBox(
          color: scaffold,
          child: Column(
            children: [
              NewLookTheme(
                isDark: isDark,
                child: Builder(
                  builder: (context) {
                    final c = context.nl;
                    final type = context.nlType;
                    return NLWinePanel(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .3),
                                borderRadius: BorderRadius.circular(99),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: nlWineGlass(radius: 15),
                                child: Icon(
                                  Icons.stars_rounded,
                                  color: c.panelText,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      context.tr(AppStrings.scoreHistory),
                                      style: type.label.copyWith(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: c.panelText,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      context.tr(
                                        AppStrings
                                            .trackPointsEarnedFromYourActivity,
                                      ),
                                      style: type.small.copyWith(
                                        fontSize: 12.5,
                                        color: c.panelMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          PointsGuideLink(color: c.panelText),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: BlocBuilder<ScoreHistoryCubit, ScoreHistoryState>(
                  builder: (context, state) {
                    return state.maybeWhen(
                      orElse: () => NLSkeleton(
                        kind: NLSkeletonKind.rows,
                        count: 6,
                        isDark: isDark,
                      ),
                      error: (message) => LoadErrorView(
                        message: message,
                        onRetry: () => cubit.getScoreHistory(widget.doctorId),
                      ),
                      loaded: (scoreHistory, isSeeMore) {
                        final entries = scoreHistory.data ?? [];
                        if (entries.isEmpty) {
                          return RefreshIndicator(
                            onRefresh: () async {
                              await cubit.getScoreHistory(widget.doctorId);
                            },
                            color: primary,
                            child: ListView(
                              physics: const AlwaysScrollableScrollPhysics(
                                parent: BouncingScrollPhysics(),
                              ),
                              children: [
                                SizedBox(
                                  height:
                                      MediaQuery.sizeOf(context).height * 0.4,
                                  child: DashboardEmptyState(
                                    isDark: isDark,
                                    icon: Icons.workspace_premium_outlined,
                                    title: context.tr(
                                      AppStrings.noScoreActivityYet,
                                    ),
                                    subtitle: context.tr(
                                      AppStrings.pointsEarnedWillAppearInHistory,
                                    ),
                                    hint: context.tr(
                                      AppStrings.completeTasksToStartEarningPoints,
                                    ),
                                    hintIcon: Icons.star_outline_rounded,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.separated(
                          controller: cubit.scrollController,
                          physics: const BouncingScrollPhysics(
                            parent: AlwaysScrollableScrollPhysics(),
                          ),
                          padding: EdgeInsets.fromLTRB(14.w, 4.h, 14.w, 20.h),
                          itemCount: entries.length + (isSeeMore ? 1 : 0),
                          separatorBuilder: (_, __) => SizedBox(height: 8.h),
                          itemBuilder: (context, index) {
                            if (index >= entries.length) {
                              return const NLMoreLoading(padding: 8);
                            }

                            final scoreModel = entries[index];
                            final points =
                                int.tryParse(scoreModel.score ?? '0') ?? 0;
                            final pointsLabel = points.abs() != 1
                                ? context.tr(AppStrings.points)
                                : (context.currentLocale?.languageCode == 'ar'
                                    ? context.tr(AppStrings.points)
                                    : context.tr(AppStrings.point));

                            return Container(
                              padding: EdgeInsets.fromLTRB(
                                12.w,
                                12.h,
                                12.w,
                                12.h,
                              ),
                              decoration: HomeDashboardDecor.card(isDark)
                                  .copyWith(
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 42.r,
                                    height: 42.r,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: HomeDashboardColors.score
                                          .withOpacity(isDark ? 0.2 : 0.12),
                                    ),
                                    child: Icon(
                                      Icons.bolt_rounded,
                                      color: HomeDashboardColors.score,
                                      size: 20.sp,
                                    ),
                                  ),
                                  SizedBox(width: 12.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          context.tr(
                                            scoreModel.action?.toString() ?? '',
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            fontWeight: FontWeight.w700,
                                            color: titleColor,
                                          ),
                                        ),
                                        SizedBox(height: 4.h),
                                        Text(
                                          TimeAgoService.instance
                                              .formatTimeAgoFromString(
                                            scoreModel.updateAt.toString(),
                                            context,
                                          ),
                                          style: TextStyle(
                                            fontSize: 11.sp,
                                            fontWeight: FontWeight.w500,
                                            color: muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 8.w),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10.w,
                                      vertical: 6.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: HomeDashboardColors.score
                                          .withOpacity(isDark ? 0.18 : 0.12),
                                      borderRadius: BorderRadius.circular(99),
                                      border: Border.all(
                                        color: HomeDashboardColors.score
                                            .withOpacity(0.3),
                                      ),
                                    ),
                                    child: Text(
                                      '${signedPoints(points)} $pointsLabel',
                                      style: TextStyle(
                                        fontSize: 11.sp,
                                        fontWeight: FontWeight.w800,
                                        color: isDark
                                            ? Colors.white
                                            : const Color(0xFF047857),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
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
