import 'package:egy_akin/features/home/presentation/widgets/start/syndicate_card_sheet.dart';
import 'package:egy_akin/app/shared/functions/signed_in_account.dart';
import 'package:egy_akin/app/shared/widgets/ask_first.dart';
import 'package:egy_akin/features/doctor_info_view/presentation/widgets/desktop/desktop_achievements.dart';
import 'package:egy_akin/features/score_history/presentation/widgets/desktop/desktop_score_history.dart';

import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_dashboard_shared.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_email_verification_banner.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_syndicate_card_banner.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';
import 'package:egy_akin/features/more/presentation/pages/more_screen.dart';
import 'package:egy_akin/features/profile/presentation/widgets/desktop/desktop_profile_tabs.dart';
import 'package:egy_akin/features/profile/presentation/widgets/desktop/desktop_profile_view.dart';
import 'package:egy_akin/features/profile/presentation/widgets/phone_profile_parts.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_motion.dart';
import 'package:egy_akin/features/saved_posts/presentation/cubit/saved_posts_state.dart';
import 'package:egy_akin/app/theme/new_look/new_look_theme.dart';
import 'package:egy_akin/features/v4_account/presentation/doctor_tools_page.dart';
import 'package:egy_akin/features/v4_account/presentation/profile_photo_sheet.dart';
import 'package:egy_akin/features/v4_doctor_profile/data/doctor_profile_api.dart';
import 'package:egy_akin/features/v4_doctor_profile/presentation/widgets/my_profile_card.dart';
import 'package:egy_akin/features/v4_invites/data/my_invite_store.dart';
import 'package:egy_akin/features/v4_invites/presentation/invite_colleague_card.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';

import '../../../../exports.dart';

/// Redesigned Profile tab body matching the home dashboard mockups.
class ProfileTabContent extends StatelessWidget {
  final ProfileCubit cubit;
  final String isSyndicateCardRequired;
  final bool accountVerification;
  final String currentDoctorRole;
  final int currentDoctorPoints;
  final HomeModelResponse homeDataModel;
  final DoctorModel currentDoctorModel;
  final bool isDark;

  const ProfileTabContent({
    super.key,
    required this.cubit,
    required this.isSyndicateCardRequired,
    required this.accountVerification,
    required this.currentDoctorRole,
    required this.currentDoctorPoints,
    required this.homeDataModel,
    required this.currentDoctorModel,
    required this.isDark,
  });

  String get _initials => doctorInitials(currentDoctorModel);

  String get _displayName => doctorName(
        firstName: currentDoctorModel.firstName ?? '',
        lastName: currentDoctorModel.lastName ?? '',
        role: isSyndicateCardRequired,
      );

  String get _specialtyLine {
    final specialty =
        capitalizeFirstText(currentDoctorModel.specialty ?? '') ?? '';
    final place = currentDoctorModel.workingplace?.trim();
    if (specialty.isEmpty && (place == null || place.isEmpty)) {
      return '';
    }
    if (place == null || place.isEmpty) return specialty;
    if (specialty.isEmpty) return place;
    return '$specialty · $place';
  }

  bool get _isVerified => isVerifiedUser(isSyndicateCardRequired);

