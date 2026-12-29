import 'dart:async';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:egy_akin/features/profile/presentation/widgets/profile_tab_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/doctor_profile_api.dart';
import '../cubit/doctor_profile_cubit.dart';
import 'profile_parts.dart';
import 'profile_sections.dart';

/// "My professional profile" on the Profile tab: how full it is, the next
/// step, and my followers. Nothing until the server answers, so the tab is
/// as it was on a server without profiles.
class MyProfileCard extends StatefulWidget {
  const MyProfileCard({
    super.key,
    required this.api,
    required this.onOpen,
    this.padding = EdgeInsets.zero,
    this.photoRevision = 0,
    this.featured = false,
  });

  final DoctorProfileApi api;

  /// Opens my profile; done when the doctor comes back from it.
  final Future<void> Function() onOpen;

  /// Around the card; there is no gap either while it is hidden.
  final EdgeInsetsGeometry padding;

  /// Another number when my photo changed: the next step may be done.
  final int photoRevision;

  /// The phone's Profile tab: a ring for how full it is.
  final bool featured;

  @override
  State<MyProfileCard> createState() => _MyProfileCardState();
}

class _MyProfileCardState extends State<MyProfileCard> {
  late final _cubit = DoctorProfileCubit(widget.api);

  @override
  void initState() {
    super.initState();
    unawaited(_cubit.load());
  }

  @override
  void didUpdateWidget(MyProfileCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photoRevision != widget.photoRevision) {
      unawaited(_cubit.load());
    }
  }

  @override
  void dispose() {
    unawaited(_cubit.close());
    super.dispose();
  }

  Future<void> _open() async {
    await widget.onOpen();
    if (mounted) await _cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DoctorProfileCubit, DoctorProfileState>(
      bloc: _cubit,
      builder: (context, state) {
        final profile = state.profile;
        if (widget.featured) {
          final completeness = profile?.completeness;
          return ProfileTabSwap(
            padding: widget.padding,
            loading: profile == null && state.problem == null,
            skeleton: const MyProfileSkeleton(),
            child: profile == null
                ? null
                : _FeaturedCard(
                    followers: profile.counts.followers,
                    following: profile.counts.following,
                    percent: completeness?.percent,
                    next: completeness?.missing.firstOrNull?.labelFor(
                      profileLanguage(context),
                    ),
                    onTap: _open,
                  ),
          );
        }
        if (profile == null) return const SizedBox.shrink();
        final c = context.nl;
        final type = context.nlType;
        final completeness = profile.completeness;
        final next = completeness?.missing.firstOrNull;
        final counts = profile.counts;
        final card = NLCard(
          key: const ValueKey('my-profile-card'),
          padding: EdgeInsets.zero,
          child: InkWell(
            onTap: _open,
            borderRadius: BorderRadius.circular(NewLookMetrics.cardRadius),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(Icons.badge_outlined, color: c.accent),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          context.tr('My professional profile'),
                          style: type.label.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: c.text,
                          ),
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: c.muted),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    context
                        .tr('{followers} followers · {following} following')
                        .replaceAll('{followers}', '${counts.followers}')
                        .replaceAll('{following}', '${counts.following}'),
                    style: type.small.copyWith(color: c.muted),
                  ),
                  if (completeness != null && next != null) ...[
                    const SizedBox(height: 10),
                    ProfileProgressBar(percent: completeness.percent),
                    const SizedBox(height: 6),
                    Text(
                      '${completeness.percent}% · '
                      '${next.labelFor(profileLanguage(context))}',
                      style: type.small.copyWith(color: c.text),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
        return Padding(padding: widget.padding, child: card);
      },
    );
  }
}

class _FeaturedCard extends StatelessWidget {
  const _FeaturedCard({
    required this.followers,
    required this.following,
    required this.percent,
    required this.next,
    required this.onTap,
  });

  final int followers;
  final int following;
  final int? percent;
  final String? next;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final inset = c.isDark ? c.text.withValues(alpha: .06) : c.background;
    final percent = this.percent;
    final next = this.next;
    Widget count(int value, String label) => Expanded(
      child: Column(
        children: [
          Text(
            '$value',
            style: type.heading2.copyWith(
              fontSize: 17,
              height: 1.2,
              color: c.text,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: type.small.copyWith(fontSize: 12, color: c.muted),
          ),
        ],
      ),
    );
    return HomePress(
      key: const ValueKey('my-profile-card'),
      scale: .98,
      child: Semantics(
        button: true,
        child: HomeSurface(
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      if (percent != null)
                        _Ring(percent)
                      else
                        const NLIconTile(Icons.badge_outlined, size: 48),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.tr('My professional profile'),
                              style: type.label.copyWith(
                                fontSize: 15,
                                height: 1.3,
                                fontWeight: FontWeight.w700,
                                color: c.text,
                              ),
                            ),
                            if (percent != null && next != null) ...[
                              const SizedBox(height: 3),
                              Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: '${context.tr('Next step')}: ',
                                      style: TextStyle(
                                        color: c.accent,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    TextSpan(text: next),
                                  ],
                                ),
                                style: type.small.copyWith(
                                  fontSize: 12.5,
                                  height: 1.35,
                                  color: c.muted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          gradient: c.primaryGradient,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: c.onPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: inset,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: IntrinsicHeight(
                      child: Row(
                        children: [
                          count(followers, context.tr('Followers')),
                          VerticalDivider(
                            width: 1,
                            thickness: 1,
                            color: c.hairline,
                          ),
                          count(following, context.tr('Doctors I follow')),
                        ],
                      ),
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

class _Ring extends StatelessWidget {
  const _Ring(this.percent);

  final int percent;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final done = percent >= 100;
    final tone = done ? c.success : c.accent;
    return Semantics(
      label: context.tr('Complete your profile'),
      value: '$percent%',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 54,
        child: HomeEase(
          value: (percent / 100).clamp(0, 1).toDouble(),
          builder: (context, shown) => Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: shown,
                strokeWidth: 5,
                strokeCap: StrokeCap.round,
                color: tone,
                backgroundColor: tone.withValues(alpha: .12),
              ),
              Padding(
                padding: const EdgeInsets.all(9),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    context.ltr('$percent%'),
                    style: context.nlType.label.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: c.text,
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
