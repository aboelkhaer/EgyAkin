import 'package:egy_akin/app/shared/widgets/local_profile_avatar_image.dart';
import 'package:egy_akin/features/home/presentation/widgets/dashboard/home_syndicate_card_banner.dart';
import 'package:egy_akin/app/constants/app_tokens.dart';
import 'package:egy_akin/app/constants/website_links.dart';
import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/shared/widgets/desktop/desktop.dart';
import 'package:egy_akin/app/utilities/open_website.dart';
import 'package:egy_akin/features/home/presentation/widgets/home_actions.dart';
import 'package:egy_akin/features/inbox/data/models/inbox_thread.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_cubit.dart';
import 'package:egy_akin/features/inbox/presentation/cubit/inbox_state.dart';
import 'package:egy_akin/features/v4_patient_api/patient_api_switch.dart';

import '../../exports.dart';

/// Sidebar items. Tab items switch the home tab; the others push a page.
enum DesktopDestination {
  home,
  patients,
  community,
  chats,
  notifications,
  profile,
  gfrCalculator,
  consultations,
  analytics,
  markedPatients,
}

/// The desktop sidebar: New patient, the home tabs with their badges, the
/// Tools pages and the signed-in doctor. Doctors whose user type hides the
/// clinical tabs see Community, Chats, Notifications and Profile only, as on
/// the phone bottom bar.
class DesktopSidebar extends StatelessWidget {
  const DesktopSidebar({super.key});

  static const double width = 248;

  static const Map<String, DesktopDestination> _routeDestinations = {
    AppRoutes.patients: DesktopDestination.patients,
    AppRoutes.currentPatients: DesktopDestination.patients,
    AppRoutes.allPatients: DesktopDestination.patients,
    AppRoutes.patientSections: DesktopDestination.patients,
    AppRoutes.patientSectionDetails: DesktopDestination.patients,
    AppRoutes.outcome: DesktopDestination.patients,
    AppRoutes.comments: DesktopDestination.patients,
    WebAddress.followUpDue: DesktopDestination.patients,
    WebAddress.myRegistries: DesktopDestination.patients,
    '/registry': DesktopDestination.patients,
    WebAddress.findPatient: DesktopDestination.patients,
    WebAddress.caseRequests: DesktopDestination.patients,
    AppRoutes.community: DesktopDestination.community,
    AppRoutes.showSingleFeed: DesktopDestination.community,
    AppRoutes.postDetails: DesktopDestination.community,
    AppRoutes.savedPosts: DesktopDestination.community,
    AppRoutes.allDoctorPosts: DesktopDestination.community,
    AppRoutes.communitySearch: DesktopDestination.community,
    AppRoutes.groupDetailsInCommunity: DesktopDestination.community,
    AppRoutes.allGroupsInCommunity: DesktopDestination.community,
    AppRoutes.createPostInCommunity: DesktopDestination.community,
    AppRoutes.createGroupInCommunity: DesktopDestination.community,
    AppRoutes.inviteMemberToGroupInCommunity: DesktopDestination.community,
    AppRoutes.createPoll: DesktopDestination.community,
    AppRoutes.inbox: DesktopDestination.chats,
    AppRoutes.chatRoom: DesktopDestination.chats,
    AppRoutes.chatInfo: DesktopDestination.chats,
    AppRoutes.chatMediaGallery: DesktopDestination.chats,
    AppRoutes.chatAddMembers: DesktopDestination.chats,
    AppRoutes.chatForward: DesktopDestination.chats,
    AppRoutes.chatSearch: DesktopDestination.chats,
    AppRoutes.inboxMemberSearch: DesktopDestination.chats,
    AppRoutes.inboxGroupCreate: DesktopDestination.chats,
    AppRoutes.inboxArchived: DesktopDestination.chats,
    AppRoutes.inboxGlobalSearch: DesktopDestination.chats,
    AppRoutes.notification: DesktopDestination.notifications,
    AppRoutes.profile: DesktopDestination.profile,
    AppRoutes.more: DesktopDestination.profile,
    AppRoutes.achievements: DesktopDestination.profile,
    AppRoutes.changePassword: DesktopDestination.profile,
    AppRoutes.aboutUs: DesktopDestination.profile,
    AppRoutes.contactUs: DesktopDestination.profile,
    AppRoutes.blockedUsers: DesktopDestination.profile,
    AppRoutes.deleteAccount: DesktopDestination.profile,
    AppRoutes.gfrCalculator: DesktopDestination.gfrCalculator,
    WebAddress.calculators: DesktopDestination.gfrCalculator,
    AppRoutes.consultation: DesktopDestination.consultations,
    AppRoutes.consultationDetails: DesktopDestination.consultations,
    AppRoutes.sendConsultation: DesktopDestination.consultations,
    AppRoutes.profilePatients: DesktopDestination.markedPatients,
  };

