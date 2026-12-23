import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/shared/widgets/local_profile_avatar_image.dart';
import 'package:egy_akin/features/profile/presentation/widgets/profile_banner_art.dart';

import '../../../../../exports.dart';

/// One number of the stats row; [onTap] opens its page.
class DesktopProfileStat {
  const DesktopProfileStat({
    required this.value,
    required this.label,
    required this.onTap,
  });

  final String value;
  final String label;
  final VoidCallback onTap;
}

/// One row of the left menu card.
class DesktopProfileMenuItem {
  const DesktopProfileMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

/// One tab of the right column card.
class DesktopProfileTab {
  const DesktopProfileTab({required this.label, required this.builder});

  final String label;
  final WidgetBuilder builder;
}

/// Desktop profile (≥ 900px): cover hero, identity, KPI strip, account menu
/// and activity tabs. Phone layout is unchanged.
class DesktopProfileView extends StatefulWidget {
  const DesktopProfileView({
    super.key,
    required this.displayName,
    required this.specialtyLine,
    required this.initials,
    required this.imageUrl,
    required this.userId,
    required this.imageRevision,
    required this.isVerified,
    required this.isCameraBusy,
    required this.onAvatarTap,
    required this.onChangePhoto,
    required this.onEditProfile,
    required this.stats,
    required this.menu,
    required this.onSignOut,
    required this.signingOut,
    required this.tabs,
    this.notices = const [],
    this.professionalProfile,
  });

  final String displayName;
  final String specialtyLine;
  final String initials;
  final String? imageUrl;
  final int? userId;
  final int imageRevision;
  final bool isVerified;
  final bool isCameraBusy;
  final VoidCallback onAvatarTap;
  final VoidCallback? onChangePhoto;
  final VoidCallback onEditProfile;
  final List<DesktopProfileStat> stats;
  final List<DesktopProfileMenuItem> menu;
  final VoidCallback? onSignOut;
  final bool signingOut;
  final List<DesktopProfileTab> tabs;
  final List<Widget> notices;

  /// The card that opens my professional profile (v4.1); brings its own gap.
  final Widget? professionalProfile;

