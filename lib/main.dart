import 'package:egy_akin/app/shared/widgets/app_keys.dart';
import 'package:egy_akin/app/routes/web_page_title.dart';
import 'package:egy_akin/exports.dart';
import 'package:egy_akin/app/responsive/desktop_app_shell.dart';
import 'package:egy_akin/app/responsive/desktop_shell_controller.dart';
import 'package:egy_akin/app/routes/web_url_observer.dart';
import 'package:egy_akin/features/chat/data/services/chat_drafts.dart';
import 'package:egy_akin/features/chat/data/services/chat_outbox.dart';
import 'package:egy_akin/features/chat/data/services/chat_push_delivery_ack.dart';
import 'package:egy_akin/features/chat/data/services/chat_realtime_service.dart';
import 'package:egy_akin/features/chat/data/services/kept_chats.dart';
import 'package:egy_akin/injection_container.dart' as di;
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/services/deep_link_handler.dart';
import 'package:egy_akin/app/services/doctor_leftovers.dart';
import 'package:egy_akin/app/services/idle_sign_out.dart';
import 'package:egy_akin/app/services/kept_drafts.dart';
import 'package:egy_akin/app/services/pending_sign_outs.dart';
import 'package:egy_akin/app/services/site_arrival.dart';
import 'package:egy_akin/app/services/website_sign_out_watch.dart';
import 'package:egy_akin/app/shared/functions/clean_old_temp_files.dart';
import 'package:egy_akin/app/shared/widgets/failed_part.dart';
import 'package:egy_akin/app/shared/widgets/keyboard_dismisser.dart';
import 'package:egy_akin/app/shared/widgets/keyboard_focus_ring.dart';
import 'package:egy_akin/app/utilities/release_log.dart';
import 'package:egy_akin/app/services/deep_link_navigation_service.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// FCM background isolate — must be a top-level function registered
/// *before* [runApp]. Posts delivered receipt per backend contract.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  silenceReleaseLogs();
  // Background isolate has its own binding + prefs.
  WidgetsFlutterBinding.ensureInitialized();
  await _ensureFirebaseInitialized();
  await ChatPushDeliveryAck.ackFromRemoteMessageData(
    message.data,
    background: true,
  );
}

/// AppDelegate already calls `FirebaseApp.configure()` on iOS. Dart may still
/// see `Firebase.apps` as empty, then hit `[core/duplicate-app]` — treat that
/// as success so Messaging keeps using `[DEFAULT]`.
Future<void> _ensureFirebaseInitialized() async {
  if (Firebase.apps.isNotEmpty) return;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (e) {
    final message = e.toString();
    if (message.contains('duplicate-app') || Firebase.apps.isNotEmpty) {
      return;
    }
    debugPrint('Firebase.initializeApp failed: $e');
    rethrow;
  }
}

/// Starts PostHog, then re-attaches a signed-in doctor.
Future<void> _initAnalytics() async {
  try {
    await AppAnalytics.init(
      apiBaseUrl: ApiEndPoint.baseUrl,
    ).timeout(const Duration(seconds: 5));
    if (di.sl.isRegistered<AppPreferences>()) {
      final doctor = await di.sl<AppPreferences>().getDoctorData();
      await AppAnalytics.identify(doctor?.id);
    }
  } catch (e) {
    debugPrint('Analytics init failed at startup: $e');
  }
}

