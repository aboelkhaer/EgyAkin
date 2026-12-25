import 'package:egy_akin/app/routes/web_address.dart';
import 'package:egy_akin/app/services/app_analytics.dart';
import 'package:egy_akin/app/services/site_arrival.dart';
import 'package:egy_akin/app/shared/functions/force_update_dialog.dart';
import 'package:egy_akin/app/shared/functions/store_version_lookup.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:pub_semver/pub_semver.dart';

import '../../../../exports.dart';
import '../../../../app/services/deep_link_handler.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:egy_akin/app/theme/new_look/new_look.dart';
import 'package:egy_akin/features/v4_centers/data/center_invite_link.dart';
import 'package:egy_akin/features/v4_invites/data/doctor_invite_link.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _introController;

  late final Animation<double> _logoFade;
  late final Animation<double> _logoScale;
  late final Animation<double> _wordmarkFade;
  late final Animation<double> _footerFade;

  String currentUserVersion = '';
  bool _isConnected = true;
  StreamSubscription<bool>? _connectivitySub;
  Timer? _connectivityPoll;
  bool _restoringConnectivity = false;

  bool _settingsReady = false;
  bool _connectionChecked = false;

  /// The store check: the first screen waits this long for it. An answer that
  /// comes later still shows the update dialog, over the screen that is open.
  static const _updateCheckCap = Duration(seconds: 3);
  late final Future<void> _updateCheck;
  Timer? _updateCheckTimer;
  bool _updateCheckDone = false;
  bool _updateCheckCapReached = false;

  /// An administrator turned the forced update on: wait for the full check.
  bool _serverForcesUpdate = false;

  /// Completes when this screen is gone.
  final Completer<void> _left = Completer<void>();
  bool _forceUpdateRequired = false;
  bool _forceUpdateDialogShown = false;
  bool _appFreeze = false;
  bool _appFreezeDialogShown = false;
  bool _hasNavigated = false;
  String? _storeUrl;
  String? _latestStoreVersion;

  bool? _isAuth;
  bool? _isWelcomed;

  @override
  void initState() {
    super.initState();
    debugPrint('=== SPLASH SCREEN: initState called ===');

    // Drop the native splash once Flutter splash is on screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _logoFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
    );
    _logoScale = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
      ),
    );
    _wordmarkFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.28, 0.7, curve: Curves.easeOut),
    );
    _footerFade = CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.62, 1.0, curve: Curves.easeOut),
    );

    _introController.forward();
    _updateCheckTimer = Timer(_updateCheckCap, () {
      _updateCheckCapReached = true;
      unawaited(_tryProceed());
    });
    // Side by side with the settings call of [SplashCubit].
    _updateCheck = checkForUpdates();
    unawaited(_checkConnection());
  }

  @override
  void dispose() {
    _stopConnectivityWatch();
    _updateCheckTimer?.cancel();
    _introController.dispose();
    _left.complete();
    super.dispose();
  }

  Future<void> checkForUpdates() async {
    await getCurrentVersion();

    try {
      if (currentUserVersion.isNotEmpty) {
        await sl<AppPreferences>().setData('userAppVersion', currentUserVersion);
      }
      // No store builds on web — always the latest deployed version.
      if (kIsWeb) return;
      if (defaultTargetPlatform == TargetPlatform.android) {
        await _checkForAndroidUpdate();
      } else if (defaultTargetPlatform == TargetPlatform.iOS) {
        await _checkForiOSUpdate();
      }
    } finally {
      _updateCheckDone = true;
      if (_hasNavigated) {
        unawaited(_showLateForceUpdate());
      } else {
        await _tryProceed();
      }
    }
  }

  /// The store answered after the app had moved on.
  Future<void> _showLateForceUpdate() async {
    if (!_forceUpdateRequired || _forceUpdateDialogShown) return;
    await _left.future;
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    await _promptUpdate(context);
  }

  Future<void> getCurrentVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      currentUserVersion = packageInfo.version;
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('Failed to get package info: $e');
    }
  }

  Future<void> _checkForAndroidUpdate() async {
    try {
      final storeInfo = await StoreVersionLookup.fetch(isAndroid: true);
      if (storeInfo != null) {
        _latestStoreVersion = storeInfo.version;
        _storeUrl = storeInfo.storeUrl;
      } else {
        _storeUrl = kAndroidPlayStoreUrl;
      }

      // Prefer semver compare against the live Play Store version name.
      // Play's in-app update flag alone is not enough (can disagree with versionName).
      _forceUpdateRequired = _isStoreNewerThanCurrent();
    } catch (e) {
      // Debug / sideload builds often fail Play update checks — that's OK.
      debugPrint('Android update check failed: $e');
    }
  }

  Future<void> _checkForiOSUpdate() async {
    try {
      final storeInfo = await StoreVersionLookup.fetch(isAndroid: false);
      if (storeInfo == null) return;

      _latestStoreVersion = storeInfo.version;
      _storeUrl = storeInfo.storeUrl;
      _forceUpdateRequired = _isStoreNewerThanCurrent();
    } catch (e) {
      debugPrint('iOS update check failed: $e');
    }
  }

  Version? _parseVersion(String? versionString) {
    if (versionString == null || versionString.trim().isEmpty) return null;
    try {
      return Version.parse(versionString.split('.').take(3).join('.'));
    } catch (e) {
      debugPrint('Version parse error: $e');
      return null;
    }
  }

  /// True only when the store marketing version is strictly greater than installed.
  bool _isStoreNewerThanCurrent() {
    final current = _parseVersion(currentUserVersion);
    final store = _parseVersion(_latestStoreVersion);
    if (current == null || store == null) return false;
    return store > current;
  }

  Future<void> _ensureStoreVersionLoaded({required bool isAndroid}) async {
    if ((_latestStoreVersion ?? '').isNotEmpty) return;
    final storeInfo = await StoreVersionLookup.fetch(isAndroid: isAndroid);
    if (storeInfo == null) return;
    _latestStoreVersion = storeInfo.version;
    _storeUrl ??= storeInfo.storeUrl;
  }

  Future<void> _showForceUpdateIfNeeded() async {
    if (!mounted || _forceUpdateDialogShown) return;

    await _ensureStoreVersionLoaded(
      isAndroid: defaultTargetPlatform == TargetPlatform.android,
    );
    if (!mounted) return;

    // Never block users when their installed version is already >= store.
    if (!_isStoreNewerThanCurrent()) {
      _forceUpdateRequired = false;
      await _navigateToNextScreen();
      return;
    }

    await _promptUpdate(context);
  }

  Future<void> _promptUpdate(BuildContext context) async {
    if (_forceUpdateDialogShown) return;
    final isAndroid = defaultTargetPlatform == TargetPlatform.android;
    _forceUpdateDialogShown = true;
    unawaited(AppAnalytics.track('app_update_prompted'));
    await showForceUpdateDialog(
      context: context,
      isAndroid: isAndroid,
      storeUrl: _storeUrl,
      currentVersion: currentUserVersion,
      latestVersion: _latestStoreVersion,
      onAndroidInAppUpdate: isAndroid
          ? () async {
              final result = await InAppUpdate.performImmediateUpdate();
              if (result == AppUpdateResult.success) return;
              throw StateError('In-app update result: $result');
            }
          : null,
    );
  }

  Future<void> _checkConnection() async {
    final networkInfo = connectionProbe();
    _isConnected = await networkInfo.isConnected;
    _connectionChecked = true;
    if (!mounted) return;
    setState(() {});
    if (!_isConnected) {
      _startConnectivityWatch(networkInfo);
      return;
    }
    await _tryProceed();
  }

  void _startConnectivityWatch(NetworkInfo networkInfo) {
    _stopConnectivityWatch();
    _connectivitySub = networkInfo.onConnectivityChanged.listen((online) {
      if (online) {
        unawaited(_onConnectivityRestored());
      }
    });
    // Backup poll — some devices are slow / silent on status change.
    _connectivityPoll = Timer.periodic(const Duration(seconds: 2), (_) async {
      if (!mounted || _isConnected || _restoringConnectivity) return;
      final ok = await networkInfo.isConnected;
      if (ok) unawaited(_onConnectivityRestored());
    });
  }

  void _stopConnectivityWatch() {
    _connectivitySub?.cancel();
    _connectivitySub = null;
    _connectivityPoll?.cancel();
    _connectivityPoll = null;
  }

  Future<void> _onConnectivityRestored() async {
    if (!mounted || _isConnected || _restoringConnectivity) return;
    _restoringConnectivity = true;
    _stopConnectivityWatch();
    _isConnected = true;
    if (mounted) setState(() {});
    try {
      await _tryProceed();
    } finally {
      _restoringConnectivity = false;
    }
  }

  Future<void> _onSplashLoaded({
    required bool isAuth,
    required bool isWelcomed,
    required bool isAppFreeze,
    required bool isForceUpdate,
  }) async {
    _isAuth = isAuth;
    _isWelcomed = isWelcomed;
    _appFreeze = isAppFreeze;
    if (!isAppFreeze && _appFreezeDialogShown) {
      // Open again: the message goes and the app starts.
      _appFreezeDialogShown = false;
      Navigator.of(context, rootNavigator: true).pop();
    }

    // Backend force_update only applies when the store version is actually newer.
    if (isForceUpdate && !kIsWeb) {
      _serverForcesUpdate = true;
      await _updateCheck;
      final isAndroid = defaultTargetPlatform == TargetPlatform.android;
      _storeUrl ??= isAndroid ? kAndroidPlayStoreUrl : kIosAppStoreUrl;
      await _ensureStoreVersionLoaded(isAndroid: isAndroid);
      _forceUpdateRequired = _isStoreNewerThanCurrent();
    }

    _settingsReady = true;
    await _tryProceed();
  }

  Future<void> _tryProceed() async {
    if (!mounted || _hasNavigated) return;
    if (!_settingsReady || !_connectionChecked) return;
    if (!_updateCheckDone &&
        (_serverForcesUpdate || !_updateCheckCapReached)) {
      return;
    }

    if (_appFreeze) {
      if (!_appFreezeDialogShown) {
        _appFreezeDialogShown = true;
        _showErrorDialog(
          context.tr(AppStrings.appIsCurrentlyUnavailablePleaseTryLater),
        );
      }
      return;
    }

    // Final guard: only force update when store > current.
    if (_forceUpdateRequired && !_isStoreNewerThanCurrent()) {
      _forceUpdateRequired = false;
    }

    if (_forceUpdateRequired) {
      await _showForceUpdateIfNeeded();
      return;
    }

    await _navigateToNextScreen();
  }

  Future<void> _navigateToNextScreen() async {
    if (!mounted || _hasNavigated || _forceUpdateRequired || _appFreeze) {
      return;
    }
    if (!_isConnected) return;

    final isAuth = _isAuth ?? false;
    final isWelcomed = _isWelcomed ?? false;
    _hasNavigated = true;

    final deepLinkHandler = DeepLinkHandler();
    await deepLinkHandler.initialLinkRead;
    final hasPendingDeepLink = deepLinkHandler.hasPendingDeepLink();
    final inviteToken =
        await deepLinkHandler.getPendingInviteToken(clear: false);

    if (!mounted) return;

    if (hasPendingDeepLink) {
      debugPrint(
        'Splash screen: Found pending deep link, navigating to home to process it',
      );
    }

    if (inviteToken != null && inviteToken.isNotEmpty) {
      if (isAuth) {
        // Home joins the consultation with this account and opens it.
        Navigator.pushReplacementNamed(
          context,
          AppRoutes.home,
          arguments: 0,
        );
        return;
      }
      await _openRegister();
      return;
    }

    // Center invite (P2-F8): sign up with the center. Signed in, the home
    // screen asks whether to join it.
    if (!isAuth) {
      final centerToken = await CenterInviteLink.pending();
      if (!mounted) return;
      if (centerToken != null) {
        await _openRegister();
        return;
      }
    }

    // A colleague's invite: sign up with it. Signed in, the home screen
    // tells the server.
    if (!isAuth) {
      final doctorToken = await DoctorInviteLink.pending();
      if (!mounted) return;
      if (doctorToken != null) {
        await _openRegister();
        return;
      }
    }

    if (!isAuth && (WebStartPage.isSet || SiteArrival.fromSite)) {
      // A browser opened on a page, or from the website: sign in first,
      // without the first-run slides. Sign-in, register and reset password open as asked.
      final page = WebStartPage.takeSignedOutPage() ?? AppRoutes.signIn;
      if (!isWelcomed) {
        await sl<AppPreferences>().setBool(AppLocalStrings.isWelcomed, true);
        if (!mounted) return;
      }
      Navigator.pushReplacementNamed(context, page);
    } else if (isAuth && isWelcomed) {
      Navigator.pushReplacementNamed(context, AppRoutes.home, arguments: 0);
    } else if (isWelcomed) {
      Navigator.pushReplacementNamed(context, AppRoutes.signIn);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.welcome);
    }
  }

  /// Opened from an invitation: sign up without the first-run slides, which
  /// would otherwise come up at the next start, over the new account.
  Future<void> _openRegister() async {
    await sl<AppPreferences>().setBool(AppLocalStrings.isWelcomed, true);
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.register);
  }

  /// Stays until the app is open again; "Try again" asks the server.
  void _showErrorDialog(String message) {
    final cubit = SplashCubit.get(context);
    var asking = false;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => PopScope(
        canPop: false,
        child: NewLookTheme(
          child: StatefulBuilder(
            builder: (context, setDialog) => NLDialog(
              key: const ValueKey('app-unavailable-dialog'),
              icon: Icons.construction_rounded,
              tone: NLDialogTone.warning,
              title: context.tr(AppStrings.nlUnavailableTitle),
              message: message,
              primaryKey: const ValueKey('app-unavailable-retry'),
              primaryLabel: context.tr(AppStrings.tryAgain),
              primaryLeading: Icons.refresh_rounded,
              primaryLoading: asking,
              onPrimary: () async {
                setDialog(() => asking = true);
                await cubit.loadData();
                // Long enough to see that it was asked.
                await Future<void>.delayed(
                  const Duration(milliseconds: 400),
                );
                if (context.mounted) setDialog(() => asking = false);
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocalizationBloc, LocalizationState>(
      builder: (context, _) {
        return NewLookTheme(
          child: Builder(
            builder: (context) {
              final c = context.nl;
              final type = context.nlType;
              final reduceMotion = NewLookMetrics.reduceMotion(context);
              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle.light.copyWith(
                  statusBarColor: Colors.transparent,
                  systemNavigationBarColor: c.panel,
                  systemNavigationBarIconBrightness: Brightness.light,
                ),
                child: Scaffold(
                  backgroundColor: c.panel,
                  body: BlocListener<SplashCubit, SplashState>(
                    listener: (context, state) {
                      state.maybeWhen(
                        loaded:
                            (isAuth, isWelcomed, isAppFreeze, isForceUpdate) {
                              _onSplashLoaded(
                                isAuth: isAuth,
                                isWelcomed: isWelcomed,
                                isAppFreeze: isAppFreeze,
                                isForceUpdate: isForceUpdate,
                              );
                            },
                        orElse: () {},
                      );
                    },
                    child: NLGridPanel(
                      child: SafeArea(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  FadeTransition(
                                    opacity: _logoFade,
                                    child: ScaleTransition(
                                      scale: _logoScale,
                                      child: const NLLogo(size: 88, halo: true),
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  FadeTransition(
                                    opacity: _wordmarkFade,
                                    child: Text(
                                      'EGYAKIN',
                                      textDirection: TextDirection.ltr,
                                      style: TextStyle(
                                        fontFamily: NewLookFonts.mono,
                                        fontWeight: FontWeight.w500,
                                        fontSize: 22,
                                        letterSpacing: 22 * 0.12,
                                        color: c.panelText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Positioned(
                              left: 24,
                              right: 24,
                              bottom: 48,
                              child: FadeTransition(
                                opacity: _footerFade,
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    if (!_isConnected)
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 360,
                                        ),
                                        child: NLNotice(
                                          key: const ValueKey(
                                            'nl-splash-offline',
                                          ),
                                          kind: NLNoticeKind.warning,
                                          icon: Icons.wifi_off_rounded,
                                          text: context.tr(
                                            AppStrings.noInternetConnection,
                                          ),
                                        ),
                                      )
                                    else ...[
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(2),
                                        child: SizedBox(
                                          width: 160,
                                          height: 3,
                                          child: LinearProgressIndicator(
                                            value: reduceMotion ? 0.6 : null,
                                            minHeight: 3,
                                            backgroundColor: c.panelTrack,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  c.panelEmphasis,
                                                ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        context.tr(
                                          AppStrings.preparingYourWorkspace,
                                        ),
                                        textAlign: TextAlign.center,
                                        style: type.small.copyWith(
                                          color: c.panelMuted,
                                        ),
                                      ),
                                    ],
                                    if (currentUserVersion.isNotEmpty) ...[
                                      const SizedBox(height: 14),
                                      Text(
                                        'v$currentUserVersion',
                                        textDirection: TextDirection.ltr,
                                        style: TextStyle(
                                          fontFamily: NewLookFonts.mono,
                                          fontSize: 12,
                                          letterSpacing: 0.4,
                                          color: c.panelMuted,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
