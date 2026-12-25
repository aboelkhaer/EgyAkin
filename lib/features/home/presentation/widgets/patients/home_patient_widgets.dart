import 'package:egy_akin/app/utilities/counted_text.dart';
import 'package:egy_akin/app/shared/functions/name_initials.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/app/shared/widgets/case_status_view.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';
import 'package:egy_akin/exports.dart';

import '../dashboard/home_dashboard_shared.dart';

class HomePatientsToggle extends StatelessWidget {
  final bool isDark;
  final bool showMyPatients;
  final int myPatientsCount;
  final int allPatientsCount;
  final ValueChanged<bool> onChanged;
  final bool showAllPatientsTab;

  /// The marked patients as one more tab, when the page shows them.
  final VoidCallback? onMarked;
  final bool showMarked;
  final int markedCount;

  const HomePatientsToggle({
    super.key,
    required this.isDark,
    required this.showMyPatients,
    required this.myPatientsCount,
    required this.allPatientsCount,
    required this.onChanged,
    this.showAllPatientsTab = true,
    this.onMarked,
    this.showMarked = false,
    this.markedCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    if (!showAllPatientsTab && onMarked == null) {
      return _MyPatientsOnlyHeader(
        isDark: isDark,
        count: myPatientsCount,
      );
    }

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: HomeLook.of(context).surfaceBg,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: _PatientTabChip(
              label: context.tr(AppStrings.myPatients),
              count: myPatientsCount,
              isSelected: showMyPatients && !showMarked,
              isDark: isDark,
              onTap: () => onChanged(true),
            ),
          ),
          if (showAllPatientsTab)
            Expanded(
              child: _PatientTabChip(
                label: context.tr(AppStrings.allPatients),
                count: allPatientsCount,
                isSelected: !showMyPatients && !showMarked,
                isDark: isDark,
                onTap: () => onChanged(false),
              ),
            ),
          if (onMarked case final onMarked?)
            Expanded(
              child: _PatientTabChip(
                key: const ValueKey('patients-tab-marked'),
                label: context.tr('Marked'),
                count: markedCount,
                isSelected: showMarked,
                isDark: isDark,
                onTap: onMarked,
              ),
            ),
        ],
      ),
    );
  }
}

class _MyPatientsOnlyHeader extends StatelessWidget {
  final bool isDark;
  final int count;

