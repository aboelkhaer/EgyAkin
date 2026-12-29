import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/inbox/presentation/widgets/inbox_header.dart';

/// Skeleton that mirrors the inbox header + thread list layout.
class InboxLoadingShimmer extends StatelessWidget {
  final bool isDark;

  const InboxLoadingShimmer({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final scaffold = HomeDashboardColors.scaffold(isDark);
    final base = isDark ? const Color(0xFF3A3337) : const Color(0xFFEFE9DE);
    final highlight = isDark
        ? const Color(0xFF463E42)
        : const Color(0xFFF6F2EA);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: inboxHeaderStatusBar,
      child: Scaffold(
        backgroundColor: scaffold,
        body: FadeIn(
          duration: const Duration(milliseconds: 280),
          child: Column(
            children: [
              InboxHeaderPanel(
                isDark: isDark,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
                  child: Shimmer.fromColors(
                    baseColor: Colors.white.withValues(alpha: .12),
                    highlightColor: Colors.white.withValues(alpha: .26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            _bone(96, 24, 8),
                            const Spacer(),
                            _bone(42, 42, 14),
                          ],
                        ),
                        const SizedBox(height: 12),
                        _bone(null, 46, 15),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            for (var i = 0; i < 3; i++) ...[
                              if (i > 0) const SizedBox(width: 8),
                              Expanded(child: _bone(null, 36, 12)),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 24.h),
                  itemCount: 8,
                  itemBuilder: (context, index) {
                    return FadeInUp(
                      from: 12,
                      duration: const Duration(milliseconds: 380),
                      delay: Duration(milliseconds: 40 * index),
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 10.h),
                        child: _ThreadRowBone(
                          isDark: isDark,
                          base: base,
                          highlight: highlight,
                          titleWidth: index.isEven ? 0.55 : 0.42,
                          previewWidth: index.isEven ? 0.88 : 0.7,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _bone(double? width, double height, double radius) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

class _ThreadRowBone extends StatelessWidget {
  final bool isDark;
  final Color base;
  final Color highlight;
  final double titleWidth;
  final double previewWidth;

  const _ThreadRowBone({
    required this.isDark,
    required this.base,
    required this.highlight,
    required this.titleWidth,
    required this.previewWidth,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
      decoration: HomeDashboardDecor.card(isDark),
      child: Shimmer.fromColors(
        baseColor: base,
        highlightColor: highlight,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40.r,
              height: 40.r,
              decoration: BoxDecoration(color: base, shape: BoxShape.circle),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: titleWidth,
                          child: Container(
                            height: 11.h,
                            decoration: BoxDecoration(
                              color: base,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
                        ),
                      ),
                      Container(
                        width: 36.w,
                        height: 9.h,
                        decoration: BoxDecoration(
                          color: base,
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 8.h),
                  FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: previewWidth,
                    child: Container(
                      height: 9.h,
                      decoration: BoxDecoration(
                        color: base,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 6.h),
                  FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: previewWidth * 0.65,
                    child: Container(
                      height: 9.h,
                      decoration: BoxDecoration(
                        color: base,
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