  @override
  State<DesktopProfileView> createState() => _DesktopProfileViewState();
}

class _DesktopProfileViewState extends State<DesktopProfileView> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: t.page,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              t.primary.withValues(alpha: Theme.of(context).brightness ==
                      Brightness.dark
                  ? 0.10
                  : 0.05),
              t.page,
              t.page,
            ],
            stops: const [0, 0.28, 1],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gutter =
                constraints.maxWidth >= 1100 ? AppSpace.xxl : AppSpace.lg;
            final twoColumns = constraints.maxWidth >= 900;
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                gutter,
                AppSpace.xl,
                gutter,
                AppSpace.xxl + 8,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _HeroCard(widget: widget),
                      if (widget.stats.isNotEmpty) ...[
                        const SizedBox(height: AppSpace.lg),
                        _StatsRow(stats: widget.stats),
                      ],
                      for (final notice in widget.notices) ...[
                        const SizedBox(height: AppSpace.md),
                        notice,
                      ],
                      ?widget.professionalProfile,
                      const SizedBox(height: AppSpace.lg),
                      if (twoColumns)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 300,
                              child: Column(
                                children: [
                                  _AccountCard(items: widget.menu),
                                  const SizedBox(height: AppSpace.md),
                                  _SignOutCard(
                                    onSignOut: widget.onSignOut,
                                    signingOut: widget.signingOut,
                                  ),
                                ],
                              ),
                            ),
                            if (widget.tabs.isNotEmpty) ...[
                              const SizedBox(width: AppSpace.lg),
                              Expanded(child: _buildTabsCard(context)),
                            ],
                          ],
                        )
                      else ...[
                        _AccountCard(items: widget.menu),
                        const SizedBox(height: AppSpace.md),
                        _SignOutCard(
                          onSignOut: widget.onSignOut,
                          signingOut: widget.signingOut,
                        ),
                        if (widget.tabs.isNotEmpty) ...[
                          const SizedBox(height: AppSpace.lg),
                          _buildTabsCard(context),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTabsCard(BuildContext context) {
    final index = widget.tabs.isEmpty
        ? 0
        : _tab.clamp(0, widget.tabs.length - 1);
    final t = context.tokens;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: t.inputBorder)),
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppUnderlineTabs(
                labels: [for (final tab in widget.tabs) tab.label],
                selectedIndex: index,
                onChanged: (i) => setState(() => _tab = i),
              ),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 280),
            child: KeyedSubtree(
              key: ValueKey('profile-tab-$index'),
              child: Builder(builder: widget.tabs[index].builder),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Hero ───────────────────────────────────────────────────────────────────

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.widget});

  final DesktopProfileView widget;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    const avatar = 124.0;
    const cover = 220.0;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(AppRadius.card),
                ),
                child: SizedBox(
                  height: cover,
                  width: double.infinity,
                  child: ProfileBannerArt(isDark: isDark, wide: true),
                ),
              ),
              PositionedDirectional(
                start: 28,
                top: cover - avatar / 2 - 2,
                child: _Avatar(
                  size: avatar,
                  initials: widget.initials,
                  imageUrl: widget.imageUrl,
                  userId: widget.userId,
                  revision: widget.imageRevision,
                  onTap: widget.onAvatarTap,
                  onCameraTap: widget.onChangePhoto,
                  isCameraBusy: widget.isCameraBusy,
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              28 + avatar + 22,
              20,
              24,
              24,
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final stackActions = constraints.maxWidth < 520;
                final identity = Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Wrap(
                      spacing: AppSpace.sm,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          widget.displayName,
                          style: AppText.pageTitle.copyWith(
                            color: t.ink,
                            fontSize: 28,
                            letterSpacing: -0.4,
                          ),
                        ),
                        if (widget.isVerified)
                          AppStatusPill(
                            label: context.tr(AppStrings.verified),
                            tone: AppStatusTone.success,
                          ),
                      ],
                    ),
                    if (widget.specialtyLine.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF342E31)
                              : t.primarySoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.medical_services_outlined,
                              size: 15,
                              color: isDark
                                  ? const Color(0xFFFFB3BD)
                                  : t.primaryText,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                widget.specialtyLine,
                                style: AppText.body.copyWith(
                                  color: isDark
                                      ? const Color(0xFFFFB3BD)
                                      : t.primaryText,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                );
                final actions = Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    AppButton.secondary(
                      label: context.tr(AppStrings.changePhoto),
                      icon: Icons.photo_camera_outlined,
                      isLoading: widget.isCameraBusy,
                      onPressed: widget.onChangePhoto,
                    ),
                    AppButton(
                      label: context.tr(AppStrings.editProfile),
                      icon: Icons.edit_outlined,
                      onPressed: widget.onEditProfile,
                    ),
                  ],
                );
                if (stackActions) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      identity,
                      const SizedBox(height: AppSpace.md),
                      actions,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: identity),
                    const SizedBox(width: AppSpace.lg),
                    actions,
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Stats ──────────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});

  final List<DesktopProfileStat> stats;

  /// Prefer one equal row; when wrapping, avoid a lonely single tile.
  int _columnsFor(double width, int count) {
    if (count <= 1) return 1;
    if (width < 520) return 1;
    if (width < 720) return count == 3 ? 3 : 2;
    const minTile = 148.0;
    var cols = (width / minTile).floor().clamp(1, count);
    while (cols > 1 && count > cols && count % cols == 1) {
      cols--;
    }
    return cols;
  }

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = _columnsFor(constraints.maxWidth, stats.length);
        final rows = <List<DesktopProfileStat>>[];
        for (var i = 0; i < stats.length; i += cols) {
          final end = (i + cols).clamp(0, stats.length);
          rows.add(stats.sublist(i, end));
        }
        return Column(
          children: [
            for (var r = 0; r < rows.length; r++) ...[
              if (r > 0) const SizedBox(height: AppSpace.md),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var c = 0; c < rows[r].length; c++) ...[
                    if (c > 0) const SizedBox(width: AppSpace.md),
                    Expanded(
                      child: AppKpiTile(
                        label: rows[r][c].label,
                        value: rows[r][c].value,
                        onTap: rows[r][c].onTap,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

// ─── Account / sign out ─────────────────────────────────────────────────────

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.items});

  final List<DesktopProfileMenuItem> items;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 8),
            child: Text(
              context.tr(AppStrings.account),
              style: AppText.cardTitle.copyWith(color: t.ink),
            ),
          ),
          for (var i = 0; i < items.length; i++)
            _MenuRow(
              icon: items[i].icon,
              title: items[i].title,
              subtitle: items[i].subtitle,
              onTap: items[i].onTap,
              showDivider: i > 0,
            ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }
}

