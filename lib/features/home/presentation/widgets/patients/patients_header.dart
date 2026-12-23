import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/email_verification/presentation/widgets/verify_email_dialog.dart';
import 'package:egy_akin/app/shared/functions/blocked_dialog.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';

import '../../../../../exports.dart';

class PatientsHeader extends StatelessWidget {
  const PatientsHeader({
    super.key,
    required this.cubit,
  });

  final HomeCubit cubit;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ThemeBloc, ThemeState>(
      builder: (context, themeState) {
        final isDark = themeState is ThemeLoaded && themeState.isDarkMode;

        return Row(
          children: [
            Expanded(
              child: Text(
                context.tr(AppStrings.patients),
                style: TextStyle(
                  fontSize: 22.sp,
                  fontWeight: FontWeight.w800,
                  color: HomeDashboardColors.title(isDark),
                ),
              ),
            ),
            _PatientsAddButton(cubit: cubit, isDark: isDark),
          ],
        );
      },
    );
  }
}

class _PatientsAddButton extends StatelessWidget {
  final HomeCubit cubit;
  final bool isDark;

  const _PatientsAddButton({
    required this.cubit,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        return state.maybeWhen(
          orElse: () => _circleButton(context: context, onTap: null),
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
            return _circleButton(
              context: context,
              onTap: () => _handleAdd(
                context: context,
                homeData: homeData,
                currentDoctorModel: currentDoctorModel,
              ),
            );
          },
        );
      },
    );
  }

  Widget _circleButton({
    required BuildContext context,
    required VoidCallback? onTap,
  }) {
    // Same solid primary button as the Home header.
    final nl = isDark ? NewLookColors.dark : NewLookColors.light;
    final fill = nl.primary;
    final border = nl.primary;
    final iconColor = nl.onPrimary;

    return Semantics(
      button: true,
      label: context.tr('Add patient'),
      child: GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36.r,
        height: 36.r,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: fill,
          gradient: nl.primaryGradient,
          border: Border.all(color: border, width: 1.2),
        ),
        child: Icon(Icons.add_rounded, color: iconColor, size: 22.sp),
      ),
    ),
    );
  }

  void _handleAdd({
    required BuildContext context,
    required HomeModelResponse homeData,
    required DoctorModel currentDoctorModel,
  }) {
    final syndicateVerified = isVerifiedUser(homeData.isSyndicateCardRequired);

    if (syndicateVerified) {
      if (!HomeActions.canAddPatientOrExplain(context)) return;

      if (homeData.isUserBlocked == true) {
        showBlockedDialog(
          context: context,
          onDismissed: () {
            cubit.signOut();
            navigatorKey.currentState?.pushReplacementNamed(AppRoutes.signIn);
          },
        );
        return;
      }

      if (homeData.verified != true) {
        showVerifyEmailDialog(
          context: context,
          onVerify: () {
            navigatorKey.currentState?.pushNamed(
              AppRoutes.emailVerification,
              arguments: AppRoutesArgs.emailVerificationRouteArgs(
                currentDoctorModel: currentDoctorModel,
              ),
            );
          },
        );
        return;
      }

      navigatorKey.currentState?.pushNamed(
        AppRoutes.addPatient,
        arguments: AppRoutesArgs.addPatientRouteArgs(
          currentDoctorModel: cubit.currentDoctorModel,
          currentDoctorRole: homeData.role.toString(),
          currentDoctorPoints: wholeNumber(homeData.scoreValue),
          homeDataModel: homeData,
        ),
      );
      return;
    }

    if (PermissionHelper.canPermission(AppPermissions.addPostInHome)) {
      navigatorKey.currentState?.pushNamed(
        AppRoutes.createPostInCommunity,
        arguments: AppRoutesArgs.createPostInCommunityRouteArgs(
          currentDoctorModel: currentDoctorModel,
          homeDataModel: homeData,
        ),
      );
    }
  }
}
