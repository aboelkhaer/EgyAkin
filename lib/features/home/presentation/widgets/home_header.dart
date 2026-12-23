import 'package:egy_akin/features/email_verification/presentation/widgets/verify_email_dialog.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';
import 'package:egy_akin/app/shared/functions/blocked_dialog.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/app/shared/widgets/local_profile_avatar_image.dart';
import 'package:intl/intl.dart';

import '../../../../exports.dart';

class HomeHeader extends StatefulWidget {
  const HomeHeader({
    super.key,
    required this.cubit,
  });

  final HomeCubit cubit;

  @override
  State<HomeHeader> createState() => _HomeHeaderState();
}

class _HomeHeaderState extends State<HomeHeader> {
  static const double _hideGreetingOffset = 20;
  bool _showGreeting = true;

  @override
  void initState() {
    super.initState();
    widget.cubit.homeTabScrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _onScroll();
    });
  }

  @override
  void dispose() {
    widget.cubit.homeTabScrollController.removeListener(_onScroll);
    super.dispose();
  }

  void _onScroll() {
    final controller = widget.cubit.homeTabScrollController;
    if (!controller.hasClients || controller.positions.length != 1) return;

    final shouldShow = controller.offset <= _hideGreetingOffset;
    if (shouldShow != _showGreeting) {
      setState(() => _showGreeting = shouldShow);
    }
  }

  String _greeting(BuildContext context) {
    final hour = DateTime.now().hour;
    if (hour < 12) return context.tr(AppStrings.goodMorning);
    if (hour < 17) return context.tr(AppStrings.goodAfternoon);
    return context.tr(AppStrings.goodEvening);
  }

  String _dateLabel(BuildContext context) {
    final localeCode = context.currentLocale?.languageCode ?? 'en';
    // The app writes numbers in Latin digits, in Arabic too.
    final format = DateFormat('EEE, MMM d', localeCode)
      ..useNativeDigits = false;
    return format.format(DateTime.now());
  }

  String _initials() {
    final first = widget.cubit.currentDoctorModel.firstName;
    final last = widget.cubit.currentDoctorModel.lastName;
    final a = (first != null && first.isNotEmpty) ? first[0] : '';
    final b = (last != null && last.isNotEmpty) ? last[0] : '';
    return ('$a$b').toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocalizationBloc, LocalizationState>(
      builder: (context, _) {
        return BlocBuilder<ThemeBloc, ThemeState>(
          builder: (context, themeState) {
            final isDark = themeState is ThemeLoaded && themeState.isDarkMode;
            final primary = HomeLook.of(context).primary;

            return Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      widget.cubit.jumpToProfileTab();
                    },
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        _buildAvatar(isDark, primary),
                        SizedBox(width: 10.w),
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ClipRect(
                                child: AnimatedSize(
                                  duration: const Duration(milliseconds: 220),
                                  curve: Curves.easeInOut,
                                  alignment: AlignmentDirectional.topStart,
                                  child: AnimatedOpacity(
                                    duration: const Duration(milliseconds: 180),
                                    opacity: _showGreeting ? 1 : 0,
                                    child: _showGreeting
                                        ? Padding(
                                            padding:
                                                EdgeInsets.only(bottom: 2.h),
                                            child: Text(
                                              '${_greeting(context)} ${_dateLabel(context)}',
                                              style: TextStyle(
                                                fontSize: 10.sp,
                                                color: HomeLook.of(context)
                                                    .subtitle,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          )
                                        : const SizedBox(
                                            width: double.infinity,
                                            height: 0,
                                          ),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      widget.cubit.currentDoctorModel
                                                  .firstName ==
                                              null
                                          ? ''
                                          : doctorName(
                                              firstName: widget
                                                      .cubit
                                                      .currentDoctorModel
                                                      .firstName ??
                                                  '',
                                              lastName: widget
                                                      .cubit
                                                      .currentDoctorModel
                                                      .lastName ??
                                                  '',
                                              role: widget.cubit.homeDataModel
                                                  .isSyndicateCardRequired
                                                  .toString(),
                                            ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color:
                                            HomeLook.of(context).title,
                                        fontSize: 13.sp,
                                      ),
                                    ),
                                  ),
                                  BlocBuilder<HomeCubit, HomeState>(
                                    builder: (context, state) {
                                      final isVerified = state.maybeWhen(
                                        loaded: (homeData,
                                                _,
                                                __,
                                                ___,
                                                ____,
                                                _____,
                                                ______,
                                                _______,
                                                ________,
                                                __________) =>
                                            homeData.isSyndicateCardRequired ==
                                            'Verified',
                                        orElse: () =>
                                            widget.cubit
                                                .isSyndicateCardRequired ==
                                            'Verified',
                                      );
                                      return isVerified
                                          ? const VerificationIcon(
                                              duration: 300,
                                              isSmaller: true,
                                            )
                                          : const SizedBox.shrink();
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _NotificationBell(
                  isDark: isDark,
                  hasUnread: widget.cubit.isUnreadNotification ||
                      (int.tryParse(
                                widget.cubit.homeDataModel.unreadCount ?? '0',
                              ) ??
                              0) >
                          0,
                  onTap: () => HomeActions.openNotifications(widget.cubit),
                ),
                SizedBox(width: 8.w),
                _AddButton(
                  cubit: widget.cubit,
                  isDark: isDark,
                  primary: primary,
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildAvatar(bool isDark, Color primary) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            final image = widget.cubit.currentDoctorModel.image;
            final userId = widget.cubit.currentDoctorModel.id;
            return CircleAvatar(
              radius: 18.r,
              backgroundColor: HomeLook.of(context).soft(primary.withOpacity(0.15)),
              child: ClipOval(
                child: LocalProfileAvatarImage(
                  imageUrl: image,
                  userId: userId,
                  width: 36.w,
                  height: 36.h,
                  fallback: Center(
                    child: Text(
                      _initials().isEmpty ? 'DR' : _initials(),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 11.sp,
                        color: primary,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
        PositionedDirectional(
          end: 0,
          bottom: 0,
          child: Container(
            width: 10.r,
            height: 10.r,
            decoration: BoxDecoration(
              color: HomeLook.of(context).online,
              shape: BoxShape.circle,
              border: Border.all(
                color: HomeLook.of(context).nl?.background ??
                    (isDark ? AppColors.darkScaffoldBG : Colors.white),
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NotificationBell extends StatelessWidget {
  final bool isDark;
  final bool hasUnread;
  final VoidCallback onTap;

  const _NotificationBell({
    required this.isDark,
    required this.hasUnread,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (previous, current) {
        String? unreadOf(HomeState state) => state.maybeWhen(
              loaded: (homeData, _, __, ___, ____, _____, ______, _______,
                      ________, _________) =>
                  homeData.unreadCount,
              orElse: () => null,
            );
        return unreadOf(previous) != unreadOf(current);
      },
      builder: (context, state) {
        final unreadFromState = state.maybeWhen(
          orElse: () => null,
          loaded: (homeData, _, __, ___, ____, _____, ______, _______, ________,
                  _________) =>
              homeData.unreadCount,
        );
        final showBadge = unreadFromState != null
            ? (int.tryParse(unreadFromState) ?? 0) > 0
            : hasUnread;

        return Semantics(
          button: true,
          label: context.tr('Notifications'),
          child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 34.r,
            height: 34.r,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: HomeLook.of(context).surfaceBg,
              border: Border.all(color: HomeLook.of(context).border),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Center(
                  child: Icon(
                    Icons.notifications_none_rounded,
                    size: 18.sp,
                    color: HomeLook.of(context).title,
                  ),
                ),
                if (showBadge)
                  PositionedDirectional(
                    end: 7,
                    top: 7,
                    child: Container(
                      width: 7.r,
                      height: 7.r,
                      decoration: BoxDecoration(
                        color: HomeLook.of(context).danger,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        );
      },
    );
  }
}

class _AddButton extends StatelessWidget {
  final HomeCubit cubit;
  final bool isDark;
  final Color primary;

  const _AddButton({
    required this.cubit,
    required this.isDark,
    required this.primary,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        return state.maybeWhen(
          orElse: () => _circleButton(context, onTap: null),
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
              context,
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

  Widget _circleButton(BuildContext context, {required VoidCallback? onTap}) {
    // New look: the solid primary button.
    final nl = HomeLook.of(context).nl;
    final fill = nl?.primary ??
        (isDark ? const Color(0xFF463E42) : const Color(0xFF41131F));
    final border = nl?.primary ??
        (isDark ? const Color(0xFFD2566A) : const Color(0xFFD2566A));
    final iconColor = nl?.onPrimary ??
        (isDark ? const Color(0xFFFFB3BD) : const Color(0xFFEFE9DE));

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
          gradient: nl?.primaryGradient,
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

    // Verified syndicate → Add patient (with email / block guards)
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

    // Not verified → Create post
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
