import '../../../../exports.dart';

class CheckIfVerified extends StatelessWidget {
  final String isSyndicateCardRequired;
  final bool isExitVerification;
  final bool isDarkMode;
  final HomeModelResponse homeData;
  const CheckIfVerified({
    super.key,
    required this.isSyndicateCardRequired,
    required this.isExitVerification,
    required this.isDarkMode,
    required this.homeData,
  });

  @override
  Widget build(BuildContext context) {
    if (context.read<HomeCubit>().isExistVerificationBanner != false ||
        context.read<HomeCubit>().isExistVerificationBanner == true) {
      return const SizedBox.shrink();
    }
    if (!homeData.verified! ) {
      return GestureDetector(
        onTap: () {
          navigatorKey.currentState?.pushNamed(AppRoutes.emailVerification,
              arguments: context.read<HomeCubit>().currentDoctorModel);
        },
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              height: 50,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDarkMode ? AppColors.darkCardBG : Colors.grey.shade200,
                boxShadow: [
                  BoxShadow(
                    color: isDarkMode
                        ? Colors.black.withOpacity(0.3)
                        : Colors.grey.withOpacity(0.5),
                    spreadRadius: 2,
                    blurRadius: 7,
                    offset: const Offset(0, 3), // changes position of shadow
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    color: isDarkMode
                        ? AppColors.darkPrimary
                        : AppColors.primary,
                    size: 16,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    context.tr(AppStrings
                        .youMustVerifyYourEmailAddressToEnjoyAllFeatures),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isDarkMode
                          ? AppColors.darkPrimary
                          : AppColors.primary,
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward,
                    size: 18,
                    color: isDarkMode
                        ? AppColors.darkPrimary
                        : AppColors.primary,
                  ),
                ],
              ),
            ),
            Positioned(
              right: 0,
              bottom: 1,
              child: IconButton(tooltip: MaterialLocalizations.of(context).closeButtonTooltip, 
                onPressed: () {
                  context.read<HomeCubit>().setVerifyBanner();
                },
                icon: Icon(
                  Icons.cancel,
                  size: 20,
                  color: AppColors.brand(context),
                ),
              ),
            ),
          ],
        ),
      );
    }
    if ((isSyndicateCardRequired == 'Required' ||
        isSyndicateCardRequired == 'Pending') &&
        homeData.userType == 'medical_statistics') {
      return GestureDetector(
        onTap: () {
          if (isSyndicateCardRequired == 'Required') {
            context.read<HomeCubit>().uploadSyndicateCard();
          }
        },
        child: Stack(
          children: [
            Container(
              width: double.infinity,
              height: 50,
              alignment: Alignment.center,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isDarkMode ? AppColors.darkCardBG : Colors.grey.shade200,
                boxShadow: [
                  BoxShadow(
                    color: isDarkMode
                        ? Colors.black.withOpacity(0.3)
                        : Colors.grey.withOpacity(0.5),
                    spreadRadius: 2,
                    blurRadius: 7,
                    offset: const Offset(0, 3), // changes position of shadow
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    color: isDarkMode
                        ? AppColors.darkPrimary
                        : AppColors.primary,
                    size: 16,
                  ),
                  const SizedBox(width: 2),
                  Text(
                    isSyndicateCardRequired == 'Required'
                        ? context.tr(AppStrings
                            .toAddPatientsYouMustVerifyYourSyndicateCard)
                        : context.tr(AppStrings
                            .theSyndicateCardIsBeingProcessedForVerification),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: isDarkMode
                          ? AppColors.darkPrimary
                          : AppColors.primary,
                    ),
                  ),
                  isSyndicateCardRequired == 'Required'
                      ? BlocConsumer<HomeCubit, HomeState>(
                          listener: (context, state) {
                            state.maybeWhen(
                              orElse: () {},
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
                                if (message.isNotEmpty) {
                                  customSnackBar(
                                      context: context, message: message);
                                }
                              },
                            );
                          },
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
                                if (isUploadingSyndicateCard) {
                                  return Row(
                                    children: [
                                      SizedBox(
                                        width: 3.w,
                                      ),
                                      const SizedBox(
                                        height: 10,
                                        width: 10,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    ],
                                  );
                                }
                                return Icon(
                                  Icons.arrow_forward,
                                  size: 18,
                                  color: isDarkMode
                                      ? AppColors.darkPrimary
                                      : AppColors.primary,
                                );
                              },
                            );
                          },
                        )
                      : const SizedBox.shrink(),
                ],
              ),
            ),
            Positioned(
              right: 0,
              bottom: 1,
              child: IconButton(tooltip: MaterialLocalizations.of(context).closeButtonTooltip, 
                onPressed: () {
                  context.read<HomeCubit>().setVerifyBanner();
                },
                icon: Icon(
                  Icons.cancel,
                  size: 20,
                  color: AppColors.brand(context),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
