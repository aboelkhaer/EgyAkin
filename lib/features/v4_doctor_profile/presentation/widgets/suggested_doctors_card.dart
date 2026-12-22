import 'dart:async';

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/utilities/translation_extension.dart';
import 'package:flutter/material.dart';

import '../../data/doctor_profile_api.dart';
import '../../data/doctor_profile_models.dart';
import '../../data/follow_changes.dart';
import 'doctor_card_row.dart';

/// "Doctors to follow". Nothing until the server suggests someone.
class SuggestedDoctorsCard extends StatefulWidget {
  const SuggestedDoctorsCard({
    super.key,
    required this.api,
    required this.onOpenDoctor,
    this.shown = 5,
  });

  final DoctorProfileApi api;
  final ValueChanged<int> onOpenDoctor;
  final int shown;

  @override
  State<SuggestedDoctorsCard> createState() => _SuggestedDoctorsCardState();
}

class _SuggestedDoctorsCardState extends State<SuggestedDoctorsCard> {
  List<DoctorCard> _doctors = const [];
  late final StreamSubscription<FollowChange> _follows;

  @override
  void initState() {
    super.initState();
    _follows = FollowChanges.stream.listen(_onFollowChange);
    unawaited(_load());
  }

  @override
  void dispose() {
    unawaited(_follows.cancel());
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final doctors = await widget.api.suggested();
      if (mounted) setState(() => _doctors = doctors);
    } catch (_) {
      // Suggestions are an extra: without them the card stays away.
    }
  }

  // A followed doctor stays in the list, so the follow can be undone.
  void _onFollowChange(FollowChange change) {
    if (!mounted) return;
    setState(
      () => _doctors = [
        for (final d in _doctors)
          d.id == change.doctorId ? d.withFollowing(change.following) : d,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_doctors.isEmpty) return const SizedBox.shrink();
    return NLCard(
      key: const ValueKey('suggested-doctors'),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              context.tr('Doctors to follow'),
              style: context.nlType.label.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: context.nl.text,
              ),
            ),
          ),
          for (final doctor in _doctors.take(widget.shown))
            DoctorCardRow(
              key: ValueKey('suggested-${doctor.id}'),
              api: widget.api,
              doctor: doctor,
              source: 'suggested',
              onOpen: widget.onOpenDoctor,
            ),
        ],
      ),
    );
  }
}