void main() async {
  silenceReleaseLogs();
  // One kind of digits: the numbers of the Arabic app are 1, 2, 3 everywhere,
  // so its times and dates are too.
  for (final arabic in const ['ar', 'ar_EG']) {
    DateFormat.useNativeDigitsByDefaultFor(arabic, false);
  }
  // Web: real paths (egyakin.com/app/post/46) instead of #/ so links can be
  // shared and opened directly. The server's .htaccess sends every unknown
  // path under /app/ to index.html. No effect on mobile.
  usePathUrlStrategy();
  // Before the first page replaces the address the website opened.
  SiteArrival.read(Uri.base);
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  // Keep the native splash up until Flutter splash is ready (avoids white flash).
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  // Safety net: never leave TestFlight users stuck on the dark native splash
  // if startup hangs before SplashScreen can call remove().
  Future<void>.delayed(const Duration(seconds: 4), () {
    try {
      FlutterNativeSplash.remove();
    } catch (_) {}
  });

  // Set up global error handlers to prevent app crashes
  FlutterError.onError = (FlutterErrorDetails details) {
    final message = details.exceptionAsString();
    // Broken OG / CDN URLs often return HTML or empty bytes labeled as .png.
    // UI already falls back via CachedNetworkImage.errorWidget — don't dump.
    if (message.contains('Invalid image data')) {
      debugPrint('Skipped invalid image decode: $message');
      return;
    }
    FlutterError.presentError(details);
    debugPrint('FlutterError: ${details.exception}');
    debugPrint('Stack trace: ${details.stack}');
  };

  // A part that cannot be drawn says so instead of showing a grey box. Debug
  // builds keep Flutter's red one with the error in it.
  if (kReleaseMode) {
    ErrorWidget.builder = (_) => const FailedPart();
  }

  // Handle errors outside of Flutter framework
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('PlatformDispatcher error: $error');
    debugPrint('Stack trace: $stack');
    return true; // Return true to prevent app from crashing
  };

  // Push is mobile-only; there is no Firebase web app configured.
  if (!kIsWeb) {
    try {
      await _ensureFirebaseInitialized().timeout(const Duration(seconds: 8));
    } catch (e) {
      debugPrint('Firebase init skipped/failed at startup: $e');
    }

    // Register BEFORE runApp (backend requirement for delivery receipts).
    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    } catch (e) {
      debugPrint('FCM background handler register failed: $e');
    }
  }

  try {
    await di.diInit().timeout(const Duration(seconds: 12));
    // It prints every state, with the doctor's session and patients in it.
    if (kDebugMode) Bloc.observer = MyBlocObserver();
  } catch (e) {
    debugPrint('diInit failed at startup: $e');
  }

  // Not awaited: the first screen does not need it. What happens meanwhile is
  // kept and sent when it is ready.
  unawaited(_initAnalytics());

  // Load saved language + translations before first frame so splash
  // does not briefly show English keys.
  try {
    await LocalizationService.instance.initialize().timeout(
      const Duration(seconds: 5),
    );
  } catch (e) {
    debugPrint('Localization init failed at startup: $e');
  }

  // Do NOT await cold-start push capture here. Initializing
  // flutter_local_notifications before runApp can deadlock the iOS
  // main isolate (blank dark splash forever on TestFlight). MyApp
  // already captures cold-start after the first frame.
  runApp(const MyApp());
}

GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late NotificationServices notificationServices;
  final DeepLinkHandler _deepLinkHandler = DeepLinkHandler();
  final DeepLinkNavigationService _deepLinkNavigationService =
      DeepLinkNavigationService();
  late LocalizationBloc _localizationBloc;
  late ThemeBloc _themeBloc;

  @override
  void initState() {
    super.initState();

    notificationServices = di.sl<NotificationServices>();
    _localizationBloc = LocalizationBloc();
    _themeBloc = ThemeBloc();

    // Call post frame callback to ensure context is available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeNotificationServices();
      _initializeDeepLinks();
      // App-wide online for any route (Splash, Home, deep link, etc.).
      _bootstrapChatPresence();
      if (di.sl.isRegistered<PendingSignOuts>()) {
        unawaited(di.sl<PendingSignOuts>().flush());
      }
      unawaited(cleanOldTempFiles());
      unawaited(_checkLeftovers());
      if (kIsWeb) {
        _idleSignOut.start();
        _websiteSignOutWatch.start();
      }
    });
    // Locale is already loaded in main(); sync bloc state immediately
    // (don't wait for first frame or English keys flash on splash).
    _initializeLocalization();
    _initializeTheme();
  }

  final _idleSignOut = IdleSignOut(
    isSignedIn: () async =>
        (await di.sl<AppPreferences>().getString(AppLocalStrings.keyToken) ??
                '')
            .isNotEmpty,
    signOut: _signOutIdle,
  );

  final _websiteSignOutWatch = WebsiteSignOutWatch(
    token: () async =>
        await di.sl<AppPreferences>().getString(AppLocalStrings.keyToken),
    signOut: () => di.sl<HomeCubit>().signOutForUnUnauthenticated(ended: true),
  );

  static Future<void> _signOutIdle() async {
    await di.sl<HomeCubit>().signOut(onPurpose: false);
    // Shown over the sign-in screen, which opens on the next frame.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    customSnackBar(
      context: context,
      message: context.tr(
        'You were signed out because the app was not used for 12 hours.',
      ),
    );
  }

  /// Unsaved answers and lists kept for a doctor: old ones go, and so does
  /// everything of a doctor who is not the one signed in.
  static Future<void> _checkLeftovers() async {
    if (!di.sl.isRegistered<KeptDrafts>()) return;
    final doctor = await di.sl<AppPreferences>().getDoctorData();
    await DoctorLeftovers.claim(di.sl<SharedPreferences>(), doctor?.id);
    await di.sl<KeptDrafts>().purge();
    if (di.sl.isRegistered<KeptChats>()) await di.sl<KeptChats>().purge();
    // Messages left from the last time go out from whatever page opens.
    if (di.sl.isRegistered<ChatOutbox>()) {
      await ChatDrafts.instance.ensureLoaded();
      await di.sl<ChatOutbox>().flush();
    }
  }

  @override
  void dispose() {
    if (kIsWeb) {
      _idleSignOut.dispose();
      _websiteSignOutWatch.dispose();
    }
    super.dispose();
  }

  void _bootstrapChatPresence() {
    if (!di.sl.isRegistered<ChatRealtimeService>()) return;
    unawaited(di.sl<ChatRealtimeService>().bootstrapFromLocalSession());
  }

  Future<void> _initializeNotificationServices() async {
    // Cold-start capture after first frame — never block UI startup.
    try {
      await notificationServices.captureColdStartLaunch().timeout(
        const Duration(seconds: 6),
      );
    } catch (e) {
      debugPrint('Cold-start capture failed/timed out: $e');
    }
    try {
      await notificationServices.requestNotificationPermissions();
      notificationServices.firebaseInit();
      await notificationServices.getDeviceToken();
    } catch (e) {
      debugPrint('Notification services init failed: $e');
    }
  }

  Future<void> _initializeDeepLinks() async {
    _deepLinkHandler.initialize(navigatorKey.currentContext!);

    // Don't process deep links immediately - wait for home screen to be ready
    // The deep link will be processed when the home screen finishes loading
  }

  void _handlePendingDeepLink(String postId) {
    // This will be called when the app is ready to handle deep links
    // We'll implement this after the app is fully initialized
    debugPrint('Handling pending deep link for post: $postId');

    // Use the navigation service to handle the deep link
    if (navigatorKey.currentContext != null) {
      _deepLinkNavigationService.navigateToPostFromDeepLink(
        postId,
        navigatorKey.currentContext!,
      );
    }
  }

  Future<void> _initializeLocalization() async {
    _localizationBloc.add(InitializeLocalization());
  }

  Future<void> _initializeTheme() async {
    _themeBloc.add(InitializeTheme());
  }

  bool _orientationApplied = false;

  /// Phones stay portrait; tablets may rotate. Browsers can't lock.
  void _applyOrientationPolicy() {
    if (_orientationApplied || kIsWeb) return;
    _orientationApplied = true;
    final display = View.of(context).display;
    final shortestSide = display.size.shortestSide / display.devicePixelRatio;
    SystemChrome.setPreferredOrientations(
      shortestSide < 600 ? const [DeviceOrientation.portraitUp] : const [],
    );
  }

  @override
  Widget build(BuildContext context) {
    _applyOrientationPolicy();
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle.dark.copyWith(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
      ),
    );

    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => _localizationBloc),
        BlocProvider(create: (context) => _themeBloc),
      ],
      child: BlocBuilder<LocalizationBloc, LocalizationState>(
        builder: (context, state) {
          return BlocBuilder<ThemeBloc, ThemeState>(
            builder: (context, themeState) {
              return ScreenUtilInit(
                designSize: responsiveDesignSize(MediaQuery.sizeOf(context)),
                minTextAdapt: true,
                splitScreenMode: true,
                // Follow the phone's text size up to 1.3x; screens were
                // checked at that size. Never smaller than the design.
                child: MediaQuery.withClampedTextScaling(
                  minScaleFactor: 1.0,
                  maxScaleFactor: 1.3,
                  child: AnimatedTheme(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    data: themeState is ThemeLoaded && themeState.isDarkMode
                        ? Themes.darkTheme
                        : Themes.lightTheme,
                    child: MaterialApp(
                      // Web: the browser tab says it is the app, not the site.
                      title: kIsWeb ? 'EGYAKIN App' : AppStrings.appName,
                      navigatorKey: navigatorKey,
                      navigatorObservers: [
                        appRouteObserver,
                        AnalyticsRouteObserver(),
                        DesktopShellController.instance.observer,
                        WebUrlRouteObserver(),
                      ],
                      debugShowCheckedModeBanner: false,
                      theme: Themes.lightTheme,
                      darkTheme: Themes.darkTheme,
                      themeMode: themeState is ThemeLoaded
                          ? themeState.themeMode
                          : ThemeMode.light,
                      locale: state is LocalizationLoaded
                          ? state.locale
                          : (LocalizationService.instance.isInitialized
                                ? LocalizationService.instance.currentLocale
                                : const Locale('en')),
                      supportedLocales: LocalizationService.supportedLocales,
                      localizationsDelegates: const [
                        GlobalMaterialLocalizations.delegate,
                        GlobalWidgetsLocalizations.delegate,
                        GlobalCupertinoLocalizations.delegate,
                      ],
                      scrollBehavior: const AppScrollBehavior(),
                      builder: (context, child) => WebPageTitle(
                        child: KeyboardDismisser(
                          child: KeyboardFocusRing(
                            child: WebShellTheme(
                              child: AppKeys(
                                navigatorKey: navigatorKey,
                                child: DesktopAppShell(child: child!),
                              ),
                            ),
                          ),
                        ),
                      ),
                      onGenerateInitialRoutes: (initialRoute) => [
                        RouteGenerator.getInitialRoute(initialRoute),
                      ],
                      onGenerateRoute: (settings) {
                        debugPrint('Route requested: ${settings.name}');
                        return RouteGenerator.getRoute(settings);
                      },
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
