import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';

/// Light status bar icons over the wine head of the chats.
const inboxHeaderStatusBar = SystemUiOverlayStyle(
  statusBarColor: Colors.transparent,
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemStatusBarContrastEnforced: false,
);

Color _chosen(NewLookColors c) =>
    c.isDark ? const Color(0xFF7A1E31) : c.primary;

/// The wine ground of the chats' head.
class InboxHeaderPanel extends StatelessWidget {
  const InboxHeaderPanel({
    super.key,
    required this.isDark,
    required this.child,
  });

  final bool isDark;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = isDark ? NewLookColors.dark : NewLookColors.light;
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
    return DecoratedBox(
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
            SafeArea(bottom: false, child: child),
          ],
        ),
      ),
    );
  }
}

/// One filter of the chats.
class InboxHeaderFilter {
  const InboxHeaderFilter({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
}

/// The phone's chats head: title, new message, search and filters on wine.
class InboxHeader extends StatelessWidget {
  const InboxHeader({
    super.key,
    required this.isDark,
    required this.composeKey,
    required this.onCompose,
    required this.onSearch,
    required this.filters,
    this.refreshing = false,
    this.pull = 0,
  });

  final bool isDark;

  /// Where the new message menu opens from.
  final GlobalKey composeKey;
  final VoidCallback onCompose;
  final VoidCallback onSearch;
  final List<InboxHeaderFilter> filters;
  final bool refreshing;

  /// 0..1 while the list is pulled down to refresh.
  final double pull;

  @override
  Widget build(BuildContext context) {
    final c = isDark ? NewLookColors.dark : NewLookColors.light;
    final type = context.nlType;
    final pulling = pull > .02;
    return InboxHeaderPanel(
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      context.tr(AppStrings.inbox),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.heading2.copyWith(
                        fontSize: 24,
                        height: 1.2,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                HomePress(
                  child: Material(
                    key: composeKey,
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    clipBehavior: Clip.antiAlias,
                    child: Semantics(
                      button: true,
                      label: context.tr('New message'),
                      child: InkWell(
                        onTap: onCompose,
                        child: SizedBox.square(
                          dimension: 42,
                          child: Icon(
                            Icons.edit_rounded,
                            size: 19,
                            color: _chosen(c),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _Search(colors: c, onTap: onSearch),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 36,
            child: _FilterRow(colors: c, filters: filters),
          ),
          const SizedBox(height: 12),
          // Always reserve the bar height so soft refresh never shoves the
          // chat list.
          SizedBox(
            height: 2,
            child: IgnorePointer(
              child: refreshing || pulling
                  ? LinearProgressIndicator(
                      minHeight: 2,
                      value: refreshing ? null : pull.clamp(0.0, 1.0),
                      color: Colors.white,
                      backgroundColor: Colors.white.withValues(alpha: .15),
                    )
                  : const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

class _Search extends StatelessWidget {
  const _Search({required this.colors, required this.onTap});

  final NewLookColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    return HomePress(
      scale: .98,
      child: Semantics(
        button: true,
        child: Material(
          color: c.isDark ? c.surface : Colors.white,
          borderRadius: BorderRadius.circular(15),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            key: const ValueKey('inbox-search'),
            onTap: onTap,
            child: SizedBox(
              height: 46,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(7, 0, 12, 0),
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
                        context.tr(AppStrings.searchChatsAndMessages),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.nlType.small.copyWith(
                          fontSize: 14,
                          color: c.muted,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: c.muted.withValues(alpha: .7),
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

/// The filters in one row; its ends fade while more wait that way.
class _FilterRow extends StatefulWidget {
  const _FilterRow({required this.colors, required this.filters});

  final NewLookColors colors;
  final List<InboxHeaderFilter> filters;

  @override
  State<_FilterRow> createState() => _FilterRowState();
}

class _FilterRowState extends State<_FilterRow> {
  final _controller = ScrollController();
  bool _before = false;
  bool _after = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_update);
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void didUpdateWidget(_FilterRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _update() {
    if (!mounted || !_controller.hasClients) return;
    final pos = _controller.position;
    final before = pos.pixels > 2;
    final after =
        pos.maxScrollExtent > 2 && pos.pixels < pos.maxScrollExtent - 2;
    if (before != _before || after != _after) {
      setState(() {
        _before = before;
        _after = after;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final direction = Directionality.of(context);
    final rtl = direction == TextDirection.rtl;
    final left = rtl ? _after : _before;
    final right = rtl ? _before : _after;
    return Stack(
      children: [
        ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) {
            final fade = rect.width <= 0 ? 0.0 : (32 / rect.width).clamp(0, .5);
            return LinearGradient(
              colors: [
                left ? Colors.transparent : Colors.white,
                Colors.white,
                Colors.white,
                right ? Colors.transparent : Colors.white,
              ],
              stops: [0, fade.toDouble(), 1 - fade.toDouble(), 1],
            ).createShader(rect);
          },
          child: ListView.separated(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: widget.filters.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (_, i) =>
                _Filter(colors: widget.colors, filter: widget.filters[i]),
          ),
        ),
        PositionedDirectional(
          end: 4,
          top: 0,
          bottom: 0,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: _after ? 1 : 0,
              duration: NewLookMetrics.tap,
              child: Center(
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: .9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: _chosen(widget.colors),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Filter extends StatelessWidget {
  const _Filter({required this.colors, required this.filter});

  final NewLookColors colors;
  final InboxHeaderFilter filter;

  @override
  Widget build(BuildContext context) {
    final on = filter.selected;
    final fg = on ? _chosen(colors) : Colors.white.withValues(alpha: .9);
    final radius = BorderRadius.circular(12);
    return Semantics(
      button: true,
      selected: on,
      child: AnimatedContainer(
        duration: NewLookMetrics.reduceMotion(context)
            ? Duration.zero
            : NewLookMetrics.tap,
        decoration: BoxDecoration(
          color: on ? Colors.white : Colors.white.withValues(alpha: .1),
          borderRadius: radius,
          border: Border.all(
            color: on ? Colors.white : Colors.white.withValues(alpha: .14),
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: filter.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(filter.icon, size: 15, color: fg),
                  const SizedBox(width: 5),
                  Text(
                    filter.label,
                    style: context.nlType.label.copyWith(
                      fontSize: 13,
                      fontWeight: on ? FontWeight.w700 : FontWeight.w500,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
