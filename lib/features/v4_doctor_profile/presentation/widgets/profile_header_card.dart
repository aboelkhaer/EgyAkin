import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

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
  });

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
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 640;
        final photo = wide ? 124.0 : 96.0;
        final cover = wide ? 128.0 : 92.0;
        final gutter = wide ? 24.0 : 16.0;
        final actions = <Widget>[...buttons, if (menu.isNotEmpty) _menu()];
        return Material(
          key: const ValueKey('profile-header'),
          color: c.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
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
                      child: const NLGridPanel(child: SizedBox.expand()),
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
                padding: EdgeInsets.fromLTRB(gutter, 12, gutter, 16),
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
            child: avatar,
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
                      style: type.body.copyWith(color: c.muted),
                    )
                  : NLOwnText(
                      h.headline!,
                      style: type.body.copyWith(color: c.text),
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
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: NLOwnText(work, style: type.small.copyWith(color: c.text)),
        ),
      if (more.isNotEmpty)
        NLOwnText(more, style: type.small.copyWith(color: c.muted)),
    ];
  }

  Widget _numbers(BuildContext context, bool wide) {
    final counts = profile.counts;
    final posts = counts.posts;
    final numbers = [
      _Number(
        key: const ValueKey('profile-followers'),
        value: counts.followers,
        label: context.tr('Followers'),
        onTap: onFollowers,
      ),
      _Number(
        key: const ValueKey('profile-following'),
        value: counts.following,
        label: context.tr(profile.isMe ? 'Doctors I follow' : 'Following'),
        onTap: onFollowing,
      ),
      if (posts != null)
        _Number(
          key: const ValueKey('profile-posts'),
          value: posts,
          label: context.tr('Posts'),
          onTap: onPosts,
        ),
      if (profile.isMe || profile.header.verified)
        _Number(
          key: const ValueKey('profile-points'),
          value: counts.points,
          label: context.tr('Points'),
          onTap: onPoints,
        ),
    ];
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(color: context.nl.hairline),
        ),
      ),
      child: Row(
        children: [
          for (final number in numbers)
            if (wide)
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 112),
                child: number,
              )
            else
              Expanded(child: number),
        ],
      ),
    );
  }

  Widget _menu() => ProfileMoreMenu(actions: menu);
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
  });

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
                  color: c.text,
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: type.small.copyWith(fontSize: 13, color: c.muted),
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
  const ProfileMoreMenu({super.key, required this.actions});

  final List<ProfileMenuAction> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    return SizedBox(
      width: NewLookMetrics.minTap,
      height: NewLookMetrics.minTap,
      child: PopupMenuButton<ProfileMenuAction>(
        key: const ValueKey('profile-more'),
        tooltip: context.tr('More'),
        padding: EdgeInsets.zero,
        color: c.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: c.border),
        ),
        icon: Icon(Icons.more_horiz_rounded, color: c.text),
        onSelected: (action) => action.onTap(),
        itemBuilder: (_) => [
          for (final action in actions)
            PopupMenuItem(
              key: ValueKey('profile-menu-${action.key}'),
              value: action,
              child: Row(
                children: [
                  Icon(action.icon, size: 20, color: c.muted),
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      action.label,
                      style: type.label.copyWith(
                        fontWeight: FontWeight.w500,
                        color: c.text,
                      ),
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
