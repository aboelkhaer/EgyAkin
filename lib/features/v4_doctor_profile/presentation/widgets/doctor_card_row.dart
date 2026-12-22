import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:flutter/material.dart';

import '../../data/doctor_profile_api.dart';
import '../../data/doctor_profile_models.dart';
import 'follow_button.dart';
import 'profile_parts.dart';

/// One doctor in a list: photo, name, headline and the follow button.
class DoctorCardRow extends StatelessWidget {
  const DoctorCardRow({
    super.key,
    required this.api,
    required this.doctor,
    required this.source,
    required this.onOpen,
  });

  final DoctorProfileApi api;
  final DoctorCard doctor;

  /// For analytics, see [FollowButton.source].
  final String source;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.nl;
    final type = context.nlType;
    final subtitle = doctor.subtitleFor(profileLanguage(context));
    return InkWell(
      onTap: () => onOpen(doctor.id),
      borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            ProfileAvatar(name: doctor.fullName, image: doctor.image),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: NLOwnText(
                          profileDoctorName(
                            context,
                            doctor.fullName,
                            verified: doctor.verified,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: type.label.copyWith(color: c.text),
                        ),
                      ),
                      if (doctor.verified) ...[
                        const SizedBox(width: 4),
                        const VerifiedMark(size: 16),
                      ],
                    ],
                  ),
                  if (subtitle != null)
                    NLOwnText(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: type.small.copyWith(color: c.muted),
                    ),
                ],
              ),
            ),
            if (!doctor.isMe) ...[
              const SizedBox(width: 8),
              // Large text must not push the name off the row.
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 148),
                child: IntrinsicWidth(
                  child: FollowButton(
                    key: ValueKey('follow-${doctor.id}'),
                    api: api,
                    doctorId: doctor.id,
                    isFollowing: doctor.isFollowing,
                    source: source,
                    dense: true,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
