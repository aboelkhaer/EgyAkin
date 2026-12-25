import 'package:egy_akin/app/shared/widgets/desktop/app_button.dart';
import 'package:egy_akin/app/theme/new_look/widgets/nl_own_text.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/asked_doctors.dart';
import 'package:egy_akin/features/consultation/presentation/widgets/new_consultation.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../../exports.dart';

class ConsultationList extends StatelessWidget {
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;
  final bool isReceivedConsultation;
  final bool isDarkMode;
  final List<GetCurrentDoctorConsultationModelResponse> consultations;

  /// The search or the filter left nothing: the list itself is not empty.
  final bool isFiltered;

  const ConsultationList({
    super.key,
    required this.consultations,
    required this.currentDoctorModel,
    required this.homeDataModel,
    required this.isReceivedConsultation,
    this.isDarkMode = false,
    this.isFiltered = false,
  });

  @override
  Widget build(BuildContext context) {
    final primary = HomeDashboardColors.primary(isDarkMode);
    final titleColor = HomeDashboardColors.title(isDarkMode);
    final muted = HomeDashboardColors.subtitle(isDarkMode);

    if (consultations.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: 80.h),
          Center(
            child: Column(
              children: [
                Icon(
                  isReceivedConsultation
                      ? Icons.inbox_outlined
                      : Icons.outbox_outlined,
                  size: 36.sp,
                  color: muted,
                ),
                SizedBox(height: 10.h),
                Text(
                  context.tr(
                    isFiltered
                        ? AppStrings.noResultsFound
                        : AppStrings.noConsultationsYet,
                  ),
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
                if (!isFiltered) ...[
                  SizedBox(height: 4.h),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 32.w),
                    child: Text(
                      context.tr(
                        isReceivedConsultation
                            ? AppStrings.receivedConsultationsWillAppearHere
                            : 'Choose a patient, write your question and pick the doctors to ask.',
                      ),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: muted,
                      ),
                    ),
                  ),
                  if (!isReceivedConsultation && canStartConsultation()) ...[
                    SizedBox(height: 14.h),
                    AppButton(
                      label: context.tr('New consultation'),
                      icon: Icons.add_comment_outlined,
                      onPressed: () => startConsultation(
                        context,
                        home: homeDataModel,
                        doctor: currentDoctorModel,
                      ),
                    ),
                  ],
                ],
              ],
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      itemCount: consultations.length,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(14.w, 10.h, 14.w, 50.h),
      itemBuilder: (context, index) {
        final consult = consultations[index];
        final isOpen = consult.isOpen ?? false;
        final isMine =
            currentDoctorModel.id.toString() == consult.doctorId.toString();
        final asked = isReceivedConsultation
            ? ''
            : askedDoctorsLine(context, consult.asked ?? const []);

        return Padding(
          padding: EdgeInsets.only(bottom: 10.h),
          child: Material(
            color: HomeDashboardColors.cardBg(isDarkMode),
            borderRadius: BorderRadius.circular(16.r),
            child: InkWell(
              borderRadius: BorderRadius.circular(16.r),
              onTap: () {
                if (!isReceivedConsultation) {
                  ConsultationCubit.get(context).markAnswersRead('${consult.id}');
                }
                navigatorKey.currentState?.pushNamed(
                  AppRoutes.consultationDetails,
                  arguments: AppRoutesArgs.consultationDetailsRouteArgs(
                    homeDataModel: homeDataModel,
                    currentDoctorModel: currentDoctorModel,
                    patientName: consult.patientName.toString(),
                    consultationId: consult.id.toString(),
                    isReceivedConsultation: isReceivedConsultation,
                    isOpen: isOpen,
                  ),
                );
              },
              child: Container(
                padding: EdgeInsets.all(14.w),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(
                    color: HomeDashboardColors.border(isDarkMode),
                  ),
                  boxShadow: isDarkMode
                      ? null
                      : [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          button: true,
                          label: context.tr('Open profile'),
                          child: GestureDetector(
                          onTap: () {
                            navigatorKey.currentState?.pushNamed(
                              AppRoutes.doctorInfoView,
                              arguments:
                                  AppRoutesArgs.doctorInfoViewRouteArgs(
                                initialIndex: 0,
                                doctorId: consult.doctorId.toString(),
                                currentDoctorModel: currentDoctorModel,
                                isSyndicateCardRequired: homeDataModel
                                    .isSyndicateCardRequired
                                    .toString(),
                                accountVerification: homeDataModel.verified!,
                                currentDoctorRole: homeDataModel.role!,
                                currentDoctorPoints: wholeNumber(homeDataModel.scoreValue),
                                homeDataModel: homeDataModel,
                                isNavigateToTheButtonOfInformationTab: false,
                              ),
                            );
                          },
                          child: Container(
                            width: 40.w,
                            height: 40.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: primary.withOpacity(0.15),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: CustomCachedNetworkImage(
                              imageUrl: consult.image.toString(),
                              personName:
                                  '${consult.doctorFirstName ?? ''} ${consult.doctorLastName ?? ''}',
                              height: 40.w,
                              width: 40.w,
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
                                    child: Text(
                                      doctorName(
                                        firstName: consult.doctorFirstName,
                                        lastName: consult.doctorLastName,
                                        role:
                                            consult.isSyndicateCard.toString(),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: isMine
                                            ? const Color(0xFF2E8F5A)
                                            : titleColor,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12.sp,
                                      ),
                                    ),
                                  ),
                                  if (consult.isSyndicateCard ==
                                      'Verified') ...[
                                    SizedBox(width: 4.w),
                                    const VerificationIcon(duration: 300),
                                  ],
                                ],
                              ),
                              SizedBox(height: 4.h),
                              NLOwnText(
                                '${consult.consultMessage}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 11.5.sp,
                                  height: 1.35,
                                  color: muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 8.w),
                        _StatusBadge(
                          isDark: isDarkMode,
                          isOpen: isOpen,
                          openLabel: consultationStateText(
                            context,
                            isOpen: true,
                          ),
                          closedLabel: consultationStateText(
                            context,
                            isOpen: false,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 10.h),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: isDarkMode
                            ? HomeDashboardColors.surfaceBg(isDarkMode)
                            : primary.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.person_outline_rounded,
                            size: 14.sp,
                            color: primary,
                          ),
                          SizedBox(width: 6.w),
                          Expanded(
                            child: Text(
                              '${context.tr(AppStrings.thePatient)}: ${consult.patientName}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: titleColor,
                                fontSize: 11.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (asked.isNotEmpty) ...[
                      SizedBox(height: 8.h),
                      Text(
                        asked,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    SizedBox(height: 8.h),
                    Row(
                      children: [
                        Icon(
                          Icons.schedule_rounded,
                          size: 12.sp,
                          color: muted,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          TimeAgoService.instance.formatTimeAgoFromString(
                            consult.createdAt.toString(),
                            context,
                          ),
                          style: TextStyle(
                            color: muted,
                            fontSize: 10.sp,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const Spacer(),
                        if (!isReceivedConsultation)
                          NewAnswersPill(count: consult.newAnswers),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 18.sp,
                          color: muted,
                          textDirection: Directionality.of(context),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isDark;
  final bool isOpen;
  final String openLabel;
  final String closedLabel;

  const _StatusBadge({
    required this.isDark,
    required this.isOpen,
    required this.openLabel,
    required this.closedLabel,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        isOpen ? const Color(0xFF2E8F5A) : const Color(0xFFD23A4E);

    return Tooltip(
      message: isOpen ? openLabel : closedLabel,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 5.h),
        decoration: BoxDecoration(
          color: color.withOpacity(isDark ? 0.18 : 0.12),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isOpen ? Icons.lock_open_rounded : Icons.lock_rounded,
              size: 12.sp,
              color: color,
            ),
            SizedBox(width: 4.w),
            Text(
              isOpen ? openLabel : closedLabel,
              style: TextStyle(
                fontSize: 9.5.sp,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
