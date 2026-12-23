import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:egy_akin/app/constants/api_end_point.dart';
import 'package:egy_akin/app/routes/app_routes.dart';
import 'package:egy_akin/app/routes/route_layout.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

/// Product analytics (PostHog), shared by the phone apps and the web app.
///
/// **One source per fact.** Everything the API does (patients, sections,
/// consultations, AI, chat messages, posts, likes, groups, search, filters,
/// sign-up, login, server errors) is recorded by the Laravel server, which
/// also owns the doctor's profile in PostHog. The app records only what the
/// server cannot see:
///
/// * screens and bottom tabs (`$screen`)
/// * app opened / backgrounded / installed / updated (the SDK, phones only)
/// * notification taps, the force-update prompt
/// * the GFR calculator, which runs on the device
/// * requests that never reached the server (offline, timeout)
/// * Flutter errors, without their messages
///
/// Both sides use the same id for a doctor (the account id), so their events
/// join on one person. Nothing here ever sends a name, email, phone, patient
/// data or free text: [track] drops any property not on its allowlist.
///
/// Sends nothing unless the build talks to the production API in release
/// mode, or was built with `--dart-define=POSTHOG_STAGING=true` for a test.
class AppAnalytics {
  AppAnalytics._();

  static const _projectKey = 'phc_Aetpjsxo2kjPJtYbZXJGshChutFyeUokqvyru83cdtGi';
  static const _host = 'https://eu.i.posthog.com';
  static const _productionApiHost = 'api.egyakin.com';
  static const _allowStaging = bool.fromEnvironment('POSTHOG_STAGING');

  /// Property keys a client event may carry. Values must be a bool, a number
  /// or a short fixed word (see [_isSafeValue]).
  static const _allowedProperties = {
    'equation',
    'reason',
    'source',
    'type',
    // v4 feature events (no free text: fixed codes and counts only).
    'language',
    'filled_count',
    'tool',
    'percent',
    'missing',
    'warnings',
    'with_missing',
    'section',
    'is_owner',
    'tab',
    'kind',
    'question_code',
    'filled_fields',
    'cases',
    'variables',
    'issue',
    'eligibility',
    'key',
    'cached',
    'balance',
  };

  static bool _enabled = false;

  /// Calls made while [init] is still running, in order; null at other times.
  /// The app does not wait for PostHog before its first screen.
  static List<Future<void> Function()>? _early;
  static String _environment = '';
  static String _idPrefix = '';
  static String? _identifiedId;
  static String? _lastTab;
  static DateTime? _lastRequestFailure;

  static bool get isEnabled => _enabled;

  /// Which PostHog environment a build reports to, or null to send nothing.
  ///
  /// Production needs a release build whose API host is the production one.
  /// Anything else reports as staging only when explicitly asked for.
  @visibleForTesting
  static String? environmentFor({
    required String apiBaseUrl,
    required bool isReleaseMode,
    required bool allowStaging,
  }) {
    final host = Uri.tryParse(apiBaseUrl)?.host ?? '';
    if (isReleaseMode && host == _productionApiHost) return 'production';
    if (allowStaging) return 'staging';
    return null;
  }

  /// Starts analytics. Call once from `main()` after the app's own error
  /// handlers are set, so PostHog wraps them instead of being replaced.
  static Future<void> init({required String apiBaseUrl}) async {
    _early = [];
    try {
      await _start(apiBaseUrl);
    } finally {
      final early = _early ?? const [];
      _early = null;
      if (_enabled) {
        for (final call in early) {
          await call();
        }
      }
    }
  }

  /// Whether [call] has to wait for [init] to finish.
  static bool _isTooEarly(Future<void> Function() call) {
    final early = _early;
    if (early == null) return false;
    if (early.length < 50) early.add(call);
    return true;
  }

