import 'package:egy_akin/app/responsive/breakpoints.dart';
import 'package:egy_akin/app/routes/app_routes.dart';
import 'package:flutter/widgets.dart';

/// How wide each pushed page is on tablet/desktop windows (see
/// `ResponsivePageFrame`). Routes not listed here fill the window: splash,
/// home, the web view, deep-link redirects, and the onboarding/welcome/sign-in
/// /register/reset-password pages, which center their own content over a
/// full-bleed background, and the new-look change password and email
/// verification pages, which centre their form under a full-width bar.
abstract final class RouteLayout {
  static const Map<String, double> _maxWidths = {
    // Short forms.
    AppRoutes.contactUs: ContentWidth.form,

    // Feeds.
    AppRoutes.showSingleFeed: ContentWidth.feed,
    AppRoutes.postDetails: ContentWidth.feed,
    AppRoutes.comments: ContentWidth.feed,
    AppRoutes.notification: ContentWidth.feed,
    AppRoutes.savedPosts: ContentWidth.feed,
    AppRoutes.allDoctorPosts: ContentWidth.feed,
    AppRoutes.communitySearch: ContentWidth.feed,

    // Lists, details and editors.
    AppRoutes.currentPatients: ContentWidth.reading,
    AppRoutes.allPatients: ContentWidth.reading,
    AppRoutes.profilePatients: ContentWidth.reading,
    AppRoutes.markedPatients: ContentWidth.reading,
    AppRoutes.search: ContentWidth.reading,
    AppRoutes.doctorProfile: ContentWidth.reading,
    AppRoutes.doctorInfoView: ContentWidth.reading,
    AppRoutes.patientSectionDetails: ContentWidth.reading,
    AppRoutes.outcome: ContentWidth.reading,
    AppRoutes.gfrCalculator: ContentWidth.reading,
    AppRoutes.aboutUs: ContentWidth.reading,
    AppRoutes.sendConsultation: ContentWidth.reading,
    AppRoutes.consultation: ContentWidth.reading,
    AppRoutes.consultationDetails: ContentWidth.reading,
    AppRoutes.consultationFromAi: ContentWidth.reading,
    AppRoutes.createPostInCommunity: ContentWidth.reading,
    AppRoutes.groupDetailsInCommunity: ContentWidth.reading,
    AppRoutes.allGroupsInCommunity: ContentWidth.reading,
    AppRoutes.inviteMemberToGroupInCommunity: ContentWidth.reading,
    AppRoutes.createGroupInCommunity: ContentWidth.reading,
    AppRoutes.chatRoom: ContentWidth.reading,
    AppRoutes.chatInfo: ContentWidth.reading,
    AppRoutes.chatMediaGallery: ContentWidth.reading,
    AppRoutes.chatAddMembers: ContentWidth.reading,
    AppRoutes.chatForward: ContentWidth.reading,
    AppRoutes.chatSearch: ContentWidth.reading,
    AppRoutes.inboxMemberSearch: ContentWidth.reading,
    AppRoutes.inboxGroupCreate: ContentWidth.reading,
    AppRoutes.inboxArchived: ContentWidth.reading,
    AppRoutes.inboxGlobalSearch: ContentWidth.reading,
    AppRoutes.blockedUsers: ContentWidth.reading,
    AppRoutes.voiceRecord: ContentWidth.reading,
    AppRoutes.aiFormUpload: ContentWidth.reading,
    AppRoutes.createPoll: ContentWidth.reading,
    AppRoutes.more: ContentWidth.reading,
  };

  static double? maxWidthFor(String? routeName) => _maxWidths[routeName];

  /// Card widths that apply only on desktop (≥ 900px), in place of
  /// [_maxWidths]: composers.
  static const Map<String, double> _desktopMaxWidths = {
    AppRoutes.inviteMemberToGroupInCommunity: ContentWidth.compose,
    AppRoutes.createPoll: ContentWidth.compose,
  };