  @override
  Widget build(BuildContext context) {
    final scaffold = HomeDashboardColors.scaffold(isDark);

    return ColoredBox(
      color: scaffold,
      child: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          state.maybeWhen(
            orElse: () {},
            error: (message) {
              customSnackBar(message: message, context: context);
            },
            loaded: (doctorModel, isLoadedImage) {
              if (isLoadedImage) {
                context.read<HomeCubit>().getDoctorDataFromLocal();
              }
            },
            signOutLoaded: () {
              // Clear the whole stack (home + profile/settings routes).
              // pushReplacement leaves /home underneath and the desktop
              // sidebar stays visible on Sign in.
              Navigator.of(context, rootNavigator: true)
                  .pushNamedAndRemoveUntil(
                AppRoutes.signIn,
                (route) => false,
              );
            },
          );
        },
        builder: (context, state) {
          final signingOut = state.maybeWhen(
            signOutLoading: () => true,
            orElse: () => false,
          );
          final isCameraBusy = cubit.isCameraBusy;
          final doctorFromCubit = state.maybeWhen(
            loaded: (doctor, _) => doctor,
            orElse: () => cubit.currentDoctor.id != null
                ? cubit.currentDoctor
                : currentDoctorModel,
          );
          final homeCubit = context.watch<HomeCubit>();
          // Prefer HomeCubit models — updated immediately on role change.
          final effectiveHome = homeCubit.homeDataModel.userType != null &&
                  homeCubit.homeDataModel.userType!.isNotEmpty
              ? homeCubit.homeDataModel
              : homeDataModel;
          final effectiveDoctor =
              homeCubit.currentDoctorModel.userType != null &&
                      homeCubit.currentDoctorModel.userType!.isNotEmpty
                  ? homeCubit.currentDoctorModel
                  : doctorFromCubit;
          final imageUrl = doctorFromCubit.image ?? currentDoctorModel.image;
          final emailVerified = isDoctorEmailVerified(
            doctor: effectiveDoctor,
            homeData: effectiveHome,
          );
          final bothVerified = _isVerified && emailVerified;
          final isResearchUser = isResearchMember(
            effectiveHome,
            doctor: effectiveDoctor,
          );

          if (context.isDesktopLayout) {
            return _buildDesktop(
              context,
              homeCubit: homeCubit,
              home: effectiveHome,
              doctor: effectiveDoctor,
              doctorFromCubit: doctorFromCubit,
              imageUrl: imageUrl,
              emailVerified: emailVerified,
              isResearchUser: isResearchUser,
              signingOut: signingOut,
            );
          }

          final wide = context.isWideWindow;
          final outer = context;
          Widget section(int order, Widget child, {double top = 14}) =>
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, top, 16, 0),
                  child: HomeReveal(order: order, child: child),
                ),
              );
          final professional = _professionalProfile(
            const EdgeInsets.fromLTRB(16, 14, 16, 0),
            featured: true,
          );
          return NewLookTheme(
            isDark: isDark,
            child: HomeMotion(
              shown: true,
              child: CenteredScrollPadding(
                maxWidth: ContentWidth.reading,
                builder: (context, gutter) => CustomScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.symmetric(horizontal: gutter),
                      sliver: SliverMainAxisGroup(
                        slivers: [
                          SliverToBoxAdapter(
                            child: HomeReveal(
                              order: 0,
                              child: PhoneProfileHeader(
                                isDark: isDark,
                                initials: _initials,
                                imageUrl: imageUrl,
                                userId:
                                    doctorFromCubit.id ?? currentDoctorModel.id,
                                imageRevision: cubit.imageRevision,
                                displayName: _displayName,
                                specialtyLine: _specialtyLine,
                                isVerified: _isVerified,
                                accountConfirmed: bothVerified,
                                isCameraBusy: isCameraBusy,
                                onAvatarTap: () => _openDoctorInfo(),
                                onCameraTap: isCameraBusy
                                    ? null
                                    : () => changeMyPhoto(outer, cubit),
                                stats: [
                                  if (isResearchUser) ...[
                                    PhoneProfileStat(
                                      icon: Icons.people_alt_rounded,
                                      value: homeCubit.myPatientsCount,
                                      label: context.tr(AppStrings.patients),
                                      onTap: () => _openPatients(outer),
                                    ),
                                    PhoneProfileStat(
                                      icon: Icons.workspace_premium_rounded,
                                      warm: true,
                                      value: homeCubit.doctorScore ??
                                          currentDoctorPoints.toString(),
                                      label: context.tr(AppStrings.score),
                                      onTap: () => _openScore(outer),
                                    ),
                                  ],
                                  PhoneProfileStat(
                                    icon: Icons.bookmark_rounded,
                                    value: effectiveHome.savedPosts ?? '0',
                                    label: context.tr(AppStrings.savedPosts),
                                    onTap: () => _openSavedPosts(outer),
                                  ),
                                  PhoneProfileStat(
                                    icon: Icons.article_rounded,
                                    value: effectiveHome.postsCount ?? '0',
                                    label: context.tr(AppStrings.allPosts),
                                    onTap: () => _openAllPosts(outer),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (!bothVerified)
                            section(
                              1,
                              _emailNotice(
                                outer,
                                effectiveDoctor,
                                doctorFromCubit,
                                emailVerified,
                              ),
                            ),
                          if (needsSyndicateCardVerification(
                            doctor: effectiveDoctor,
                            homeData: effectiveHome,
                          ))
                            section(1, _syndicateNotice(effectiveHome),
                                top: 10),
                          if (professional != null)
                            SliverToBoxAdapter(
                              child: HomeReveal(order: 2, child: professional),
                            ),
                          section(
                            3,
                            PhoneProfileMenu(
                              items: [
                                for (final item in _menuItems(
                                  outer,
                                  showResearchFeatures: isResearchUser,
                                  homeData: effectiveHome,
                                  doctor: effectiveDoctor,
                                ))
                                  PhoneProfileLink(
                                    icon: item.icon,
                                    title: item.title,
                                    subtitle: item.subtitle,
                                    onTap: item.onTap,
                                  ),
                              ],
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: Padding(
                              // Phones clear the floating bottom nav.
                              padding: EdgeInsets.fromLTRB(
                                  16, 14, 16, wide ? 24.h : 100.h),
                              child: HomeReveal(
                                order: 4,
                                child: PhoneProfileSignOut(
                                  loading: signingOut,
                                  onTap: signingOut
                                      ? null
                                      : () => _signOut(outer, cubit),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  static Future<void> _signOut(BuildContext context, ProfileCubit cubit) async {
    if (await askToSignOut(context) && !cubit.isClosed) await cubit.signOut();
  }

  /// Desktop layout (≥ 900px): same data and flows as the phone page.
  Widget _buildDesktop(
    BuildContext context, {
    required HomeCubit homeCubit,
    required HomeModelResponse home,
    required DoctorModel doctor,
    required DoctorModel doctorFromCubit,
    required String? imageUrl,
    required bool emailVerified,
    required bool isResearchUser,
    required bool signingOut,
  }) {
    final doctorId = (doctorFromCubit.id ?? currentDoctorModel.id).toString();
    final stats = <DesktopProfileStat>[
      if (isResearchUser) ...[
        DesktopProfileStat(
          value: homeCubit.myPatientsCount,
          label: context.tr(AppStrings.patients),
          onTap: () => _openPatients(context),
        ),
        DesktopProfileStat(
          value: home.markedPatientsCount ?? '0',
          label: context.tr(AppStrings.markedPatients),
          onTap: () => HomeActions.openMarkedPatients(
            currentDoctorModel: doctor,
            homeDataModel: home,
          ),
        ),
        DesktopProfileStat(
          value: homeCubit.doctorScore ?? currentDoctorPoints.toString(),
          label: context.tr(AppStrings.score),
          onTap: () => _openScore(context),
        ),
      ],
      DesktopProfileStat(
        value: home.postsCount ?? '0',
        label: context.tr(AppStrings.posts),
        onTap: () => _openAllPosts(context),
      ),
      DesktopProfileStat(
        value: home.savedPosts ?? '0',
        label: context.tr(AppStrings.savedPosts),
        onTap: () => _openSavedPosts(context),
      ),
    ];
    final menu = [
      for (final item in _menuItems(
        context,
        showResearchFeatures: isResearchUser,
        homeData: home,
        doctor: doctor,
      ))
        DesktopProfileMenuItem(
          icon: item.icon,
          title: item.title,
          subtitle: item.subtitle,
          onTap: item.onTap,
        ),
    ];
    final allPostsCubit = sl<AllDoctorPostsCubit>();
    final savedCubit = resolveSavedPostsCubit();
    final tabs = <DesktopProfileTab>[
      if (isResearchUser)
        DesktopProfileTab(
          label: context.tr(AppStrings.patients),
          builder: (_) => DesktopProfilePatientsTab(
            doctorId: doctorId,
            onSeeAll: () => _openPatients(context),
            onPatientTap: (patient) {
              navigatorKey.currentState?.pushNamed(
                AppRoutes.patientSections,
                arguments: AppRoutesArgs.patientSectionsRouteArguments(
                  patientId: patient.id.toString(),
                  currentDoctorRole: currentDoctorRole,
                  currentDoctorPoints: currentDoctorPoints,
                  currentDoctorModel: doctor,
                  homeDataModel: home,
                  isAllDataOpen: false,
                ),
              );
            },
          ),
        ),
      DesktopProfileTab(
        label: context.tr(AppStrings.posts),
        builder: (_) => DesktopProfileLoadOnce(
          onInit: () => allPostsCubit.getAllDoctorPosts(doctorId),
          child: BlocBuilder<AllDoctorPostsCubit, AllDoctorPostsState>(
            bloc: allPostsCubit,
            builder: (context, state) => DesktopProfilePostsTab(
              posts: state.maybeWhen(
                loaded: (response, _, __, ___, ____, _____, ______) =>
                    response.data?.data ?? const [],
                orElse: () => null,
              ),
              isLoading: state.maybeWhen(
                error: (_) => false,
                orElse: () => true,
              ),
              emptyMessage: context.tr(AppStrings.noPostsYet),
              seeAllLabel: context.tr(AppStrings.seeAllPosts),
              onSeeAll: () => _openAllPosts(context),
              onPostTap: (post) => _openPost(
                post,
                ShowPostFromEnum.allDoctorPosts,
                home,
              ),
            ),
          ),
        ),
      ),
      DesktopProfileTab(
        label: context.tr(AppStrings.saved),
        builder: (_) => DesktopProfileLoadOnce(
          onInit: () => savedCubit.ensureSavedPostsLoaded(doctorId),
          child: BlocBuilder<SavedPostsCubit, SavedPostsState>(
            bloc: savedCubit,
            builder: (context, state) => DesktopProfilePostsTab(
              posts: state.maybeWhen(
                loaded: (response, _, __, ___, ____, _____, ______) =>
                    response.data?.data ?? const [],
                orElse: () => null,
              ),
              isLoading: state.maybeWhen(
                error: (_) => false,
                orElse: () => true,
              ),
              emptyMessage: context.tr(AppStrings.noSavedPostsYet),
              seeAllLabel: context.tr(AppStrings.savedPosts),
              onSeeAll: () => _openSavedPosts(context),
              onPostTap: (post) => _openPost(
                post,
                ShowPostFromEnum.savedPosts,
                home,
              ),
            ),
          ),
        ),
      ),
    ];

    final needsSyndicate = needsSyndicateCardVerification(
      doctor: doctor,
      homeData: home,
    );
    return DesktopProfileView(
      displayName: _displayName,
      specialtyLine: _specialtyLine,
      initials: _initials,
      imageUrl: imageUrl,
      userId: doctorFromCubit.id ?? currentDoctorModel.id,
      imageRevision: cubit.imageRevision,
      isVerified: _isVerified,
      isCameraBusy: cubit.isCameraBusy,
      onAvatarTap: _openDoctorInfo,
      onChangePhoto: cubit.isCameraBusy
          ? null
          : () => changeMyPhoto(context, cubit),
      onEditProfile: () =>
          navigatorKey.currentState?.pushNamed(AppRoutes.doctorProfile),
      stats: stats,
      menu: menu,
      onSignOut: () => _signOut(context, cubit),
      signingOut: signingOut,
      tabs: tabs,
      notices: [
        if (!emailVerified)
          _emailNotice(context, doctor, doctorFromCubit, emailVerified),
        if (needsSyndicate) _syndicateNotice(home),
      ],
      professionalProfile: _professionalProfile(
        const EdgeInsets.only(top: AppSpace.md),
      ),
    );
  }

  void _openPost(
    PostCommunityModel post,
    ShowPostFromEnum from,
    HomeModelResponse home,
  ) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.showSingleFeed,
      arguments: AppRoutesArgs.showSingleFeedRouteArgs(
        homeDataModel: home,
        currentDoctorModel: currentDoctorModel,
        feed: post,
        isComeFromNotification: false,
        feedId: post.id.toString(),
        showPostFrom: from.name,
      ),
    );
  }

  /// Bottom sheet on phones, side panel on desktop.
  void _showSheetOrPanel(
    BuildContext context, {
    required WidgetBuilder builder,
    required double heightFactor,
  }) {
    if (context.isDesktopLayout) {
      showAppSidePanel<void>(context: context, width: 480, builder: builder);
      return;
    }
    showCustomBottomSheet(
      context: context,
      heightFactor: heightFactor,
      builder: builder,
    );
  }

  Widget _emailNotice(
    BuildContext context,
    DoctorModel effectiveDoctor,
    DoctorModel doctorFromCubit,
    bool emailVerified,
  ) {
    return ProfileEmailVerificationStatus(
      isDark: isDark,
      isVerified: emailVerified,
      email: effectiveDoctor.email ??
          doctorFromCubit.email ??
          currentDoctorModel.email,
      onTap: () {
        navigatorKey.currentState?.pushNamed(
          AppRoutes.emailVerification,
          arguments: AppRoutesArgs.emailVerificationRouteArgs(
            currentDoctorModel: effectiveDoctor,
          ),
        );
      },
    );
  }

  Widget _syndicateNotice(HomeModelResponse effectiveHome) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, homeState) {
        final isUploading = homeState.maybeWhen(
          loaded: (
            _,
            __,
            ___,
            ____,
            isUploadingSyndicateCard,
            _____,
            ______,
            _______,
            ________,
            _________,
          ) =>
              isUploadingSyndicateCard,
          orElse: () => false,
        );
        return ProfileSyndicateCardStatus(
          isDark: isDark,
          // From the cubit: the page keeps the copy it was opened with.
          isPending: isSyndicateCardPending(
            context.read<HomeCubit>().homeDataModel,
          ),
          refusal: context
              .read<HomeCubit>()
              .homeDataModel
              .syndicateCardRejectionReason,
          isUploading: isUploading,
          onTap: () => showSyndicateCardSheet(from: context),
        );
      },
    );
  }

  List<_MenuItemData> _menuItems(
    BuildContext context, {
    required bool showResearchFeatures,
    required HomeModelResponse homeData,
    required DoctorModel doctor,
  }) {
    final items = <_MenuItemData>[
      _MenuItemData(
        icon: Icons.person_outline_rounded,
        iconBg: const Color(0xFFD2566A),
        title: context.tr(AppStrings.account),
        subtitle: context.tr(AppStrings.manageYourPersonalInfo),
        onTap: () {
          navigatorKey.currentState?.pushNamed(AppRoutes.doctorProfile);
        },
      ),
      if (PatientApiSwitch.useV4 && !signedInIsCommunityOnly())
        _MenuItemData(
          icon: Icons.apartment_rounded,
          iconBg: const Color(0xFFD2566A),
          title: context.tr('Center, templates and research'),
          subtitle: context.tr('Also your certificate and AI credits'),
          onTap: DoctorToolsPage.open,
        ),
    ];

    if (showResearchFeatures &&
        PermissionHelper.canPermission(
            AppPermissions.viewConsultationInHomeProfile)) {
      items.add(
        _MenuItemData(
          icon: Icons.chat_bubble_outline_rounded,
          iconBg: const Color(0xFFD2566A),
          title: context.tr(AppStrings.consultation),
          subtitle: context.tr(AppStrings.initateOrViewConsultations),
          onTap: () {
            HomeActions.openConsultations(
              homeDataModel: homeData,
              currentDoctorModel: doctor,
            );
          },
        ),
      );
    }

    if (showResearchFeatures &&
        PermissionHelper.canPermission(
            AppPermissions.viewAchievementsInHomeProfile)) {
      items.add(
        _MenuItemData(
          icon: Icons.emoji_events_outlined,
          iconBg: const Color(0xFFD2566A),
          title: context.tr(AppStrings.achievements),
          subtitle: context.tr(AppStrings.exploreYourAccomplishments),
          onTap: () {
            if (context.isDesktopLayout) {
              openDesktopAchievements(doctorId: doctor.id.toString());
              return;
            }
            _showSheetOrPanel(
              context,
              heightFactor: 0.78,
              builder: (context) {
                return BlocProvider(
                  create: (context) =>
                      DoctorInfoViewCubit(sl(), sl(), sl(), sl(), sl(), sl()),
                  child: AchievementsTab(
                    isProfileFeature: true,
                    currentDoctorId: doctor.id.toString(),
                  ),
                );
              },
            );
          },
        ),
      );
    }

    items.add(
      _MenuItemData(
        icon: Icons.tune_rounded,
        iconBg: const Color(0xFFD2566A),
        title: context.tr(AppStrings.settingsAndMore),
        // A community account has no Analytics.
        subtitle: context.tr(signedInIsCommunityOnly()
            ? AppStrings.settingsAndMoreCommunitySubtitle
            : AppStrings.settingsAndMoreSubtitle),
        onTap: () {
          // Pushed routes sit under the root navigator, so they do not
          // inherit Profile/Home providers — pass HomeCubit explicitly.
          final homeCubit = context.read<HomeCubit>();
          Navigator.of(context).push(
            MaterialPageRoute(
              settings: const RouteSettings(name: AppRoutes.more),
              builder: (_) => MultiBlocProvider(
                providers: [
                  BlocProvider.value(value: homeCubit),
                  BlocProvider(create: (_) => sl<MoreCubit>()),
                ],
                child: MoreScreen(
                  currentDoctorModel: doctor,
                  accountVerification: accountVerification,
                  homeDataModel: homeData,
                ),
              ),
            ),
          );
        },
      ),
    );

    return items;
  }

  /// The professional profile's card and my invite link; null where the server is on API v3.
  Widget? _professionalProfile(EdgeInsetsGeometry padding,
      {bool featured = false}) {
    if (!PatientApiSwitch.useV4 || !sl.isRegistered<DoctorProfileApi>()) {
      return null;
    }
    return NewLookTheme(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          MyProfileCard(
            api: sl<DoctorProfileApi>(),
            padding: padding,
            photoRevision: cubit.imageRevision,
            featured: featured,
            onOpen: () async {
              await _openDoctorInfo();
              // The photo can be changed there.
              if (!cubit.isClosed) await cubit.getDoctorDataFromLocal();
            },
          ),
          if (sl.isRegistered<MyInviteStore>())
            InviteColleagueCard(
              store: sl<MyInviteStore>(),
              padding: padding,
              featured: featured,
            ),
        ],
      ),
    );
  }

  Future<void> _openDoctorInfo() async {
    await navigatorKey.currentState?.pushNamed(
      AppRoutes.doctorInfoView,
      arguments: AppRoutesArgs.doctorInfoViewRouteArgs(
        doctorId: cubit.currentDoctor.id.toString(),
        currentDoctorModel: cubit.currentDoctor,
        isSyndicateCardRequired:
            homeDataModel.isSyndicateCardRequired.toString(),
        accountVerification: homeDataModel.verified ?? accountVerification,
        currentDoctorRole: homeDataModel.role.toString(),
        currentDoctorPoints:
            int.tryParse(homeDataModel.scoreValue ?? '') ?? currentDoctorPoints,
        homeDataModel: homeDataModel,
        initialIndex: 0,
        isNavigateToTheButtonOfInformationTab: false,
      ),
    );
  }

  void _openPatients(BuildContext context) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.profilePatients,
      arguments: AppRoutesArgs.profilePatientsRouteArgs(
        doctorId: cubit.currentDoctor.id.toString(),
        currentDoctorModel: cubit.currentDoctor,
        accountVerification: accountVerification,
        currentDoctorPoints: currentDoctorPoints,
        isSyndicateCardRequired: isSyndicateCardRequired,
        doctorFirstName: cubit.currentDoctor.firstName.toString(),
        currentDoctorRole: currentDoctorRole,
        homeDataModel: homeDataModel,
      ),
    );
  }

  void _openScore(BuildContext context) {
    if (context.isDesktopLayout) {
      showDesktopScoreHistory(
        context: context,
        doctorId: cubit.currentDoctor.id.toString(),
      );
      return;
    }
    _showSheetOrPanel(
      context,
      heightFactor: 0.72,
      builder: (context) {
        return BlocProvider(
          create: (context) => ScoreHistoryCubit(sl()),
          child: ScoreHistoryScreen(
            doctorId: cubit.currentDoctor.id.toString(),
          ),
        );
      },
    );
  }

  void _openSavedPosts(BuildContext context) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.savedPosts,
      arguments: AppRoutesArgs.savedPostsRouteArgs(
        currentDoctorModel: currentDoctorModel,
        homeDataModel: homeDataModel,
        doctorId: currentDoctorModel.id.toString(),
        doctorName: _displayName,
      ),
    );
  }

  void _openAllPosts(BuildContext context) {
    navigatorKey.currentState?.pushNamed(
      AppRoutes.allDoctorPosts,
      arguments: AppRoutesArgs.allDoctorPostsRouteArgs(
        currentDoctorModel: currentDoctorModel,
        homeDataModel: homeDataModel,
        doctorId: currentDoctorModel.id.toString(),
        doctorName: _displayName,
      ),
    );
  }
}

class _MenuItemData {
  final IconData icon;
  final Color iconBg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuItemData({
    required this.icon,
    required this.iconBg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}