  static Future<void> _start(String apiBaseUrl) async {
    try {
      final environment = environmentFor(
        apiBaseUrl: apiBaseUrl,
        isReleaseMode: kReleaseMode,
        allowStaging: _allowStaging,
      );
      if (environment == null) {
        // A browser that once ran a staging test build stays opted in.
        if (kIsWeb) await Posthog().optOut();
        return;
      }

      final config = PostHogConfig(_projectKey)
        ..host = _host
        ..personProfiles = PostHogPersonProfiles.identifiedOnly
        ..captureApplicationLifecycleEvents = true
        ..sessionReplay = false
        ..surveys = false
        ..sendFeatureFlagEvent = false
        ..preloadFeatureFlags = false
        // The FCM token and notification contents stay out of PostHog;
        // taps are recorded by [notificationOpened] with the type only.
        ..capturePushNotificationSubscriptions = false
        ..capturePushNotificationOpened = false
        ..debug = kDebugMode
        ..beforeSend = [scrubEvent];
      config.errorTrackingConfig
        ..captureFlutterErrors = true
        ..capturePlatformDispatcherErrors = true;

      await Posthog().setup(config);
      if (kIsWeb && await Posthog().isOptOut()) {
        await Posthog().optIn();
      }

      _idPrefix = environment == 'production' ? '' : '$environment-';
      _environment = environment;
      await _registerSuperProperties();
      _enabled = true;
    } catch (e) {
      debugPrint('Analytics init skipped: $e');
    }
  }