  const _MyPatientsOnlyHeader({
    required this.isDark,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    final primary = HomeLook.of(context).primary;
    final titleColor = HomeLook.of(context).title;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: HomeLook.of(context).soft(primary.withOpacity(isDark ? 0.14 : 0.08)),
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(
          color: HomeLook.of(context).line(primary.withOpacity(isDark ? 0.24 : 0.16)),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 32.r,
            height: 32.r,
            decoration: BoxDecoration(
              color: HomeLook.of(context).soft(primary.withOpacity(isDark ? 0.22 : 0.14)),
              borderRadius: BorderRadius.circular(10.r),
            ),
            child: Icon(
              Icons.people_alt_rounded,
              size: 16.sp,
              color: primary,
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Text(
              context.tr(AppStrings.myPatients),
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w700,
                color: titleColor,
              ),
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 3.h),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withOpacity(0.12)
                  : Colors.white.withOpacity(0.9),
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(
                color: HomeLook.of(context).line(primary.withOpacity(isDark ? 0.28 : 0.18)),
              ),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w800,
                color: primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PatientTabChip extends StatelessWidget {
  final String label;
  final int count;
  final bool isSelected;
  final bool isDark;
  final VoidCallback onTap;

  const _PatientTabChip({
    super.key,
    required this.label,
    required this.count,
    required this.isSelected,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final look = HomeLook.of(context);
    final primary = look.primary;
    final nl = look.nl;
    // New look: segmented control (thumb on a track, plain text).
    final selectedBg = nl != null
        ? nl.segmentThumb
        : (isDark ? primary : primary.withOpacity(0.15));
    final selectedText =
        nl != null ? nl.text : (isDark ? Colors.white : primary);
    final selectedBadge = nl != null
        ? nl.segmentTrack
        : (isDark ? Colors.white.withOpacity(0.2) : primary.withOpacity(0.2));

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : Colors.transparent,
          borderRadius: BorderRadius.circular(11.r),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Three tabs share a phone's width.
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? selectedText : look.subtitle,
                ),
              ),
            ),
            SizedBox(width: 6.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 7.w, vertical: 2.h),
              decoration: BoxDecoration(
                color: isSelected ? selectedBadge : look.border,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                '$count',
                style: TextStyle(
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w700,
                  color: isSelected ? selectedText : look.subtitle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomePatientCard extends StatelessWidget {
  final bool isDark;
  final PatientHomeDataModel patient;
  final VoidCallback? onTap;
  final VoidCallback? onOutcomeTap;
  final VoidCallback? onAddCommentTap;
  final VoidCallback? onDoctorTap;

  /// False where the doctor can only read an outcome and there is none.
  final bool showOutcome;

  /// In "My patients": the signed-in doctor's id. A case of another doctor is
  /// there because it was shared, and says who shared it.
  final String? myDoctorId;

  const HomePatientCard({
    super.key,
    required this.isDark,
    required this.patient,
    this.onTap,
    this.onOutcomeTap,
    this.onAddCommentTap,
    this.onDoctorTap,
    this.showOutcome = true,
    this.myDoctorId,
  });

  Future<void> _openDoctorProfile(BuildContext context) async {
    if (onDoctorTap != null) {
      onDoctorTap!();
      return;
    }

    final doctorId = patient.doctor?.id?.toString();
    if (doctorId == null || doctorId.isEmpty) return;

    HomeCubit homeCubit;
    try {
      homeCubit = context.read<HomeCubit>();
    } catch (_) {
      homeCubit = sl<HomeCubit>();
    }

    final homeData = homeCubit.homeDataModel;
    final currentDoctor = homeCubit.currentDoctorModel;
    final isOwnProfile = currentDoctor.id.toString() == doctorId;

    final hasPermission = await PermissionHelper.hasPermission(
      AppPermissions.viewDoctorProfile,
    );

    if (!context.mounted) return;

    if (!hasPermission && !isOwnProfile) {
      showCustomDialog(
        context: context,
        title: context.tr(AppStrings.attention),
        description: context.tr(
          AppStrings.youDontHavePermissionToViewDoctorProfiles,
        ),
        coloredButtonText: context.tr(AppStrings.ok),
        coloredButtonOnTap: () => navigatorKey.currentState?.pop(),
        isNoColorShow: false,
      );
      return;
    }

    navigatorKey.currentState?.pushNamed(
      AppRoutes.doctorInfoView,
      arguments: AppRoutesArgs.doctorInfoViewRouteArgs(
        doctorId: doctorId,
        currentDoctorModel: currentDoctor,
        isSyndicateCardRequired: homeData.isSyndicateCardRequired ?? '',
        accountVerification: homeData.verified ?? false,
        currentDoctorRole: homeData.role.toString(),
        currentDoctorPoints: int.tryParse(homeData.scoreValue ?? '0') ?? 0,
        homeDataModel: homeData,
        initialIndex: 0,
        isNavigateToTheButtonOfInformationTab: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final primary = HomeLook.of(context).primary;
    final status = CaseStatus.of(patient.sections);
    final outcomeMissing = patient.sections?.outcomeMissing == true;
    final accent = outcomeMissing
        ? HomeLook.of(context).danger
        : switch (status) {
            CaseStatus.draft => HomeLook.of(context).warning,
            CaseStatus.submitted => HomeLook.of(context).success,
            CaseStatus.followUpDue => primary,
          };
    final name = _patientName(patient);
    final doctorName = _doctorName(patient);
    final isShared = myDoctorId != null &&
        doctorName.isNotEmpty &&
        patient.doctor?.id != null &&
        patient.doctor!.id.toString() != myDoctorId;
    final canOpenDoctor = doctorName.isNotEmpty &&
        (onDoctorTap != null ||
            (patient.doctor?.id?.toString().isNotEmpty ?? false));
    // My own name on every one of my cases says nothing.
    final isMine = myDoctorId != null && !isShared;
    final showDoctor = doctorName.isNotEmpty && !isMine;
    // An outcome opens once the case is submitted, or to read the one it has.
    final canOpenOutcome = showOutcome &&
        (patient.sections?.submitStatus == true ||
            patient.sections?.outcomeStatus == true);
    final hospital = patient.hospital?.trim() ?? '';
    final updatedRaw = (patient.updatedAt?.trim().isNotEmpty ?? false)
        ? patient.updatedAt
        : patient.sectionsLastUpdatedAt;
    final updatedLabel = (updatedRaw == null || updatedRaw.trim().isEmpty)
        ? ''
        : TimeAgoService.instance.formatTimeAgoFromString(
            updatedRaw,
            context,
          );

    return Material(
      color: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      borderRadius: BorderRadius.circular(20.r),
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: HomeLook.of(context).card().copyWith(
            borderRadius: BorderRadius.circular(20.r),
          ),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 5.w,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadiusDirectional.only(
                      topStart: Radius.circular(20.r),
                      bottomStart: Radius.circular(20.r),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(11.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            HomeInitialsAvatar(
                              initials: _initialsFromName(name),
                              radius: 16,
                            ),
                            SizedBox(width: 10.w),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w700,
                                      color: HomeLook.of(context).title,
                                    ),
                                  ),
                                  SizedBox(height: 4.h),
                                  Text(
                                    [
                                      if (patient.age != null)
                                        patient.age! % 1 == 0
                                            ? context.trCount('{n} y', patient.age!.toInt())
                                            // An age such as 0.5 has no word of its own.
                                            : context.tr('{n} years').replaceAll('{n}', _formatCompactNum(patient.age!)),
                                      if (patient.id != null) '#${patient.id}',
                                      if (hospital.isNotEmpty) hospital,
                                    ].join(' · '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      color:
                                          HomeLook.of(context).subtitle,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 8.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: accent.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    outcomeMissing
                                        ? Icons.flag_outlined
                                        : status.icon,
                                    size: 12.sp,
                                    color: accent,
                                  ),
                                  SizedBox(width: 4.w),
                                  Text(
                                    context.tr(
                                      outcomeMissing
                                          ? 'Outcome missing'
                                          : status.label,
                                    ),
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      fontWeight: FontWeight.w700,
                                      color: accent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 36.r,
                              height: 32.r,
                              child: NLMenuButton(
                                key: ValueKey('patient-menu-${patient.id}'),
                                tooltip: context.tr('More'),
                                items: [
                                  if (canOpenOutcome)
                                    NLMenuItem(
                                      label: context.tr(AppStrings.outcome),
                                      icon: Icons.assignment_turned_in_outlined,
                                      onTap: onOutcomeTap ?? onTap ?? () {},
                                    ),
                                  NLMenuItem(
                                    label: context.tr(AppStrings.addComment),
                                    icon: Icons.add_comment_outlined,
                                    onTap: onAddCommentTap ?? onTap ?? () {},
                                  ),
                                  if (canOpenDoctor && !isMine)
                                    NLMenuItem(
                                      label: context.tr('Doctor profile'),
                                      icon: Icons.person_outline_rounded,
                                      onTap: () => _openDoctorProfile(context),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 8.h),
                        _PatientMetricsRow(
                          egfr: patient.egfr,
                          egfrDelta: patient.egfrDelta,
                          egfrPrevious: patient.egfrPrevious,
                          bmi: patient.bmi,
                          updatedLabel: updatedLabel,
                        ),
                        if (showDoctor) ...[
                          SizedBox(height: 6.h),
                          _DoctorLine(
                            name: isShared
                                ? context
                                      .tr('Shared by {name}')
                                      .replaceAll('{name}', doctorName)
                                : doctorName,
                            icon: isShared
                                ? Icons.group_outlined
                                : Icons.medical_services_outlined,
                            verified: patient.doctor?.isSyndicateCardRequired ==
                                'Verified',
                            onTap: canOpenDoctor
                                ? () => _openDoctorProfile(context)
                                : null,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Whose case it is; the name opens the doctor's page.
class _DoctorLine extends StatelessWidget {
  const _DoctorLine({
    required this.name,
    required this.icon,
    required this.verified,
    required this.onTap,
  });

  final String name;
  final IconData icon;
  final bool verified;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final look = HomeLook.of(context);
    final color = onTap == null ? look.subtitle : look.primary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, size: 14.sp, color: color),
          SizedBox(width: 4.w),
          Flexible(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.sp,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ),
          if (verified) const VerificationIcon(duration: 0, isSmaller: true),
        ],
      ),
    );
  }
}

String _patientName(PatientHomeDataModel patient) {
  final name = patient.name?.trim();
  if (name != null && name.isNotEmpty) return name;
  return LocalizationService.instance.translate('Patient #{id}')
      .replaceAll('{id}', '${patient.id ?? ''}');
}

String _formatCompactNum(num value) {
  if (value % 1 == 0) return value.toInt().toString();
  return value.toStringAsFixed(1);
}

/// "eGFR 16 ↓ was 80 · BMI 24" and, at the end, when the file last changed.
class _PatientMetricsRow extends StatelessWidget {
  /// Null (v4: an input is missing) shows "—", never 0.
  final num? egfr;
  final num? egfrDelta;

  /// The first eGFR of the same case, for "was 80".
  final num? egfrPrevious;
  final num? bmi;
  final String updatedLabel;

  const _PatientMetricsRow({
    required this.egfr,
    required this.egfrDelta,
    required this.egfrPrevious,
    required this.bmi,
    required this.updatedLabel,
  });

  @override
  Widget build(BuildContext context) {
    final look = HomeLook.of(context);
    // Without two readings there is no change to show, not a change of 0.
    final delta = egfr == null ? 0 : egfrDelta ?? 0;
    final egfrUp = delta > 0;
    final egfrFlat = delta == 0;
    final rowColor = egfrFlat
        ? look.title
        : (egfrUp ? look.success : look.danger);
    final previous = egfrPrevious;
    final deltaLabel = previous == null
        ? '${delta.abs().round()}'
        : context.tr('was {n}').replaceAll('{n}', '${previous.round()}');
    final label = TextStyle(
      fontSize: 10.sp,
      fontWeight: FontWeight.w600,
      color: look.subtitle,
    );
    final value = TextStyle(
      fontSize: 13.sp,
      fontWeight: FontWeight.w800,
      color: look.title,
    );

    return Row(
      children: [
        Expanded(
          child: Wrap(
            spacing: 12.w,
            runSpacing: 4.h,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.tr(AppStrings.egfrLabel), style: label),
                  SizedBox(width: 5.w),
                  Text(
                    egfr == null ? '—' : '${egfr!.round()}',
                    style: value.copyWith(color: rowColor),
                  ),
                  if (!egfrFlat) ...[
                    SizedBox(width: 4.w),
                    Icon(
                      egfrUp
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      size: 13.sp,
                      color: rowColor,
                    ),
                    Text(
                      deltaLabel,
                      key: const ValueKey('egfr-change'),
                      style: label.copyWith(color: rowColor),
                    ),
                  ],
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(context.tr(AppStrings.bmiUpper), style: label),
                  SizedBox(width: 5.w),
                  Text(
                    bmi == null ? '—' : _formatCompactNum(bmi!),
                    style: value,
                  ),
                ],
              ),
            ],
          ),
        ),
        if (updatedLabel.isNotEmpty) ...[
          SizedBox(width: 8.w),
          Text(updatedLabel, style: label.copyWith(fontWeight: FontWeight.w400)),
        ],
      ],
    );
  }
}

String _doctorName(PatientHomeDataModel patient) {
  final first = patient.doctor?.firstName?.trim() ?? '';
  final last = patient.doctor?.lastName?.trim() ?? '';
  return '$first $last'.trim();
}

String _initialsFromName(String name) => nameInitials(name, fallback: 'P');

class PatientsListEmptyState extends StatelessWidget {
  final bool isDark;
  final bool isFiltered;
  final String? title;
  final String? subtitle;
  final String? hint;

  const PatientsListEmptyState({
    super.key,
    required this.isDark,
    this.isFiltered = false,
    this.title,
    this.subtitle,
    this.hint,
  });

  @override
  Widget build(BuildContext context) {
    final primary = HomeLook.of(context).primary;
    final cardBg = isDark ? const Color(0xFF342E31) : Colors.white;
    final border = isDark
        ? Colors.white.withOpacity(0.06)
        : const Color(0xFFE4DCCD);

    final resolvedTitle = title ??
        (isFiltered
            ? context.tr(AppStrings.noMatchingPatients)
            : context.tr(AppStrings.noPatientsYet));
    final resolvedSubtitle = subtitle ??
        (isFiltered
            ? context.tr(AppStrings.nothingMatchesCurrentFilters)
            : context.tr(AppStrings.patientsWillShowOnceAdded));
    final resolvedHint = hint ??
        (isFiltered
            ? context.tr(AppStrings.useFilterIconToChangeCriteria)
            : context.tr(AppStrings.pullDownToRefreshThisList));

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 32.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88.r,
              height: 88.r,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    HomeLook.of(context).soft(primary.withOpacity(isDark ? 0.28 : 0.16)),
                    HomeLook.of(context).soft(primary.withOpacity(isDark ? 0.1 : 0.05)),
                  ],
                ),
                border: Border.all(color: HomeLook.of(context).line(primary.withOpacity(0.22))),
              ),
              child: Icon(
                isFiltered
                    ? Icons.filter_alt_off_rounded
                    : Icons.people_outline_rounded,
                size: 36.sp,
                color: primary,
              ),
            ),
            SizedBox(height: 18.h),
            Text(
              resolvedTitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
                color: HomeLook.of(context).title,
              ),
            ),
            SizedBox(height: 8.h),
            Text(
              resolvedSubtitle,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.5.sp,
                fontWeight: FontWeight.w500,
                height: 1.45,
                color: HomeLook.of(context).subtitle,
              ),
            ),
            SizedBox(height: 18.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isFiltered
                        ? Icons.tune_rounded
                        : Icons.person_add_alt_1_rounded,
                    size: 14.sp,
                    color: primary,
                  ),
                  SizedBox(width: 6.w),
                  Flexible(
                    child: Text(
                      resolvedHint,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w600,
                        color: HomeLook.of(context).subtitle,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
