import '../../../../exports.dart';

class NotificationTabIcon extends StatelessWidget {
  const NotificationTabIcon({super.key});

  @override
  Widget build(BuildContext context) {
    HomeCubit cubit = HomeCubit.get(context);
    return BlocBuilder<HomeCubit, HomeState>(builder: (context, state) {
      return state.maybeWhen(
        orElse: () {
          return Stack(
            alignment: Alignment.center,
            children: [
              const Icon(Icons.notifications),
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
                      return Positioned(
                        left: 0,
                        right: 10.w,
                        top: 2.h,
                        child: homeData.unreadCount == null ||
                                homeData.unreadCount.toString() == '0'
                            ? const SizedBox.shrink()
                            : CircleAvatar(
                                backgroundColor: const Color(0xFFD23A4E),
                                radius: 5.r,
                                child: Text(
                                  homeData.unreadCount == null
                                      ? ''
                                      : homeData.unreadCount.toString(),
                                  style: TextStyle(
                                      fontSize: 7.sp, color: AppColors.white),
                                ),
                              ),
                      );
                    },
                  );
                },
              ),
            ],
          );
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
          return GestureDetector(
            onTap: () {
              if (context.read<HomeCubit>().tabsController.index != 1) {
                context.read<HomeCubit>().tabsController.jumpToTab(1);
                context.read<HomeCubit>().hideHomeHeader(1);
              }

              if (wholeNumber(homeData.unreadCount) > 0) {
                context.read<NotificationCubit>().getAllNotifications();
                Future.delayed(
                  const Duration(milliseconds: 100),
                  () {
                    context.read<HomeCubit>().getHome();
                  },
                );
              }
            },
            onLongPress: () {
              context.read<NotificationCubit>().getAllNotifications();

              Future.delayed(
                const Duration(milliseconds: 300),
                () {
                  context.read<HomeCubit>().getHome();
                },
              );
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                const Icon(Icons.notifications),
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
                        return Positioned(
                          left: 0,
                          right: 10.w,
                          top: 2.h,
                          child: cubit.homeDataModel.unreadCount == null ||
                                  cubit.homeDataModel.unreadCount.toString() ==
                                      '0'
                              ? const SizedBox.shrink()
                              : CircleAvatar(
                                  backgroundColor: const Color(0xFFD23A4E),
                                  radius: 5.r,
                                  child: Text(
                                    cubit.homeDataModel.unreadCount == null
                                        ? ''
                                        : cubit.homeDataModel.unreadCount
                                            .toString(),
                                    style: TextStyle(
                                        fontSize: 7.sp, color: AppColors.white),
                                  ),
                                ),
                        );
                      },
                    );
                  },
                ),
              ],
            ),
          );
        },
      );
    });
  }
}