  /// Which item to highlight: the one of the page on top, or for a page of
  /// no item (search, a calculator page) of the page it was opened from,
  /// where [pages] are the open ones from the top down.
  static DesktopDestination? selectedAmong(
    Iterable<String> pages, {
    required HomeCubit homeCubit,
  }) {
    for (final page in pages) {
      final item = selectedFor(topPageName: page, homeCubit: homeCubit);
      if (item != null) return item;
    }
    return null;
  }

  static DesktopDestination? selectedFor({
    required String? topPageName,
    required HomeCubit homeCubit,
  }) {
    if (topPageName == AppRoutes.home) {
      final index = homeCubit.tabsController.index;
      if (index == homeCubit.communityTabIndex) {
        return DesktopDestination.community;
      }
      if (index == homeCubit.inboxTabIndex) return DesktopDestination.chats;
      if (index == homeCubit.profileTabIndex) return DesktopDestination.profile;
      if (index == homeCubit.notificationsTabIndex) {
        return DesktopDestination.notifications;
      }
      if (homeCubit.showClinicalTabs) {
        if (index == homeCubit.homeTabIndex) return DesktopDestination.home;
        if (index == homeCubit.patientsTabIndex) {
          return DesktopDestination.patients;
        }
      }
      return null;
    }
    final destination = _routeDestinations[topPageName];
    if (destination == DesktopDestination.patients &&
        homeCubit.hideClinicalTabs) {
      return null;
    }
    return destination;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final homeCubit = resolveHomeCubit();
    final shell = DesktopShellController.instance;
    return SizedBox(
      width: width,
      child: Material(
        color: t.surface,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: BorderDirectional(end: BorderSide(color: t.border)),
          ),
          child: BlocBuilder<HomeCubit, HomeState>(
            bloc: homeCubit,
            builder: (context, _) => ListenableBuilder(
              listenable: Listenable.merge([shell, homeCubit.tabsController]),
              builder: (context, _) => _SidebarContent(
                homeCubit: homeCubit,
                selected: selectedAmong(
                  shell.openPages,
                  homeCubit: homeCubit,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SidebarContent extends StatelessWidget {
  const _SidebarContent({required this.homeCubit, required this.selected});

  final HomeCubit homeCubit;
  final DesktopDestination? selected;

  /// Dialogs need a context under the app navigator; the sidebar sits
  /// beside it.
  BuildContext get _navigatorContext => navigatorKey.currentContext!;

  void _goToTab(int index) {
    final shell = DesktopShellController.instance;
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;
    shell.forgetClosedPages();
    if (!shell.homeIsTopPage) {
      navigator.popUntil(
        (route) => RouteLayout.nameOf(route) == AppRoutes.home,
      );
    }
    final handler = shell.homeTabHandler;
    if (handler != null) {
      handler(index);
    } else {
      homeCubit.jumpToTabSafe(index);
    }
  }

  /// The page of a destination that takes the open pages off the stack;
  /// null for the ones that open over them.
  static String? _replacingPage(DesktopDestination destination) =>
      switch (destination) {
        DesktopDestination.home => AppRoutes.home,
        DesktopDestination.patients ||
        DesktopDestination.markedPatients => AppRoutes.patients,
        DesktopDestination.community => AppRoutes.community,
        DesktopDestination.chats => AppRoutes.inbox,
        DesktopDestination.profile => AppRoutes.profile,
        DesktopDestination.notifications => AppRoutes.notification,
        _ => null,
      };

  void _open(DesktopDestination destination, BuildContext context) {
    final shell = DesktopShellController.instance;
    final page = _replacingPage(destination);
    if (page == null || page == shell.topPageName) {
      shell.openFromMenu(() => _go(destination, context));
      return;
    }
    shell.leavePages(() {
      if (context.mounted) shell.openFromMenu(() => _go(destination, context));
    });
  }

  void _go(DesktopDestination destination, BuildContext context) {
    final doctor = homeCubit.currentDoctorModel;
    final home = homeCubit.homeDataModel;
    switch (destination) {
      case DesktopDestination.home:
        _goToTab(homeCubit.homeTabIndex);
      case DesktopDestination.patients:
        HomeActions.openDesktopPatients(homeCubit);
      case DesktopDestination.community:
        HomeActions.openCommunity(homeCubit);
      case DesktopDestination.chats:
        HomeActions.openInbox(homeCubit);
      case DesktopDestination.profile:
        HomeActions.openDesktopProfile(homeCubit);
      case DesktopDestination.notifications:
        HomeActions.openDesktopNotifications(homeCubit);
      case DesktopDestination.gfrCalculator:
        HomeActions.openCalculators(
          homeCubit: homeCubit,
          currentDoctorModel: doctor,
          homeDataModel: home,
        );
      case DesktopDestination.consultations:
        HomeActions.openConsultations(
          homeDataModel: home,
          currentDoctorModel: doctor,
        );
      case DesktopDestination.analytics:
        HomeActions.openAnalytics(
          context: _navigatorContext,
          currentDoctorModel: doctor,
          isDark: Theme.of(context).brightness == Brightness.dark,
        );
      case DesktopDestination.markedPatients:
        HomeActions.openDesktopPatients(homeCubit, marked: true);
    }
  }

  int _count(String? raw) => HomeActions.parseHomeInt(raw);

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final clinical = homeCubit.showClinicalTabs;
    final home = homeCubit.homeDataModel;
    final doctor = homeCubit.currentDoctorModel;

    Widget item(
      DesktopDestination destination,
      IconData icon,
      String label, {
      int badge = 0,
      bool muted = false,
    }) {
      return _SidebarItem(
        icon: icon,
        label: label,
        selected: selected == destination,
        badge: badge,
        mutedBadge: muted,
        height: muted ? 38 : AppSize.navItem,
        onTap: () => _open(destination, context),
      );
    }

    return SafeArea(
      right: false,
      left: false,
      child: Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: _side + 8),
              child: Row(
                children: [
                  Image.asset(AppImages.appIcon, width: 34, height: 34),
                  const SizedBox(width: 10),
                  Image.asset(
                    Theme.of(context).brightness == Brightness.dark
                        ? AppImages.whiteEgyAkin
                        : AppImages.blackEgyAkin,
                    height: 14,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (clinical) ...[
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: _side),
                child: AppButton(
                  label: context.tr(AppStrings.newPatient),
                  icon: Icons.add_rounded,
                  expand: true,
                  onPressed: () => HomeActions.openAddPatient(
                    context: _navigatorContext,
                    homeCubit: homeCubit,
                    currentDoctorModel: doctor,
                    homeData: home,
                  ),
                ),
              ),
              const SizedBox(height: 18),
            ],
            Expanded(
              // Up to the edge, so the scroll bar runs in the side space and
              // not over the counts.
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: _side),
                children: [
                  if (clinical) ...[
                    item(
                      DesktopDestination.home,
                      Icons.home_outlined,
                      context.tr(AppStrings.home),
                    ),
                    item(
                      DesktopDestination.patients,
                      Icons.groups_outlined,
                      context.tr(AppStrings.patients),
                      badge: _count(home.doctorPatientCount),
                      muted: false,
                    ),
                  ],
                  item(
                    DesktopDestination.community,
                    Icons.explore_outlined,
                    context.tr(AppStrings.community),
                  ),
                  BlocBuilder<InboxCubit, InboxState>(
                    bloc: sl<InboxCubit>(),
                    buildWhen: (a, b) => _unreadChats(a) != _unreadChats(b),
                    builder: (context, state) => item(
                      DesktopDestination.chats,
                      Icons.forum_outlined,
                      context.tr(AppStrings.inbox),
                      badge: _unreadChats(state),
                    ),
                  ),
                  item(
                    DesktopDestination.notifications,
                    Icons.notifications_none_rounded,
                    context.tr(AppStrings.notification),
                    badge: _count(home.unreadCount),
                  ),
                  item(
                    DesktopDestination.profile,
                    Icons.person_outline_rounded,
                    context.tr(AppStrings.profile),
                  ),
                  if (clinical) ...[
                    const SizedBox(height: 14),
                    Divider(height: 1, color: t.divider),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 14, 12, 6),
                      child: Text(
                        context.tr(AppStrings.tools),
                        style: AppText.caption.copyWith(color: t.muted),
                      ),
                    ),
                    _SidebarItem.tool(
                      label: context.tr(
                        PatientApiSwitch.useV4
                            ? 'Calculators'
                            : AppStrings.gfrCalc,
                      ),
                      icon: Icons.calculate_outlined,
                      selected: selected == DesktopDestination.gfrCalculator,
                      onTap: () =>
                          _open(DesktopDestination.gfrCalculator, context),
                    ),
                    _SidebarItem.tool(
                      label: context.tr(AppStrings.consultations),
                      icon: Icons.monitor_heart_outlined,
                      selected: selected == DesktopDestination.consultations,
                      badge: home.pendingConsultationCount ?? 0,
                      waiting: true,
                      onTap: () =>
                          _open(DesktopDestination.consultations, context),
                    ),
                    _SidebarItem.tool(
                      label: context.tr(AppStrings.analytics),
                      icon: Icons.bar_chart_rounded,
                      selected: false,
                      onTap: () => _open(DesktopDestination.analytics, context),
                    ),
                    _SidebarItem.tool(
                      label: context.tr(AppStrings.marked),
                      icon: Icons.bookmark_border_rounded,
                      selected: selected == DesktopDestination.markedPatients,
                      badge: _count(home.markedPatientsCount),
                      onTap: () =>
                          _open(DesktopDestination.markedPatients, context),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Divider(height: 1, color: t.divider),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(12, 14, 12, 6),
                    child: Text(
                      '${context.tr(AppStrings.learnSection)} · egyakin.com',
                      style: AppText.caption.copyWith(color: t.muted),
                    ),
                  ),
                  _SidebarItem.tool(
                    label: context.tr(AppStrings.articlesAndGuides),
                    icon: Icons.menu_book_outlined,
                    selected: false,
                    external: true,
                    onTap: () => openWebsite(WebsiteLinks.url(
                      WebsiteLinks.articles,
                      languageCode: context.currentLocale?.languageCode,
                    )),
                  ),
                  _SidebarItem.tool(
                    label: context.tr(AppStrings.videoLibrary),
                    icon: Icons.ondemand_video_outlined,
                    selected: false,
                    external: true,
                    onTap: () => openWebsite(WebsiteLinks.url(
                      WebsiteLinks.learn,
                      languageCode: context.currentLocale?.languageCode,
                    )),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: _side),
              child: _DoctorCard(
                name: _accountName(doctor, home),
                image: doctor.image,
                userId: doctor.id,
                detail: _doctorDetail(context, doctor, home),
                selected: selected == DesktopDestination.profile,
                onTap: () => _open(DesktopDestination.profile, context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Space on both sides of the menu.
  static const double _side = 14;

  static int _unreadChats(InboxState state) => state.maybeWhen(
    loaded: (threads, _, __, ___, ____, _____, ______, _______) =>
        unreadChats(threads),
    orElse: () => 0,
  );

  /// "Dr." only with an approved card, as on posts and the profile.
  static String _accountName(DoctorModel doctor, HomeModelResponse home) =>
      doctorName(
        firstName: doctor.firstName,
        lastName: doctor.lastName,
        role: home.isSyndicateCardRequired ?? '',
      );

  static String _doctorDetail(
    BuildContext context,
    DoctorModel doctor,
    HomeModelResponse home,
  ) {
    final parts = <String>[
      if ((doctor.specialty ?? '').trim().isNotEmpty) doctor.specialty!.trim(),
      // A community account follows no patients.
      if (!isNormalMember(home, doctor: doctor) &&
          (home.doctorPatientCount ?? '').trim().isNotEmpty)
        '${context.tr(AppStrings.patients)}: '
            '${home.doctorPatientCount!.trim()}',
    ];
    return parts.join(' · ');
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
    this.mutedBadge = false,
    this.height = AppSize.navItem,
  }) : external = false;

  const _SidebarItem.tool({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge = 0,
    this.external = false,
    bool waiting = false,
  }) : mutedBadge = !waiting,
       height = 38;

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final int badge;

  /// Plain grey number instead of a coloured pill (counts, not unread).
  final bool mutedBadge;
  final double height;

  /// Opens a page outside the app (in a new tab): shows an arrow.
  final bool external;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final color = selected ? t.primaryText : t.inkSoft;
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Semantics(
        selected: selected,
        button: true,
        child: Material(
          color: selected ? t.primarySoft : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.control),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRadius.control),
            hoverColor: t.surfaceMuted,
            onTap: onTap,
            child: SizedBox(
              height: height,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: color),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.table.copyWith(
                          color: color,
                          fontWeight: selected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (external)
                      Icon(Icons.north_east_rounded, size: 14, color: t.muted),
                    if (badge > 0)
                      mutedBadge
                          ? Text(
                              '$badge',
                              style: AppText.caption.copyWith(color: t.muted),
                            )
                          : AppCountBadge(count: badge),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DoctorCard extends StatelessWidget {
  const _DoctorCard({
    required this.name,
    required this.detail,
    required this.selected,
    required this.onTap,
    this.image,
    this.userId,
  });

  final String name;
  final String? image;
  final int? userId;
  final String detail;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Material(
      color: selected ? t.primarySoft : t.surfaceMuted.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipOval(
                child: LocalProfileAvatarImage(
                  imageUrl: image,
                  userId: userId,
                  width: 36,
                  height: 36,
                  fallback: AppInitialsAvatar(name: name, size: 36),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppText.secondary.copyWith(
                        color: t.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (detail.isNotEmpty)
                      Text(
                        detail,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.caption.copyWith(color: t.muted),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
