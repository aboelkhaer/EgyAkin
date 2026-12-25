import 'package:egy_akin/app/routes/app_routes.dart';
import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:egy_akin/exports.dart' show PostCommunityModel;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// What the browser's address bar shows for a page, so a refresh or a
/// copied link opens the same page (see [WebStartPage]).
///
/// A page that needs more than its route name, such as a patient's file,
/// has its own address here; every other page keeps its route name.
abstract final class WebAddress {
  static const String followUpDue = '/followUpDue';
  static const String myRegistries = '/myRegistries';
  static const String myResearch = '/myResearch';
  static const String myTemplates = '/myTemplates';
  static const String findPatient = '/findPatient';
  static const String caseRequests = '/caseRequests';
  static const String calculators = '/calculators';
  static const String weeklyChallenge = '/weeklyChallenge';
  static const String leaderboard = '/leaderboard';

  /// What the address bar shows now; the browser tab takes its title from it.
  static final ValueNotifier<String?> shown = ValueNotifier(null);

  static final Expando<String> _addresses = Expando('webAddress');

  /// A patient's file, at one tab when [tab] is given.
  static String patient(String id, {String? tab}) =>
      tab == null ? '/patient/$id' : '/patient/$id?tab=$tab';

  static String patientLabs(String id) => '/patient/$id/labs';

  static String patientComments(String id) => '/patient/$id/comments';

  static String askAi(String patientId) => '/patient/$patientId/ask-ai';

  static String askDoctor(String patientId) => '/patient/$patientId/ask-doctor';

  /// One consultation; [received] when a colleague asked for it.
  static String consultation(String id, {required bool received}) =>
      received ? '/consultation/$id?received=1' : '/consultation/$id';

  /// The patients of one registry.
  static String registry(String key) => '/registry/$key';

  static String study(String id) => '/study/$id';

  /// The tabs of the community, in the order they show.
  static const List<String> communityTabs = [
    'feeds',
    'trending',
    'groups',
    'saved',
  ];

  static String community(int tab) => tab <= 0 || tab >= communityTabs.length
      ? AppRoutes.community
      : '${AppRoutes.community}?tab=${communityTabs[tab]}';

  static String communitySearch(String text) => text.trim().isEmpty
      ? AppRoutes.communitySearch
      : Uri(
          path: AppRoutes.communitySearch,
          queryParameters: {'q': text.trim()},
        ).toString();

  static String tool(String key) => '/tool/$key';

  /// A doctor's profile.
  static String doctor(String id) => '/doctor/$id';

  /// A group of the community.
  static String group(String id) => '/group/$id';

  /// The page that [address] belongs under, for the way back when it was
  /// opened from a link and not from a page of the app; null means home.
  static String? parentOf(String address) {
    final segments = Uri.tryParse(address)?.pathSegments ?? const [];
    return switch (segments) {
      ['patient', ...] => AppRoutes.patients,
      ['consultation', _, ...] => AppRoutes.consultation,
      ['tool', 'calculators' || 'drugs', ...] => calculators,
      ['tool',
        'research' || 'registries' || 'clinical-review' || 'research-feed',
        ...] =>
        AppRoutes.profile,
      ['post', ...] || ['doctor', ...] => AppRoutes.community,
      ['group', ...] => community(communityTabs.indexOf('groups')),
      _ => switch ('/${segments.firstOrNull}') {
        AppRoutes.savedPosts ||
        AppRoutes.communitySearch ||
        AppRoutes.allGroupsInCommunity ||
        weeklyChallenge ||
        leaderboard => AppRoutes.community,
        AppRoutes.changePassword ||
        AppRoutes.aboutUs ||
        AppRoutes.contactUs ||
        AppRoutes.blockedUsers ||
        AppRoutes.deleteAccount ||
        AppRoutes.doctorProfile => AppRoutes.profile,
        AppRoutes.gfrCalculator => calculators,
        _ => null,
      },
    };
  }

  static Route<T> tag<T>(Route<T> route, String? address) {
    if (address != null) _addresses[route] = address;
    return route;
  }

