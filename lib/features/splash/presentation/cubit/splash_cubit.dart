import 'dart:convert';

import 'package:egy_akin/app/services/idle_session.dart';
import 'package:egy_akin/app/services/native_shared_auth.dart';
import 'package:egy_akin/app/services/patient_version_at_start.dart';
import 'package:egy_akin/app/services/website_session/website_session.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/features/authentication/data/models/authentication_with_google_model_response.dart';
import 'package:egy_akin/features/authentication/data/datasources/registration_form_cache.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/chat/data/services/chat_realtime_service.dart';
import 'package:egy_akin/features/chat/data/services/chat_session_cleanup.dart';

import '../../../../exports.dart';

class SplashCubit extends SafeCubit<SplashState> {
  SplashCubit(this._getAppSettingsUsecase) : super(const SplashState.loading());
  final GetAppSettingsUsecase _getAppSettingsUsecase;
  static SplashCubit get(context) => BlocProvider.of(context);

  /// The app opens without the website when it does not answer in time.
  static const _websiteTimeout = Duration(seconds: 5);

  Future<void> loadData() async {
    // Public, the same for everyone: no need to wait for the session below.
    final settings = _getAppSettingsUsecase.execute(NoParams());
    bool isAuthentication = false;
    String? token =
        await sl<AppPreferences>().getString(AppLocalStrings.keyToken);
    bool? isWelcomed =
        await sl<AppPreferences>().getBool(AppLocalStrings.isWelcomed) ?? false;
    // Web: one browser, one signed-in member on egyakin.com and /app.
    if (kIsWeb) {
      final synced = await _endIdleSession(token)
          ? (token: null, adopted: false)
          : await _syncWithWebsite(token);
      IdleSession.instance.touch();
      token = synced.token;
      if (synced.adopted && isWelcomed != true) {
        // A site member skips the first-run welcome and lands on home.
        isWelcomed = true;
        await sl<AppPreferences>().setBool(AppLocalStrings.isWelcomed, true);
      }
    }
    // Sessions from before the NotificationService extension shipped.
    unawaited(NativeSharedAuth.save(token));
    if (token != null && token != AppStrings.empty) {
      isAuthentication = true;
      // Go Online during splash (before Home / any screen) so peers see
      // Online within ~1s — not only after opening a chat room.
      if (sl.isRegistered<ChatRealtimeService>()) {
        unawaited(sl<ChatRealtimeService>().bootstrapFromLocalSession());
      }
    }
    bool appFreeze = false;
    bool forceUpdate = false;
    String? registrationFormVersion;
    final result = await settings;
    await result.fold<Future<void>>(
      (l) async {
        appFreeze = false;
        forceUpdate = false;
        await PatientVersionAtStart.failed();
      },
      (settings) async {
        await PatientVersionAtStart.answered(settings.patientApiVersion);
        SupportContact.apply(settings.supportEmail);
        appFreeze = settings.appFreeze ?? false;
        forceUpdate = settings.forceUpdate ?? false;
        registrationFormVersion = settings.registrationFormVersion;
      },
    );

    // Only the sign-up screen opens this form right away.
    final registrationForm = _syncRegistrationForm(registrationFormVersion);
    if (!isAuthentication) await registrationForm;
    if (isClosed) return;

    emit(SplashState.loaded(
      isAuthentication,
      isWelcomed,
      appFreeze,
      forceUpdate,
    ));
  }

  /// Web: nobody used the app in this browser for 12 hours, so its session
  /// ends, before the website's own could be brought back with it. A doctor
  /// who is signed in on the website stays: that session is a recent one.
  Future<bool> _endIdleSession(String? token) async {
    if (token == null || token.isEmpty || !IdleSession.instance.isOver) {
      return false;
    }
    try {
      final site = await fetchWebsiteStatus().timeout(
        _websiteTimeout,
        onTimeout: () => null,
      );
      if (site?.signedIn ?? false) return false;
      await signOutOnServer(sl<SignOutUsecase>());
      await clearChatSessionOnSignOut();
    } catch (e) {
      debugPrint('idle sign-out failed: ${e.runtimeType}');
    }
    final prefs = sl<AppPreferences>();
    await prefs.removeDoctorData();
    await prefs.removeData(AppLocalStrings.permissions);
    PermissionHelper.clearCache();
    return true;
  }

