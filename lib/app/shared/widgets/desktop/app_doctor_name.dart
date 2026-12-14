import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/shared/widgets/desktop/app_status_pill.dart';
import 'package:egy_akin/exports.dart';

/// Doctor photo, name and Verified pill on one line, for table cells and
/// list rows.
class AppDoctorName extends StatelessWidget {
  const AppDoctorName({super.key, required this.doctor, this.avatarSize = 36});

  final DoctorModel doctor;
  final double avatarSize;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Row(
      children: [
        DoctorCircleAvatar(
          doctor: doctor,
          size: avatarSize,
          primary: t.primary,
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            doctorDisplayName(doctor),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.table.copyWith(
              color: t.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (doctorIsVerified(doctor)) ...[
          const SizedBox(width: AppSpace.sm),
          AppStatusPill(
            label: context.tr(AppStrings.verified),
            tone: AppStatusTone.success,
          ),
        ],
      ],
    );
  }
}