  /// The page width on desktop: [_desktopMaxWidths], else [maxWidthFor].
  static double? desktopMaxWidthFor(String? routeName) =>
      _desktopMaxWidths[routeName] ?? maxWidthFor(routeName);

  static double? desktopMaxWidthForRoute(Route<dynamic>? route) =>
      desktopMaxWidthFor(nameOf(route));

  /// Routes with their own desktop layout: on desktop (≥ 900px) they fill
  /// the content area instead of the centred column above.
  static const Set<String> _desktopFullWidth = {
    AppRoutes.community,
    AppRoutes.inbox,
    AppRoutes.notification,
    AppRoutes.consultation,
    AppRoutes.outcome,
    AppRoutes.gfrCalculator,
    AppRoutes.search,
    AppRoutes.more,
    AppRoutes.doctorInfoView,
    AppRoutes.doctorProfile,
    AppRoutes.allGroupsInCommunity,
    AppRoutes.groupDetailsInCommunity,
    AppRoutes.markedPatients,
    AppRoutes.createPostInCommunity,
    AppRoutes.createGroupInCommunity,
    AppRoutes.sendConsultation,
    AppRoutes.savedPosts,
    AppRoutes.allDoctorPosts,
    AppRoutes.comments,
    AppRoutes.communitySearch,
    AppRoutes.profilePatients,
    AppRoutes.showSingleFeed,
    AppRoutes.chatRoom,
    AppRoutes.inboxMemberSearch,
    AppRoutes.inboxGroupCreate,
    AppRoutes.inboxArchived,
    AppRoutes.inboxGlobalSearch,
    AppRoutes.blockedUsers,
    AppRoutes.consultationFromAi,
    AppRoutes.changePassword,
    AppRoutes.emailVerification,
    AppRoutes.contactUs,
    AppRoutes.aboutUs,
  };

  /// Community / Chats / Notifications (and their child pages) hide the
  /// desktop sidebar so they open as full-screen routes.
  static const Set<String> _desktopImmersive = {
    AppRoutes.community,
    AppRoutes.communitySearch,
    AppRoutes.showSingleFeed,
    AppRoutes.postDetails,
    AppRoutes.savedPosts,
    AppRoutes.allDoctorPosts,
    AppRoutes.allGroupsInCommunity,
    AppRoutes.groupDetailsInCommunity,
    AppRoutes.createPostInCommunity,
    AppRoutes.createGroupInCommunity,
    AppRoutes.inviteMemberToGroupInCommunity,
    AppRoutes.createPoll,
    AppRoutes.inbox,
    AppRoutes.chatRoom,
    AppRoutes.chatInfo,
    AppRoutes.chatMediaGallery,
    AppRoutes.chatAddMembers,
    AppRoutes.chatForward,
    AppRoutes.chatSearch,
    AppRoutes.inboxMemberSearch,
    AppRoutes.inboxGroupCreate,
    AppRoutes.inboxArchived,
    AppRoutes.inboxGlobalSearch,
    AppRoutes.notification,
  };

  static bool fillsDesktop(Route<dynamic>? route) =>
      _desktopFullWidth.contains(nameOf(route));

  static bool hidesDesktopSidebar(String? routeName) =>
      routeName != null && _desktopImmersive.contains(routeName);

  static double? maxWidthForRoute(Route<dynamic>? route) =>
      maxWidthFor(nameOf(route));

  /// Most generated routes don't pass their [RouteSettings] on, so their own
  /// `settings.name` is null; [tag] keeps the name they were requested with.
  static final Expando<String> _requestedNames = Expando('requestedRouteName');

  static Route<T> tag<T>(Route<T> route, String? name) {
    if (name != null) _requestedNames[route] = name;
    return route;
  }

  static String? nameOf(Route<dynamic>? route) =>
      route == null ? null : route.settings.name ?? _requestedNames[route];
}
