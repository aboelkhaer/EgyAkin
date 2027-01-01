import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/score_history/presentation/cubit/score_history_state.dart';
import 'package:egy_akin/features/score_history/presentation/signed_points.dart';
import 'package:egy_akin/features/v4_account/presentation/points_guide_sheet.dart';

/// Opens the score history page as a desktop dialog.
Future<void> showDesktopScoreHistory({
  required BuildContext context,
  required String doctorId,
}) {
  return showAppDialog<void>(
    context: context,
    width: 640,
    builder: (_) => BlocProvider(
      create: (_) => ScoreHistoryCubit(sl()),
      child: ScoreHistoryScreen(doctorId: doctorId),
    ),
  );
}

/// Desktop score history: what earned the points, when, and how many.
class DesktopScoreHistory extends StatelessWidget {
  const DesktopScoreHistory({
    super.key,
    required this.state,
    required this.hasMore,
    required this.scrollController,
    required this.onLoadMore,
    required this.onRetry,
  });

  final ScoreHistoryState state;
  final bool hasMore;
  final ScrollController? scrollController;
  final VoidCallback onLoadMore;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppOverlayHeader(
          title: context.tr(AppStrings.scoreHistory),
          subtitle: context.tr(AppStrings.trackPointsEarnedFromYourActivity),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpace.xl),
          child: PointsGuideLink(),
        ),
        Flexible(
          child: state.maybeWhen(
            orElse: () => const NLSkeleton(
              kind: NLSkeletonKind.rows,
              count: 4,
              padding: EdgeInsets.all(AppSpace.xl),
              framed: false,
            ),
            error: (message) => AppEmptyState(
              message: message,
              actionLabel: context.tr(AppStrings.tryAgain),
              onAction: onRetry,
            ),
            loaded: (history, isSeeMore) {
              final entries = history.data ?? const [];
              if (entries.isEmpty) {
                return AppEmptyState(
                  message: context.tr(
                    AppStrings.pointsEarnedWillAppearInHistory,
                  ),
                );
              }
              return SingleChildScrollView(
                controller: scrollController,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppDataTable(
                      semanticLabel: context.tr(AppStrings.scoreHistory),
                      columns: [
                        AppTableColumn(
                          context.tr(AppStrings.activityLabel),
                          minWidth: 200,
                        ),
                        AppTableColumn(
                          context.tr(AppStrings.whenLabel),
                          width: 150,
                        ),
                        AppTableColumn(
                          context.tr(AppStrings.points),
                          width: 90,
                          alignEnd: true,
                        ),
                      ],
                      rows: [for (final entry in entries) _row(context, entry)],
                    ),
                    if (hasMore || isSeeMore)
                      Padding(
                        padding: const EdgeInsets.all(AppSpace.lg),
                        child: Center(
                          child: AppButton.tinted(
                            label: context.tr(AppStrings.loadMore),
                            icon: Icons.expand_more_rounded,
                            size: AppButtonSize.small,
                            isLoading: isSeeMore,
                            onPressed: onLoadMore,
                          ),
                        ),
                      )
                    else
                      const SizedBox(height: AppSpace.sm),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  List<Widget> _row(BuildContext context, ScoreModel entry) {
    final t = context.tokens;
    return [
      Text(
        context.tr(entry.action ?? ''),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: AppText.table.copyWith(
          color: t.ink,
          fontWeight: FontWeight.w600,
        ),
      ),
      Text(
        TimeAgoService.instance.formatTimeAgoFromString(
          entry.updateAt.toString(),
          context,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: AppText.table.copyWith(color: t.muted),
      ),
      AppStatusPill(
        label: signedPoints(int.tryParse(entry.score ?? '') ?? 0),
        tone: AppStatusTone.success,
      ),
    ];
  }
}
