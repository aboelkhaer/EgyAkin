import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../../exports.dart';

class YourPatientSection extends StatelessWidget {
  const YourPatientSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            return state.maybeWhen(
              orElse: () {
                return const SizedBox.shrink();
              },
              loaded: (
                homeData,
                currentDoctorModel,
                dotsPosition,
                homeIndex,
                isUploadingSyndicateCard,
                isUploadedSyndicateCard,
                message,
                checkUpdateMessageCounter,
                isUserBlocked,
                changesCounter,
              ) {
                // if (!isVerifiedUser(homeData.isSyndicateCardRequired)) {
                //   return const SizedBox.shrink();
                // }
                return PermissionGuard(
                  permission: AppPermissions.viewCurrentPatients,
                  child: Column(
                    children: [
                      SizedBox(height: 10.h),
                      HomePatientTitleHeader(
                        title: context.tr(AppStrings.yourPatients),
                        patientCount: homeData.doctorPatientCount.toString(),
                        leftArrow: ' ( ',
                        rightArrow: ' ) ',
                        onTap: () {
                          navigatorKey.currentState?.pushNamed(
                              AppRoutes.currentPatients,
                              arguments:
                                  AppRoutesArgs.currentDoctorPatientsRouteArgs(
                                accountVerification: homeData.verified!,
                                currentDoctorModel: currentDoctorModel,
                                isSyndicateCardRequired:
                                    homeData.isSyndicateCardRequired!,
                                currentDoctorPoints:
                                    wholeNumber(homeData.scoreValue),
                                currentDoctorRole: homeData.role.toString(),
                                homeDataModel: homeData,
                              ));
                        },
                      ),
                      SizedBox(height: 10.h),
                    ],
                  ),
                );
              },
            );
          },
        ),
        BlocBuilder<HomeCubit, HomeState>(builder: (context, state) {
          return state.maybeWhen(
            orElse: () {
              return const ShimmerLoadingPatientsCards(ishorizontal: true);
            },
            loaded: (
              homeData,
              currentDoctorModel,
              dotsPosition,
              homeIndex,
              isUploadingSyndicateCard,
              isUploadedSyndicateCard,
              message,
              checkUpdateMessageCounter,
              isUserBlocked,
              changesCounter,
            ) {
              // if (!isVerifiedUser(homeData.isSyndicateCardRequired)) {
              //   return const SizedBox.shrink();
              // }
              return PermissionGuard(
                permission: AppPermissions.viewCurrentPatients,
                child: FadeIn(
                  duration: const Duration(seconds: 2),
                  child: SizedBox(
                    height:
                        homeData.data!.currentPatients!.isEmpty ? 100.h : 160.h,
                    child: homeData.data!.currentPatients!.isEmpty
                        ? BlocBuilder<ThemeBloc, ThemeState>(
                            builder: (context, themeState) {
                              final isDark = themeState is ThemeLoaded &&
                                  themeState.isDarkMode;
                              return DashboardEmptyState(
                                isDark: isDark,
                                compact: true,
                                icon: Icons.person_outline_rounded,
                                title: context.tr(AppStrings.noPatientsYet),
                                subtitle: context.tr(
                                  AppStrings.yourPatientsWillAppearOnceAdded,
                                ),
                              );
                            },
                          )
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            shrinkWrap: true,
                            scrollDirection: Axis.horizontal,
                            padding: EdgeInsets.zero,
                            itemCount:
                                homeData.data!.currentPatients!.length < 5
                                    ? homeData.data!.currentPatients!.length
                                    : 5,
                            itemBuilder: (BuildContext context, int index) {
                              var patient =
                                  homeData.data!.currentPatients![index];

                              return PatientCard(
                                patientName: patient.name ?? AppStrings.empty,
                                drFirstName: patient.doctor?.firstName ??
                                    AppStrings.empty,
                                isAllDataOpen: false,
                                homeDataModel: homeData,
                                 width: 300.w,
                                drLastName: patient.doctor?.lastName ??
                                    AppStrings.empty,
                                accountVerification: homeData.verified!,
                                updatedAt:
                                    patient.updatedAt ?? AppStrings.empty,
                                hospital: patient.hospital ?? AppStrings.empty,
                                currentDoctorModel: currentDoctorModel,
                                isSyndicateCardRequired:
                                    patient.doctor?.isSyndicateCardRequired ??
                                        AppStrings.empty,
                                currentDoctorPoints:
                                    wholeNumber(homeData.scoreValue),
                                currentDoctorRole: homeData.role.toString(),
                                doctorId: '${patient.doctor?.id ?? ''}',
                                doctorImage: patient.doctor?.image,
                                submitStatus: patient.sections == null
                                    ? false
                                    : patient.sections!.submitStatus ?? false,
                                isOutcomeStatus:
                                    patient.sections?.outcomeStatus ?? false,
                                onOutcomeTap: () {
                                  navigatorKey.currentState?.pushNamed(
                                    AppRoutes.outcome,
                                    arguments: AppRoutesArgs.outcomeRouteArgs(
                                        verified: homeData.verified!,
                                        outcomeStatus:
                                            patient.sections?.outcomeStatus ?? false,
                                        patientName: patient.name.toString(),
                                        patientId: patient.id.toString(),
                                        currentDoctorModel: currentDoctorModel,
                                        doctorId: '${patient.doctor?.id ?? ''}',
                                        isSyndicateCardRequired:
                                            homeData.isSyndicateCardRequired!,
                                        homeDataModel: homeData,
                                        currentDoctorPoints:
                                            wholeNumber(homeData.scoreValue),
                                        currentDoctorRole:
                                            homeData.role.toString()),
                                  );
                                },
                                onAddCommentTap: () {
                                  navigatorKey.currentState?.pushNamed(
                                    AppRoutes.comments,
                                    arguments:
                                        AppRoutesArgs.patientCommentsRouteArgs(
                                      patientId: patient.id.toString(),
                                      currentDoctorModel: currentDoctorModel,
                                      verified: homeData.verified!,
                                      patientName: patient.name.toString(),
                                      currentDoctorPoints:
                                          wholeNumber(homeData.scoreValue),
                                      homeDataModel: homeData,
                                      isSyndicateCardRequired:
                                          homeData.isSyndicateCardRequired!,
                                      currentDoctorRole:
                                          homeData.role.toString(),
                                    ),
                                  );
                                },
                                onTap: () {
                                  navigatorKey.currentState?.pushNamed(
                                    AppRoutes.patientSections,
                                    arguments: AppRoutesArgs
                                        .patientSectionsRouteArguments(
                                      patientId: patient.id.toString(),
                                      currentDoctorPoints:
                                          wholeNumber(homeData.scoreValue),
                                      currentDoctorModel: currentDoctorModel,
                                      currentDoctorRole:
                                          homeData.role.toString(),
                                      homeDataModel: homeData,
                                      isAllDataOpen: false,
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                  ),
                ),
              );
            },
          );
        }),
      ],
    );
  }
}