  /// Lines the app up with the website (see [decideWebSessionSync]): takes
  /// the website's account, follows it to another one, or brings back its
  /// expired session. Any failure leaves the app as it was.
  Future<({String? token, bool adopted})> _syncWithWebsite(
      String? token) async {
    final hasToken = token != null && token != AppStrings.empty;
    try {
      final prefs = sl<AppPreferences>();
      final appUserId = hasToken ? (await prefs.getDoctorData())?.id : null;
      final action = decideWebSessionSync(
        hasAppToken: hasToken,
        appUserId: appUserId,
        site: await fetchWebsiteStatus().timeout(
          _websiteTimeout,
          onTimeout: () => null,
        ),
      );
      switch (action) {
        case WebSessionAction.keep:
          return (token: token, adopted: false);
        case WebSessionAction.adopt:
          final body = await _websiteSession();
          final adopted = body == null ? null : await _saveWebsiteSession(body);
          return (token: adopted ?? token, adopted: adopted != null);
        case WebSessionAction.switchToSite:
          final body = await _websiteSession();
          if (body == null) return (token: token, adopted: false);
          await _signOutLocally();
          final adopted = await _saveWebsiteSession(body);
          return (token: adopted, adopted: adopted != null);
        case WebSessionAction.resume:
          final result = await resumeWebsiteSession(token!).timeout(
            _websiteTimeout,
            onTimeout: () => WebsiteResume.failed,
          );
          if (result != WebsiteResume.refused) {
            return (token: token, adopted: false);
          }
          await _signOutLocally();
          return (token: null, adopted: false);
      }
    } catch (e) {
      debugPrint('website session sync failed: $e');
      return (token: token, adopted: false);
    }
  }

  Future<Map<String, dynamic>?> _websiteSession() =>
      fetchWebsiteSession().timeout(_websiteTimeout, onTimeout: () => null);

  /// Ends the app's session in this browser only: the website already did
  /// (or moved on to another account), so it is not signed out again.
  Future<void> _signOutLocally() async {
    final prefs = sl<AppPreferences>();
    try {
      await clearChatSessionOnSignOut();
    } catch (_) {}
    await prefs.removeDoctorData(endWebsite: false);
    await prefs.removeData(AppLocalStrings.permissions);
    PermissionHelper.clearCache();
  }

  /// Saves the website's sign-in the way Google sign-in does (token, doctor
  /// data, permissions). Returns the token, or null when there is none.
  Future<String?> _saveWebsiteSession(Map<String, dynamic> body) async {
    try {
      final response = AuthenticationWithGoogleModelResponse.fromJson(body);
      final data = response.data;
      final token = data?.token ?? '';
      if (data == null || token.isEmpty || data.doctorModel == null) {
        return null;
      }
      final prefs = sl<AppPreferences>();
      markWebsiteSessionLinked(token);
      await prefs.setData(AppLocalStrings.keyToken, token);
      await prefs.setDoctorData(data.doctorModel!);
      if (data.permissions != null && data.permissions!.isNotEmpty) {
        await prefs.setData(
            AppLocalStrings.permissions, jsonEncode(data.permissions));
        await PermissionHelper.refreshPermissions();
      }
      return token;
    } catch (e) {
      debugPrint('website session adopt failed: $e');
      return null;
    }
  }

  /// Refetch `/registration/questions` when Settings version differs.
  Future<void> _syncRegistrationForm(String? serverVersion) async {
    try {
      final cache = RegistrationFormCache.instance;
      final storedVersion = await cache.getStoredVersion();
      final storedEmpty =
          storedVersion == null || storedVersion.isEmpty;
      final needsFetch = storedEmpty ||
          (serverVersion != null &&
              serverVersion.isNotEmpty &&
              storedVersion != serverVersion);
      if (!needsFetch) return;

      final raw = await sl<ApiServices>().getRegistrationQuestions();
      final form = RegistrationQuestionsResponse.fromJson(raw);
      if (form.data.isNotEmpty || form.version != null) {
        await cache.save(form);
      }
    } catch (e) {
      debugPrint('registration form sync failed: $e');
      // Keep the stored form on failure.
    }
  }
}
