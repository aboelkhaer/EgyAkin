import 'dart:math' as math;

import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';

import '../../../../../exports.dart';
import 'home_dashboard_shared.dart';

class HomeConsultationsSection extends StatelessWidget {
  final bool isDark;
  final DoctorModel currentDoctorModel;
  final HomeModelResponse homeDataModel;
  final List<GetCurrentDoctorConsultationModelResponse> consultations;

  static const int _maxVisible = 3;

  const HomeConsultationsSection({
    super.key,
    required this.isDark,
    required this.currentDoctorModel,
    required this.homeDataModel,
    required this.consultations,
  });

  void _openConsultationList() {
    HomeActions.openReceivedConsultations(
      homeDataModel: homeDataModel,
      currentDoctorModel: currentDoctorModel,
    );
  }

  void _openConsultationDetails(
    GetCurrentDoctorConsultationModelResponse consult,
  ) {
    HomeActions.openConsultationDetails(
      consult: consult,
      homeDataModel: homeDataModel,
      currentDoctorModel: currentDoctorModel,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (consultations.isEmpty) {
      return const SizedBox.shrink();
    }

    final visible = consultations.take(_maxVisible).toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: 8.h),
        HomeSectionHeader(
          title: context.tr(AppStrings.pendingConsultations),
          isDark: isDark,
          badgeCount: math.max(
            homeDataModel.pendingConsultationCount ?? 0,
            consultations.length,
          ),
          actionLabel: context.tr(AppStrings.viewAll),
          onAction: _openConsultationList,
        ),
        SizedBox(height: 10.h),
        ...visible.map(
          (item) => Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: _ConsultationCard(
              isDark: isDark,
              item: item,
              onTap: () => _openConsultationDetails(item),
            ),
          ),
        ),
      ],
    );
  }
}

class _ConsultationCard extends StatelessWidget {
  final bool isDark;
  final GetCurrentDoctorConsultationModelResponse item;
  final VoidCallback onTap;

  const _ConsultationCard({
    required this.isDark,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = HomeLook.of(context).primary;
    final name = doctorName(
      firstName: item.doctorFirstName,
      lastName: item.doctorLastName,
      role: item.isSyndicateCard?.toString() ?? '',
    );
    final workplace = (item.workingplace ?? '').trim();
    final message = (item.consultMessage ?? '').trim();
    final patient = (item.patientName ?? '').trim();
    final imageUrl = (item.image ?? '').trim();
    final timeLabel = TimeAgoService.instance.formatTimeAgoFromString(
      item.createdAt?.toString() ?? '',
      context,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16.r),
        child: Ink(
          padding: EdgeInsets.all(11.w),
          decoration: HomeLook.of(context).card(),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: HomeLook.of(context).soft(primary.withOpacity(0.15)),
                ),
                clipBehavior: Clip.antiAlias,
                child: imageUrl.isNotEmpty
                    ? CustomCachedNetworkImage(
                        imageUrl: imageUrl,
                        height: 36.r,
                        width: 36.r,
                      )
                    : Center(
                        child: Icon(
                          Icons.person_rounded,
                          size: 18.sp,
                          color: primary,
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
                        Expanded(
                          child: NLOwnText(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w700,
                              color: HomeLook.of(context).title,
                            ),
                          ),
                        ),
                        Text(
                          timeLabel,
                          style: TextStyle(
                            fontSize: 10.sp,
                            color: HomeLook.of(context).subtitle,
                          ),
                        ),
                      ],
                    ),
                    if (workplace.isNotEmpty) ...[
                      SizedBox(height: 3.h),
                      NLOwnText(
                        workplace,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          color: primary,
                        ),
                      ),
                    ],
                    if (message.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      NLOwnText(
                        message,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: HomeLook.of(context).subtitle,
                        ),
                      ),
                    ],
                    if (patient.isNotEmpty) ...[
                      SizedBox(height: 4.h),
                      Text(
                        '${context.tr(AppStrings.thePatient)}: $patient',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10.sp,
                          fontWeight: FontWeight.w600,
                          color: HomeLook.of(context).subtitle,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              SizedBox(width: 4.w),
              Icon(
                Icons.chevron_right_rounded,
                size: 18.sp,
                color: HomeLook.of(context).subtitle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
