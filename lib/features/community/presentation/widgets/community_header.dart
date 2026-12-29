import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

/// The phone's Community header: search and the three tabs on wine.
class CommunityHeader extends StatelessWidget {
  const CommunityHeader({
    super.key,
    required this.isDark,
    required this.controller,
    required this.onSearch,
    this.onTabTap,
    this.onBack,
  });

  final bool isDark;
  final TabController controller;
  final VoidCallback onSearch;
  final ValueChanged<int>? onTabTap;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    final c = isDark ? NewLookColors.dark : NewLookColors.light;
    final top = MediaQuery.paddingOf(context).top;
    const radius = BorderRadius.vertical(bottom: Radius.circular(26));
    final colors = isDark
        ? const [Color(0xFF2E0D16), Color(0xFF5C1727), Color(0xFF7A1E31)]
        : [
            const Color(0xFF2A0B13),
            c.primary,
            Color.lerp(c.primary, c.accent, .45)!,
          ];
    Widget ring(double size) => IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: .08),
            width: 1.2,
          ),
        ),
      ),
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Only while the header is up: the feed under it is light.
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemStatusBarContrastEnforced: false,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: colors,
            stops: const [0, .55, 1],
          ),
          borderRadius: radius,
          boxShadow: homeShadow(c, tint: c.primary),
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Stack(
            children: [
              PositionedDirectional(end: -70, top: -80, child: ring(230)),
              PositionedDirectional(end: -25, top: -35, child: ring(140)),
              Padding(
                padding: EdgeInsets.fromLTRB(16, top + 8, 16, 14),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    MaxWidthBox(
                      maxWidth: ContentWidth.feed - 32,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              if (onBack != null) ...[
                                _Back(onTap: onBack!),
                                const SizedBox(width: 10),
                              ],
                              Expanded(
                                child: _Search(colors: c, onTap: onSearch),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _Tabs(
                            colors: c,
                            controller: controller,
                            onTap: onTabTap,
                          ),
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
    );
  }
}

class _Back extends StatelessWidget {
  const _Back({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    onPressed: onTap,
    style: IconButton.styleFrom(
      fixedSize: const Size.square(46),
      backgroundColor: Colors.white.withValues(alpha: .12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    ),
    icon: const Icon(
      Icons.arrow_back_ios_new_rounded,
      size: 18,
      color: Colors.white,
    ),
  );
}

class _Search extends StatelessWidget {
  const _Search({required this.colors, required this.onTap});

  final NewLookColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    final fill = c.isDark ? c.surface : Colors.white;
    return HomePress(
      scale: .98,
      child: Semantics(
        button: true,
        child: Material(
          color: fill,
          borderRadius: BorderRadius.circular(15),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const ValueKey('community-search'),
            onTap: onTap,
            child: SizedBox(
              height: 46,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(7, 0, 14, 0),
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: c.accent.withValues(alpha: c.isDark ? .16 : .08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.search_rounded,
                        size: 19,
                        color: c.accent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        context.tr(AppStrings.searchPostsPeopleHashtags),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.nlType.small.copyWith(
                          fontSize: 14,
                          color: c.muted,
                        ),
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

class _Tabs extends StatelessWidget {
  const _Tabs({required this.colors, required this.controller, this.onTap});

  final NewLookColors colors;
  final TabController controller;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    final type = context.nlType.label;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.white.withValues(alpha: .12)),
      ),
      child: TabBar(
        controller: controller,
        onTap: onTap,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        splashBorderRadius: BorderRadius.circular(11),
        overlayColor: WidgetStatePropertyAll(
          Colors.white.withValues(alpha: .06),
        ),
        indicator: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(11),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .18),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        labelColor: colors.isDark ? const Color(0xFF7A1E31) : colors.primary,
        unselectedLabelColor: Colors.white.withValues(alpha: .78),
        labelStyle: type.copyWith(fontSize: 13, fontWeight: FontWeight.w700),
        unselectedLabelStyle: type.copyWith(
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        tabs: [
          _tab(Icons.article_outlined, context.tr(AppStrings.feeds)),
          _tab(Icons.trending_up_rounded, context.tr(AppStrings.trending)),
          _tab(Icons.groups_rounded, context.tr(AppStrings.groups)),
        ],
      ),
    );
  }

  Tab _tab(IconData icon, String label) => Tab(
    height: 38,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          size: 16,
          // The trending arrow points up in Arabic too.
          textDirection: TextDirection.ltr,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    ),
  );
}
