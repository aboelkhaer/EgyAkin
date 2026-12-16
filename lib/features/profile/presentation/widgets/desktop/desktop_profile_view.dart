import 'dart:ui';

import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/shared/widgets/local_profile_avatar_image.dart';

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
    const avatar = 118.0;
    const cover = 168.0;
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
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              t.primary,
                              Color.lerp(t.primary, const Color(0xFF342E31), 0.35)!,
                              Color.lerp(t.primary, const Color(0xFF0F172A), 0.55)!,
                            ],
                            stops: const [0, 0.55, 1],
                          ),
                        ),
                      ),
                      Positioned(
                        top: -40,
                        right: -30,
                        child: _GlowOrb(
                          size: 200,
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      Positioned(
                        bottom: -50,
                        left: 80,
                        child: _GlowOrb(
                          size: 160,
                          color: Colors.white.withValues(alpha: 0.10),
                        ),
                      ),
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0),
                                Colors.black.withValues(
                                  alpha: isDark ? 0.35 : 0.18,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      // Soft brand watermark
                      const Positioned(
                        right: 28,
                        bottom: 18,
                        child: Opacity(
                          opacity: 0.22,
                          child: Text(
                            'EgyAkin',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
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
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              28 + avatar + 22,
              18,
              24,
              22,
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
                      const SizedBox(height: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.work_outline_rounded,
                            size: 15,
                            color: t.muted,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              widget.specialtyLine,
                              style: AppText.body.copyWith(
                                color: t.muted,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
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

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 28, sigmaY: 28),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}

// ─── Stats ──────────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.stats});

  final List<DesktopProfileStat> stats;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final perRow = constraints.maxWidth >= 900
            ? stats.length.clamp(1, 4)
            : (constraints.maxWidth >= 640 ? 2 : 1);
        return Wrap(
          spacing: AppSpace.md,
          runSpacing: AppSpace.md,
          children: [
            for (final stat in stats)
              SizedBox(
                width: perRow == 1
                    ? constraints.maxWidth
                    : (constraints.maxWidth - AppSpace.md * (perRow - 1)) /
                        perRow,
                child: AppKpiTile(
                  label: stat.label,
                  value: stat.value,
                  onTap: stat.onTap,
                ),
              ),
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
  });

  final double size;
  final String initials;
  final String? imageUrl;
  final int? userId;
  final int revision;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return MouseRegion(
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
    );
  }
}
