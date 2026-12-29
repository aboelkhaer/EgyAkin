import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../../exports.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'consult_look.dart';
import 'doctor_row_action.dart';

class ConsultationDoctorCard extends StatelessWidget {
  final bool isDark;
  final DoctorModelInConsultationModelResponse doctor;
  final bool isSelected;
  final bool isExistingMember;
  final bool selectionEnabled;
  final bool isCurrentUser;
  final VoidCallback onOpenProfile;
  final ValueChanged<bool>? onSelectionChanged;

  /// In place of the tick, on a doctor who is already asked.
  final DoctorRowAction? action;

  const ConsultationDoctorCard({
    super.key,
    required this.isDark,
    required this.doctor,
    required this.isSelected,
    required this.isExistingMember,
    required this.selectionEnabled,
    required this.onOpenProfile,
    this.isCurrentUser = false,
    this.onSelectionChanged,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final c = consultColors(isDark);
    final primary = c.accent;
    final checked = isSelected;
    final canTick = action == null && !isExistingMember;
    // The row chooses the doctor, as on desktop; the picture and the name
    // open the profile. A row with nothing to choose opens it whole.
    final choose =
        canTick &&
            !isCurrentUser &&
            selectionEnabled &&
            onSelectionChanged != null
        ? () => onSelectionChanged!(!checked)
        : null;
    final name = doctorName(
      firstName: doctor.firstName,
      lastName: doctor.lastName,
      role: doctor.isSyndicateCardRequired.toString(),
    );
    final email = doctor.email?.toString() ?? '';
    final specialty = doctor.specialty?.toString().trim() ?? '';
    final place = doctor.placeLine(context.tr);
    final initial = (doctor.firstName?.isNotEmpty == true)
        ? doctor.firstName![0].toUpperCase()
        : 'D';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: ValueKey('doctor-row-${doctor.id}'),
        onTap: choose ?? onOpenProfile,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: checked && !isCurrentUser
                  ? c.accent
                  : c.hairline.withValues(alpha: .9),
              width: checked && !isCurrentUser ? 1.5 : 1,
            ),
            boxShadow: homeShadow(c),
          ),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Row(
              children: [
                Semantics(
                  button: true,
                  label: context.tr('Open profile'),
                  child: GestureDetector(
                    key: ValueKey('doctor-profile-${doctor.id}'),
                    onTap: onOpenProfile,
                    child:
                        doctor.image == null || doctor.image.toString().isEmpty
                        ? HomeInitialsAvatar(initials: initial, radius: 20)
                        : CircleAvatar(
                            radius: 20.r,
                            backgroundColor: primary.withOpacity(0.15),
                            child: ClipOval(
                              child: CustomCachedNetworkImage(
                                imageUrl: doctor.image.toString(),
                                height: 40.r,
                                width: 40.r,
                              ),
                            ),
                          ),
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: GestureDetector(
                              onTap: onOpenProfile,
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w700,
                                  color: HomeDashboardColors.title(isDark),
                                ),
                              ),
                            ),
                          ),
                          if (doctor.isSyndicateCardRequired.toString() ==
                              'Verified')
                            const VerificationIcon(
                              duration: 0,
                              isSmaller: true,
                            ),
                        ],
                      ),
                      if (email.isNotEmpty) ...[
                        SizedBox(height: 3.h),
                        Text(
                          email,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: HomeDashboardColors.subtitle(isDark),
                          ),
                        ),
                      ],
                      if (specialty.isNotEmpty) ...[
                        SizedBox(height: 2.h),
                        Container(
                          margin: const EdgeInsets.only(top: 2, bottom: 2),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: consultInset(c),
                            borderRadius: BorderRadius.circular(7),
                          ),
                          child: Text(
                            specialty,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w600,
                              color: primary,
                            ),
                          ),
                        ),
                      ],
                      if (place.isNotEmpty) ...[
                        SizedBox(height: 2.h),
                        Text(
                          place,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: HomeDashboardColors.subtitle(isDark),
                          ),
                        ),
                      ],
                      if (doctor.isInvited == true) ...[
                        SizedBox(height: 2.h),
                        Text(
                          context.tr('Invited'),
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                            color: HomeDashboardColors.subtitle(isDark),
                          ),
                        ),
                      ],
                      if (action?.note != null) ...[
                        SizedBox(height: 4.h),
                        Text(
                          action!.note!,
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                            color: HomeDashboardColors.subtitle(isDark),
                          ),
                        ),
                      ],
                      if (action?.onTap != null)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            key: ValueKey('row-action-${doctor.id}'),
                            onPressed: action!.onTap,
                            style: TextButton.styleFrom(
                              foregroundColor: isExistingMember
                                  ? HomeDashboardColors.danger
                                  : primary,
                              padding: EdgeInsetsDirectional.only(end: 10.w),
                              minimumSize: const Size(48, 40),
                            ),
                            icon: Icon(action!.icon, size: 16.sp),
                            label: Text(
                              action!.label,
                              style: TextStyle(
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                      if (isExistingMember && !isCurrentUser) ...[
                        SizedBox(height: 4.h),
                        Text(
                          context.tr(AppStrings.alreadyInConsultation),
                          style: TextStyle(
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w600,
                            color: HomeDashboardColors.success,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                SizedBox(width: 8.w),
                if (isCurrentUser)
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                    decoration: BoxDecoration(
                      color: HomeDashboardColors.surfaceBg(isDark),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: HomeDashboardColors.border(isDark),
                      ),
                    ),
                    child: Text(
                      context.tr(AppStrings.you),
                      style: TextStyle(
                        fontSize: 10.sp,
                        fontWeight: FontWeight.w700,
                        color: HomeDashboardColors.subtitle(isDark),
                      ),
                    ),
                  )
                else if (canTick)
                  _SelectionControl(
                    isDark: isDark,
                    checked: checked,
                    enabled: selectionEnabled && onSelectionChanged != null,
                    onChanged: onSelectionChanged,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectionControl extends StatelessWidget {
  final bool isDark;
  final bool checked;
  final bool enabled;
  final ValueChanged<bool>? onChanged;

  const _SelectionControl({
    required this.isDark,
    required this.checked,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = consultColors(isDark);
    final primary = c.primary;

    return Semantics(
      button: true,
      label: context.tr('Select'),
      child: GestureDetector(
      onTap: !enabled ? null : () => onChanged?.call(!checked),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 26.r,
        height: 26.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: checked ? primary : Colors.transparent,
          border: Border.all(
            color: checked ? primary : c.fieldBorder,
            width: 1.6,
          ),
        ),
        child: checked
            ? Icon(Icons.check_rounded, size: 16.sp, color: Colors.white)
            : null,
      ),
    ),
    );
  }
}
