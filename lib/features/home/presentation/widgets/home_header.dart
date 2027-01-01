import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_look.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';
import 'package:egy_akin/app/shared/widgets/local_profile_avatar_image.dart';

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
    return context.nlDates('EEE, d MMM').format(DateTime.now());
  }

  String _initials() {
    return doctorInitials(widget.cubit.currentDoctorModel, fallback: '');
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
                                              '${_greeting(context)} · ${_dateLabel(context)}',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 11.5,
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
                                        fontSize: 16,
                                        letterSpacing: -.2,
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
            final look = HomeLook.of(context);
            return Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: look.nl?.primaryGradient,
                color: primary,
              ),
              child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(shape: BoxShape.circle, color: look.header),
              child: CircleAvatar(
              radius: 19,
              backgroundColor: look.soft(primary.withValues(alpha: 0.15)),
              child: ClipOval(
                child: LocalProfileAvatarImage(
                  imageUrl: image,
                  userId: userId,
                  width: 38,
                  height: 38,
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

        final look = HomeLook.of(context);
        final c = look.nl ?? context.nl;
        return Semantics(
          button: true,
          label: context.tr('Notifications'),
          child: HomePress(
            scale: .9,
            child: GestureDetector(
              onTap: onTap,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: c.surface,
                  border: Border.all(color: c.hairline),
                  boxShadow: homeShadow(c),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      size: 21,
                      color: c.text,
                    ),
                    if (showBadge)
                      PositionedDirectional(
                        end: 10,
                        top: 10,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: c.accent,
                            shape: BoxShape.circle,
                            border: Border.all(color: c.surface, width: 1.5),
                          ),
                        ),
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
              onTap: () => HomeActions.openAdd(
                context: context,
                homeCubit: cubit,
                currentDoctorModel: currentDoctorModel,
                homeData: homeData,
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
        (isDark ? const Color(0xFFFFB3BD) : const Color(0xFFE9EBF0));

    return Semantics(
      button: true,
      label: context.tr('Add patient'),
      child: HomePress(
        enabled: onTap != null,
        scale: .9,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: fill,
              gradient: nl?.primaryGradient,
              border: nl == null ? Border.all(color: border, width: 1.2) : null,
              boxShadow: nl == null ? null : homeShadow(nl, tint: nl.primary),
            ),
            child: Icon(Icons.add_rounded, color: iconColor, size: 24),
          ),
        ),
      ),
    );
  }
}
