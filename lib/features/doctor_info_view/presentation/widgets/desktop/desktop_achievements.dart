import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/v4_account/presentation/points_guide_sheet.dart';

/// Opens my achievements as a desktop page.
Future<void>? openDesktopAchievements({required String doctorId}) {
  return navigatorKey.currentState?.push<void>(
    MaterialPageRoute(
      settings: const RouteSettings(name: AppRoutes.achievements),
      builder: (_) => BlocProvider(
        create: (_) =>
            DoctorInfoViewCubit(sl(), sl(), sl(), sl(), sl(), sl()),
        child: Scaffold(
          body: AchievementsTab(
            isProfileFeature: true,
            currentDoctorId: doctorId,
          ),
        ),
      ),
    ),
  );
}

/// Page frame of my achievements: breadcrumb, title and the badge count.
class DesktopAchievementsPage extends StatelessWidget {
  const DesktopAchievementsPage({
    super.key,
    required this.count,
    required this.child,
  });

  /// Null while loading.
  final int? count;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppPageBody(
      title: context.tr(AppStrings.achievements),
      subtitle: Text(context.tr(AppStrings.exploreYourAccomplishments)),
      maxWidth: ContentWidth.wide,
      breadcrumbs: [
        AppBreadcrumb(
          context.tr(AppStrings.profile),
          onTap: () => Navigator.of(context).maybePop(),
        ),
        AppBreadcrumb(context.tr(AppStrings.achievements)),
      ],
      actions: [
        if ((count ?? 0) > 0)
          AppStatusPill(
            label: '$count ${context.tr(AppStrings.badges)}',
            tone: AppStatusTone.info,
          ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PointsGuideLink(),
          const SizedBox(height: AppSpace.sm),
          child,
        ],
      ),
    );
  }
}

/// Badges in as many columns of at least 180px as fit. A badge opens its
/// details in a dialog.
class DesktopAchievementsGrid extends StatelessWidget {
  const DesktopAchievementsGrid({super.key, required this.achievements});

  final List<GetAchievementsModelResponse> achievements;

  static const double _minCard = 180;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppSpace.lg;
        final columns = ((constraints.maxWidth + gap) / (_minCard + gap))
            .floor()
            .clamp(1, 12);
        return Column(
          children: [
            for (var i = 0; i < achievements.length; i += columns)
              Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : gap),
                // Cards of a row share its height.
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var j = i; j < i + columns; j++) ...[
                        if (j > i) const SizedBox(width: gap),
                        Expanded(
                          child: j < achievements.length
                              ? _card(context, achievements[j])
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _card(BuildContext context, GetAchievementsModelResponse badge) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 20, 14, 16),
      onTap: () => _showDetails(context, badge),
      child: Column(
        children: [
          _BadgeImage(url: badge.image ?? '', size: 84),
          const SizedBox(height: 10),
          Text(
            badge.name ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppText.table.copyWith(
              color: context.tokens.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (_hasScore(badge)) ...[
            const SizedBox(height: 10),
            _points(context, badge),
          ],
        ],
      ),
    );
  }

  static bool _hasScore(GetAchievementsModelResponse badge) =>
      (badge.score ?? '').trim().isNotEmpty;

  static Widget _points(
    BuildContext context,
    GetAchievementsModelResponse badge,
  ) => AppStatusPill(
    label: '+${badge.score!.trim()} ${context.tr(AppStrings.points)}',
    tone: AppStatusTone.warning,
  );

  void _showDetails(BuildContext context, GetAchievementsModelResponse badge) {
    final description = (badge.description ?? '').trim();
    showAppDialog<void>(
      context: context,
      width: 420,
      builder: (dialogContext) => AppDialog(
        title: badge.name ?? '',
        actions: [
          AppButton(
            label: dialogContext.tr(AppStrings.ok),
            icon: Icons.check_rounded,
            onPressed: () => Navigator.of(dialogContext).pop(),
          ),
        ],
        child: Column(
          children: [
            _BadgeImage(url: badge.image ?? '', size: 112),
            if (_hasScore(badge)) ...[
              const SizedBox(height: AppSpace.md),
              _points(dialogContext, badge),
            ],
            if (description.isNotEmpty) ...[
              const SizedBox(height: AppSpace.md),
              Text(description, textAlign: TextAlign.center),
            ],
          ],
        ),
      ),
    );
  }
}

class _BadgeImage extends StatelessWidget {
  const _BadgeImage({required this.url, required this.size});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final inner = size * 0.72;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: t.primarySoft),
      child: url.isEmpty
          ? Icon(
              Icons.emoji_events_outlined,
              size: size * 0.45,
              color: t.primaryText,
            )
          : ClipOval(
              child: CustomCachedNetworkImage(
                imageUrl: url,
                width: inner,
                height: inner,
              ),
            ),
    );
  }
}