class _SignOutCard extends StatelessWidget {
  const _SignOutCard({
    required this.onSignOut,
    required this.signingOut,
  });

  final VoidCallback? onSignOut;
  final bool signingOut;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      padding: EdgeInsets.zero,
      child: _MenuRow(
        icon: Icons.logout_rounded,
        title: context.tr(AppStrings.signOut),
        onTap: signingOut ? null : onSignOut,
        showDivider: false,
        danger: true,
        trailing: signingOut
            ? SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: t.danger,
                ),
              )
            : null,
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.onTap,
    required this.showDivider,
    this.subtitle,
    this.danger = false,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool showDivider;
  final bool danger;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        hoverColor: t.rowHover,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            border: showDivider
                ? Border(top: BorderSide(color: t.divider))
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: danger ? t.dangerSoft : t.primarySoft,
                  borderRadius: BorderRadius.circular(AppRadius.control),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: danger ? t.danger : t.primaryText,
                ),
              ),
              const SizedBox(width: AppSpace.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: AppText.table.copyWith(
                        color: danger ? t.danger : t.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.secondary.copyWith(color: t.muted),
                      ),
                  ],
                ),
              ),
              trailing ??
                  Icon(
                    Directionality.of(context) == TextDirection.rtl
                        ? Icons.chevron_left_rounded
                        : Icons.chevron_right_rounded,
                    size: 20,
                    color: t.muted,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Avatar ─────────────────────────────────────────────────────────────────

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.size,
    required this.initials,
    required this.imageUrl,
    required this.userId,
    required this.revision,
    required this.onTap,
    this.onCameraTap,
    this.isCameraBusy = false,
  });

  final double size;
  final String initials;
  final String? imageUrl;
  final int? userId;
  final int revision;
  final VoidCallback onTap;
  final VoidCallback? onCameraTap;
  final bool isCameraBusy;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: t.primarySoft,
                border: Border.all(color: t.surface, width: 5),
                boxShadow: [
                  BoxShadow(
                    color: t.primary.withValues(alpha: 0.35),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: ClipOval(
                child: LocalProfileAvatarImage(
                  imageUrl: imageUrl,
                  userId: userId,
                  revision: revision,
                  width: size,
                  height: size,
                  fallback: Center(
                    child: Text(
                      initials,
                      style: TextStyle(
                        fontSize: size * 0.28,
                        fontWeight: FontWeight.w700,
                        color: t.primaryText,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        if (onCameraTap != null)
          Positioned(
            right: 2,
            bottom: 2,
            child: Material(
              color: Colors.transparent,
              child: Semantics(
                button: true,
                label: context.tr('Change photo'),
                child: InkWell(
                onTap: isCameraBusy ? null : onCameraTap,
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFFFFB3BD),
                        Color(0xFFD2566A),
                        Color(0xFF8E0E23),
                      ],
                      stops: [0.0, 0.55, 1.0],
                    ),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: isDark ? 0.28 : 0.7),
                      width: 1.6,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFB3BD)
                            .withValues(alpha: isDark ? 0.35 : 0.28),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: isCameraBusy
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 1.8,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(
                            Icons.photo_camera_rounded,
                            size: 17,
                            color: Colors.white,
                          ),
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
