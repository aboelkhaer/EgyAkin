import 'dart:async';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:egy_akin/features/community/presentation/cubit/community_cubit.dart';
import 'package:egy_akin/features/community/presentation/cubit/community_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/doctor_profile_api.dart';
import 'suggested_doctors_card.dart';

/// Above the community feed: posts of all doctors, or of those I follow.
class FeedScopeSwitch extends StatelessWidget {
  const FeedScopeSwitch({super.key, this.padding = EdgeInsets.zero});

  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => NewLookTheme(
    child: Padding(
      padding: padding,
      child: BlocBuilder<CommunityCubit, CommunityState>(
        builder: (context, _) {
          final cubit = context.read<CommunityCubit>();
          return NLSegmented(
            key: const ValueKey('feed-scope'),
            options: [
              context.tr('All doctors'),
              context.tr('Doctors I follow'),
            ],
            selected: cubit.followingOnly ? 1 : 0,
            onSelect: (i) => unawaited(cubit.showFollowing(i == 1)),
          );
        },
      ),
    ),
  );
}

/// The feed of the doctors I follow has no posts: says why, and suggests
/// doctors to follow.
class FollowingFeedEmpty extends StatelessWidget {
  const FollowingFeedEmpty({
    super.key,
    required this.api,
    required this.onOpenDoctor,
    required this.onRefresh,
    this.padding = EdgeInsets.zero,
  });

  final DoctorProfileApi api;
  final ValueChanged<int> onOpenDoctor;
  final VoidCallback onRefresh;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => NewLookTheme(
    child: Builder(
      builder: (context) {
        final c = context.nl;
        final type = context.nlType;
        return Padding(
          key: const ValueKey('following-empty'),
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 24),
              Icon(Icons.group_add_outlined, size: 40, color: c.muted),
              const SizedBox(height: 12),
              Text(
                context.tr('Follow doctors to see their posts here'),
                textAlign: TextAlign.center,
                style: type.label.copyWith(color: c.text),
              ),
              const SizedBox(height: 16),
              SuggestedDoctorsCard(
                api: api,
                onOpenDoctor: onOpenDoctor,
                shown: 10,
              ),
              const SizedBox(height: 12),
              NLSecondaryButton(
                key: const ValueKey('following-refresh'),
                label: context.tr('Refresh posts'),
                icon: Icons.refresh_rounded,
                onPressed: onRefresh,
              ),
            ],
          ),
        );
      },
    ),
  );
}