  static String? of(Route<dynamic>? route) =>
      route == null ? null : _addresses[route] ?? RouteLayout.nameOf(route);

  /// The address of a generated route, from its arguments; null keeps the
  /// route name.
  static String? forSettings(RouteSettings settings) {
    final args = settings.arguments;
    if (args is! Map) return null;
    switch (settings.name) {
      case AppRoutes.patientSections:
        final id = _id(args['patientId']);
        return id == null ? null : patient(id, tab: args['openTab'] as String?);
      case AppRoutes.showSingleFeed:
        final id =
            _id(args['feedId']) ??
            switch (args['feed']) {
              final PostCommunityModel post => _id(post.id),
              _ => null,
            };
        return id == null ? null : '/post/$id';
      case AppRoutes.comments:
        final id = _id(args['patientId']);
        return id == null ? null : patientComments(id);
      case AppRoutes.consultationFromAi:
        final id = _id(args['patientId']);
        return id == null ? null : askAi(id);
      case AppRoutes.sendConsultation:
        // Adding doctors to a consultation goes back to it.
        final about = _id(args['consultationId']);
        if (about != null) return consultation(about, received: false);
        final id = _id(args['patientId']);
        return id == null ? null : askDoctor(id);
      case AppRoutes.consultationDetails:
        final id = _id(args['consultationId']);
        return id == null
            ? null
            : consultation(id, received: args['isReceivedConsultation'] == true);
      case AppRoutes.allDoctorPosts:
        final id = _id(args['doctorId']);
        return id == null ? null : '/doctor/$id/posts';
      case AppRoutes.community:
        return community(args['initialTab'] is int ? args['initialTab'] : 0);
      case AppRoutes.communitySearch:
        return communitySearch('${args['initialValueInSearch'] ?? ''}');
      case AppRoutes.doctorInfoView:
        final id = _id(args['doctorId']);
        return id == null ? null : doctor(id);
      case AppRoutes.groupDetailsInCommunity:
        final id = _id(args['groupId']);
        return id == null ? null : group(id);
    }
    return null;
  }

  static String? _id(Object? value) {
    final id = value?.toString() ?? '';
    return RegExp(r'^\d+$').hasMatch(id) ? id : null;
  }

  /// The page around [context] now shows another part of itself, e.g. a
  /// tab of the patient file.
  static void update(
    BuildContext context,
    String address, {
    bool web = kIsWeb,
  }) {
    final route = ModalRoute.of(context);
    if (route == null) return;
    _addresses[route] = address;
    if (web && route.isCurrent) report(address);
  }

  static void report(String address) {
    shown.value = address;
    SystemNavigator.routeInformationUpdated(uri: Uri.parse(address));
  }
}

/// The page the browser was opened (or refreshed) on. The app always starts
/// at splash, which signs the doctor in; home then opens this page.
abstract final class WebStartPage {
  static String? _address;

  /// Pages a signed-out visitor may open directly.
  static const Set<String> signedOutPages = {
    AppRoutes.signIn,
    AppRoutes.register,
    AppRoutes.resetPassword,
  };

  static const Set<String> _startsAnyway = {
    '',
    AppRoutes.splash,
    AppRoutes.home,
    AppRoutes.welcome,
    AppRoutes.onboarding,
  };

  static bool get isSet => _address != null;

  static String? get address => _address;

  static void remember(String address, {bool web = kIsWeb}) {
    final path = Uri.tryParse(address)?.path;
    if (!web || path == null || _startsAnyway.contains(path)) return;
    _address = address;
  }

  /// The signed-out page the browser asked for, if it was one.
  static String? takeSignedOutPage() {
    final path = Uri.tryParse(_address ?? '')?.path;
    if (!signedOutPages.contains(path)) return null;
    _address = null;
    return path;
  }

  /// The page to open over home; only the first call gets it.
  static Uri? take() {
    final address = _address;
    _address = null;
    final uri = address == null ? null : Uri.tryParse(address);
    return uri == null || signedOutPages.contains(uri.path) ? null : uri;
  }
}
