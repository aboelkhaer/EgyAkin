import 'dart:async';

import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../data/doctor_profile_api.dart';
import '../../data/doctor_profile_models.dart';
import '../../data/follow_changes.dart';
import 'profile_parts.dart';

/// Follow / Following. Changes at once and goes back if the server refuses.
class FollowButton extends StatefulWidget {
  const FollowButton({
    super.key,
    required this.api,
    required this.doctorId,
    required this.isFollowing,
    required this.source,
    this.onChanged,
    this.dense = false,
  });

  final DoctorProfileApi api;
  final int doctorId;
  final bool isFollowing;

  /// Where the button is, for analytics: profile, followers, suggested…
  final String source;

  /// The server's answer, with the doctor's new number of followers.
  final ValueChanged<FollowResult>? onChanged;

  /// In a list row, where the name needs the room: smaller, no check mark.
  final bool dense;

  @override
  State<FollowButton> createState() => _FollowButtonState();
}

class _FollowButtonState extends State<FollowButton> {
  late bool _following = widget.isFollowing;
  bool _saving = false;

  @override
  void didUpdateWidget(FollowButton old) {
    super.didUpdateWidget(old);
    if (_saving) return;
    if (old.doctorId != widget.doctorId ||
        old.isFollowing != widget.isFollowing) {
      _following = widget.isFollowing;
    }
  }

  Future<void> _toggle() async {
    if (_saving) return;
    final follow = !_following;
    final doctorId = widget.doctorId;
    setState(() {
      _following = follow;
      _saving = true;
    });
    try {
      final result = await widget.api.setFollowing('$doctorId', follow);
      unawaited(
        AppAnalytics.track(follow ? 'doctor_followed' : 'doctor_unfollowed', {
          'source': widget.source,
        }),
      );
      if (mounted) {
        setState(() {
          _saving = false;
          _following = result.follow.isFollowing;
        });
        widget.onChanged?.call(result);
      }
      // After this screen has the server's own numbers.
      FollowChanges.add(doctorId, following: result.follow.isFollowing);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _following = !follow;
      });
      showProfileSnack(context, profileErrorText(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_following) {
      return NLPrimaryButton(
        key: const ValueKey('follow-button'),
        label: context.tr('Follow'),
        icon: Icons.person_add_alt_1_outlined,
        arrow: false,
        radius: widget.dense ? NewLookMetrics.radius : 14,
        height: NewLookMetrics.denseButtonHeight,
        fontSize: widget.dense ? 14 : 15,
        onPressed: _toggle,
      );
    }
    return Semantics(
      button: true,
      selected: true,
      hint: context.tr('Tap to unfollow'),
      child: NLSecondaryButton(
        key: const ValueKey('following-button'),
        label: context.tr('Following this doctor'),
        radius: widget.dense ? NewLookMetrics.radius : 14,
        height: NewLookMetrics.denseButtonHeight,
        fontSize: widget.dense ? 14 : 15,
        leading: widget.dense
            ? null
            : Icon(Icons.check_rounded, size: 18, color: context.nl.success),
        onPressed: _toggle,
      ),
    );
  }
}
