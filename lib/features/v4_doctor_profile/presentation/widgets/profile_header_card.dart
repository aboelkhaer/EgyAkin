import 'package:egy_akin/app/constants/app_strings.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../../v4_patient_file/presentation/widgets/patient_panel_parts.dart'
    show PatientPanel, panelGlass;
import '../../data/doctor_profile_models.dart';
import 'profile_parts.dart';

/// One entry of the "more" menu of a profile.
class ProfileMenuAction {
  const ProfileMenuAction({
    required this.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final String key;
  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

/// Who the doctor is: photo, name, headline, job and place, the follow
/// numbers and the main buttons.
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.profile,
    required this.buttons,
    this.menu = const [],
    this.onPhoto,
    this.photoAction,
    this.onEditHeadline,
    this.onFollowers,
    this.onFollowing,
    this.onPosts,
    this.onPoints,
    this.hero = false,
  });

  /// Across the whole width of a phone, under the page's own bar.
  final bool hero;
  final DoctorProfile profile;

  /// Follow and Message, or the buttons of my own profile.
  final List<Widget> buttons;
  final List<ProfileMenuAction> menu;

  /// Opens the photo.
  final VoidCallback? onPhoto;

  /// The small camera button on my own photo.
  final Widget? photoAction;
  final VoidCallback? onEditHeadline;
  final VoidCallback? onFollowers;
  final VoidCallback? onFollowing;
  final VoidCallback? onPosts;
  final VoidCallback? onPoints;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    if (hero) return _hero(context);
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 640;
        final photo = wide ? 124.0 : 96.0;
        final cover = wide ? 140.0 : 96.0;
        final gutter = wide ? 24.0 : 16.0;
        final actions = <Widget>[...buttons, if (menu.isNotEmpty) _menu()];
        return Material(
          key: const ValueKey('profile-header'),
          color: c.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(color: c.hairline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: cover + photo * .5,
                child: Stack(
                  children: [
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: cover,
                      child: const _Cover(),
                    ),
                    PositionedDirectional(
                      start: gutter,
                      bottom: 0,
                      child: _photo(context, photo),
                    ),
                    if (wide)
                      PositionedDirectional(
                        end: gutter,
                        bottom: 4,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final (i, action) in actions.indexed) ...[
                              if (i > 0) const SizedBox(width: 8),
                              IntrinsicWidth(child: action),
                            ],
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(gutter, 8, gutter, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ..._identity(context),
                    const SizedBox(height: 12),
                    _numbers(context, wide),
                    if (!wide && actions.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          for (final (i, button) in buttons.indexed) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(child: button),
                          ],
                          if (menu.isNotEmpty) ...[
                            const SizedBox(width: 4),
                            _menu(),
                          ],
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _hero(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final h = profile.header;
    final lang = profileLanguage(context);
    final place = [
      ?h.workplaceFor(lang),
      ?(h.center?.governorate ?? h.governorate),
      ?h.country,
    ].join(' · ');
    final credentials = [
      if (h.job case final v?) (Icons.work_outline_rounded, AppStrings.job, v),
      if (h.highestDegree case final v?)
        (Icons.school_outlined, AppStrings.highestDegree, v),
      if (h.specialty case final v?)
        (Icons.medical_services_outlined, AppStrings.specialty, v),
    ];
    final hasCard = credentials.isNotEmpty || buttons.isNotEmpty;
    return Column(
      key: const ValueKey('profile-header'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          children: [
            Positioned.fill(
              bottom: hasCard ? 34 : 0,
              child: const PatientPanel(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
                child: SizedBox.expand(),
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 752),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        16,
                        8,
                        16,
                        hasCard ? 16 : 20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              _photo(context, 84),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Semantics(
                                            header: true,
                                            child: NLOwnText(
                                              profileDoctorName(
                                                context,
                                                h.fullName,
                                                verified: h.verified,
                                              ),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: type.heading2.copyWith(
                                                fontSize: 21,
                                                height: 1.25,
                                                color: c.panelText,
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (h.verified) ...[
                                          const SizedBox(width: 6),
                                          const VerifiedMark(size: 19),
                                        ],
                                      ],
                                    ),
                                    if (h.headline != null ||
                                        onEditHeadline != null)
                                      Row(
                                        children: [
                                          Expanded(
                                            child: h.headline == null
                                                ? Text(
                                                    context.tr(
                                                      'Add a headline, like "Dialysis unit lead"',
                                                    ),
                                                    style: type.small.copyWith(
                                                      fontSize: 13,
                                                      color: c.panelMuted,
                                                    ),
                                                  )
                                                : NLOwnText(
                                                    h.headline!,
                                                    style: type.small.copyWith(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: c.panelText,
                                                    ),
                                                  ),
                                          ),
                                          if (onEditHeadline != null)
                                            IconButton(
                                              key: const ValueKey(
                                                'edit-headline',
                                              ),
                                              tooltip: context.tr(
                                                'Edit headline',
                                              ),
                                              onPressed: onEditHeadline,
                                              visualDensity:
                                                  VisualDensity.compact,
                                              icon: Icon(
                                                Icons.edit_outlined,
                                                size: 17,
                                                color: c.panelText,
                                              ),
                                            ),
                                        ],
                                      ),
                                    if (place.isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              top: 2,
                                            ),
                                            child: Icon(
                                              Icons.place_outlined,
                                              size: 15,
                                              color: c.panelMuted,
                                            ),
                                          ),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: NLOwnText(
                                              place,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: type.small.copyWith(
                                                fontSize: 13,
                                                color: c.panelMuted,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                    if (profile.follow?.followsMe ?? false) ...[
                                      const SizedBox(height: 6),
                                      _FollowsYou(),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          _numbers(context, false, onPanel: true),
                        ],
                      ),
                    ),
                    if (hasCard)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: HomeSurface(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              if (credentials.isNotEmpty)
                                IntrinsicHeight(
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      for (final (i, (icon, label, value))
                                          in credentials.indexed) ...[
                                        if (i > 0)
                                          Container(
                                            width: 1,
                                            margin: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 4,
                                            ),
                                            color: c.hairline,
                                          ),
                                        Expanded(
                                          child: Column(
                                            children: [
                                              Icon(
                                                icon,
                                                size: 18,
                                                color: c.accent,
                                              ),
                                              const SizedBox(height: 5),
                                              NLOwnText(
                                                value,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.center,
                                                style: type.label.copyWith(
                                                  fontSize: 13.5,
                                                  height: 1.25,
                                                  fontWeight: FontWeight.w700,
                                                  color: c.text,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                context.tr(label),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                textAlign: TextAlign.center,
                                                style: type.small.copyWith(
                                                  fontSize: 11.5,
                                                  color: c.muted,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              if (credentials.isNotEmpty && buttons.isNotEmpty)
                                const SizedBox(height: 12),
                              if (buttons.isNotEmpty)
                                Row(
                                  children: [
                                    for (final (i, button)
                                        in buttons.indexed) ...[
                                      if (i > 0) const SizedBox(width: 8),
                                      Expanded(child: button),
                                    ],
                                  ],
                                ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _photo(BuildContext context, double size) {
    final avatar = ProfileAvatar(
      name: profile.header.fullName,
      image: profile.header.image,
      size: size,
      ring: 4,
    );
    final canOpen = onPhoto != null && profile.header.image != null;
    return Stack(
      children: [
        Semantics(
          button: canOpen,
          label: context.tr('Photo'),
          child: GestureDetector(
            key: const ValueKey('profile-photo'),
            onTap: canOpen ? onPhoto : null,
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: avatar,
            ),
          ),
        ),
        if (photoAction != null)
          PositionedDirectional(end: 0, bottom: 0, child: photoAction!),
      ],
    );
  }

  List<Widget> _identity(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final h = profile.header;
    final lang = profileLanguage(context);
    final work = [?h.specialty, ?h.workplaceFor(lang)].join(' · ');
    final more = [
      ?h.job,
      ?h.highestDegree,
      ?(h.center?.governorate ?? h.governorate),
      ?h.country,
    ].join(' · ');
    return [
      Row(
        children: [
          Flexible(
            child: Semantics(
              header: true,
              child: NLOwnText(
                profileDoctorName(context, h.fullName, verified: h.verified),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: type.heading2.copyWith(color: c.text),
              ),
            ),
          ),
          if (h.verified) ...[
            const SizedBox(width: 6),
            const VerifiedMark(size: 20),
          ],
          if (profile.follow?.followsMe ?? false) ...[
            const SizedBox(width: 8),
            _FollowsYou(),
          ],
        ],
      ),
      if (h.headline != null || onEditHeadline != null)
        Row(
          children: [
            Expanded(
              child: h.headline == null
                  ? Text(
                      context.tr('Add a headline, like "Dialysis unit lead"'),
                      style: type.body.copyWith(fontSize: 15, color: c.muted),
                    )
                  : NLOwnText(
                      h.headline!,
                      style: type.body.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: c.text,
                      ),
                    ),
            ),
            if (onEditHeadline != null)
              ProfileIconAction(
                key: const ValueKey('edit-headline'),
                icon: Icons.edit_outlined,
                label: context.tr('Edit headline'),
                onTap: onEditHeadline!,
              ),
          ],
        ),
      if (work.isNotEmpty)
        _fact(context, Icons.medical_services_outlined, work, c.text),
      if (more.isNotEmpty) _fact(context, Icons.badge_outlined, more, c.muted),
    ];
  }

  Widget _fact(BuildContext context, IconData icon, String text, Color color) =>
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, size: 16, color: context.nl.muted),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: NLOwnText(
                text,
                style: context.nlType.small.copyWith(
                  fontSize: 13.5,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      );

  Widget _numbers(BuildContext context, bool wide, {bool onPanel = false}) {
    final c = context.nl;
    final counts = profile.counts;
    final posts = counts.posts;
    final numbers = [
      _Number(
        key: const ValueKey('profile-followers'),
        onPanel: onPanel,
        value: counts.followers,
        label: context.tr('Followers'),
        onTap: onFollowers,
      ),
      _Number(
        key: const ValueKey('profile-following'),
        onPanel: onPanel,
        value: counts.following,
        label: context.tr(profile.isMe ? 'Doctors I follow' : 'Following'),
        onTap: onFollowing,
      ),
      if (posts != null)
        _Number(
          key: const ValueKey('profile-posts'),
          onPanel: onPanel,
          value: posts,
          label: context.tr('Posts'),
          onTap: onPosts,
        ),
      if (profile.isMe || profile.header.verified)
        _Number(
          key: const ValueKey('profile-points'),
          onPanel: onPanel,
          value: counts.points,
          label: context.tr('Points'),
          onTap: onPoints,
        ),
    ];
    if (onPanel) {
      return Container(
        decoration: panelGlass(radius: 16),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Row(
            children: [
              for (final (i, number) in numbers.indexed) ...[
                if (i > 0)
                  Container(
                    width: 1,
                    height: 26,
                    color: Colors.white.withValues(alpha: .14),
                  ),
                Expanded(child: number),
              ],
            ],
          ),
        ),
      );
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Material(
        color: c.background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: c.hairline),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          mainAxisSize: wide ? MainAxisSize.min : MainAxisSize.max,
          children: [
            for (final (i, number) in numbers.indexed) ...[
              if (i > 0) Container(width: 1, height: 28, color: c.hairline),
              if (wide)
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 112),
                  child: number,
                )
              else
                Expanded(child: number),
            ],
          ],
        ),
      ),
    );
  }

  Widget _menu() => ProfileMoreMenu(actions: menu);
}

/// The wine cover behind the photo.
class _Cover extends StatelessWidget {
  const _Cover();

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    Widget ring(double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: c.onPrimary.withValues(alpha: 0.1),
          width: 18,
        ),
      ),
    );
    return PatientPanel(
      child: ClipRect(
        child: Stack(
          children: [
            PositionedDirectional(end: -50, top: -70, child: ring(220)),
            PositionedDirectional(end: 90, bottom: -90, child: ring(140)),
          ],
        ),
      ),
    );
  }
}

class _FollowsYou extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: c.segmentTrack,
        borderRadius: BorderRadius.circular(NewLookMetrics.pillRadius),
      ),
      child: Text(
        context.tr('Follows you'),
        maxLines: 1,
        style: context.nlType.small.copyWith(fontSize: 13, color: c.text),
      ),
    );
  }
}

class _Number extends StatelessWidget {
  const _Number({
    super.key,
    required this.value,
    required this.label,
    this.onTap,
    this.onPanel = false,
  });

  final bool onPanel;
  final int value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return Semantics(
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: Column(
            children: [
              Text(
                '$value',
                textDirection: TextDirection.ltr,
                style: type.label.copyWith(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: onPanel ? c.panelText : c.text,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: type.small.copyWith(
                    fontSize: 12,
                    color: onPanel ? c.panelMuted : c.muted,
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

/// The ⋯ button of a profile.
class ProfileMoreMenu extends StatelessWidget {
  const ProfileMoreMenu({
    super.key,
    required this.actions,
    this.onPanel = false,
  });

  final List<ProfileMenuAction> actions;
  final bool onPanel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: NewLookMetrics.minTap,
      height: NewLookMetrics.minTap,
      child: NLMenuButton(
        key: const ValueKey('profile-more'),
        tooltip: context.tr('More'),
        icon: Icons.more_horiz_rounded,
        color: onPanel ? context.nl.panelText : context.nl.text,
        style: onPanel
            ? IconButton.styleFrom(
                fixedSize: const Size.square(40),
                minimumSize: const Size.square(40),
                padding: EdgeInsets.zero,
                backgroundColor: Colors.white.withValues(alpha: .1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              )
            : null,
        items: [
          for (final action in actions)
            NLMenuItem(
              key: ValueKey('profile-menu-${action.key}'),
              icon: action.icon,
              label: action.label,
              onTap: action.onTap,
            ),
        ],
      ),
    );
  }
}
