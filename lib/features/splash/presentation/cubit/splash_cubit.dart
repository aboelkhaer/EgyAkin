import 'dart:convert';

import 'package:egy_akin/app/services/native_shared_auth.dart';
import 'package:egy_akin/app/services/website_session/website_session.dart';
import 'package:egy_akin/app/shared/functions/permissions_helper.dart';
import 'package:egy_akin/features/authentication/data/models/authentication_with_google_model_response.dart';
import 'package:egy_akin/features/authentication/data/datasources/registration_form_cache.dart';
import 'package:egy_akin/features/authentication/data/models/registration_questions_model.dart';
import 'package:egy_akin/features/chat/data/services/chat_realtime_service.dart';

import '../../../../exports.dart';

class SplashCubit extends Cubit<SplashState> {
  SplashCubit(this._getAppSettingsUsecase) : super(const SplashState.loading());
  final GetAppSettingsUsecase _getAppSettingsUsecase;
  static SplashCubit get(context) => BlocProvider.of(context);

  Future<void> loadData() async {
    bool isAuthentication = false;
    String? token =
        await sl<AppPreferences>().getString(AppLocalStrings.keyToken);
    bool? isWelcomed =
        await sl<AppPreferences>().getBool(AppLocalStrings.isWelcomed) ?? false;
    // Web: someone already signed in on egyakin.com/account gets the same
    // account here without a second sign-in.
    if (kIsWeb && (token == null || token == AppStrings.empty)) {
      token = await _adoptWebsiteSession();
      if (token != null && isWelcomed != true) {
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
    await Future.delayed(const Duration(seconds: AppStrings.splashDelay));
    bool appFreeze = false;
    bool forceUpdate = false;
    String? registrationFormVersion;
    final result = await _getAppSettingsUsecase.execute(NoParams());
    result.fold(
      (l) {
        appFreeze = false;
        forceUpdate = false;
      },
      (settings) {
        appFreeze = settings.appFreeze ?? false;
        forceUpdate = settings.forceUpdate ?? false;
        registrationFormVersion = settings.registrationFormVersion;
      },
    );

    await _syncRegistrationForm(registrationFormVersion);

    emit(SplashState.loaded(
      isAuthentication,
      isWelcomed,
      appFreeze,
      forceUpdate,
    ));
  }

  /// Saves the website's sign-in the way Google sign-in does (token, doctor
  /// data, permissions). Returns the token, or null when there is none.
  Future<String?> _adoptWebsiteSession() async {
    final body = await fetchWebsiteSession();
    if (body == null) return null;
    try {
      final response = AuthenticationWithGoogleModelResponse.fromJson(body);
      final data = response.data;
      final token = data?.token ?? '';
      if (data == null || token.isEmpty || data.doctorModel == null) {
        return null;
      }
      final prefs = sl<AppPreferences>();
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