  @visibleForTesting
  static String get platformName {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => 'android',
      TargetPlatform.iOS => 'ios',
      _ => defaultTargetPlatform.name,
    };
  }

  /// Ties this device to the signed-in account. The id only: the server sets
  /// the doctor's name and type on the same person.
  static Future<void> identify(int? userId) async {
    if (_isTooEarly(() => identify(userId))) return;
    if (!_enabled || userId == null || userId <= 0) return;
    final distinctId = '$_idPrefix$userId';
    if (_identifiedId == distinctId) return;
    _identifiedId = distinctId;
    await _guard(() => Posthog().identify(userId: distinctId));
  }

  /// Forgets the account on logout or account deletion.
  static Future<void> reset() async {
    if (_isTooEarly(reset)) return;
    if (!_enabled) return;
    _identifiedId = null;
    _lastTab = null;
    await _guard(() async {
      await Posthog().reset();
      // reset() also clears registered properties; every tile filters on them.
      await _registerSuperProperties();
    });
  }

  /// Properties on every event: which environment, which surface, which
  /// platform. Dashboards filter on all three.
  static Future<void> _registerSuperProperties() async {
    await Posthog().register('environment', _environment);
    await Posthog().register('site', 'app');
    await Posthog().register('platform', platformName);
    await Posthog().register('api_version', ApiEndPoint.versioning);
  }

  /// A screen view for a page opened outside a named route (desktop side
  /// panels and dialogs).
  static Future<void> screen(String? routeName) async {
    if (_isTooEarly(() => screen(routeName))) return;
    if (!_enabled) return;
    final name = screenNameFor(routeName);
    if (name == null) return;
    await _guard(() => Posthog().screen(screenName: name));
  }

  /// A bottom-tab (phone) or rail (desktop) change. Sent only when the tab
  /// really changes, since the tab listener fires on every rebuild.
  static Future<void> tab(String tabName) async {
    if (_isTooEarly(() => tab(tabName))) return;
    if (!_enabled || tabName == _lastTab) return;
    _lastTab = tabName;
    await _guard(() => Posthog().screen(screenName: '/tab/$tabName'));
  }

  /// Screen names that may leave the device: the app's own route names.
  /// Anything else (a web URL typed by hand, a deep link carrying a token)
  /// is sent as `other`.
  static const _knownScreens = {
    AppRoutes.splash,
    AppRoutes.onboarding,
    AppRoutes.welcome,
    AppRoutes.signIn,
    AppRoutes.register,
    AppRoutes.home,
    AppRoutes.currentPatients,
    AppRoutes.allPatients,
    AppRoutes.patients,
    AppRoutes.doctorProfile,
    AppRoutes.profile,
    AppRoutes.search,
    AppRoutes.patientSections,
    AppRoutes.patientSectionDetails,
    AppRoutes.contactUs,
    AppRoutes.addPatient,
    AppRoutes.outcome,
    AppRoutes.comments,
    AppRoutes.postDetails,
    AppRoutes.notification,
    AppRoutes.resetPassword,
    AppRoutes.emailVerification,
    AppRoutes.doctorInfoView,
    AppRoutes.gfrCalculator,
    AppRoutes.changePassword,
    AppRoutes.profilePatients,
    AppRoutes.aboutUs,
    AppRoutes.sendConsultation,
    AppRoutes.consultation,
    AppRoutes.consultationDetails,
    AppRoutes.community,
    AppRoutes.showSingleFeed,
    AppRoutes.consultationFromAi,
    AppRoutes.createPostInCommunity,
    AppRoutes.groupDetailsInCommunity,
    AppRoutes.allGroupsInCommunity,
    AppRoutes.inviteMemberToGroupInCommunity,
    AppRoutes.createGroupInCommunity,
    AppRoutes.communitySearch,
    AppRoutes.savedPosts,
    AppRoutes.allDoctorPosts,
    AppRoutes.webview,
    AppRoutes.markedPatients,
    AppRoutes.chatRoom,
    AppRoutes.inboxMemberSearch,
    AppRoutes.inboxGroupCreate,
    AppRoutes.inboxArchived,
    AppRoutes.inboxGlobalSearch,
    AppRoutes.chatInfo,
    AppRoutes.blockedUsers,
    AppRoutes.deleteAccount,
    AppRoutes.chatAddMembers,
    AppRoutes.chatForward,
    AppRoutes.chatSearch,
    AppRoutes.chatMediaGallery,
    AppRoutes.voiceRecord,
    AppRoutes.aiFormUpload,
    AppRoutes.createPoll,
    AppRoutes.more,
    AppRoutes.achievements,
  };

  /// The screen name PostHog gets for a route: one of [_knownScreens] or
  /// `other`, never a path that came from outside the app.
  static String? screenNameFor(String? routeName) {
    if (routeName == null || routeName.trim().isEmpty) return null;
    final path = Uri.tryParse(routeName.trim())?.path ?? '';
    return _knownScreens.contains(path) ? path : 'other';
  }

  /// A push or local notification the doctor tapped.
  static Future<void> notificationOpened(Map<String, dynamic> data) {
    final type = (data['notification_type'] ?? data['type'] ?? '')
        .toString()
        .trim();
    return track('notification_opened', {
      'type': type.isEmpty ? 'unknown' : type,
    });
  }

  /// A request that failed before any server answered (no network, DNS,
  /// timeout). Server-side failures are recorded by the server itself.
  /// At most one a minute, so an offline phone doesn't flood.
  static Future<void> requestFailed(String reason) async {
    final now = DateTime.now();
    final last = _lastRequestFailure;
    if (last != null && now.difference(last) < const Duration(minutes: 1)) {
      return;
    }
    _lastRequestFailure = now;
    await track('api_request_failed', {'reason': reason});
  }

  /// The only way the app sends its own events.
  static Future<void> track(
    String event, [
    Map<String, Object> properties = const {},
  ]) async {
    if (_isTooEarly(() => track(event, properties))) return;
    if (!_enabled) return;
    await _guard(
      () => Posthog().capture(
        eventName: event,
        properties: safeProperties(properties),
      ),
    );
  }

  @visibleForTesting
  static Map<String, Object> safeProperties(Map<String, Object> properties) {
    return Map<String, Object>.fromEntries(
      properties.entries.where(
        (entry) =>
            _allowedProperties.contains(entry.key) && _isSafeValue(entry.value),
      ),
    );
  }

  static bool _isSafeValue(Object value) {
    if (value is bool || value is num) return true;
    return value is String &&
        RegExp(r'^[A-Za-z0-9_.\-]{1,40}$').hasMatch(value);
  }

  /// Runs on every event the Dart side sends. Errors keep their type and
  /// stack frames but lose their message and Flutter's widget description,
  /// either of which can quote text from the screen or a request URL.
  @visibleForTesting
  static PostHogEvent? scrubEvent(PostHogEvent event) {
    if (event.event != r'$exception') return event;
    final properties = event.properties;
    if (properties == null) return event;
    properties.remove('flutter_error_details');
    properties.remove(r'$exception_message');
    final list = properties[r'$exception_list'];
    if (list is List) {
      for (final item in list) {
        if (item is Map) item.remove('value');
      }
    }
    return event;
  }

  static Future<void> _guard(Future<void> Function() call) async {
    try {
      await call();
    } catch (e) {
      // Analytics must never break a screen.
      debugPrint('Analytics call failed: $e');
    }
  }
}

/// Sends a `$screen` for every page route shown. The app's routes are built
/// without [RouteSettings], so the name comes from [RouteLayout.nameOf]
/// (PostHog's own observer would see no names).
class AnalyticsRouteObserver extends NavigatorObserver {
  void _send(Route<dynamic>? route) {
    if (route is! PageRoute) return;
    unawaited(
      AppAnalytics.screen(RouteLayout.nameOf(route) ?? route.settings.name),
    );
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _send(route);

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) =>
      _send(newRoute);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _send(previousRoute);
}
