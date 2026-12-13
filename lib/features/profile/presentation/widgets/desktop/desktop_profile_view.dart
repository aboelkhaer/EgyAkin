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

/// Desktop profile (≥ 900px): header card with cover, avatar, name,
/// specialty and the photo / edit buttons, the stats row, then the menu on
/// the left and the profile tabs on the right. Every action is passed in, so
/// the phone page and this one run the same flows.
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

  /// Verification and syndicate card notices, shown under the header.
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final gutter = constraints.maxWidth >= 1000
              ? AppSpace.xxl
              : AppSpace.lg;
          final twoColumns = constraints.maxWidth >= 860;
          final menu = _MenuCard(
            items: widget.menu,
            onSignOut: widget.onSignOut,
            signingOut: widget.signingOut,
          );
          final tabs = widget.tabs.isEmpty ? null : _buildTabsCard(context);
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              gutter,
              AppSpace.xl,
              gutter,
              AppSpace.xxl,
            ),
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeaderCard(context),
                    for (final notice in widget.notices) ...[
                      const SizedBox(height: AppSpace.md),
                      notice,
                    ],
                    const SizedBox(height: AppSpace.lg),
                    if (twoColumns)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(width: 320, child: menu),
                          if (tabs != null) ...[
                            const SizedBox(width: AppSpace.lg),
                            Expanded(child: tabs),
                          ],
                        ],
                      )
                    else ...[
                      menu,
                      if (tabs != null) ...[
                        const SizedBox(height: AppSpace.lg),
                        tabs,
                      ],
                    ],
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderCard(BuildContext context) {
    final t = context.tokens;
    const avatar = 108.0;
    const cover = 120.0;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                height: cover,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [t.primary, t.primary.withValues(alpha: 0.62)],
                  ),
                ),
              ),
              PositionedDirectional(
                start: 24,
                top: cover - avatar / 2 - 4,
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
            padding: const EdgeInsetsDirectional.fromSTEB(
              24 + avatar + 20,
              14,
              24,
              20,
            ),
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpace.lg,
              runSpacing: AppSpace.md,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Wrap(
                      spacing: AppSpace.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          widget.displayName,
                          style: AppText.pageTitle.copyWith(color: t.ink),
                        ),
                        if (widget.isVerified)
                          AppStatusPill(
                            label: context.tr(AppStrings.verified),
                            tone: AppStatusTone.success,
                          ),
                      ],
                    ),
                    if (widget.specialtyLine.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        widget.specialtyLine,
                        style: AppText.table.copyWith(color: t.muted),
                      ),
                    ],
                  ],
                ),
                Wrap(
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
                ),
              ],
            ),
          ),
          if (widget.stats.isNotEmpty)
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: t.divider)),
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < widget.stats.length; i++)
                      Expanded(
                        child: _StatCell(
                          stat: widget.stats[i],
                          showDivider: i > 0,
                        ),
                      ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTabsCard(BuildContext context) {
    final index = _tab.clamp(0, widget.tabs.length - 1);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsetsDirectional.only(start: 4, top: 4),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: context.tokens.inputBorder),
              ),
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
          KeyedSubtree(
            key: ValueKey('profile-tab-$index'),
            child: Builder(builder: widget.tabs[index].builder),
          ),
        ],
      ),
    );
  }
}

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
            border: Border.all(color: t.surface, width: 4),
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
                    fontSize: size * 0.3,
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

class _StatCell extends StatelessWidget {
  const _StatCell({required this.stat, required this.showDivider});

  final DesktopProfileStat stat;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: stat.onTap,
        hoverColor: t.rowHover,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
          decoration: BoxDecoration(
            border: showDivider
                ? BorderDirectional(start: BorderSide(color: t.divider))
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(stat.value, style: AppText.kpi.copyWith(color: t.ink)),
              const SizedBox(height: 4),
              Text(
                stat.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.secondary.copyWith(color: t.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({
    required this.items,
    required this.onSignOut,
    required this.signingOut,
  });

  final List<DesktopProfileMenuItem> items;
  final VoidCallback? onSignOut;
  final bool signingOut;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < items.length; i++)
            _MenuRow(
              icon: items[i].icon,
              title: items[i].title,
              subtitle: items[i].subtitle,
              onTap: items[i].onTap,
              showDivider: i > 0,
            ),
          _MenuRow(
            icon: Icons.logout_rounded,
            title: context.tr(AppStrings.signOut),
            onTap: signingOut ? null : onSignOut,
            showDivider: items.isNotEmpty,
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
                : const SizedBox.shrink(),
          ),
        ],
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
                width: 36,
                height: 36,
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
