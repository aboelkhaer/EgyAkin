import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../../v4_doctor_profile/data/doctor_profile_api.dart';
import '../../data/challenge_api.dart';
import '../widgets/leaderboard_view.dart';

/// The leaderboard on its own page; wide windows also show it beside the
/// challenge.
class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({
    super.key,
    required this.api,
    required this.profiles,
    required this.onOpenDoctor,
  });

  final ChallengeApi api;
  final DoctorProfileApi profiles;
  final ValueChanged<int> onOpenDoctor;

  @override
  Widget build(BuildContext context) => NLPageScaffold(
    title: context.tr('Leaderboard'),
    maxWidth: 680,
    child: LeaderboardView(
      api: api,
      profiles: profiles,
      onOpenDoctor: onOpenDoctor,
    ),
  );
}
