import 'package:egy_akin/app/shared/widgets/local_profile_avatar_image.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:egy_akin/features/profile/presentation/widgets/profile_banner_art.dart';

/// The soft fill inside the Profile tab's cards.
Color profileInset(NewLookColors c) =>
    c.isDark ? c.text.withValues(alpha: .06) : c.background;

/// One number under my name.
class PhoneProfileStat {
  const PhoneProfileStat({
    required this.icon,
    required this.value,
    required this.label,
    required this.onTap,
    this.warm = false,
  });

  final IconData icon;
  final String value;
  final String label;
  final VoidCallback onTap;

  /// Points keep their amber.
  final bool warm;
}

/// One line of the Profile tab's menu.
class PhoneProfileLink {
  const PhoneProfileLink({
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

/// The cover, my photo and name, and my numbers.
class PhoneProfileHeader extends StatelessWidget {
  const PhoneProfileHeader({
    super.key,
    required this.isDark,
    required this.initials,
    required this.imageUrl,
    required this.userId,
    required this.imageRevision,
    required this.displayName,
    required this.specialtyLine,
    required this.isVerified,
    required this.accountConfirmed,
    required this.isCameraBusy,
    required this.onAvatarTap,
    required this.onCameraTap,
    required this.stats,
  });

  final bool isDark;
  final String initials;
  final String? imageUrl;
  final int? userId;
  final int imageRevision;
  final String displayName;
  final String specialtyLine;
  final bool isVerified;

  /// E-mail and syndicate card are both confirmed.
  final bool accountConfirmed;
  final bool isCameraBusy;
  final VoidCallback onAvatarTap;
  final VoidCallback? onCameraTap;
  final List<PhoneProfileStat> stats;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final bannerHeight = 110.h;
    const photo = 84.0;
    const ring = photo + 14;
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: HomeSurface(
          radius: 26,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: bannerHeight + ring / 2 + 4,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: bannerHeight,
                      child: ProfileBannerArt(isDark: isDark),
                    ),
                    Positioned(
                      bottom: 0,
                      child: Stack(
                        children: [
                          // Room for the camera, so that all of it answers.
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
                            child: GestureDetector(
                              onTap: onAvatarTap,
                              child: Container(
                                width: ring,
                                height: ring,
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: c.surface,
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: isDark ? .35 : .1,
                                      ),
                                      blurRadius: 14,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                      colors: [
                                        const Color(0xFFFFB3BD),
                                        c.accent,
                                        c.primary,
                                      ],
                                    ),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: c.surface,
                                    ),
                                    child: ClipOval(
                                      child: Stack(
                                        fit: StackFit.expand,
                                        children: [
                                          ColoredBox(
                                            color: c.segmentTrack,
                                            child: LocalProfileAvatarImage(
                                              imageUrl: imageUrl,
                                              userId: userId,
                                              revision: imageRevision,
                                              height: photo,
                                              width: photo,
                                              fallback: Center(
                                                child: Text(
                                                  initials,
                                                  style: type.heading2.copyWith(
                                                    fontSize: 24,
                                                    color: isDark
                                                        ? c.text
                                                        : c.primary,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                          _PhotoBusy(busy: isCameraBusy),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          PositionedDirectional(
                            end: 0,
                            bottom: 0,
                            child: _CameraButton(
                              busy: isCameraBusy,
                              onTap: onCameraTap,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: NLOwnText(
                            displayName,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: type.heading2.copyWith(
                              fontSize: 20,
                              height: 1.25,
                              color: c.text,
                            ),
                          ),
                        ),
                        if (isVerified) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.verified_rounded,
                            size: 19,
                            color: c.success,
                          ),
                        ],
                      ],
                    ),
                    if (specialtyLine.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.medical_services_outlined,
                            size: 14,
                            color: c.muted,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: NLOwnText(
                              specialtyLine,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: type.small.copyWith(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: c.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (accountConfirmed) ...[
                      const SizedBox(height: 12),
                      const _Confirmed(),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: Material(
                  color: profileInset(c),
                  borderRadius: BorderRadius.circular(18),
                  clipBehavior: Clip.antiAlias,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, stat) in stats.indexed) ...[
                          if (i > 0)
                            VerticalDivider(
                              width: 1,
                              thickness: 1,
                              indent: 16,
                              endIndent: 16,
                              color: c.hairline,
                            ),
                          Expanded(child: _Stat(stat)),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dims my photo while a new one is on its way.
class _PhotoBusy extends StatelessWidget {
  const _PhotoBusy({required this.busy});

  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: busy ? 1 : 0,
        duration: NewLookMetrics.tap,
        child: ColoredBox(
          color: Colors.black.withValues(alpha: .35),
          child: Center(
            child: busy
                ? Container(
                    width: 40,
                    height: 40,
                    padding: const EdgeInsets.all(9),
                    decoration: BoxDecoration(
                      color: c.surface,
                      shape: BoxShape.circle,
                    ),
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      strokeCap: StrokeCap.round,
                      color: c.accent,
                      backgroundColor: c.accent.withValues(alpha: .15),
                    ),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}

class _CameraButton extends StatelessWidget {
  const _CameraButton({required this.busy, required this.onTap});

  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Semantics(
      button: true,
      label: context.tr('Change photo'),
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: c.surface, width: 2.5),
          boxShadow: [
            BoxShadow(
              color: c.primary.withValues(alpha: .25),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: c.primary,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(gradient: c.primaryGradient),
            child: InkWell(
              onTap: onTap,
              child: Center(
                child: AnimatedOpacity(
                  opacity: busy ? .5 : 1,
                  duration: NewLookMetrics.tap,
                  child: Icon(
                    Icons.photo_camera_rounded,
                    size: 15,
                    color: c.onPrimary,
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

class _Confirmed extends StatelessWidget {
  const _Confirmed();

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: c.successFill.withValues(alpha: c.isDark ? .7 : .6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: c.success.withValues(alpha: .18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.shield_rounded, size: 18, color: c.success),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.tr(AppStrings.verifiedAccount),
                  style: type.label.copyWith(
                    fontSize: 12.5,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                    color: c.success,
                  ),
                ),
                Text(
                  context.tr(AppStrings.emailAndSyndicateCardConfirmed),
                  style: type.small.copyWith(
                    fontSize: 11.5,
                    height: 1.35,
                    color: c.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.stat);

  final PhoneProfileStat stat;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final tone = stat.warm ? c.warning : c.accent;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: stat.onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          child: Column(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: c.isDark ? .16 : .09),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(stat.icon, size: 15, color: tone),
              ),
              const SizedBox(height: 7),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  stat.value,
                  maxLines: 1,
                  style: type.heading2.copyWith(
                    fontSize: 18,
                    height: 1.1,
                    fontFeatures: const [FontFeature.tabularFigures()],
                    color: c.text,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                stat.label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: type.small.copyWith(
                  fontSize: 11,
                  height: 1.25,
                  fontWeight: FontWeight.w500,
                  color: c.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The Profile tab's menu.
class PhoneProfileMenu extends StatelessWidget {
  const PhoneProfileMenu({super.key, required this.items});

  final List<PhoneProfileLink> items;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(4, 6, 4, 10),
          child: Text(
            context.tr('Account and tools'),
            style: type.label.copyWith(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: c.muted,
            ),
          ),
        ),
        HomeSurface(
          child: Column(
            children: [
              for (final (i, item) in items.indexed) ...[
                if (i > 0)
                  Divider(
                    height: 1,
                    thickness: 1,
                    indent: 66,
                    endIndent: 14,
                    color: c.hairline.withValues(alpha: .7),
                  ),
                InkWell(
                  onTap: item.onTap,
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      14,
                      12,
                      12,
                      12,
                    ),
                    child: Row(
                      children: [
                        NLIconTile(item.icon),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                style: type.label.copyWith(
                                  fontSize: 14.5,
                                  height: 1.3,
                                  color: c.text,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.subtitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: type.small.copyWith(
                                  fontSize: 12,
                                  height: 1.35,
                                  color: c.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: profileInset(c),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            size: 17,
                            color: c.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class PhoneProfileSignOut extends StatelessWidget {
  const PhoneProfileSignOut({
    super.key,
    required this.loading,
    required this.onTap,
  });

  final bool loading;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final radius = BorderRadius.circular(16);
    return HomePress(
      enabled: onTap != null,
      scale: .98,
      child: Semantics(
        button: true,
        child: Material(
          color: c.dangerFill.withValues(alpha: c.isDark ? .6 : .7),
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: c.danger.withValues(alpha: .18)),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: SizedBox(
              height: 52,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: 19,
                      child: loading
                          ? CircularProgressIndicator(
                              strokeWidth: 2.2,
                              strokeCap: StrokeCap.round,
                              color: c.danger,
                              backgroundColor: c.danger.withValues(alpha: .15),
                            )
                          : Icon(
                              Icons.logout_rounded,
                              size: 19,
                              color: c.danger,
                            ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      context.tr(AppStrings.signOut),
                      style: context.nlType.label.copyWith(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: loading
                            ? c.danger.withValues(alpha: .7)
                            : c.danger,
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

/// A step left before the account is confirmed.
class PhoneProfileNotice extends StatelessWidget {
  const PhoneProfileNotice({
    super.key,
    required this.icon,
    required this.tone,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
    this.busy = false,
  });

  final IconData icon;
  final Color tone;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final String? badge;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return HomeSurface(
      radius: 18,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: tone.withValues(alpha: c.isDark ? .16 : .1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: busy
                    ? SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          strokeCap: StrokeCap.round,
                          color: tone,
                          backgroundColor: tone.withValues(alpha: .15),
                        ),
                      )
                    : Icon(icon, size: 20, color: tone),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: type.label.copyWith(
                        fontSize: 14,
                        height: 1.3,
                        color: c.text,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: type.small.copyWith(
                        fontSize: 12,
                        height: 1.4,
                        color: c.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (badge case final badge?)
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 100),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: tone.withValues(alpha: c.isDark ? .16 : .1),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      badge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: type.label.copyWith(fontSize: 11, color: tone),
                    ),
                  ),
                )
              else
                Icon(Icons.chevron_right_rounded, size: 20, color: tone),
            ],
          ),
        ),
      ),
    );
  }
}
