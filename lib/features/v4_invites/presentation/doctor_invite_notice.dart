import 'dart:async';

import 'package:flutter/material.dart';

import '../../../app/theme/new_look/new_look.dart';
import '../../../app/utilities/translation_extension.dart';
import '../../v4_doctor_profile/presentation/widgets/profile_parts.dart';
import '../../v4_patient_api/patient_api_exception.dart';
import '../data/doctor_invite.dart';
import '../data/doctor_invite_api.dart';

/// Sign-up from a colleague's invite: who sent it. Nothing until the server
/// answers, and nothing for a link it doesn't know: [onNotFound] drops that
/// one. Signing up works the same either way.
class DoctorInviteNotice extends StatefulWidget {
  const DoctorInviteNotice({
    super.key,
    required this.api,
    required this.token,
    this.onNotFound,
  });

  final DoctorInviteApi api;
  final String token;
  final VoidCallback? onNotFound;

  @override
  State<DoctorInviteNotice> createState() => _DoctorInviteNoticeState();
}

class _DoctorInviteNoticeState extends State<DoctorInviteNotice> {
  DoctorInviter? _doctor;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final doctor = await widget.api.inviter(widget.token);
      if (mounted) setState(() => _doctor = doctor);
    } on PatientApiException catch (e) {
      if (mounted && e.failure == PatientApiFailure.notFound) {
        widget.onNotFound?.call();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final doctor = _doctor;
    if (doctor == null) return const SizedBox.shrink();
    final c = context.nl;
    final type = context.nlType;
    return Container(
      key: const ValueKey('doctor-invite'),
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.infoFill,
        borderRadius: BorderRadius.circular(NewLookMetrics.radius),
      ),
      child: Row(
        children: [
          ProfileAvatar(name: doctor.name, image: doctor.image, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('A colleague invited you'),
                  style: type.small.copyWith(color: c.muted),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        doctor.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: type.label.copyWith(color: c.text),
                      ),
                    ),
                    if (doctor.verified) ...[
                      const SizedBox(width: 6),
                      Icon(
                        Icons.verified_rounded,
                        size: 16,
                        color: c.info,
                        semanticLabel: context.tr('Verified'),
                      ),
                    ],
                  ],
                ),
                if (doctor.headline case final headline?)
                  Text(
                    headline,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: type.small.copyWith(color: c.text),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
